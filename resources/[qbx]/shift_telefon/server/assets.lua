-- shift_telefon - Garasje (shift_garages / player_vehicles) og Eiendom (nolag_properties). Bare lesing og GPS:
-- telefonen endrer ingenting i de systemene.
if not Telefon then return end

local function player(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return nil end
    return exports.qbx_core:GetPlayer(src)
end

---------------------------------------------------------------------------------------------------
-- Garasje
---------------------------------------------------------------------------------------------------

-- Garasjer og inntauingsplasser fra shift_garages sin config (navn -> koordinater).
local places
local function garagePlaces()
    if places then return places end
    places = {}
    local text = LoadResourceFile('shift_garages', 'config/config.lua') or ''
    for name, x, y, z in text:gmatch('%["([^"]+)"%]%s*=%s*{[^\n]*\n%s*coords%s*=%s*vector3%(%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)') do
        places[name] = vec3(tonumber(x), tonumber(y), tonumber(z))
    end
    return places
end

local function vehicleNames()
    local ok, list = pcall(function() return exports.qbx_core:GetVehiclesByName() end)
    return ok and list or {}
end

local function percent(v, max)
    v = tonumber(v) or max
    return math.max(0, math.min(100, math.floor(v / max * 100 + 0.5)))
end

local function ownVehicles(cid)
    local ok, rows = pcall(MySQL.query.await, [[
        SELECT vehicle, plate, garage_id, in_garage, impound, impound_data, fuel, engine, body, nickname
        FROM player_vehicles WHERE citizenid = ? AND COALESCE(job_vehicle, 0) = 0 AND COALESCE(gang_vehicle, 0) = 0
    ]], { cid })
    return ok and rows or {}
end

lib.callback.register('shift_telefon:getVehicles', function(src)
    local p = player(src)
    if not p then return false end
    local names = vehicleNames()
    local out = {}
    for _, v in ipairs(ownVehicles(p.PlayerData.citizenid)) do
        local info = names[v.vehicle]
        local state, loc
        if tonumber(v.impound) == 1 then
            state = 'Beslaglagt'
            local ok, data = pcall(json.decode, v.impound_data or '')
            loc = ok and type(data) == 'table' and data.reason or 'Inntauing'
        elseif v.in_garage == 1 or v.in_garage == true then
            state, loc = 'I garasjen', v.garage_id or 'Garasje'
        else
            state, loc = 'Ute', 'Ute på veien'
        end
        out[#out + 1] = {
            plate = v.plate,
            name = (v.nickname and v.nickname ~= '' and v.nickname) or (info and ('%s %s'):format(info.brand or '', info.name or ''):gsub('^%s+', '')) or v.vehicle,
            state = state, loc = loc,
            fuel = percent(v.fuel, 100), engine = percent(v.engine, 1000), body = percent(v.body, 1000),
        }
    end
    return out
end)

--- Hvor kjøretøyet er: ute på veien (finner bilen), i en garasje eller på inntauingsplassen.
lib.callback.register('shift_telefon:garageWaypoint', function(src, data)
    local p = player(src)
    if not p or type(data) ~= 'table' or type(data.plate) ~= 'string' then return false end
    for _, v in ipairs(ownVehicles(p.PlayerData.citizenid)) do
        if v.plate == data.plate then
            if tonumber(v.impound) ~= 1 and not (v.in_garage == 1 or v.in_garage == true) then
                local want = v.plate:gsub('%s+', ''):upper()
                for _, veh in ipairs(GetAllVehicles()) do
                    if (GetVehicleNumberPlateText(veh) or ''):gsub('%s+', ''):upper() == want then
                        local c = GetEntityCoords(veh)
                        return { x = c.x, y = c.y }
                    end
                end
                return { error = 'finner_ikke' }
            end
            local spot = garagePlaces()[v.garage_id or '']
            if tonumber(v.impound) == 1 then
                for name, c in pairs(garagePlaces()) do
                    if name:lower():find('inntau') or name:lower():find('impound') then spot = c break end
                end
            end
            return spot and { x = spot.x, y = spot.y } or { error = 'ukjent_sted' }
        end
    end
    return false
end)

---------------------------------------------------------------------------------------------------
-- Eiendom
---------------------------------------------------------------------------------------------------

local function propertyCoords(meta)
    local ok, m = pcall(json.decode, meta or '')
    if not ok or type(m) ~= 'table' then return nil end
    for _, key in ipairs({ 'entrance', 'door', 'managePoint' }) do
        local c = m[key]
        if type(c) == 'table' and c.x and c.y then return c end
    end
    local yard = m.yardZone
    if type(yard) == 'table' and type(yard.center) == 'table' then return yard.center end
    return nil
end

local function ownProperties(p)
    local cid, job = p.PlayerData.citizenid, p.PlayerData.job and p.PlayerData.job.name or ''
    local ok, rows = pcall(MySQL.query.await, [[
        SELECT p.id, p.address, p.label, p.type, p.metadata, 'Eier' AS role
            FROM properties p JOIN properties_owners o ON o.property_id = p.id
            WHERE o.type = 'user' AND o.identifier = ?
        UNION
        SELECT p.id, p.address, p.label, p.type, p.metadata, 'Leier' AS role
            FROM properties p JOIN properties_renters r ON r.property_id = p.id
            WHERE r.type = 'user' AND r.identifier = ? AND (r.rented_to IS NULL OR r.rented_to > NOW()) AND r.canceled_on IS NULL
        UNION
        SELECT p.id, p.address, p.label, p.type, p.metadata, 'Bedriften' AS role
            FROM properties p JOIN properties_owners o ON o.property_id = p.id
            WHERE o.type = 'society' AND o.identifier = ?
        UNION
        SELECT p.id, p.address, p.label, p.type, p.metadata, 'Nøkkel' AS role
            FROM properties p WHERE p.keyholders LIKE ?
    ]], { cid, cid, job, '%"' .. cid .. '"%' })
    return ok and rows or {}
end

local TYPES = { mlo = 'Leilighet', shell = 'Bolig', ipl = 'Bolig' }

lib.callback.register('shift_telefon:getProperties', function(src)
    local p = player(src)
    if not p then return false end
    local out, seen = {}, {}
    for _, r in ipairs(ownProperties(p)) do
        if not seen[r.id] then
            seen[r.id] = true
            out[#out + 1] = { id = r.id, name = r.label or r.address, addr = r.address or '', type = TYPES[r.type] or 'Eiendom', state = r.role, gps = propertyCoords(r.metadata) ~= nil }
        end
    end
    return out
end)

lib.callback.register('shift_telefon:propertyWaypoint', function(src, data)
    local p = player(src)
    if not p or type(data) ~= 'table' then return false end
    for _, r in ipairs(ownProperties(p)) do
        if r.id == tonumber(data.id) then
            local c = propertyCoords(r.metadata)
            return c and { x = c.x, y = c.y } or false
        end
    end
    return false
end)
