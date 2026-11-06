local Config = require 'config'
local Stats = require 'shared.stats'

local RESOURCE = GetCurrentResourceName()
local DATA_FILE = 'data/maalinger.json'
local CFG_FILE = 'perflab.cfg'

-- Sperre: bare på dev. Prod har ikke «DEV» i prosjektnavnet.
local ENABLED = GetConvar('sv_projectName', ''):find('DEV', 1, true) ~= nil
GlobalState.perflabEnabled = ENABLED
if not ENABLED then
    print('^1[perflab] Ikke dev (sv_projectName uten «DEV»): perflab er AV.^7')
    return
end

local profilesById = {}
for _, p in ipairs(Config.profiles) do profilesById[p.id] = p end

local function allowed(src)
    return src ~= 0 and IsPlayerAceAllowed(src, 'command.perflab')
end

-- Mål og data ---------------------------------------------------------------------

local function loadData()
    local raw = LoadResourceFile(RESOURCE, DATA_FILE)
    local ok, data = pcall(json.decode, raw or '[]')
    return ok and type(data) == 'table' and data or {}
end

local measurements = loadData()

local function saveData()
    SaveResourceFile(RESOURCE, DATA_FILE, json.encode(measurements), -1)
end

-- '[mlo]' i en stoppliste betyr alle ressurser som ligger i den mappen.
local function expand(list)
    local out, seen = {}, {}
    for _, name in ipairs(list) do
        if name:sub(1, 1) == '[' then
            for i = 0, GetNumResources() - 1 do
                local res = GetResourceByFindIndex(i)
                local path = res and GetResourcePath(res) or ''
                if path:find('/' .. name .. '/', 1, true) or path:find('\\' .. name .. '\\', 1, true) then
                    if not seen[res] then seen[res] = true; out[#out + 1] = res end
                end
            end
        elseif not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    return out
end

-- Hvilket restart-oppsett serveren faktisk kjører nå (fra ressursenes tilstand).
local function activeRestartProfile()
    for _, p in ipairs(Config.profiles) do
        if p.mode == 'restart' and #p.stop > 0 then
            local all = true
            for _, res in ipairs(expand(p.stop)) do
                if GetResourceState(res) == 'started' then all = false break end
            end
            if all then return p.id end
        end
    end
    return 'alt'
end

-- Live-oppsett: stopp/start rene script ------------------------------------------

local stoppedByUs = {}

local function restoreLive()
    for res in pairs(stoppedByUs) do
        if GetResourceState(res) == 'stopped' then StartResource(res) end
        stoppedByUs[res] = nil
    end
end

local function applyLive(profileId)
    local p = profilesById[profileId]
    if not p then return false, 'ukjent oppsett' end
    if p.mode ~= 'live' then return false, 'oppsettet krever restart' end
    restoreLive()
    for _, res in ipairs(expand(p.stop)) do
        if Config.neverStop[res] then return false, res .. ' kan ikke stoppes' end
        if GetResourceState(res) == 'started' then
            StopResource(res)
            stoppedByUs[res] = true
        end
    end
    return true
end

lib.callback.register('shift_perflab:applyArm', function(src, profileId)
    if not allowed(src) then return false, 'ingen tilgang' end
    local ok, err = applyLive(profileId)
    if ok then Wait(2500) end -- la stoppede/startede script komme i gang igjen
    return ok, err
end)

lib.callback.register('shift_perflab:status', function(src)
    if not allowed(src) then return nil end
    local profiles = {}
    for _, p in ipairs(Config.profiles) do
        profiles[#profiles + 1] = { id = p.id, label = p.label, mode = p.mode, stop = expand(p.stop) }
    end
    return { profiles = profiles, active = activeRestartProfile(), count = #measurements }
end)

-- Neste restart: skriv perflab.cfg (lest av «exec @shift_perflab/perflab.cfg» i dev sin server.cfg).
lib.callback.register('shift_perflab:setRestartProfile', function(src, profileId)
    if not allowed(src) then return false end
    local p = profilesById[profileId]
    if not p then return false end
    local lines = {
        '# Skrevet av shift_perflab ' .. os.date('%Y-%m-%d %H:%M:%S') .. '. Oppsett: ' .. p.label,
        '# Leses av «exec @shift_perflab/perflab.cfg» i dev sin server.cfg. Uten stop-linjer = alt på.',
        -- Tidtakeren (shim/shim.lua) beholder innstillingen sin.
        ('setr perflab_shim %s'):format(GetConvar('perflab_shim', '0') == '1' and '1' or '0'),
    }
    if p.mode == 'restart' then
        for _, res in ipairs(expand(p.stop)) do
            if not Config.neverStop[res] then lines[#lines + 1] = 'stop ' .. res end
        end
    end
    SaveResourceFile(RESOURCE, CFG_FILE, table.concat(lines, '\n') .. '\n', -1)
    print(('[perflab] perflab.cfg satt til «%s». Gjelder etter restart av dev.'):format(p.label))
    return true
end)

-- Målinger -------------------------------------------------------------------------

RegisterNetEvent('shift_perflab:sample', function(sample)
    local src = source
    if not allowed(src) or type(sample) ~= 'table' then return end
    local profile = profilesById[sample.profil]
    if not profile then return end
    local entry = {
        okt = tostring(sample.okt or ''):sub(1, 40),
        profil = profile.id,
        mode = profile.mode,
        runde = tonumber(sample.runde) or 0,
        scenario = tostring(sample.scenario or ''):sub(1, 20),
        navn = tostring(sample.navn or ''):sub(1, 30),
        median = tonumber(sample.median),
        p99 = tonumber(sample.p99),
        frames = tonumber(sample.frames) or 0,
        kontroll = tonumber(sample.kontroll),
        gyldig = sample.gyldig ~= false,
        oppl = tostring(sample.oppl or ''):sub(1, 12),
        spiller = GetPlayerName(src),
        tid = os.date('%Y-%m-%d %H:%M:%S'),
    }
    if not entry.median then return end
    measurements[#measurements + 1] = entry
    saveData()
    print(('[perflab] %s %-10s %-12s runde %d  median %.2f ms  p99 %.2f ms%s'):format(
        entry.profil, entry.scenario, entry.navn, entry.runde, entry.median, entry.p99 or 0,
        entry.gyldig and '' or '  (UGYLDIG: kontroll avviker)'))
end)

-- Rapport --------------------------------------------------------------------------

local function round(v, d) local m = 10 ^ (d or 2) return v and math.floor(v * m + 0.5) / m end

-- Sammenligner arm A og B per sted/scenario. Live-oppsett: rå ms. Restart-oppsett:
-- andel av kontrollstedet i samme runde, regnet om til ms med A sin kontroll.
local function buildReport(aId, bId)
    local a, b = profilesById[aId], profilesById[bId]
    if not a or not b then return nil end
    local normalize = a.mode == 'restart' or b.mode == 'restart'
    local groups, order = {}, {}
    local controlA = {}
    for _, m in ipairs(measurements) do
        if m.gyldig and (m.profil == aId or m.profil == bId) then
            local key = m.scenario .. '|' .. m.navn
            if not groups[key] then groups[key] = { a = {}, b = {}, scenario = m.scenario, navn = m.navn }; order[#order + 1] = key end
            local value = m.median
            if normalize then
                if not m.kontroll or m.kontroll <= 0 then value = nil else value = m.median / m.kontroll end
                if m.profil == aId and m.kontroll then controlA[#controlA + 1] = m.kontroll end
            end
            if value then table.insert(m.profil == aId and groups[key].a or groups[key].b, value) end
        end
    end
    local scale = normalize and (Stats.median(controlA) or 1) or 1
    local rows = {}
    for _, key in ipairs(order) do
        local g = groups[key]
        local ma, mb = Stats.mean(g.a), Stats.mean(g.b)
        local diff, lo, hi = Stats.welchDiff(g.a, g.b)
        local rel = (diff and ma and ma ~= 0) and diff / ma or nil
        rows[#rows + 1] = {
            scenario = g.scenario, navn = g.navn, nA = #g.a, nB = #g.b,
            aMs = round(ma and ma * scale), bMs = round(mb and mb * scale),
            diffMs = round(diff and diff * scale), lo = round(lo and lo * scale), hi = round(hi and hi * scale),
            pct = round(rel and rel * 100, 1),
            dom = Stats.verdict(#g.a, #g.b, lo, hi, rel),
        }
    end
    table.sort(rows, function(x, y) return (x.diffMs or 0) < (y.diffMs or 0) end)
    return { a = a.label, b = b.label, aId = aId, bId = bId, normalize = normalize, rows = rows,
        tid = os.date('%Y-%m-%d %H:%M:%S') }
end

lib.callback.register('shift_perflab:report', function(src, aId, bId)
    if not allowed(src) then return nil end
    return buildReport(aId, bId)
end)

local function reportMarkdown(r)
    local out = {
        ('# Perflab-rapport %s'):format(r.tid), '',
        ('A = %s, B = %s. %s'):format(r.a, r.b, r.normalize
            and 'Sammenlignet som andel av kontrollstedet (Skog) i samme runde, regnet om til ms.'
            or 'Sammenlignet i rå bildetid (ms), A/B vekslet i samme økt.'),
        'Snitt av rundenes median-bildetid. Lavere er bedre. 95 %-intervall (Welch).', '',
        '| Scenario | Sted | A (ms) | B (ms) | Forskjell | 95 % KI | n A/B | Dom |',
        '|---|---|---:|---:|---:|---|---|---|',
    }
    for _, row in ipairs(r.rows) do
        out[#out + 1] = ('| %s | %s | %s | %s | %s (%s %%) | %s … %s | %d/%d | %s |'):format(
            row.scenario, row.navn, tostring(row.aMs or '–'), tostring(row.bMs or '–'),
            tostring(row.diffMs or '–'), tostring(row.pct or '–'), tostring(row.lo or '–'), tostring(row.hi or '–'),
            row.nA, row.nB, row.dom)
    end
    return table.concat(out, '\n') .. '\n'
end

lib.callback.register('shift_perflab:saveReport', function(src, aId, bId)
    if not allowed(src) then return nil end
    local r = buildReport(aId, bId)
    if not r then return nil end
    local name = ('rapporter/%s_%s-mot-%s'):format(os.date('%Y-%m-%d_%H%M'), aId, bId)
    SaveResourceFile(RESOURCE, name .. '.md', reportMarkdown(r), -1)
    SaveResourceFile(RESOURCE, name .. '.json', json.encode(r, { indent = true }), -1)
    print(('[perflab] Rapport lagret: %s.md'):format(name))
    return name .. '.md'
end)

-- Tidtaker (shim) i godkjente ressurser sender tallene sine hit (se shim/shim.lua).
local shimData = {}
RegisterNetEvent('shift_perflab:shim', function(resource, data)
    local src = source
    if not allowed(src) or type(resource) ~= 'string' or type(data) ~= 'table' then return end
    shimData[resource:sub(1, 64)] = data
end)
lib.callback.register('shift_perflab:shimData', function(src)
    if not allowed(src) then return nil end
    return shimData
end)

lib.addCommand('perflab', {
    help = 'Åpne perflab (FPS-målinger, bare dev)',
    -- ox_lib gir gruppen ACE-en command.perflab, som resten av filen sjekker.
    restricted = 'group.admin',
}, function(src)
    TriggerClientEvent('shift_perflab:open', src)
end)

-- Server-profiler: FiveM sin innebygde profiler tar opp N server-ticks og lagres som
-- Chrome-trace (JSON) i serverens arbeidsmappe. Les den med:
--   py tools/fivem-optimizer/fxopt.py profile <fil>
-- Krever ACE for hver underkommando (server.cfg på dev): command.profiler, command.record,
-- command.saveJSON og command.status for resource.shift_perflab.
lib.addCommand('perflabserver', {
    help = 'Ta opp server-profiler (bare dev)',
    params = { { name = 'ticks', type = 'number', help = 'antall ticks (standard 500)', optional = true } },
    restricted = 'group.admin',
}, function(src, args)
    local ticks = math.max(50, math.min(args.ticks or 500, 5000))
    local file = ('perflab_server_%s.json'):format(os.date('%Y-%m-%d_%H%M%S'))
    CreateThread(function()
        ExecuteCommand(('profiler record %d'):format(ticks))
        Wait(500)
        while ProfilerIsRecording() do Wait(250) end
        ExecuteCommand(('profiler saveJSON %s'):format(file))
        local msg = ('[perflab] Server-profiler (%d ticks) lagret som %s i servermappen.'):format(ticks, file)
        print(msg)
        if src > 0 then TriggerClientEvent('ox_lib:notify', src, { description = msg, type = 'inform' }) end
    end)
end)

AddEventHandler('onResourceStop', function(res)
    if res == RESOURCE then restoreLive() end
end)
