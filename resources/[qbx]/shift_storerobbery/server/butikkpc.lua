-- /butikkpc <butikknr>: kopierer FruitOS-maskinen («Butikk – safesystem») ved PC-en i én
-- butikk til alle butikker med samme planløsning. Props maskinen erstattet
-- (/fruitos erstatt) skjules også i de andre butikkene.
-- Butikker som allerede har en slik maskin, hoppes over. Etterpå: restart shift_fruitos.
--
-- Flytte butikk-PC-ene til en annen server (admin / serverkonsoll):
--   /butikkpc eksport   lagrer alle butikk-PC-ene i data/butikkpcs.json
--   /butikkpc import    legger dem inn i databasen (hopper over de som finnes)
-- Etterpå: restart shift_fruitos.

local EXPORT_FILE = 'data/butikkpcs.json'

local function exportMachines()
    local list = {}
    for _, m in ipairs(MySQL.query.await('SELECT * FROM shift_fruitos_machines WHERE profile = ?', { 'butikkran' }) or {}) do
        local hidden = {}
        for _, r in ipairs(MySQL.query.await('SELECT model, x, y, z, radius FROM shift_fruitos_removed WHERE machine_id = ?', { m.id }) or {}) do
            hidden[#hidden + 1] = { model = r.model, x = r.x, y = r.y, z = r.z, radius = r.radius }
        end
        list[#list + 1] = { prop = m.prop, profile = m.profile, x = m.x, y = m.y, z = m.z, heading = m.heading, hidden = hidden }
    end
    SaveResourceFile(GetCurrentResourceName(), EXPORT_FILE, json.encode(list, { indent = true }), -1)
    return #list
end

local function importMachines()
    local list = json.decode(LoadResourceFile(GetCurrentResourceName(), EXPORT_FILE) or 'null')
    if type(list) ~= 'table' then return nil end
    local existing = MySQL.query.await('SELECT x, y, z FROM shift_fruitos_machines WHERE profile = ?', { 'butikkran' }) or {}
    local added, skipped = 0, 0
    for _, m in ipairs(list) do
        local pos, has = vec3(m.x, m.y, m.z), false
        for _, e in ipairs(existing) do
            if #(vec3(e.x, e.y, e.z) - pos) <= 1.0 then has = true break end
        end
        if has then
            skipped = skipped + 1
        else
            local id = MySQL.insert.await(
                'INSERT INTO shift_fruitos_machines (prop, profile, x, y, z, heading, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
                { m.prop, m.profile, m.x, m.y, m.z, m.heading or 0.0, 'butikkpc import' })
            if id then
                added = added + 1
                for _, r in ipairs(m.hidden or {}) do
                    MySQL.insert.await(
                        'INSERT INTO shift_fruitos_removed (model, x, y, z, radius, machine_id, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
                        { r.model, r.x, r.y, r.z, r.radius or 0.3, id, 'butikkpc import' })
                end
            end
        end
    end
    return added, skipped
end

local PROFILE = 'butikkran'
local GROUPS = {
    ['24/7'] = { 1, 2, 3, 4, 6, 7, 8, 9, 10 },
    ['LTD']  = { 5, 11, 12, 13, 14 },
}

local function storeData()
    local gabz = GetResourceState('cfx-gabz-247') == 'started'
    local fm = GetResourceState('cfx-fm-supermarkets') == 'started'
    return gabz and require 'data.gabz' or fm and require 'data.fmshop' or require 'data.default'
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
    local cos, sin = math.cos(th), math.sin(th)
    return function(x, y, z, heading)
        local dx, dy = x - ca.x, y - ca.y
        return cb.x + dx * cos - dy * sin, cb.y + dx * sin + dy * cos, z - ca.z + cb.z,
            ((heading or 0.0) + math.deg(th)) % 360.0
    end
end

RegisterCommand('butikkpc', function(src, args)
    local function reply(msg, kind)
        if src == 0 then return print(msg) end
        TriggerClientEvent('ox_lib:notify', src, { type = kind or 'inform', description = msg, duration = 10000 })
    end

    if args[1] == 'eksport' then
        return reply(('Lagret %d butikk-PC-er i %s. Ta med hele shift_storerobbery til den andre serveren.'):format(exportMachines(), EXPORT_FILE), 'success')
    elseif args[1] == 'import' then
        local added, skipped = importMachines()
        if not added then return reply('Fant ikke ' .. EXPORT_FILE .. '. Kjør /butikkpc eksport på serveren PC-ene er satt opp på.', 'error') end
        return reply(('La inn %d butikk-PC-er (%d fantes fra før). Skriv «restart shift_fruitos» i serverkonsollen.'):format(added, skipped), 'success')
    end

    local from = tonumber(args[1])
    if not from then return reply('Bruk: /butikkpc <butikknr> (f.eks. 1 for 24/7 ved PDM, 12 for LTD Grove Street)', 'error') end
    local group
    for _, list in pairs(GROUPS) do
        for _, n in ipairs(list) do if n == from then group = list end end
    end
    if not group then return reply(('Butikk %d har ingen like butikker å kopiere til.'):format(from), 'error') end

    local data = storeData()
    local machines = MySQL.query.await('SELECT * FROM shift_fruitos_machines WHERE profile = ?', { PROFILE }) or {}
    local function near(row, store)
        local c = data.computers[store]
        return c and #(vec3(row.x, row.y, row.z) - c) <= 5.0
    end

    local sources = {}
    for _, row in ipairs(machines) do
        if near(row, from) then sources[#sources + 1] = row end
    end
    if #sources == 0 then
        return reply(('Fant ingen maskin med oppsettet «Butikk – safesystem» ved PC-en i butikk %d.'):format(from), 'error')
    end

    local hidden = {}
    for _, m in ipairs(sources) do
        hidden[m.id] = MySQL.query.await('SELECT * FROM shift_fruitos_removed WHERE machine_id = ?', { m.id }) or {}
    end

    local copied, skipped = 0, {}
    for _, to in ipairs(group) do
        if to ~= from then
            local has = false
            for _, row in ipairs(machines) do if near(row, to) then has = true end end
            if has then
                skipped[#skipped + 1] = to
            else
                local transform = fit(data, from, to)
                for _, m in ipairs(sources) do
                    local x, y, z, h = transform(m.x, m.y, m.z, m.heading)
                    local id = MySQL.insert.await(
                        'INSERT INTO shift_fruitos_machines (prop, profile, x, y, z, heading, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
                        { m.prop, m.profile, x, y, z, h, ('butikkpc %d'):format(from) })
                    if id then
                        copied = copied + 1
                        for _, r in ipairs(hidden[m.id]) do
                            local rx, ry, rz = transform(r.x, r.y, r.z, 0.0)
                            MySQL.insert.await(
                                'INSERT INTO shift_fruitos_removed (model, x, y, z, radius, machine_id, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)',
                                { r.model, rx, ry, rz, r.radius, id, 'butikkpc' })
                        end
                    end
                end
            end
        end
    end

    local msg = ('Kopierte %d maskin(er) fra butikk %d. Skriv «restart shift_fruitos» i serverkonsollen for å laste dem.'):format(copied, from)
    if #skipped > 0 then msg = msg .. ' Hoppet over (har allerede maskin): ' .. table.concat(skipped, ', ') end
    reply(msg, 'success')
end, true)
