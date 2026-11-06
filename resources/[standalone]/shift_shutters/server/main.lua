local RES, FILE = GetCurrentResourceName(), 'data/shutters.json'
local shutters = json.decode(LoadResourceFile(RES, FILE) or '[]') or {}
local closed = {}

local validModel = {}
for _, m in ipairs(Config.models) do validModel[m] = true end

local function save()
    SaveResourceFile(RES, FILE, json.encode(shutters, { indent = true }), -1)
end

local function nextId()
    local max = 0
    for _, s in ipairs(shutters) do if s.id > max then max = s.id end end
    return max + 1
end

local function nearest(src, maxDist)
    local pos = GetEntityCoords(GetPlayerPed(src))
    local best, bestDist
    for i, s in ipairs(shutters) do
        local d = #(pos - vec3(s.coords.x, s.coords.y, s.coords.z))
        if d <= maxDist and (not bestDist or d < bestDist) then best, bestDist = i, d end
    end
    return best
end

local function setShutter(id, state)
    state = state and true or nil
    if closed[id] == state then return end
    closed[id] = state
    TriggerClientEvent('shift_shutters:state', -1, id, state == true)
end

lib.callback.register('shift_shutters:get', function()
    return shutters, closed
end)

RegisterNetEvent('shift_shutters:save', function(data)
    local src = source
    if not IsPlayerAceAllowed(src, 'command.shutterplace') then return end
    if type(data) ~= 'table' or not validModel[data.model] or type(data.coords) ~= 'table' then return end
    local s = {
        id = nextId(),
        model = data.model,
        label = tostring(data.label or ''):sub(1, 64),
        store = tonumber(data.store),
        coords = { x = tonumber(data.coords.x) + 0.0, y = tonumber(data.coords.y) + 0.0, z = tonumber(data.coords.z) + 0.0 },
        heading = (tonumber(data.heading) or 0.0) + 0.0,
    }
    shutters[#shutters + 1] = s
    save()
    TriggerClientEvent('shift_shutters:added', -1, s)
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = ('Port #%d lagret. Test med /shuttertoggle'):format(s.id) })
end)

RegisterCommand('shutterplace', function(src, args)
    if src == 0 then return end
    TriggerClientEvent('shift_shutters:place', src, args[1])
end, true)

RegisterCommand('shutteredit', function(src)
    if src == 0 then return end
    local i = nearest(src, 5.0)
    if not i then return TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen port innen 5 meter' }) end
    TriggerClientEvent('shift_shutters:edit', src, shutters[i])
end, true)

RegisterNetEvent('shift_shutters:update', function(id, data)
    local src = source
    if not IsPlayerAceAllowed(src, 'command.shutterplace') then return end
    if type(data) ~= 'table' or not validModel[data.model] or type(data.coords) ~= 'table' then return end
    for _, s in ipairs(shutters) do
        if s.id == id then
            s.model = data.model
            s.coords = { x = tonumber(data.coords.x) + 0.0, y = tonumber(data.coords.y) + 0.0, z = tonumber(data.coords.z) + 0.0 }
            s.heading = (tonumber(data.heading) or 0.0) + 0.0
            s.copiedFrom = nil -- regnes nå som håndplassert
            save()
            TriggerClientEvent('shift_shutters:updated', -1, s, closed[id] == true)
            TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = ('Port #%d oppdatert'):format(id) })
            return
        end
    end
end)

RegisterCommand('shuttertoggle', function(src)
    if src == 0 then return end
    local i = nearest(src, 15.0)
    if not i then return TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen port innen 15 meter' }) end
    local id = shutters[i].id
    setShutter(id, not closed[id])
end, true)

RegisterCommand('shutterall', function(src, args)
    local state = args[1] ~= 'open'
    for _, s in ipairs(shutters) do setShutter(s.id, state) end
end, true)

RegisterCommand('shutterdelete', function(src)
    if src == 0 then return end
    local i = nearest(src, 5.0)
    if not i then return TriggerClientEvent('ox_lib:notify', src, { type = 'error', description = 'Ingen port innen 5 meter' }) end
    local id = shutters[i].id
    table.remove(shutters, i)
    closed[id] = nil
    save()
    TriggerClientEvent('shift_shutters:removed', -1, id)
    TriggerClientEvent('ox_lib:notify', src, { type = 'success', description = ('Port #%d slettet'):format(id) })
end, true)

------------------------------------------------------------
-- /shuttercopy <butikk-nr>: kopier porter til alle like butikker
------------------------------------------------------------
local function storePoints()
    local src = LoadResourceFile('shift_storerobbery', 'data/default.lua')
    if not src then return nil end
    local ok, data = pcall(load(src))
    if not ok or type(data) ~= 'table' then return nil end
    return data
end

-- Beste rotasjon + flytting mellom to butikker (kasse, PC og safe som referanse)
local function fit(data, from, to)
    local a, b = {}, {}
    for _, kind in ipairs({ 'registers', 'computers', 'safes' }) do
        a[#a + 1], b[#b + 1] = data[kind][from], data[kind][to]
    end
    local ca, cb = vec3(0, 0, 0), vec3(0, 0, 0)
    for i = 1, #a do ca, cb = ca + a[i], cb + b[i] end
    ca, cb = ca / #a, cb / #b
    local sx, sy = 0.0, 0.0
    for i = 1, #a do
        local p, q = a[i] - ca, b[i] - cb
        sx = sx + p.x * q.x + p.y * q.y
        sy = sy + p.x * q.y - p.y * q.x
    end
    local th = math.atan(sy, sx)
    return function(c, heading)
        local dx, dy = c.x - ca.x, c.y - ca.y
        local cos, sin = math.cos(th), math.sin(th)
        return { x = cb.x + dx * cos - dy * sin, y = cb.y + dx * sin + dy * cos, z = c.z - ca.z + cb.z },
            (heading + math.deg(th)) % 360
    end
end

RegisterCommand('shuttercopy', function(src, args)
    local from = tonumber(args[1])
    local reply = function(msg, kind)
        if src == 0 then return print(msg) end
        TriggerClientEvent('ox_lib:notify', src, { type = kind or 'inform', description = msg })
    end
    if not from then return reply('Bruk: /shuttercopy <butikk-nr>', 'error') end

    local group
    for _, list in pairs(Config.storeGroups) do
        for _, n in ipairs(list) do if n == from then group = list end end
    end
    if not group then return reply('Butikken er ikke i noen gruppe i config.lua', 'error') end

    local data = storePoints()
    if not data then return reply('Fant ikke butikkposisjonene i shift_storerobbery', 'error') end

    local sources = {}
    for _, s in ipairs(shutters) do
        if s.store == from and not s.copiedFrom then sources[#sources + 1] = s end
    end
    if #sources == 0 then return reply(('Butikk %d har ingen plasserte porter'):format(from), 'error') end

    local copied, skipped = 0, {}
    for _, to in ipairs(group) do
        if to ~= from then
            local manual = false
            for _, s in ipairs(shutters) do
                if s.store == to and not s.copiedFrom then manual = true end
            end
            if manual then
                skipped[#skipped + 1] = to
            else
                -- fjern gamle kopier i denne butikken
                for i = #shutters, 1, -1 do
                    if shutters[i].store == to and shutters[i].copiedFrom then
                        local id = shutters[i].id
                        table.remove(shutters, i)
                        if closed[id] then closed[id] = nil end
                        TriggerClientEvent('shift_shutters:removed', -1, id)
                    end
                end
                local transform = fit(data, from, to)
                for _, s in ipairs(sources) do
                    local coords, heading = transform(s.coords, s.heading)
                    local new = {
                        id = nextId(), model = s.model, store = to, copiedFrom = from,
                        label = ('%s (kopi til butikk %d)'):format(s.label, to),
                        coords = coords, heading = heading,
                    }
                    shutters[#shutters + 1] = new
                    TriggerClientEvent('shift_shutters:added', -1, new)
                    copied = copied + 1
                end
            end
        end
    end
    save()
    local msg = ('Kopierte %d porter fra butikk %d.'):format(copied, from)
    if #skipped > 0 then msg = msg .. ' Hoppet over (har egne porter): ' .. table.concat(skipped, ', ') end
    reply(msg, 'success')
end, true)

-- Til butikkranet senere:
-- exports.shift_shutters:SetShutter(id, true/false)
-- exports.shift_shutters:SetStoreShutters(butikkNr, true/false)
exports('SetShutter', setShutter)
exports('SetStoreShutters', function(store, state)
    for _, s in ipairs(shutters) do
        if s.store == store then setShutter(s.id, state) end
    end
end)
