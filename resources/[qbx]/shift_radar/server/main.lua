local lastAction = {}

local function cooldown(src, key, ms)
    local now = GetGameTimer()
    local entry = lastAction[src]
    if not entry then
        entry = {}
        lastAction[src] = entry
    end
    if entry[key] and now - entry[key] < ms then return true end
    entry[key] = now
    return false
end

AddEventHandler('playerDropped', function()
    lastAction[source] = nil
end)

local function getOfficer(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local data = player.PlayerData
    if data.job.type ~= Config.JobType or not data.job.onduty then return end
    return data
end

local function cleanString(value, maxLength, pattern)
    if type(value) ~= 'string' then return nil end
    value = value:gsub(pattern or '[%c<>]', ''):sub(1, maxLength)
    value = value:match('^%s*(.-)%s*$')
    return value ~= '' and value or nil
end

local function cleanNumber(value, min, max)
    value = tonumber(value)
    if not value or value ~= value then return nil end
    return math.floor(math.max(min, math.min(max, value)) + 0.5)
end

local function isAllowedLimit(limit)
    for i = 1, #Config.Limits do
        if Config.Limits[i] == limit then return true end
    end
    return false
end

local function getCallsign(src)
    if GetResourceState('shift_dutygps') ~= 'started' then return nil end
    local ok, info = pcall(function()
        return exports.shift_dutygps:getCallsignInfo(src)
    end)
    return ok and info and info.callsign or nil
end

-- Radaren er slått på per bil (statebag på kjøretøyet), så den står på når du setter deg
-- inn i samme bil igjen, og både sjåfør og forsetepassasjer ser den samme radaren.
RegisterNetEvent('shift_radar:server:setOn', function(netId, on)
    local src = source
    if cooldown(src, 'toggle', 300) or not getOfficer(src) then return end

    local vehicle = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end

    local ped = GetPlayerPed(src)
    if GetVehiclePedIsIn(ped, false) ~= vehicle then return end
    if GetPedInVehicleSeat(vehicle, -1) ~= ped and GetPedInVehicleSeat(vehicle, 0) ~= ped then return end

    Entity(vehicle).state:set('shiftRadarOn', on == true or nil, true)
end)

RegisterNetEvent('shift_radar:server:print', function(m)
    local src = source
    if type(m) ~= 'table' or cooldown(src, 'print', 2500) then return end

    local officer = getOfficer(src)
    if not officer then return end

    -- Utskrift skjer fra radialen i radarbil eller med lasermåleren. Sjekk at spilleren
    -- faktisk sitter i et kjøretøy eller har en lasermåler, og ikke er død.
    local ped = GetPlayerPed(src)
    if ped == 0 or Player(src).state.dead then return end
    if GetVehiclePedIsIn(ped, false) == 0
        and (exports.ox_inventory:Search(src, 'count', 'WEAPON_PROLASER4') or 0) < 1 then
        return
    end

    local speed = cleanNumber(m.speed, 0, 400)
    local limit = cleanNumber(m.limit, 0, 200)
    local plate = cleanString(m.plate, 8, '[^%w ]')
    if not speed or not limit or not plate or not isAllowedLimit(limit) then return end

    local now = os.time()
    local measuredAt = cleanNumber(m.time, now - 12 * 3600, now + 60) or now
    local callsign = getCallsign(src)
    local charinfo = officer.charinfo or {}

    local radar = {
        id = ('RAD-%06d'):format(math.random(0, 999999)),
        speed = speed,
        limit = limit,
        over = math.max(0, speed - limit),
        plate = plate:upper(),
        model = cleanString(m.model, 40) or 'Ukjent kjøretøy',
        colour = cleanString(m.colour, 20),
        place = cleanString(m.place, 80) or 'Ukjent sted',
        distance = cleanNumber(m.distance, 0, 500),
        ownSpeed = cleanNumber(m.ownSpeed, 0, 400),
        unit = m.unit == 'haand' and 'haand' or 'bil',
        date = os.date('%d.%m.%Y', measuredAt),
        clock = os.date('%H:%M:%S', measuredAt),
        officer = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''):match('^%s*(.-)%s*$'),
        rank = officer.job.grade and officer.job.grade.name or 'Politi',
        callsign = callsign,
    }

    local metadata = {
        radar = radar,
        description = ('%d km/t i %d-sone · %s · %s %s'):format(radar.speed, radar.limit, radar.plate, radar.date, radar.clock),
    }

    if not exports.ox_inventory:CanCarryItem(src, Config.PaperItem, 1, metadata) then
        return TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Du har ikke plass til utskriften.' })
    end

    exports.ox_inventory:AddItem(src, Config.PaperItem, 1, metadata)
    -- Målingen kommer fra klienten, så logg hver utskrift (lar admins se om noen dikter opp målinger).
    print(('[shift_radar] %s (%s, id %d) skrev ut %s: %d km/t i %d-sone, %s, %s'):format(
        radar.officer, officer.citizenid, src, radar.id, radar.speed, radar.limit, radar.plate, radar.unit))
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = ('Måling %s skrevet ut.'):format(radar.id) })
end)

-- Viser arket til nærmeste spiller. Dataene hentes fra eget inventar på serveren,
-- så en klient kan ikke vise frem et ark den ikke har.
RegisterNetEvent('shift_radar:server:show', function(slot)
    local src = source
    if cooldown(src, 'show', 1500) then return end

    local item = exports.ox_inventory:GetSlot(src, tonumber(slot) or -1)
    if not item or item.name ~= Config.PaperItem or type(item.metadata) ~= 'table' or not item.metadata.radar then return end

    local ped = GetPlayerPed(src)
    if ped == 0 then return end
    local origin = GetEntityCoords(ped)
    local nearest, nearestDist = nil, Config.ShowDistance

    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        if target ~= src then
            local targetPed = GetPlayerPed(target)
            if targetPed ~= 0 then
                local dist = #(GetEntityCoords(targetPed) - origin)
                if dist < nearestDist then
                    nearest, nearestDist = target, dist
                end
            end
        end
    end

    if not nearest then
        return TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen er nær nok.' })
    end

    TriggerClientEvent('shift_radar:client:viewPaper', nearest, item.metadata.radar)
    TriggerClientEvent('ox_lib:notify', src, { type = 'inform', description = 'Du viser frem utskriften.' })
end)
