-- shift_streamdebug (klient): oppdager teksturtap og samler bevis om årsaken.
--
-- Signaler som måles:
--   probe      tid det tar å laste en liten vanilla-modell (treg/tidsavbrudd = strømmingen er mettet)
--   reqs       GetNumberOfStreamingRequests (kø som ikke tømmes)
--   loadscene  NewLoadScene som blir stående aktiv
--   collision  kollisjon rundt spilleren laster ikke
--   cam        script-kamera som blir stående aktivt i spillet
--   entiteter  script-opprettede entiteter som blir liggende langt unna (lekkasje)
--   pedmodell  hvor ofte spillermodellen byttes (multikarakter/utseende-løkker)
--   estMB      diskstørrelse på tunge custom-modeller i nærheten (indeks fra audit.py)
-- Ved hendelse kjøres et eksperiment: ClearFocus() + NewLoadSceneStop(), så måles det på nytt.
-- Blir det friskt etter det, har strømmefokuset sittet fast et sted (typisk spawn/kamera-script).

local RES <const> = GetCurrentResourceName()

local CFG <const> = {
    radius = 200.0,           -- meter for estimert last
    farMeters = 250.0,        -- script-entiteter lenger unna enn dette regnes som "liggende igjen"
    warnMB = 450.0,
    probeEvery = 45000,
    probeTimeout = 4000,
    probeSlowMs = 1500,
    reqStuck = 60,            -- GetNumberOfStreamingRequests-grense
    reqStuckSec = 8,
    collisionStuckSec = 8,
    loadSceneStuckSec = 15,
    camStuckSec = 90,
    incidentCooldown = 120000,
    experimentCooldown = 300000,
    sampleEvery = 60000,
    censusIdle = 300000,      -- full entitetstelling: kun hvert 5. minutt når overlay er av
    censusOverlay = 3000,
    reloadCooldown = 30000,
    reloadMaxMs = 7000,
}

local assets = {}
do
    local raw = LoadResourceFile(RES, 'data/assets.json')
    if raw then assets = json.decode(raw) or {} end
end

local PROBES <const> = {
    `prop_tennis_ball`, `prop_golf_ball`, `prop_ld_can_01`, `prop_cs_walking_stick`, `prop_beach_ball_01`,
    `prop_cs_beer_bot_01`, `prop_bowling_ball`, `a_c_cat_01`, `a_c_hen`, `a_c_rabbit_01`, `a_c_pigeon`, `a_c_rat`,
}
local IPLS <const> = {
    'hei_carrier', 'hei_yacht_heist', 'smboat', 'cargoship', 'prologue01', 'h4_islandx_terrain_01', 'farm',
    'des_farmhouse', 'xm_siloentranceclosed_x17', 'lr_cs6_08_grave_closed', 'm24_1_legacyfixes', 'hei_bi_hw1_13_door',
}

local enabled = false
local fps, frames, lastFpsAt = 0, 0, GetGameTimer()
local census = { peds = 0, vehicles = 0, objects = 0, estMB = 0.0, top = {}, byResource = {}, mission = { total = 0, far = 0, creators = {} } }
local probe = { last = nil, slow = {}, nextAt = 0, idx = 0 }
local reqRing = {}
local flags = { loadScene = 0, collision = 0, cam = 0 }
local timeline = {}
local pedChanges = {}
local lastPedModel = nil
local loginAt = nil
local lastIncident, lastExperiment, lastSample = 0, 0, 0
local busy = false
local reloadBusy, lastReload = false, 0
local reloadTextures   -- defineres lenger ned (brukes av 1 Hz-løkken)
local autoReload = GetResourceKvpInt('shift_streamdebug:auto') == 1

local function now() return GetGameTimer() end
local function curFps() return math.floor(1.0 / math.max(GetFrameTime(), 0.001) + 0.5) end

local function push(what)
    timeline[#timeline + 1] = { t = math.floor(now() / 1000), w = what }
    if #timeline > 40 then table.remove(timeline, 1) end
end

local scriptStart = GetGameTimer()
AddEventHandler('onClientResourceStart', function(r)
    if GetGameTimer() - scriptStart > 120000 then push('start ' .. r) end   -- ignorer oppstart ved tilkobling
end)
AddEventHandler('onClientResourceStop', function(r) push('stop ' .. r) end)

local function loggedIn()
    return LocalPlayer.state.isLoggedIn == true
end

-- ── test-last: laster en liten modell og måler tiden ────────────────────────────────
local function probeOnce()
    for _ = 1, #PROBES do
        probe.idx = probe.idx % #PROBES + 1
        local m = PROBES[probe.idx]
        if IsModelInCdimage(m) and not HasModelLoaded(m) then
            local t0 = now()
            RequestModel(m)
            local ok = false
            while now() - t0 < CFG.probeTimeout do
                if HasModelLoaded(m) then ok = true break end
                Wait(0)
            end
            local ms = now() - t0
            SetModelAsNoLongerNeeded(m)
            return ok and ms or -1
        end
    end
    return nil
end

local function recordProbe(ms)
    if ms == nil then return end
    probe.last = ms
    probe.slow[#probe.slow + 1] = (ms < 0 or ms >= CFG.probeSlowMs) and 1 or 0
    if #probe.slow > 3 then table.remove(probe.slow, 1) end
end

local function probeSlow()
    local n = 0
    for _, v in ipairs(probe.slow) do n = n + v end
    return n >= 2
end

-- ── telling av entiteter og estimert last ───────────────────────────────────────
local function scan()
    local me = GetEntityCoords(PlayerPedId())
    local seen, counts = {}, { peds = 0, vehicles = 0, objects = 0 }
    local creators = {}
    local missionTotal, missionFar, n = 0, 0, 0

    local function visit(pool, key)
        for _, e in ipairs(GetGamePool(pool)) do
            counts[key] = counts[key] + 1
            n = n + 1
            if n % 250 == 0 then Wait(0) end
            local d = #(GetEntityCoords(e) - me)
            if d <= CFG.radius then
                local h = GetEntityModel(e)
                local s = seen[h]
                if s then s.count = s.count + 1 else seen[h] = { count = 1, entry = assets[tostring(h)] } end
            end
            if IsEntityAMissionEntity(e) then
                local who = GetEntityScript(e) or 'ukjent'
                local c = creators[who]
                if not c then c = { count = 0, far = 0 }; creators[who] = c end
                c.count = c.count + 1
                missionTotal = missionTotal + 1
                if d > CFG.farMeters then c.far = c.far + 1; missionFar = missionFar + 1 end
            end
        end
    end
    visit('CVehicle', 'vehicles'); visit('CPed', 'peds'); visit('CObject', 'objects')

    local list, byRes, total = {}, {}, 0.0
    for _, s in pairs(seen) do
        local e = s.entry
        if e then
            total = total + e[2]
            list[#list + 1] = { name = e[1], mb = e[2], count = s.count, resource = e[3] }
            byRes[e[3]] = (byRes[e[3]] or 0.0) + e[2]
        end
    end
    table.sort(list, function(a, b) return a.mb > b.mb end)
    local resList = {}
    for name, mb in pairs(byRes) do resList[#resList + 1] = { name = name, mb = mb } end
    table.sort(resList, function(a, b) return a.mb > b.mb end)
    local cl = {}
    for name, c in pairs(creators) do cl[#cl + 1] = { name = name, count = c.count, far = c.far } end
    table.sort(cl, function(a, b) if a.far ~= b.far then return a.far > b.far end return a.count > b.count end)

    census = {
        peds = counts.peds, vehicles = counts.vehicles, objects = counts.objects, estMB = total,
        top = { table.unpack(list, 1, 12) }, byResource = { table.unpack(resList, 1, 8) },
        mission = { total = missionTotal, far = missionFar, creators = { table.unpack(cl, 1, 8) } },
    }
end

-- ── hvem venter på strømming: peds med klær som aldri blir ferdige, kjøretøy uten modell/mods ──────────
-- Klesnavnet (DLC-pakken) hentes med collection-natives (build 2699+), pcall i tilfelle de mangler.
local function pedParts(ped)
    local out = {}
    for comp = 0, 11 do
        local d = GetPedDrawableVariation(ped, comp)
        if d > 0 then
            local okN, coll = pcall(GetPedCollectionNameFromDrawable, ped, comp, d)
            local okI, idx = pcall(GetPedCollectionLocalIndexFromDrawable, ped, comp, d)
            out[#out + 1] = ('c%d:%d/%d%s'):format(comp, d, GetPedTextureVariation(ped, comp),
                okN and coll and coll ~= '' and (' ' .. coll .. '#' .. tostring(okI and idx or '?')) or '')
        end
    end
    for prop = 0, 7 do
        local p = GetPedPropIndex(ped, prop)
        if p >= 0 then
            local okN, coll = pcall(GetPedCollectionNameFromProp, ped, prop, p)
            out[#out + 1] = ('p%d:%d/%d%s'):format(prop, p, GetPedPropTextureIndex(ped, prop),
                okN and coll and coll ~= '' and (' ' .. coll) or '')
        end
    end
    return out
end

local function stuckStreaming()
    local me = GetEntityCoords(PlayerPedId())
    local peds, vehicles = {}, {}
    for _, ped in ipairs(GetGamePool('CPed')) do
        if #peds < 8 and #(GetEntityCoords(ped) - me) < 300.0 and not HaveAllStreamingRequestsCompleted(ped) then
            local pl = NetworkGetPlayerIndexFromPed(ped)
            peds[#peds + 1] = {
                player = (pl ~= -1 and IsPedAPlayer(ped)) and GetPlayerServerId(pl) or nil,
                model = GetEntityModel(ped), parts = pedParts(ped),
            }
        end
    end
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        if #vehicles < 8 and #(GetEntityCoords(veh) - me) < 300.0 then
            local h = GetEntityModel(veh)
            local modsDone = IsVehicleModLoadDone(veh)
            if not modsDone or not HasModelLoaded(h) then
                local a = assets[tostring(h)]
                local driver = GetPedInVehicleSeat(veh, -1)
                local pl = driver ~= 0 and NetworkGetPlayerIndexFromPed(driver) or -1
                vehicles[#vehicles + 1] = {
                    name = a and a[1] or GetDisplayNameFromVehicleModel(h), resource = a and a[3] or nil,
                    mb = a and a[2] or nil, modsDone = modsDone, player = pl ~= -1 and GetPlayerServerId(pl) or nil,
                }
            end
        end
    end
    return { peds = peds, vehicles = vehicles }
end

local function activeIpls()
    local out = {}
    for _, n in ipairs(IPLS) do if IsIplActive(n) then out[#out + 1] = n end end
    return out
end

local function startedResources()
    local n = 0
    for i = 0, GetNumResources() - 1 do
        if GetResourceState(GetResourceByFindIndex(i)) == 'started' then n = n + 1 end
    end
    return n
end

local function pedChangeCount()
    local cut, n = now() - 600000, 0
    for i = #pedChanges, 1, -1 do
        if pedChanges[i] >= cut then n = n + 1 else break end
    end
    return n
end

local function snapshot()
    local c = GetEntityCoords(PlayerPedId())
    return {
        x = c.x, y = c.y, z = c.z, fps = curFps(),
        reqs = GetNumberOfStreamingRequests(), probeMs = probe.last,
        flags = { loadScene = flags.loadScene, collision = flags.collision, cam = flags.cam },
        sinceLogin = loginAt and math.floor((now() - loginAt) / 1000) or nil,
        peds = census.peds, vehicles = census.vehicles, objects = census.objects,
        estMB = census.estMB, top = census.top, byResource = census.byResource, mission = census.mission,
        pedChanges10m = pedChangeCount(), ipls = activeIpls(), started = startedResources(),
        timeline = { table.unpack(timeline, math.max(1, #timeline - 14)) },
        stuck = (function() local ok, r = pcall(stuckStreaming) return ok and r or { err = tostring(r) } end)(),
    }
end

-- ── hendelse: ta bilde, kjør eksperiment, send ───────────────────────────────────────
local function incident(kind, reasons)
    if busy then return end
    busy = true
    CreateThread(function()
        scan()
        local snap = snapshot()
        snap.reasons = reasons

        local canTest = loggedIn() and GetRenderingCam() == -1 and IsScreenFadedIn()
            and not IsEntityPositionFrozen(PlayerPedId()) and now() - lastExperiment > CFG.experimentCooldown
        if canTest then
            lastExperiment = now()
            local beforeProbe, beforeReqs = probe.last, GetNumberOfStreamingRequests()
            ClearFocus()
            if IsNewLoadSceneActive() then NewLoadSceneStop() end
            Wait(3500)
            local afterProbe = probeOnce()
            recordProbe(afterProbe)
            local afterReqs = GetNumberOfStreamingRequests()
            local wasSlow = beforeProbe ~= nil and (beforeProbe < 0 or beforeProbe >= CFG.probeSlowMs)
            local fastNow = afterProbe ~= nil and afterProbe >= 0 and afterProbe < 600
            snap.experiment = {
                beforeProbe = beforeProbe, afterProbe = afterProbe, beforeReqs = beforeReqs, afterReqs = afterReqs,
                recovered = (wasSlow and fastNow) or (beforeReqs >= 30 and afterReqs <= beforeReqs * 0.5) or false,
            }
        end
        TriggerServerEvent('shift_streamdebug:incident', snap, kind)
        print(('[strdebug] hendelse (%s): %s%s'):format(kind, table.concat(reasons, ','),
            snap.experiment and (snap.experiment.recovered and ' | ClearFocus HJALP (fokus satt fast)' or ' | ClearFocus hjalp ikke') or ''))
        lastIncident = now()
        busy = false
    end)
end

-- ── løkker ─────────────────────────────────────────────────────────────────────────
-- 1 Hz overvåking
CreateThread(function()
    Wait(8000)
    while true do
        Wait(1000)
        if NetworkIsPlayerActive(PlayerId()) then
            local li = loggedIn()
            if li and not loginAt then loginAt = now() elseif not li then loginAt = nil end

            local reqs = GetNumberOfStreamingRequests()
            reqRing[#reqRing + 1] = reqs
            if #reqRing > 20 then table.remove(reqRing, 1) end

            flags.loadScene = IsNewLoadSceneActive() and flags.loadScene + 1 or 0
            local ped = PlayerPedId()
            local collisionBad = li and DoesEntityExist(ped) and not HasCollisionLoadedAroundEntity(ped)
                and not IsEntityPositionFrozen(ped) and not IsEntityDead(ped) and IsScreenFadedIn()
            flags.collision = collisionBad and flags.collision + 1 or 0
            flags.cam = (li and GetRenderingCam() ~= -1) and flags.cam + 1 or 0

            local reasons = {}
            if probeSlow() then reasons[#reasons + 1] = 'probe-treg' end
            if #reqRing >= CFG.reqStuckSec then
                local all = true
                for i = #reqRing - CFG.reqStuckSec + 1, #reqRing do if reqRing[i] < CFG.reqStuck then all = false break end end
                if all then reasons[#reasons + 1] = 'kø-stuck' end
            end
            if #reqRing >= 20 then
                local lo, hi = reqRing[1], reqRing[1]
                for i = 2, #reqRing do
                    if reqRing[i] < lo then lo = reqRing[i] end
                    if reqRing[i] > hi then hi = reqRing[i] end
                end
                if lo >= 30 and hi - lo <= 2 then reasons[#reasons + 1] = 'kø-konstant' end
            end
            if flags.loadScene >= CFG.loadSceneStuckSec then reasons[#reasons + 1] = 'loadscene-stuck' end
            if flags.collision >= CFG.collisionStuckSec then reasons[#reasons + 1] = 'kollisjon-stuck' end
            if flags.cam >= CFG.camStuckSec then reasons[#reasons + 1] = 'kamera-stuck' end

            if #reasons > 0 and not reloadBusy and not busy and now() - lastIncident > CFG.incidentCooldown then
                if autoReload and now() - lastReload > CFG.reloadCooldown then
                    reloadTextures({ auto = true, unpin = false })
                else
                    incident('auto', reasons)
                end
            end
        end
    end
end)

-- test-last
CreateThread(function()
    Wait(15000)
    while true do
        Wait(1000)
        if now() >= probe.nextAt and not busy and NetworkIsPlayerActive(PlayerId()) and IsScreenFadedIn() then
            probe.nextAt = now() + CFG.probeEvery
            recordProbe(probeOnce())
        end
    end
end)

-- entitetstelling + periodisk utvalg til serveren
CreateThread(function()
    Wait(20000)
    while true do
        scan()
        if now() - lastSample >= CFG.sampleEvery then
            lastSample = now()
            TriggerServerEvent('shift_streamdebug:sample', {
                estMB = census.estMB, reqs = GetNumberOfStreamingRequests(), probeMs = probe.last, fps = curFps(),
                farMission = census.mission.far, pedChanges10m = pedChangeCount(),
            })
        end
        Wait(enabled and CFG.censusOverlay or CFG.censusIdle)
    end
end)

-- spillermodell-endringer
CreateThread(function()
    while true do
        Wait(500)
        local m = GetEntityModel(PlayerPedId())
        if m ~= lastPedModel then
            if lastPedModel ~= nil then
                pedChanges[#pedChanges + 1] = now()
                if #pedChanges > 100 then table.remove(pedChanges, 1) end
                push(('spillermodell %s'):format(tostring(m)))
            end
            lastPedModel = m
        end
    end
end)

-- ── kommandoer / overlay ────────────────────────────────────────────────────────────
RegisterNetEvent('shift_streamdebug:toggle', function()
    enabled = not enabled
    print(('[strdebug] overlay %s'):format(enabled and 'PÅ' or 'AV'))
end)

RegisterNetEvent('shift_streamdebug:sendNow', function() incident('manuell', { 'manuell' }) end)


-- ── /reloadtexture ──────────────────────────────────────────────────────────────────
-- Lokalt for spilleren som skriver den. Ingen entiteter slettes, ingenting synkes til andre.
-- 1) slipper fast strømmefokus/load scene  2) ber motoren laste kart/tekstur rundt spilleren på nytt
-- 3) måler før/etter og sender kompakte data til serveren.
local function feed(msg)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, false)
end

local function fmtProbe(ms)
    if ms == nil then return '-' end
    if ms < 0 then return 'tidsavbrudd' end
    return ms .. ' ms'
end

-- Frigjør tunge custom-modeller som er lastet, men ikke i bruk innen 300 m. SetModelAsNoLongerNeeded på en
-- modell uten bruk er ufarlig; modeller som brukes av entiteter blir liggende. Spres over frames.
local function unpinHeavy()
    local keep, me = {}, GetEntityCoords(PlayerPedId())
    for _, pool in ipairs({ 'CVehicle', 'CPed', 'CObject' }) do
        for _, e in ipairs(GetGamePool(pool)) do
            if #(GetEntityCoords(e) - me) < 300.0 then keep[GetEntityModel(e)] = true end
        end
        Wait(0)
    end
    local n, released = 0, 0
    for key in pairs(assets) do
        local h = tonumber(key)
        if h and not keep[h] and HasModelLoaded(h) then
            SetModelAsNoLongerNeeded(h)
            released = released + 1
        end
        n = n + 1
        if n % 150 == 0 then Wait(0) end
    end
    return released
end

-- opts: { unpin = bool, auto = bool, silent = bool }
function reloadTextures(opts)
    opts = opts or {}
    local function say(m) if not opts.silent then feed(m) end end
    if reloadBusy or busy then return say('Tekstur-reload pågår allerede.') end
    local wait = CFG.reloadCooldown - (now() - lastReload)
    if wait > 0 then return say(('Vent %d s før du laster på nytt.'):format(math.ceil(wait / 1000))) end
    if not loggedIn() or GetRenderingCam() ~= -1 or not IsScreenFadedIn() or IsPauseMenuActive() then
        return say('Kan ikke laste tekstur på nytt akkurat nå.')
    end
    reloadBusy, lastReload = true, now()
    say(opts.auto and 'Teksturtap oppdaget, laster på nytt ...' or (opts.unpin and 'Rydder og laster tekstur på nytt ...' or 'Laster tekstur på nytt rundt deg ...'))

    CreateThread(function()
        local startedAt = now()
        local c = GetEntityCoords(PlayerPedId())
        local before = { probe = probe.last, reqs = GetNumberOfStreamingRequests() }
        local unpinned = opts.unpin and unpinHeavy() or 0

        -- fase 1: slipp fast fokus / load scene
        ClearFocus()
        if IsNewLoadSceneActive() then NewLoadSceneStop() end
        Wait(1500)
        local p1 = probeOnce(); recordProbe(p1)
        local reqs1 = GetNumberOfStreamingRequests()

        -- fase 2: be motoren laste kart/tekstur rundt spilleren (avbrytes når ferdig eller etter maks tid)
        local primed = false
        c = GetEntityCoords(PlayerPedId())
        if NewLoadSceneStartSphere(c.x, c.y, c.z, 120.0, 0) then
            local t0 = now()
            while not IsNewLoadSceneLoaded() and now() - t0 < CFG.reloadMaxMs - 2500 do
                RequestCollisionAtCoord(c.x, c.y, c.z)
                Wait(150)
            end
            primed = IsNewLoadSceneLoaded()
        end
        if IsNewLoadSceneActive() then NewLoadSceneStop() end
        local p2 = probeOnce(); recordProbe(p2)
        local after = { probe = p2, reqs = GetNumberOfStreamingRequests() }

        scan()
        local snap = snapshot()
        snap.reasons = { opts.auto and 'reload-auto' or 'reload' }
        local wasSlow = before.probe ~= nil and (before.probe < 0 or before.probe >= CFG.probeSlowMs)
        snap.experiment = {
            beforeProbe = before.probe, afterProbe = p2, beforeReqs = before.reqs, afterReqs = after.reqs,
            recovered = (wasSlow and p1 ~= nil and p1 >= 0 and p1 < 600) or (before.reqs >= 30 and reqs1 <= before.reqs * 0.5) or false,
            phase1Probe = p1, phase1Reqs = reqs1, primed = primed,
            primeHelped = (before.reqs >= 15 and after.reqs <= before.reqs * 0.6) or false,
            ms = now() - startedAt, unpinned = unpinned,
        }
        TriggerServerEvent('shift_streamdebug:incident', snap, 'reload')
        say(('Ferdig. Strømmekø %d → %d, test-last %s → %s.%s'):format(before.reqs, after.reqs, fmtProbe(before.probe), fmtProbe(p2),
            opts.unpin and (' Frigjorde %d ubrukte tunge modeller.'):format(unpinned) or ''))
        lastIncident = now()
        reloadBusy = false
    end)
end

local function showStatus()
    scan()
    feed(('Strømmekø %d | test-last %s | tunge modeller i nærheten ca. %.0f MB | fps %d'):format(
        GetNumberOfStreamingRequests(), fmtProbe(probe.last), census.estMB, curFps()))
    print(('[strdebug] status: %d peds, %d kjøretøy, %d objekter, ~%.0f MB tunge modeller innen %dm'):format(
        census.peds, census.vehicles, census.objects, census.estMB, CFG.radius))
    for i = 1, math.min(8, #census.top) do
        local m = census.top[i]
        print(('   %6.1f MB x%d %s [%s]'):format(m.mb, m.count, m.name, m.resource or '?'))
    end
end

local function reloadCommand(_, args)
    local sub = (args[1] or ''):lower()
    if sub == '' or sub == 'reload' then
        reloadTextures({})
    elseif sub == 'rens' or sub == 'clean' then
        reloadTextures({ unpin = true })
    elseif sub == 'rapport' or sub == 'report' then
        if now() - lastIncident < 30000 then return feed('Vent litt før du sender ny rapport.') end
        incident('manuell', { 'spiller-meldt' })
        feed('Rapport sendt. Takk!')
    elseif sub == 'status' then
        showStatus()
    elseif sub == 'auto' then
        autoReload = not autoReload
        SetResourceKvpInt('shift_streamdebug:auto', autoReload and 1 or 0)
        feed(autoReload and 'Automatisk tekstur-reload: PÅ (kun for deg).' or 'Automatisk tekstur-reload: AV.')
    elseif sub == 'debug' then
        TriggerServerEvent('shift_streamdebug:wantOverlay')
    else
        feed('/reloadtexture [rens | rapport | status | auto | debug]  (uten valg: last tekstur på nytt)')
    end
end

RegisterCommand('reloadtexture', reloadCommand, false)
RegisterCommand('reloadrexture', reloadCommand, false)   -- alias
TriggerEvent('chat:addSuggestion', '/reloadtexture', 'Last tekstur på nytt og send data', {
    { name = 'valg', help = 'rens | rapport | status | auto | debug' } })

local function text(x, y, str, scale, r, g, b)
    SetTextFont(4); SetTextScale(0.0, scale or 0.3)
    SetTextColour(r or 255, g or 255, b or 255, 255)
    SetTextOutline()
    BeginTextCommandDisplayText('STRING'); AddTextComponentSubstringPlayerName(str)
    EndTextCommandDisplayText(x, y)
end

CreateThread(function()
    while true do
        if not enabled then
            Wait(500)
        else
            Wait(0)
            frames = frames + 1
            local t = now()
            if t - lastFpsAt >= 1000 then fps = frames; frames = 0; lastFpsAt = t end
            local reqs = GetNumberOfStreamingRequests()
            local probeBad = probe.last ~= nil and (probe.last < 0 or probe.last >= CFG.probeSlowMs)
            local y = 0.02
            text(0.012, y, ('STREAM DEBUG  fps %d'):format(fps), 0.34); y = y + 0.026
            text(0.012, y, ('peds %d  kjøretøy %d  objekter %d'):format(census.peds, census.vehicles, census.objects), 0.3); y = y + 0.022
            text(0.012, y, ('test-last %s ms   strømmekø %d'):format(probe.last and (probe.last < 0 and 'TIDSAVBRUDD' or tostring(probe.last)) or '-', reqs), 0.3,
                probeBad and 255 or 120, probeBad and 90 or 255, probeBad and 90 or 140); y = y + 0.022
            text(0.012, y, ('loadscene %ds  kollisjon %ds  kamera %ds'):format(flags.loadScene, flags.collision, flags.cam), 0.28); y = y + 0.022
            text(0.012, y, ('script-entiteter %d (langt unna %d)  spillermodell-bytter/10min %d  innlogget %s'):format(
                census.mission.total, census.mission.far, pedChangeCount(), loginAt and (math.floor((t - loginAt) / 1000) .. 's') or 'nei'), 0.28); y = y + 0.026
            local col = census.estMB >= CFG.warnMB and { 255, 90, 90 } or census.estMB >= CFG.warnMB * 0.6 and { 255, 200, 80 } or { 120, 255, 140 }
            text(0.012, y, ('egendefinert last innen %dm: ca. %.0f MB'):format(CFG.radius, census.estMB), 0.3, col[1], col[2], col[3]); y = y + 0.026
            for i, m in ipairs(census.top) do
                if i > 8 then break end
                text(0.012, y, ('%6.1f MB x%-2d %s [%s]'):format(m.mb, m.count, m.name, m.resource or '?'), 0.25); y = y + 0.019
            end
            y = y + 0.008
            for i, c in ipairs(census.mission.creators) do
                if i > 5 then break end
                text(0.012, y, ('script %s: %d entiteter (%d langt unna)'):format(c.name, c.count, c.far), 0.25, 180, 200, 255); y = y + 0.019
            end
        end
    end
end)
