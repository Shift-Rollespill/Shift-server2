--[[ ============================================================================
    sander-test • Lagring av in-game områdenavn  (vei_server.lua)
    ============================================================================
    Lagrer navn satt med /settsone, /settvei og tegne-verktøyet i fila
    zonenavn.json (ligger i denne resursen) og synker dem til alle spillere.

    RETTIGHETER:
      Kun Sander kan endre navn (+ serverkonsollen).
      Legg Sander sin license-ID i ADMINS-tabellen under.

      Slik finner Sander ID-en sin:
        1. Hopp inn i spillet og skriv  /minid
        2. Trykk F8 – der står "license:...." (kopier HELE linja)
        3. Lim den inn i ADMINS nedenfor (mellom 'license:' og ']').
============================================================================ ]]--

local STORE_FILE = 'zonenavn.json'
local Store = { zones = {}, streets = {}, areas = {}, roads = {}, calib = {} }

----------------------------------------------------------------------------
-- Last / lagre fil
----------------------------------------------------------------------------
local function loadStore()
    local raw = LoadResourceFile(GetCurrentResourceName(), STORE_FILE)
    if raw and raw ~= '' then
        local ok, data = pcall(json.decode, raw)
        if ok and type(data) == 'table' then
            Store.zones   = data.zones   or {}
            Store.streets = data.streets or {}
            Store.areas   = data.areas   or {}
            Store.roads   = data.roads   or {}
            Store.calib   = data.calib   or {}
        end
    end
end

local function saveStore()
    SaveResourceFile(GetCurrentResourceName(), STORE_FILE,
        json.encode(Store, { indent = true }), -1)
end

loadStore()

----------------------------------------------------------------------------
-- Rettighetssjekk  –  KUN Sander (+ serverkonsoll)
----------------------------------------------------------------------------
-- Fyll inn Sander sin license-ID her (finn den med /minid):
local ADMINS = {
    ['license:4eb078f98c51872ce3eb1dbada688654ee5072fe'] = true, -- Sander
}

local function canEdit(src)
    if src == 0 then return true end -- konsoll
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if ADMINS[id] then return true end
    end
    return false
end

local function deny(src)
    if src ~= 0 then
        TriggerClientEvent('sander:zone:notify', src, 'Du har ikke tilgang til dette', 'error')
    end
end

-- /minid : skriver spilleren sin license-ID i F8 (for å fylle ut ADMINS)
RegisterCommand('minid', function(src)
    if src == 0 then print('Kjør /minid inne i spillet.') return end
    local license
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, 8) == 'license:' then license = id break end
    end
    license = license or 'fant ingen license-ID'
    print(('[minid] %s -> %s'):format(GetPlayerName(src), license))
    TriggerClientEvent('sander:zone:showid', src, license)
end, false)

----------------------------------------------------------------------------
-- Synk til klient(er)
----------------------------------------------------------------------------
RegisterNetEvent('sander:zone:request', function()
    TriggerClientEvent('sander:zone:sync', source, Store)
end)

local function broadcast()
    TriggerClientEvent('sander:zone:sync', -1, Store)
end

----------------------------------------------------------------------------
-- Sett / fjern SONE
----------------------------------------------------------------------------
RegisterNetEvent('sander:zone:set', function(key, name)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(key) ~= 'string' or key == '' then return end
    Store.zones[key] = tostring(name)
    saveStore()
    broadcast()
end)

RegisterNetEvent('sander:zone:reset', function(key)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(key) ~= 'string' then return end
    if Store.zones[key] ~= nil then
        Store.zones[key] = nil
        saveStore()
        broadcast()
    end
end)

-- Sett mange soner på én gang (brukes av tegne-verktøyet)
RegisterNetEvent('sander:zone:setMany', function(keys, name)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(keys) ~= 'table' then return end
    name = tostring(name)
    local changed = false
    for _, key in ipairs(keys) do
        if type(key) == 'string' and key ~= '' then
            Store.zones[key] = name
            changed = true
        end
    end
    if changed then
        saveStore()
        broadcast()
    end
end)

----------------------------------------------------------------------------
-- Sett / fjern VEI  (lagres på gate-hash)
----------------------------------------------------------------------------
RegisterNetEvent('sander:street:set', function(hash, name)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(hash) ~= 'number' then return end
    Store.streets[tostring(hash)] = tostring(name)
    saveStore()
    broadcast()
end)

RegisterNetEvent('sander:street:reset', function(hash)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(hash) ~= 'number' then return end
    local k = tostring(hash)
    if Store.streets[k] ~= nil then
        Store.streets[k] = nil
        saveStore()
        broadcast()
    end
end)

----------------------------------------------------------------------------
-- EGNE SONER  (polygon eller sirkel)
----------------------------------------------------------------------------
local function nextAreaId()
    local max = 0
    for _, a in ipairs(Store.areas) do
        if type(a.id) == 'number' and a.id > max then max = a.id end
    end
    return max + 1
end

RegisterNetEvent('sander:area:add', function(area)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(area) ~= 'table' or type(area.name) ~= 'string' or area.name == '' then return end

    local clean = { id = nextAreaId(), name = tostring(area.name) }

    if type(area.poly) == 'table' and #area.poly >= 3 then
        clean.poly = {}
        for _, p in ipairs(area.poly) do
            if type(p) == 'table' and tonumber(p.x) and tonumber(p.y) then
                clean.poly[#clean.poly + 1] = { x = p.x + 0.0, y = p.y + 0.0 }
            end
        end
        if #clean.poly < 3 then return end
    elseif tonumber(area.r) and tonumber(area.cx) and tonumber(area.cy) then
        clean.cx = area.cx + 0.0
        clean.cy = area.cy + 0.0
        clean.r  = area.r + 0.0
    else
        return -- ugyldig form
    end

    Store.areas[#Store.areas + 1] = clean
    saveStore()
    broadcast()
end)

RegisterNetEvent('sander:area:delete', function(id)
    local src = source
    if not canEdit(src) then deny(src) return end
    for i, a in ipairs(Store.areas) do
        if a.id == id then
            table.remove(Store.areas, i)
            saveStore()
            broadcast()
            return
        end
    end
end)

RegisterNetEvent('sander:area:rename', function(id, name)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(name) ~= 'string' or name == '' then return end
    for _, a in ipairs(Store.areas) do
        if a.id == id then
            a.name = name
            saveStore()
            broadcast()
            return
        end
    end
end)

-- Merk om sonenavnet skal trykkes inn på kartet ved baking (bake_names.js)
RegisterNetEvent('sander:area:kart', function(id, on)
    local src = source
    if not canEdit(src) then deny(src) return end
    for _, a in ipairs(Store.areas) do
        if a.id == id then
            a.kart = (on == true) or nil
            saveStore()
            broadcast()
            return
        end
    end
end)

----------------------------------------------------------------------------
-- EGNE VEIER  (linjer tegnet i kart-editoren)
----------------------------------------------------------------------------
local function nextRoadId()
    local max = 0
    for _, r in ipairs(Store.roads) do
        if type(r.id) == 'number' and r.id > max then max = r.id end
    end
    return max + 1
end

RegisterNetEvent('sander:road:add', function(road)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(road) ~= 'table' or type(road.name) ~= 'string' or road.name == '' then return end
    if type(road.points) ~= 'table' or #road.points < 2 then return end

    local clean = { id = nextRoadId(), name = tostring(road.name), points = {} }
    for _, p in ipairs(road.points) do
        if type(p) == 'table' and tonumber(p.x) and tonumber(p.y) then
            clean.points[#clean.points + 1] = { x = p.x + 0.0, y = p.y + 0.0 }
        end
    end
    if #clean.points < 2 then return end

    Store.roads[#Store.roads + 1] = clean
    saveStore()
    broadcast()
end)

RegisterNetEvent('sander:road:delete', function(id)
    local src = source
    if not canEdit(src) then deny(src) return end
    for i, r in ipairs(Store.roads) do
        if r.id == id then
            table.remove(Store.roads, i)
            saveStore()
            broadcast()
            return
        end
    end
end)

RegisterNetEvent('sander:road:rename', function(id, name)
    local src = source
    if not canEdit(src) then deny(src) return end
    if type(name) ~= 'string' or name == '' then return end
    for _, r in ipairs(Store.roads) do
        if r.id == id then
            r.name = name
            saveStore()
            broadcast()
            return
        end
    end
end)

----------------------------------------------------------------------------
-- KALIBRERING  (kobler kartbildet i editoren til spillverdenen)
----------------------------------------------------------------------------
RegisterNetEvent('sander:calib:set', function(index, px, py, wx, wy)
    local src = source
    if not canEdit(src) then deny(src) return end
    if index ~= 1 and index ~= 2 then return end
    if not (tonumber(px) and tonumber(py) and tonumber(wx) and tonumber(wy)) then return end
    Store.calib['p' .. index] = { px = px + 0.0, py = py + 0.0, wx = wx + 0.0, wy = wy + 0.0 }
    saveStore()
    broadcast()
end)
