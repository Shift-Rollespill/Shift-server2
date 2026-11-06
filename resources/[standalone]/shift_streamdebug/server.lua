-- shift_streamdebug (server)
--   /strdebug        overlay av/på hos deg            (ACE command.strdebug)
--   /strdebug_send   registrer hendelse nå            (ACE command.strdebug_send)
--   /strdiag         analyse av alle hendelser        (konsoll eller ACE command.strdiag)
--   /strdiag_clear   nullstill innsamlede hendelser   (konsoll)
--   /reloadtexture   (alle spillere) last tekstur på nytt + send data; undervalg: rens, rapport, status, auto, debug
-- Hendelser lagres i incidents.json. Analysen skrives til strdiag.txt og konsollen.

local RES <const> = GetCurrentResourceName()
local MAX_INCIDENTS <const> = 300

local incidents = {}
local baseline = {}      -- { estMB, probeMs, reqs, fps, farMission, pedChanges10m }
local lastFrom = {}      -- rate limit per spiller

do
    local raw = LoadResourceFile(RES, 'incidents.json')
    if raw and #raw > 2 then incidents = json.decode(raw) or {} end
end

local function save()
    while #incidents > MAX_INCIDENTS do table.remove(incidents, 1) end
    SaveResourceFile(RES, 'incidents.json', json.encode(incidents), -1)
end

local function id(src)
    return GetPlayerIdentifierByType(src, 'fivem') or GetPlayerIdentifierByType(src, 'license') or 'ukjent'
end

-- ── kommandoer ──────────────────────────────────────────────────────────────────
RegisterCommand('strdebug', function(src)
    if src == 0 then return print('[strdebug] kjøres fra spillet') end
    TriggerClientEvent('shift_streamdebug:toggle', src)
end, true)

RegisterCommand('strdebug_send', function(src)
    if src == 0 then return end
    TriggerClientEvent('shift_streamdebug:sendNow', src)
end, true)

-- ── innsamling ──────────────────────────────────────────────────────────────────
local function sane(t) return type(t) == 'table' end

RegisterNetEvent('shift_streamdebug:wantOverlay', function()
    local src = source
    if IsPlayerAceAllowed(src, 'command.strdebug') then TriggerClientEvent('shift_streamdebug:toggle', src) end
end)

RegisterNetEvent('shift_streamdebug:sample', function(s)
    local src = source
    if not sane(s) then return end
    local t = os.time()
    lastFrom[src] = lastFrom[src] or {}
    -- lastFrom[src] kan finnes fra en hendelse (incident) uten at .sample er satt ennå
    if lastFrom[src].sample and t - lastFrom[src].sample < 50 then return end
    lastFrom[src].sample = t
    baseline[#baseline + 1] = {
        estMB = tonumber(s.estMB) or 0, probeMs = tonumber(s.probeMs), reqs = tonumber(s.reqs) or 0, fps = tonumber(s.fps) or 0,
        farMission = tonumber(s.farMission) or 0, pedChanges10m = tonumber(s.pedChanges10m) or 0,
    }
    if #baseline > 600 then table.remove(baseline, 1) end
end)

RegisterNetEvent('shift_streamdebug:incident', function(snap, kind)
    local src = source
    if not sane(snap) then return end
    local t = os.time()
    lastFrom[src] = lastFrom[src] or {}
    if lastFrom[src].incident and t - lastFrom[src].incident < 25 then return end
    lastFrom[src].incident = t
    if kind ~= 'auto' and kind ~= 'manuell' and kind ~= 'reload' then kind = 'auto' end
    incidents[#incidents + 1] = { t = t, name = GetPlayerName(src), id = id(src), kind = kind, snap = snap }
    save()
    local ex = snap.experiment
    print(('[strdebug] hendelse fra %s (%s): %s, estimert %.0f MB, kø %s, test-last %s ms%s'):format(
        GetPlayerName(src), kind, table.concat(snap.reasons or {}, ','), tonumber(snap.estMB) or 0, tostring(snap.reqs), tostring(snap.probeMs),
        ex and (ex.recovered and ' | ClearFocus HJALP' or ' | ClearFocus hjalp ikke') or ''))

    -- hvem i nærheten venter på strømming (klær/kjøretøy som aldri blir ferdige)
    local st = sane(snap.stuck) and snap.stuck or {}
    local function who(id)
        local n = tonumber(id) and GetPlayerName(tonumber(id))
        if n then snap.stuckNames = snap.stuckNames or {}; snap.stuckNames[tostring(id)] = n end
        return n or (id and ('id ' .. tostring(id))) or 'NPC'
    end
    for _, p in ipairs(sane(st.peds) and st.peds or {}) do
        print(('[strdebug]   venter: ped %s (%s) %s'):format(who(p.player), tostring(p.model),
            table.concat(sane(p.parts) and p.parts or {}, ' | ')))
    end
    for _, v in ipairs(sane(st.vehicles) and st.vehicles or {}) do
        print(('[strdebug]   venter: kjøretøy %s [%s] %s MB, mods ferdig: %s, fører %s'):format(tostring(v.name),
            tostring(v.resource or 'vanilla?'), tostring(v.mb or '?'), tostring(v.modsDone), who(v.player)))
    end
    if snap.stuckNames then save() end
end)

AddEventHandler('playerDropped', function() lastFrom[source] = nil end)

-- ── analyse ─────────────────────────────────────────────────────────────────────
local function median(list)
    if #list == 0 then return nil end
    table.sort(list)
    return list[math.ceil(#list / 2)]
end

local function loadStatic()
    local raw = LoadResourceFile(RES, 'data/static.json')
    return raw and json.decode(raw) or {}
end

local function analyze()
    local out = {}
    local function w(s) out[#out + 1] = s end
    local causes = {}   -- { score, title, evidence = {}, action }
    local function cause(score, title, evidence, action)
        causes[#causes + 1] = { score = score, title = title, evidence = evidence, action = action }
    end

    local n = #incidents
    w(('STREAM-DIAGNOSE  %s'):format(os.date('%Y-%m-%d %H:%M')))
    w(('Hendelser: %d   Utvalg (baseline): %d'):format(n, #baseline))
    if n == 0 then
        w('')
        w('Ingen hendelser samlet ennå. Spill en stund og/eller be spillere skrive /tekstur når teksturene forsvinner,')
        w('eller bruk /strdebug_send selv. Kjør /strdiag igjen etterpå.')
        return out
    end

    -- aggregater
    local reasons, kinds = {}, { auto = 0, manuell = 0, reload = 0 }
    local est, sinceLogin, pedCh, farM, probes, reqs = {}, {}, {}, {}, {}, {}
    local exp, expRec = 0, 0
    local reloadN, reloadHelped, reloadNotLoaded = 0, 0, 0
    local resMB, modelMB, creators, iplSeen, tl = {}, {}, {}, {}, {}
    local recentRestarts = 0
    for _, inc in ipairs(incidents) do
        local s = inc.snap or {}
        kinds[inc.kind] = (kinds[inc.kind] or 0) + 1
        for _, r in ipairs(s.reasons or {}) do reasons[r] = (reasons[r] or 0) + 1 end
        est[#est + 1] = tonumber(s.estMB) or 0
        if s.sinceLogin then sinceLogin[#sinceLogin + 1] = s.sinceLogin end
        pedCh[#pedCh + 1] = tonumber(s.pedChanges10m) or 0
        farM[#farM + 1] = tonumber((s.mission or {}).far) or 0
        if s.probeMs and s.probeMs >= 0 then probes[#probes + 1] = s.probeMs end
        reqs[#reqs + 1] = tonumber(s.reqs) or 0
        if s.experiment then
            exp = exp + 1
            if s.experiment.recovered then expRec = expRec + 1 end
            if inc.kind == 'reload' then
                reloadN = reloadN + 1
                if s.experiment.primeHelped then reloadHelped = reloadHelped + 1 end
                if s.experiment.primed == false then reloadNotLoaded = reloadNotLoaded + 1 end
            end
        end
        for _, r in ipairs(s.byResource or {}) do resMB[r.name] = (resMB[r.name] or 0) + r.mb end
        for _, m in ipairs(s.top or {}) do
            local k = m.name .. '|' .. (m.resource or '?')
            modelMB[k] = (modelMB[k] or 0) + m.mb
        end
        for _, c in ipairs((s.mission or {}).creators or {}) do
            local e = creators[c.name] or { far = 0, count = 0, n = 0 }
            e.far = e.far + (c.far or 0); e.count = e.count + (c.count or 0); e.n = e.n + 1
            creators[c.name] = e
        end
        for _, i in ipairs(s.ipls or {}) do iplSeen[i] = (iplSeen[i] or 0) + 1 end
        for _, e in ipairs(s.timeline or {}) do
            if type(e.w) == 'string' and (e.w:find('^start ') or e.w:find('^stop ')) then recentRestarts = recentRestarts + 1 end
        end
    end
    local reasonTxt = {}
    for r, c in pairs(reasons) do reasonTxt[#reasonTxt + 1] = ('%s x%d'):format(r, c) end
    w(('Av hendelsene: %d automatiske, %d meldt av spillere (/reloadtexture rapport), %d via /reloadtexture.  Utløsere: %s'):format(kinds.auto or 0, kinds.manuell or 0, kinds.reload or 0, table.concat(reasonTxt, ', ')))

    local base = {}
    for _, b in ipairs(baseline) do base[#base + 1] = b.estMB end
    local baseMB, incMB = median(base), median(est)

    -- 1 fokus / spawn
    if exp > 0 then
        local share = expRec / exp
        local sl = median(sinceLogin)
        local ev = { ('ClearFocus()-eksperiment: %d av %d hendelser ble friske umiddelbart etterpå.'):format(expRec, exp) }
        if sl then ev[#ev + 1] = ('Median tid fra innlogging til hendelse: %d s.'):format(sl) end
        local score = math.floor(share * 100)
        if score > 0 and sl and sl < 600 then
            score = math.min(100, score + 10)
            ev[#ev + 1] = 'Hendelsene kommer kort tid etter innlogging, noe som peker mot spawn/multikarakter.'
        end
        cause(score, 'STRØMMEFOKUS SITTER FAST (script setter fokus og rydder ikke)', ev,
            'Se statiske funn "fokus-ubalanse/fokus-lekkasje" (multikarakter, uz_AutoShot m.fl.). Sørg for at alle veier ender i ClearFocus().')
    end

    -- 1b reload: hjalp det å be motoren laste området på nytt, eller klarer den det ikke?
    if reloadN > 0 then
        local ev = { ('/reloadtexture brukt %d ganger: køen ble bedre i %d, load scene rakk ikke å bli ferdig i %d.'):format(reloadN, reloadHelped, reloadNotLoaded) }
        local score = 0
        if reloadHelped / reloadN >= 0.5 then
            score = 40 + math.floor(reloadHelped / reloadN * 30)
            ev[#ev + 1] = 'Å laste området på nytt hjelper: verdenen lastes ikke inn rundt spilleren av seg selv (fokus, stuck kø eller mettet minne).'
        elseif reloadNotLoaded / reloadN >= 0.5 then
            score = 35
            ev[#ev + 1] = 'Load scene blir ikke ferdig selv når motoren tvinges: strømmeminnet er sannsynligvis fullt, ikke bare fastlåst.'
        end
        cause(score, 'RELOAD-RESULTATER', ev, 'Sammenlign med minnebelastning og fokus-funn.')
    end

    -- 2 minnebelastning
    do
        local ev = {}
        local score = 0
        if incMB and incMB >= 450 then score = score + 40 end
        if incMB and baseMB and baseMB > 0 and incMB > baseMB * 1.3 then
            score = score + 35
            ev[#ev + 1] = ('Median estimert last ved hendelse: %.0f MB mot %.0f MB ellers (%.1fx).'):format(incMB, baseMB, incMB / baseMB)
        elseif incMB then
            ev[#ev + 1] = ('Median estimert last ved hendelse: %.0f MB (normalt ellers: %s).'):format(incMB, baseMB and ('%.0f MB'):format(baseMB) or 'ukjent')
        end
        local list = {}
        for k, mb in pairs(modelMB) do list[#list + 1] = { k = k, mb = mb } end
        table.sort(list, function(a, b) return a.mb > b.mb end)
        for i = 1, math.min(6, #list) do
            local name, res = list[i].k:match('^(.-)|(.*)$')
            ev[#ev + 1] = ('  tung modell i nærheten: %s (%s)'):format(name, res)
        end
        local rl = {}
        for name, mb in pairs(resMB) do rl[#rl + 1] = { name = name, mb = mb / n } end
        table.sort(rl, function(a, b) return a.mb > b.mb end)
        local rtxt = {}
        for i = 1, math.min(5, #rl) do rtxt[#rtxt + 1] = ('%s %.0fMB'):format(rl[i].name, rl[i].mb) end
        if #rtxt > 0 then ev[#ev + 1] = 'Mest last per ressurs (snitt per hendelse): ' .. table.concat(rtxt, ', ') end
        cause(score, 'FOR MYE TUNGE MODELLER I NÆRHETEN (strømmeminne fullt)', ev,
            'Fjern/krymp de øverste ressursene. Kjør tools/stream-audit/audit.py for størrelser og overstore filer.')
    end

    -- 3 strømmekø
    if (reasons['kø-stuck'] or 0) > 0 or (reasons['kø-konstant'] or 0) > 0 then
        local rq = median(reqs)
        cause(math.min(100, 30 + (reasons['kø-stuck'] or 0) * 15), 'STRØMMEKØEN TØMMES IKKE',
            { ('Streaming-forespørsler ved hendelse (median): %s'):format(tostring(rq)),
              'En kø som blir stående høy betyr ofte at en korrupt/for stor fil sitter fast, eller at fokus er feil.' },
            'Se overstore/polstrede filer i audit-rapporten og lokale klientlogger (F8) for "failed to load".')
    end

    -- 4 treg lasting uten andre tegn
    if (reasons['probe-treg'] or 0) > 0 then
        local pm = median(probes)
        cause(math.min(100, 20 + (reasons['probe-treg'] or 0) * 10), 'MODELLER LASTER TREGT/FEILER (strømmingen er mettet)',
            { ('Test-last (liten vanilla-modell) var treg/tidsavbrudd i %d hendelser. Median blant de som lastet: %s ms.'):format(reasons['probe-treg'], tostring(pm)) },
            'Samme tiltak som minnebelastning. Hvis ClearFocus hjelper er det fokus; ellers er det mettet minne.')
    end

    -- 5 loadscene / kollisjon / kamera
    for _, r in ipairs({ { 'loadscene-stuck', 'NEW LOAD SCENE BLIR STÅENDE AKTIV', 'Et script startet NewLoadSceneStart uten NewLoadSceneStop.' },
                         { 'kollisjon-stuck', 'KOLLISJON LASTER IKKE RUNDT SPILLEREN', 'Typisk tegn på feil strømmefokus eller kollisjon som ikke blir forespurt.' },
                         { 'kamera-stuck', 'SCRIPT-KAMERA BLIR STÅENDE AKTIVT', 'Et script-kamera (RenderScriptCams) ble ikke avsluttet; det kan holde fokus et annet sted.' } }) do
        if (reasons[r[1]] or 0) > 0 then
            cause(math.min(100, 25 + reasons[r[1]] * 15), r[2], { ('%d hendelser. %s'):format(reasons[r[1]], r[3]) }, 'Se statiske funn for loadscene/fokus og multikarakter/spawn-flyten.')
        end
    end

    -- 6 entitetslekkasje
    do
        local fm = median(farM)
        if fm and fm >= 20 then
            local list = {}
            for name, c in pairs(creators) do list[#list + 1] = { name = name, far = c.far / c.n, count = c.count / c.n } end
            table.sort(list, function(a, b) return a.far > b.far end)
            local ev = { ('Median %d script-opprettede entiteter ligger langt unna spilleren ved hendelse.'):format(fm) }
            for i = 1, math.min(5, #list) do ev[#ev + 1] = ('  %s: snitt %.0f langt unna (%.0f totalt)'):format(list[i].name, list[i].far, list[i].count) end
            cause(math.min(35, math.floor(fm / 4)), 'SCRIPTS LAR ENTITETER LIGGE IGJEN (liten påvirkning hvis modellene er vanilla)', ev, 'Sørg for at scriptene i listen sletter modellene/entitetene sine (DeleteEntity) når de ikke trengs.')
        end
    end

    -- 7 spillermodell-bytter
    do
        local pc = median(pedCh)
        if pc and pc >= 6 then
            cause(math.min(90, 20 + pc * 5), 'SPILLERMODELLEN BYTTES OFTE (multikarakter/utseende)',
                { ('Median %d modellbytter siste 10 min før hendelse (normalt 0-2).'):format(pc),
                  'Hver SetPlayerModel laster og kaster hele freemode-ped med klær; mange bytter fyller strømmingen.' },
                'Sjekk shift_multikarakter, illenium-appearance og klesbutikk-flyten for løkker som bytter modell flere ganger.')
        end
    end

    -- 8 ressurs-restart
    if recentRestarts >= 6 then
        cause(25, 'MANGE RESSURSER STARTES/STOPPES RETT FØR HENDELSER',
            { ('%d start/stopp-hendelser i tidslinjene.'):format(recentRestarts) }, 'Hot-restart av ressurser med stream-filer kan etterlate lastede modeller. Restart serveren i stedet.')
    end

    -- 9 IPL-er
    do
        local list = {}
        for name, c in pairs(iplSeen) do list[#list + 1] = ('%s (%d)'):format(name, c) end
        if #list >= 4 then
            table.sort(list)
            cause(15, 'MANGE TUNGE IPL-ER ER AKTIVE', { 'Aktive tunge IPL-er: ' .. table.concat(list, ', ') }, 'Skru av IPL-er dere ikke bruker i bob74_ipl/client.lua.')
        end
    end

    -- hotspots: samme sted flere ganger, eller fast kø/kollisjon, peker på noe LOKALT (kart/MLO) og ikke globalt minne
    do
        local cells = {}
        for _, inc in ipairs(incidents) do
            local s = inc.snap or {}
            if s.x and s.y then
                local key = ('%d,%d'):format(math.floor(s.x / 100) * 100, math.floor(s.y / 100) * 100)
                local c = cells[key] or { n = 0, reqs = 0, coll = 0, konst = 0, x = 0, y = 0 }
                c.n = c.n + 1; c.reqs = c.reqs + (tonumber(s.reqs) or 0); c.x = c.x + s.x; c.y = c.y + s.y
                if ((s.flags or {}).collision or 0) >= 8 then c.coll = c.coll + 1 end
                for _, r in ipairs(s.reasons or {}) do if r == 'kø-konstant' then c.konst = c.konst + 1 end end
                cells[key] = c
            end
        end
        local list = {}
        for key, c in pairs(cells) do list[#list + 1] = { key = key, c = c } end
        table.sort(list, function(a, b) return (a.c.n + a.c.coll * 2 + a.c.konst * 2) > (b.c.n + b.c.coll * 2 + b.c.konst * 2) end)
        local local_signal = 0
        for _, e in ipairs(list) do local_signal = local_signal + e.c.coll + e.c.konst end
        if local_signal > 0 then
            local ev = {}
            for i = 1, math.min(4, #list) do
                local c = list[i].c
                ev[#ev + 1] = ('Område rundt (%.0f, %.0f): %d hendelser, snitt kø %.0f, kollisjon ikke lastet i %d, fast kø i %d.'):format(
                    c.x / c.n, c.y / c.n, c.n, c.reqs / c.n, c.coll, c.konst)
            end
            ev[#ev + 1] = 'Fast kø (nøyaktig samme antall over tid) og/eller kollisjon som ikke laster betyr at noe på STEDET ikke lar seg laste (korrupt/duplisert kart- eller kollisjonsfil), ikke at minnet er fullt.'
            cause(math.min(100, 40 + local_signal * 20), 'LOKAL FLASKEHALS: kart/MLO/kollisjon på bestemte steder', ev,
                'A/B-test: stopp kart-ressursene som dekker stedet (MLO-er, vanilla-overstyringer) og se om køen forsvinner. Sjekk ressurser som overstyrer samme vanilla-ymap/ybn.')
        end
    end

    -- konfidens: få hendelser gir usikre konklusjoner
    local factor = n >= 10 and 1.0 or n >= 5 and 0.85 or n >= 2 and 0.7 or 0.55
    if factor < 1.0 then
        w(('NB: Bare %d hendelse(r). Sikkerheten er lav, tallene under er nedskalert (x%.2f). Samle flere for en trygg konklusjon.'):format(n, factor))
        for _, c in ipairs(causes) do c.score = math.floor(c.score * factor) end
    end

    table.sort(causes, function(a, b) return a.score > b.score end)
    w('')
    w('=== MULIGE ÅRSAKER (sterkest bevis først) ===')
    if #causes == 0 then
        w('Ingen tydelig mønster ennå. Samle flere hendelser.')
    end
    for i, c in ipairs(causes) do
        w(('%d. [%d%%] %s'):format(i, c.score, c.title))
        for _, e in ipairs(c.evidence) do w('     - ' .. e) end
        w('     TILTAK: ' .. c.action)
    end

    -- statiske funn
    local st = loadStatic()
    local shown = 0
    w('')
    w('=== STATISKE FUNN I KODEN (fra audit.py; mulige årsaker, ikke bevis) ===')
    for _, f in ipairs(st) do
        if f.sev >= 2 and shown < 12 then
            shown = shown + 1
            w(('  [%s] %s %s: %s'):format(f.sev == 3 and 'HØY' or 'MIDDELS', f.res, f.rule, f.text))
        end
    end
    if shown == 0 then w('  (kjør audit.py for å fylle på)') end
    return out
end

RegisterCommand('strdiag', function(src)
    if src ~= 0 and not IsPlayerAceAllowed(src, 'command.strdiag') then return end
    local lines = analyze()
    local text = table.concat(lines, '\n')
    SaveResourceFile(RES, 'strdiag.txt', text .. '\n', -1)
    if src == 0 then
        print('\n' .. text .. '\n\n[strdebug] lagret i resources/[standalone]/shift_streamdebug/strdiag.txt')
    else
        TriggerClientEvent('chat:addMessage', src, { args = { 'strdiag', 'Analyse lagret i strdiag.txt (og skrevet til serverkonsollen).' } })
        print('\n' .. text)
    end
end, true)

RegisterCommand('strdiag_clear', function(src)
    if src ~= 0 then return end
    incidents, baseline = {}, {}
    save()
    print('[strdebug] hendelser og utvalg nullstilt')
end, true)

-- ── /optimize ───────────────────────────────────────────────────────────────────
-- Rangerer tunge scripts (statisk analyse fra tools/stream-audit/audit.py → data/optimize.json) og viser
-- hva som faktisk koster, med forslag og lettvekts-kode.
--   /optimize                  topp klient- og serverressurser
--   /optimize <ressurs>        løkkene som koster mest, hvorfor, og kode du kan bruke
--   /optimize regler           alle regler og eksempelkode
-- NB: Score er et estimat (vektet native-kall per sekund), ikke målt CPU-tid. Ekte tall: `profiler record` i F8.

local function loadOptimize()
    local raw = LoadResourceFile(RES, 'data/optimize.json')
    return raw and json.decode(raw) or nil
end

local function rankSide(data, side, limit)
    local rows = {}
    for name, sides in pairs(data.resources or {}) do
        if sides[side] then rows[#rows + 1] = { name = name, a = sides[side] } end
    end
    table.sort(rows, function(x, y) return x.a.score > y.a.score end)
    local out = {}
    for i = 1, math.min(limit, #rows) do out[#out + 1] = rows[i] end
    return out
end

local function ruleTitles(data, rules, max)
    local ids = {}
    for id in pairs(rules or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    local t = {}
    for i = 1, math.min(max, #ids) do t[#t + 1] = (data.rules[ids[i]] or {}).title or ids[i] end
    return #t > 0 and table.concat(t, '; ') or 'mange tunge kall'
end

local function optimizeText(args)
    local data = loadOptimize()
    local out = {}
    local function w(s) out[#out + 1] = s end
    if not data then
        w('Ingen data. Kjør: python tools/stream-audit/audit.py  (og restart shift_streamdebug)')
        return out
    end
    local arg = (args[1] or ''):lower()

    if arg == 'regler' or arg == 'rules' then
        for id, r in pairs(data.rules) do
            w(('=== %s [%s] ==='):format(r.title, id))
            w('Hvorfor: ' .. r.why)
            w('Tiltak:  ' .. r.fix)
            w(r.code)
            w('')
        end
        return out
    end

    if arg == '' then
        w('=== /optimize: tyngste scripts (estimat, ikke målt tid) ===')
        for _, side in ipairs({ 'client', 'server' }) do
            w('')
            w(side == 'client' and 'KLIENT (belaster hver spillers FPS):' or 'SERVER:')
            for i, r in ipairs(rankSide(data, side, side == 'client' and 15 or 8)) do
                w(('%2d. %6.0f  %-28s  %d løkker/frame  - %s'):format(i, r.a.score, r.name, r.a.perFrameLoops or 0, ruleTitles(data, r.a.rules, 2)))
            end
        end
        w('')
        w('Detaljer og lettvekts-kode for en ressurs:  /optimize <ressursnavn>')
        return out
    end

    -- ressursdetaljer (delvis navn tillatt)
    local match
    for name in pairs(data.resources or {}) do
        if name:lower() == arg then match = name break end
    end
    if not match then
        for name in pairs(data.resources or {}) do
            if name:lower():find(arg, 1, true) then match = name break end
        end
    end
    if not match then
        w(('Fant ingen tung ressurs som matcher "%s". Kjør /optimize for listen.'):format(arg))
        return out
    end
    w(('=== %s ==='):format(match))
    local shown = {}
    for _, side in ipairs({ 'client', 'server' }) do
        local a = data.resources[match][side]
        if a then
            w('')
            w(('%s: score %.0f, %d løkker som kjører hver frame'):format(side == 'client' and 'KLIENT' or 'SERVER', a.score, a.perFrameLoops or 0))
            for i, lp in ipairs(a.loops or {}) do
                if i > 4 then break end
                local calls = {}
                for k, v in pairs(lp.calls or {}) do calls[#calls + 1] = ('%s x%d'):format(k, v) end
                w(('  %s:%d  Wait(%s)  ~%.0f/s  kostnad %.0f  [%s]'):format(lp.file, lp.line, tostring(lp.wait), lp.freq, lp.cost, table.concat(calls, ', ')))
            end
            for id in pairs(a.rules or {}) do shown[id] = true end
        end
    end
    local any = false
    for id in pairs(shown) do
        any = true
        local r = data.rules[id]
        if r then
            w('')
            w(('-- %s'):format(r.title))
            w('Hvorfor: ' .. r.why)
            w('Tiltak:  ' .. r.fix)
            w(r.code)
        end
    end
    if not any then w(''); w('Ingen konkrete regler traff. Kostnaden kommer av mange tunge kall; se løkkene over.') end
    return out
end

RegisterCommand('optimize', function(src, args)
    if src ~= 0 and not IsPlayerAceAllowed(src, 'command.optimize') then return end
    local lines = optimizeText(args)
    local text = table.concat(lines, '\n')
    SaveResourceFile(RES, 'optimize.txt', text .. '\n', -1)
    print('\n' .. text .. '\n\n[optimize] også lagret i resources/[standalone]/shift_streamdebug/optimize.txt')
    if src ~= 0 then
        TriggerClientEvent('chat:addMessage', src, { args = { 'optimize', 'Oversikt skrevet til serverkonsollen og optimize.txt.' } })
    end
end, true)
