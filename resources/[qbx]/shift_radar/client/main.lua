-- shift_radar: frontradar i politibil + håndholdt lasermåler.
-- Måler kun fart og leser skilt. Den sier aldri noe om kjøretøyet er etterlyst eller stjålet.

local state = {
    mode = nil,        -- 'bil' | 'haand' | nil
    on = false,        -- radaren i bilen er slått på (følger bilen, se vehicleRadarOn)
    limit = GetResourceKvpInt('shift_radar:limit'),
    sound = GetResourceKvpInt('shift_radar:mute') ~= 1,
    target = nil,      -- siste måling { speed, plate, distance, ... }
    lock = nil,        -- låst måling (holdes til betjenten frigjør)
    aiming = false,
}

do
    local valid = false
    for i = 1, #Config.Limits do
        if Config.Limits[i] == state.limit then valid = true end
    end
    if not valid then state.limit = Config.DefaultLimit end
end

---------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------

local function isOfficer()
    local job = QBX.PlayerData and QBX.PlayerData.job
    return LocalPlayer.state.isLoggedIn and job and job.type == Config.JobType and job.onduty
end

-- wasabi_ambulance setter dead/laststand som statebag; IsEntityDead dekker vanlig GTA-død.
local function isIncapacitated()
    local s = LocalPlayer.state
    return s.dead or s.laststand or s.isDead or IsEntityDead(cache.ped)
end

local function isRadarVehicle(vehicle)
    if not vehicle or vehicle == 0 then return false end
    return GetVehicleClass(vehicle) == Config.VehicleClass or Config.ExtraVehicles[GetEntityModel(vehicle)] == true
end

-- Radaren er på per bil: statebag på kjøretøyet som serveren setter. Ikke-nettverkede
-- biler (lokale testbiler) huskes bare lokalt.
local localOn = {}
local pendingUntil = 0 -- egen bryter trykket nettopp: ikke les bilens tilstand før serveren har svart

local function vehicleRadarOn(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    if not NetworkGetEntityIsNetworked(vehicle) then return localOn[vehicle] == true end
    local on = Entity(vehicle).state.shiftRadarOn
    if on == nil then return Config.StartOn end
    return on == true
end

local function setVehicleRadarOn(vehicle, on)
    if NetworkGetEntityIsNetworked(vehicle) then
        TriggerServerEvent('shift_radar:server:setOn', NetworkGetNetworkIdFromEntity(vehicle), on)
    else
        localOn[vehicle] = on or nil
    end
end

local function trim(s)
    return (s or ''):match('^%s*(.-)%s*$')
end

local modelNames = {}
local function vehicleName(vehicle)
    local model = GetEntityModel(vehicle)
    if modelNames[model] then return modelNames[model] end

    local name
    local ok, info = pcall(function() return exports.qbx_core:GetVehiclesByHash(model) end)
    if ok and type(info) == 'table' and info.name then
        name = trim(((info.brand or '') .. ' ' .. info.name))
    end

    if not name or name == '' then
        local make = GetLabelText(GetMakeNameFromVehicleModel(model))
        local label = GetLabelText(GetDisplayNameFromVehicleModel(model))
        if make == 'NULL' then make = '' end
        if label == 'NULL' then label = GetDisplayNameFromVehicleModel(model) end
        name = trim(make .. ' ' .. label)
    end

    modelNames[model] = name
    return name
end

-- Grov norsk fargebetegnelse ut fra kjøretøyets faktiske RGB-farge.
local function colourName(vehicle)
    local r, g, b = GetVehicleColor(vehicle)
    local max, min = math.max(r, g, b), math.min(r, g, b)
    local v, s = max / 255, max > 0 and (max - min) / max or 0

    if v < 0.16 then return 'Svart' end
    if s < 0.18 then
        if v > 0.82 then return 'Hvit' end
        if v > 0.5 then return 'Sølv' end
        return 'Grå'
    end

    local h
    if max == r then h = ((g - b) / (max - min)) % 6
    elseif max == g then h = (b - r) / (max - min) + 2
    else h = (r - g) / (max - min) + 4 end
    h = h * 60

    if h < 15 or h >= 345 then return v < 0.45 and 'Vinrød' or 'Rød' end
    if h < 45 then return v < 0.6 and 'Brun' or 'Oransje' end
    if h < 70 then return 'Gul' end
    if h < 165 then return 'Grønn' end
    if h < 200 then return 'Turkis' end
    if h < 255 then return 'Blå' end
    if h < 290 then return 'Lilla' end
    return 'Rosa'
end

local function placeName(coords)
    local street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
    local zone

    if GetResourceState('sander-test') == 'started' then
        local ok, custom = pcall(function() return exports['sander-test']:GetZoneName(coords) end)
        if ok and custom and custom ~= '' then zone = custom end
    end

    if not zone then
        local label = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
        if label ~= 'NULL' and label ~= '' then zone = label end
    end

    if street ~= '' and zone then return street .. ', ' .. zone end
    return street ~= '' and street or zone or 'Ukjent sted'
end

local function clockNow()
    local _, _, _, h, m, s = GetLocalTime()
    return ('%02d:%02d:%02d'):format(h, m, s)
end

local function notify(description, kind)
    lib.notify({ description = description, type = kind or 'inform' })
end

---------------------------------------------------------------------------
-- Måling
---------------------------------------------------------------------------

local function measure(vehicle, distance, ownSpeed)
    local coords = GetEntityCoords(vehicle)
    return {
        speed = math.floor(GetEntitySpeed(vehicle) * 3.6 + 0.5),
        plate = trim(GetVehicleNumberPlateText(vehicle)),
        distance = math.floor(distance + 0.5),
        ownSpeed = ownSpeed,
        entity = vehicle,
        coords = coords,
    }
end

-- Nærmeste kjøretøy rett foran politibilen, innenfor en stråle som blir litt bredere
-- med avstanden. Bruker kjøretøy-poolen i stedet for shapetest, slik at målet ikke
-- forsvinner hver gang strålen treffer en stolpe eller en bakketopp midt på bilen.
local function scanFront(vehicle)
    local origin = GetEntityCoords(vehicle)
    local forward = GetEntityForwardVector(vehicle)
    local cfg = Config.Front
    local best, bestAlong

    for _, other in ipairs(GetGamePool('CVehicle')) do
        -- Som en ekte trafikkradar ignoreres biler som står stille (parkerte biler langs
        -- veien ville ellers stjålet målet fra bilen som faktisk kjører foran).
        if other ~= vehicle and GetEntitySpeed(other) >= cfg.minSpeed then
            local delta = GetEntityCoords(other) - origin
            local along = delta.x * forward.x + delta.y * forward.y + delta.z * forward.z
            if along > cfg.minDistance and along < cfg.range and (not bestAlong or along < bestAlong) then
                local side = #(delta - forward * along)
                if side < cfg.laneWidth + cfg.spread * along then
                    best, bestAlong = other, along
                end
            end
        end
    end

    if best and HasEntityClearLosToEntity(vehicle, best, 17) then
        return best, bestAlong
    end
end

local function scanHandheld()
    local camCoords = GetFinalRenderedCamCoord()
    local rot = GetFinalRenderedCamRot(2)
    local pitch, yaw = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(yaw) * math.cos(pitch), math.cos(yaw) * math.cos(pitch), math.sin(pitch))
    local cfg = Config.Handheld
    local to = camCoords + dir * cfg.range

    -- 1 = verden, 2 = kjøretøy: treffer laseren en vegg først, er det ingen måling.
    -- Peds er ikke med i flaggene, så sitter du i en bil er det den som må ignoreres.
    local ignore = cache.vehicle or cache.ped
    local handle = StartShapeTestCapsule(camCoords.x, camCoords.y, camCoords.z, to.x, to.y, to.z, cfg.radius, 3, ignore, 7)
    local status, hit, endCoords, _, entity
    repeat
        Wait(0)
        status, hit, endCoords, _, entity = GetShapeTestResult(handle)
    until status ~= 1

    local pedCoords = GetEntityCoords(cache.ped)
    if hit == 1 and entity ~= 0 and GetEntityType(entity) == 2 and entity ~= cache.vehicle then
        return entity, #(endCoords - pedCoords)
    end

    -- Bommer strålen (lang avstand, liten bil), tar vi bilen nærmest siktelinja.
    local best, bestSide
    for _, vehicle in ipairs(GetGamePool('CVehicle')) do
        if vehicle ~= cache.vehicle then
            local delta = GetEntityCoords(vehicle) - camCoords
            local along = delta.x * dir.x + delta.y * dir.y + delta.z * dir.z
            if along > 3.0 and along < cfg.range then
                local side = #(delta - dir * along)
                if side < cfg.tolerance + cfg.spread * along and (not bestSide or side < bestSide) then
                    best, bestSide = vehicle, side
                end
            end
        end
    end

    if best and HasEntityClearLosToEntity(cache.ped, best, 17) then
        return best, #(GetEntityCoords(best) - pedCoords)
    end
end

local function updateLock(m)
    if not m or m.speed <= state.limit then return end
    if state.lock and m.speed <= state.lock.speed then return end

    state.lock = {
        speed = m.speed,
        limit = state.limit,
        plate = m.plate,
        model = vehicleName(m.entity),
        colour = colourName(m.entity),
        place = placeName(m.coords),
        distance = m.distance,
        ownSpeed = m.ownSpeed,
        unit = state.mode,
        time = GetCloudTimeAsInt(),
        clock = clockNow(),
    }

    if state.sound then
        SendNUIMessage({ action = 'beep' })
    end
end

---------------------------------------------------------------------------
-- HUD
---------------------------------------------------------------------------

-- Panelet legger seg etter resten av kjøretøy-HUD-en: til venstre for speedometeret
-- når shift_hud viser det, og over tastehintene (shift_vehiclehints) mens de vises.
-- style = speedometeret spilleren har valgt i shift_hud ('circular' eller 'linear').
local layout = { hud = false, hints = false, style = 'circular' }

local function readLayout()
    if GetResourceState('shift_hud') == 'started' then
        local ok, visible = pcall(function() return exports.shift_hud:isVehicleHudVisible() end)
        if ok then layout.hud = visible == true end
        local okStyle, style = pcall(function() return exports.shift_hud:getVehicleHudStyle() end)
        if okStyle and (style == 'circular' or style == 'linear') then layout.style = style end
    end
    if GetResourceState('shift_vehiclehints') == 'started' then
        local ok, visible = pcall(function() return exports.shift_vehiclehints:IsVisible() end)
        if ok then layout.hints = visible == true end
    end
end

local pushHud
AddEventHandler('shift_hud:vehicleHudVisible', function(visible)
    layout.hud = visible == true
    if pushHud then pushHud() end
end)

AddEventHandler('shift_hud:settingChanged', function(key, value)
    if key ~= 'vehicleHudStyle' or (value ~= 'circular' and value ~= 'linear') then return end
    layout.style = value
    if pushHud then pushHud() end
end)

AddEventHandler('shift_vehiclehints:visible', function(visible)
    layout.hints = visible == true
    if pushHud then pushHud() end
end)

-- Restartes en av dem mens de vises, kommer det ikke noe «skjult»-signal; nullstill selv.
AddEventHandler('onClientResourceStop', function(resource)
    if resource == 'shift_vehiclehints' then layout.hints = false
    elseif resource == 'shift_hud' then layout.hud = false
    else return end
    if pushHud then pushHud() end
end)

local lastHud
function pushHud()
    local show = state.mode == 'bil' and state.on or state.mode == 'haand' and state.aiming
    if show and (IsPauseMenuActive() or IsHudHidden() or isIncapacitated()) then show = false end

    local t, l = state.target, state.lock
    local payload = {
        action = 'hud',
        show = show and true or false,
        mode = state.mode,
        limit = state.limit,
        own = state.mode == 'bil' and cache.vehicle and math.floor(GetEntitySpeed(cache.vehicle) * 3.6 + 0.5) or nil,
        target = t and { speed = t.speed, plate = t.plate, distance = t.distance } or nil,
        lock = l and { speed = l.speed, plate = l.plate, clock = l.clock, over = l.speed - l.limit } or nil,
        layout = { hud = layout.hud, hints = layout.hints, style = layout.style },
    }

    local encoded = json.encode(payload)
    if encoded ~= lastHud then
        lastHud = encoded
        SendNUIMessage(payload)
    end
end

---------------------------------------------------------------------------
-- Radialmeny (shift_radialmenu / ox_lib). Knappen «Radar» legges inn herfra og bare
-- når du er politi på vakt i radarbil eller holder lasermåleren.
---------------------------------------------------------------------------

local radialShown = false
local printLock

local function buildMenus()
    local items = {}

    if state.mode == 'bil' then
        items[#items + 1] = {
            icon = 'power-off',
            label = state.on and 'Slå av radar' or 'Slå på radar',
            keepOpen = true,
            onSelect = function()
                state.on = not state.on
                if cache.vehicle then
                    pendingUntil = GetGameTimer() + 1500
                    setVehicleRadarOn(cache.vehicle, state.on)
                end
                if not state.on then state.target = nil end
                readLayout()
                buildMenus()
                pushHud()
            end,
        }
    end

    items[#items + 1] = {
        icon = 'lock-open',
        label = 'Frigjør lås',
        onSelect = function()
            if not state.lock then return notify('Ingen måling er låst.') end
            state.lock = nil
            pushHud()
            notify('Låsen er frigjort.')
        end,
    }
    items[#items + 1] = { icon = 'print', label = 'Skriv ut måling', onSelect = function() printLock() end }
    items[#items + 1] = { icon = 'gauge-high', label = ('Fartsgrense · %d'):format(state.limit), menu = 'shift_radar_limits' }
    items[#items + 1] = {
        icon = state.sound and 'volume-high' or 'volume-xmark',
        label = state.sound and 'Lyd · På' or 'Lyd · Av',
        keepOpen = true,
        onSelect = function()
            state.sound = not state.sound
            SetResourceKvpInt('shift_radar:mute', state.sound and 0 or 1)
            buildMenus()
        end,
    }

    lib.registerRadial({ id = 'shift_radar_menu', items = items })

    local limits = {}
    for i = 1, #Config.Limits do
        local limit = Config.Limits[i]
        limits[i] = {
            icon = limit == state.limit and 'circle-check' or 'gauge',
            label = ('%d km/t'):format(limit),
            onSelect = function()
                state.limit = limit
                SetResourceKvpInt('shift_radar:limit', limit)
                buildMenus()
                pushHud()
                notify(('Fartsgrense satt til %d km/t.'):format(limit))
            end,
        }
    end
    lib.registerRadial({ id = 'shift_radar_limits', items = limits })
end

local function showRadial()
    buildMenus()
    lib.addRadialItem({ id = 'shift_radar', icon = 'satellite-dish', label = 'Radar', menu = 'shift_radar_menu' })
    radialShown = true
end

local function hideRadial()
    if radialShown then lib.removeRadialItem('shift_radar') end
    radialShown = false
end

-- shift_radialmenu tømmer hele radialen ved død/gjenoppliving og når den restartes.
local function reAddRadial()
    SetTimeout(500, function()
        if state.mode then showRadial() end
    end)
end

RegisterNetEvent('radialmenu:client:deadradial', function(isDead)
    if not isDead then reAddRadial() end
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource == 'shift_radialmenu' or resource == 'ox_lib' then reAddRadial() end
end)

---------------------------------------------------------------------------
-- Utskrift
---------------------------------------------------------------------------

printLock = function()
    local lock = state.lock
    if not lock then return notify('Ingen låst måling å skrive ut.', 'error') end

    if lib.progressBar({
        duration = 1500,
        label = 'Skriver ut måling',
        canCancel = true,
        disable = { combat = true },
    }) then
        TriggerServerEvent('shift_radar:server:print', {
            speed = lock.speed, limit = lock.limit, plate = lock.plate, model = lock.model,
            colour = lock.colour, place = lock.place, distance = lock.distance,
            ownSpeed = lock.unit == 'bil' and lock.ownSpeed or nil, unit = lock.unit, time = lock.time,
        })
    end
end

---------------------------------------------------------------------------
-- Løkker
---------------------------------------------------------------------------

local function resolveMode()
    -- Død/bevisstløs: ingen radar, og ingen Radar-knapp i den nedstrippede døds-radialen.
    if not isOfficer() or isIncapacitated() then return nil end
    local vehicle = cache.vehicle
    -- Lasermåleren: til fots når den er i hånda, i bil bare mens du faktisk sikter med den
    -- (GTA beholder valgt våpen når du setter deg inn, så ellers ville frontradaren aldri kommet).
    if cache.weapon == Config.Handheld.weapon and (not vehicle or IsPlayerFreeAiming(cache.playerId)) then
        return 'haand'
    end
    if vehicle and (cache.seat == -1 or cache.seat == 0) and isRadarVehicle(vehicle) then return 'bil' end
    return nil
end

local radarVehicle = false
local loopId = 0
local function measureLoop()
    loopId = loopId + 1
    local id = loopId
    while state.mode and id == loopId do
        local wait = 500

        if state.mode == 'bil' and state.on and cache.vehicle then
            wait = Config.Front.interval
            local own = math.floor(GetEntitySpeed(cache.vehicle) * 3.6 + 0.5)
            local target, distance = scanFront(cache.vehicle)
            state.target = target and measure(target, distance, own) or nil
            updateLock(state.target)
        elseif state.mode == 'haand' then
            state.aiming = IsPlayerFreeAiming(cache.playerId)
            if state.aiming then
                wait = Config.Handheld.interval
                local target, distance = scanHandheld()
                state.target = target and measure(target, distance, nil) or nil
                updateLock(state.target)
            else
                state.target = nil
            end
        else
            state.target = nil
        end

        pushHud()
        Wait(wait)
    end
    if id ~= loopId then return end
    state.target, state.aiming = nil, false
    pushHud()
end

CreateThread(function()
    while true do
        local mode = resolveMode()

        -- Går du av vakt eller logger ut, skal ikke en gammel låst måling bli med videre
        -- (til en annen karakter, eller til neste vakt timer senere).
        if state.lock and not isOfficer() then
            state.lock = nil
        end

        -- Radaren følger bilen: slått på i en bil står den på der til noen slår den av,
        -- mens en ny bil starter av. Sjåfør og passasjer foran deler samme bryter, så
        -- vi leser bilens tilstand hver runde i tilfelle den andre slo den av eller på.
        if cache.vehicle ~= radarVehicle then
            radarVehicle = cache.vehicle
            readLayout()
        end
        local on = vehicleRadarOn(cache.vehicle)
        if on ~= state.on and GetGameTimer() >= pendingUntil then
            state.on = on
            if not on then state.target = nil end
            if state.mode then buildMenus() end
            pushHud()
        end

        if mode ~= state.mode then
            local wasActive = state.mode ~= nil
            state.mode = mode
            state.target = nil
            if mode then
                showRadial()
                if not wasActive then CreateThread(measureLoop) end
                pushHud()
            else
                hideRadial()
            end
        end
        Wait(500)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    hideRadial()
end)
