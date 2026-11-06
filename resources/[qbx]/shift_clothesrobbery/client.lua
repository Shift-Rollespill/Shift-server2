-- Ekspeditørene lages av serveren (én felles, nettverkssynket ped per butikk), så alle spillere ser det samme.
-- Den som raner tar kontroll over henne mens ranet pågår; replikker og åpen kasse sendes ut til alle.

local robbing = false
local localData = {}    -- [i] = { inside, denyUntil }  (bare for denne spilleren)
local configured = {}   -- [ped] = true når denne spilleren styrer henne og har satt opp oppførselen

---------------------------------------------------------------------
-- Hjelpefunksjoner
---------------------------------------------------------------------
local function loadModel(name)
    local hash = type(name) == 'number' and name or joaat(name)
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(10) end
    return hash
end

local function loadDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(10) end
end

local function notify(msg, kind)
    lib.notify({ description = msg, type = kind or 'inform' })
end
RegisterNetEvent('clothesrob:notify', notify)

-- Spiller én replikk. Linjen kan være 'NAVN' (hennes egen stemme) eller { 'NAVN', 'STEMME' } (annen stemme).
local function playLine(ped, line, params)
    if type(line) == 'table' then
        PlayPedAmbientSpeechWithVoiceNative(ped, line[1], line[2], params, false)
    else
        PlayPedAmbientSpeechNative(ped, line, params)
    end
end

-- Prøver replikkene i rekkefølge og stopper på den første som faktisk spilles
local function say(ped, lines, params)
    CreateThread(function()
        StopCurrentPlayingAmbientSpeech(ped)
        for _, line in ipairs(lines) do
            playLine(ped, line, params or 'SPEECH_PARAMS_FORCE')
            Wait(250)
            if IsAmbientSpeechPlaying(ped) then return end
        end
    end)
end

-- Spiller en animasjon på hele kroppen (fjerner først alt som ligger fra før, så ikke hendene blir hengende oppe)
local function playAnim(ped, dict, anim, flag, duration)
    loadDict(dict)
    ClearPedSecondaryTask(ped)
    ClearPedTasks(ped)
    TaskPlayAnim(ped, dict, anim, 4.0, -4.0, duration or -1, flag or 1, 0, false, false, false)
end

-- Props festet til henne lages som nettverksobjekter, så alle ser posen og telefonen
local function attachProp(model, ped, bone, pos, rot)
    local hash = loadModel(model)
    local c = GetEntityCoords(ped)
    local obj = CreateObject(hash, c.x, c.y, c.z, true, true, false)
    SetEntityCollision(obj, false, false)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, bone), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(hash)
    return obj
end

local function removeProp(obj)
    if obj and DoesEntityExist(obj) then DeleteEntity(obj) end
end

local phones = {}   -- [ped] = telefon-objekt
local function removePhone(ped)
    removeProp(phones[ped])
    phones[ped] = nil
end

local function handsUp(ped)
    removePhone(ped)
    playAnim(ped, 'missminuteman_1ig_2', 'handsup_base', 1)
end

local function isAimingAt(ped)
    local pid, myPed = PlayerId(), PlayerPedId()
    local weapon = GetSelectedPedWeapon(myPed)
    if weapon == `WEAPON_UNARMED` then return false end
    if Config.AllowedWeapons then
        local ok = false
        for _, w in ipairs(Config.AllowedWeapons) do
            if joaat(w) == weapon then ok = true break end
        end
        if not ok then return false end
    end
    if IsPlayerFreeAiming(pid) then
        local hit, ent = GetEntityPlayerIsFreeAimingAt(pid)
        if hit and ent == ped then return true end
    end
    -- Lock-on (fungerer også med kniv og andre nærkampvåpen)
    return IsPlayerTargettingEntity(pid, ped)
end

---------------------------------------------------------------------
-- Felles ekspeditør: tilstand fra serveren og kontroll over ped-en
---------------------------------------------------------------------
local function storeState(i)
    return GlobalState['clothesrob:' .. i] or {}
end

local function getPed(i)
    local net = storeState(i).net
    if not net or not NetworkDoesNetworkIdExist(net) then return nil end
    local ped = NetworkGetEntityFromNetworkId(net)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return nil end
    return ped
end

-- Tar kontroll over henne, så det denne spilleren gjør med henne synes for alle
local function takeControl(ped, ms)
    if NetworkHasControlOfEntity(ped) then return true end
    local timeout = GetGameTimer() + (ms or 1500)
    while not NetworkHasControlOfEntity(ped) and GetGameTimer() < timeout do
        NetworkRequestControlOfEntity(ped)
        Wait(0)
    end
    return NetworkHasControlOfEntity(ped)
end

-- Låser kontrollen til denne spilleren mens ranet pågår (så hun ikke bytter "eier" midt i)
local function setMigrate(ped, can)
    if DoesEntityExist(ped) and NetworkHasControlOfEntity(ped) then
        SetNetworkIdCanMigrate(NetworkGetNetworkIdFromEntity(ped), can)
    end
end

-- Oppførselen hennes må settes av den som styrer henne (og på nytt hvis en annen spiller tar over)
local function setupClerk(ped)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCanRagdollFromPlayerImpact(ped, false)
    SetPedKeepTask(ped, true)
end

-- Replikker alle i nærheten skal høre
local function sayAll(i, key, shout)
    TriggerServerEvent('clothesrob:say', i, key, shout)
end

RegisterNetEvent('clothesrob:say', function(i, key, shout)
    local ped = getPed(i)
    if not ped or not Config.Speech[key] then return end
    if #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) > 40.0 then return end
    say(ped, Config.Speech[key], shout and 'SPEECH_PARAMS_FORCE_SHOUTED' or nil)
end)

---------------------------------------------------------------------
-- Politivarsling
---------------------------------------------------------------------
local function alertPolice(store)
    local c = store.coords.xyz
    if Config.Dispatch == 'ps-dispatch' then
        exports['ps-dispatch']:CustomAlert({
            coords = c,
            message = 'Ran av klesbutikk',
            dispatchCode = 'clothesrobbery',
            code = '10-90',
            icon = 'fas fa-shirt',
            priority = 2,
            information = 'Ekspeditør ringer inn væpnet ran i ' .. store.label .. '.',
            informationLabel = 'Operasjonssentral',
            alertTime = 10,
            radius = 0,
            sprite = 73,
            color = 1,
            scale = 1.0,
            length = 3,
            jobs = Config.PoliceJobs,
        })
    elseif Config.Dispatch == 'cd_dispatch' then
        TriggerServerEvent('cd_dispatch:AddNotification', {
            job_table = Config.PoliceJobs,
            coords = c,
            title = '10-90 - Butikkran',
            message = 'Ekspeditør melder om væpnet ran i ' .. store.label,
            flash = 0,
            unique_id = tostring(math.random(0, 9999999)),
            sound = 1,
            blip = { sprite = 73, scale = 1.2, colour = 1, flashes = true, text = 'Butikkran', time = 5, radius = 0 },
        })
    else
        TriggerServerEvent('clothesrob:alertPolice', store.label, c)
    end
end

-- Serveren har godkjent varselet (bare ett per ran)
RegisterNetEvent('clothesrob:doAlert', function(i)
    if Config.Stores[i] then alertPolice(Config.Stores[i]) end
end)

-- Standard-varsling (Config.Dispatch = 'default')
RegisterNetEvent('clothesrob:policeAlert', function(label, coords)
    PlaySoundFrontend(-1, 'Lose_1st', 'GTAO_FM_Events_Soundset', false)
    notify('Væpnet ran i ' .. label .. '. Ekspeditøren ringte inn.', 'error')
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 73)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.2)
    SetBlipFlashes(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName('Butikkran')
    EndTextCommandSetBlipName(blip)
    SetTimeout(120000, function() RemoveBlip(blip) end)
end)

---------------------------------------------------------------------
-- Kassa
---------------------------------------------------------------------
local pending = {}
RegisterNetEvent('clothesrob:approved', function(i) pending[i] = 'ok' end)
local denyMsg = {}
RegisterNetEvent('clothesrob:denied', function(i, msg) denyMsg[i] = msg pending[i] = 'denied' end)

local function askServer(i, kind)
    pending[i] = nil
    denyMsg[i] = nil
    TriggerServerEvent('clothesrob:tryStart', i, kind)
    local timeout = GetGameTimer() + 5000
    while not pending[i] and GetGameTimer() < timeout do Wait(50) end
    return pending[i] == 'ok'
end

-- Alle kassemodeller vi ser etter (vanlige + de med åpen skuff)
local function tillModelList()
    local list, seen = {}, {}
    for _, m in ipairs(Config.TillModels) do
        local h = joaat(m)
        if not seen[h] then seen[h] = true list[#list + 1] = h end
    end
    for _, open in pairs(Config.TillOpenModels) do
        local h = joaat(open)
        if not seen[h] then seen[h] = true list[#list + 1] = h end
    end
    return list
end

local function canOpen(model)
    if Config.TillOpenModels[model] then return true end
    for _, open in pairs(Config.TillOpenModels) do
        if joaat(open) == model then return true end   -- allerede åpen
    end
    return false
end

-- Finner nærmeste kasse rundt et punkt. Kasser som kan åpnes foretrekkes.
local function findTillNear(pos, radius)
    local best, bestDist, bestOpen, bestOpenDist
    for _, hash in ipairs(tillModelList()) do
        local obj = GetClosestObjectOfType(pos.x, pos.y, pos.z, radius, hash, false, false, false)
        if obj ~= 0 then
            local d = #(GetEntityCoords(obj) - pos)
            if not bestDist or d < bestDist then best, bestDist = obj, d end
            if canOpen(hash) and (not bestOpenDist or d < bestOpenDist) then bestOpen, bestOpenDist = obj, d end
        end
    end
    return bestOpen or best
end

-- Velger kassa i midten når butikken har flere kasser på rad (ellers den eneste/nærmeste)
local function findStoreTill(cfg)
    local wanted = {}
    for _, h in ipairs(tillModelList()) do wanted[h] = true end
    local list = {}
    for _, obj in ipairs(GetGamePool('CObject')) do
        if wanted[GetEntityModel(obj)] and #(GetEntityCoords(obj) - cfg.coords.xyz) < Config.TillSearchRadius then
            list[#list + 1] = obj
        end
    end
    if #list == 0 then return nil end
    if #list == 1 or not Config.TillPreferMiddle then
        local best, bd
        for _, o in ipairs(list) do
            local d = #(GetEntityCoords(o) - cfg.coords.xyz)
            if not bd or d < bd then best, bd = o, d end
        end
        return best
    end
    local c = vec3(0.0, 0.0, 0.0)
    for _, o in ipairs(list) do c = c + GetEntityCoords(o) end
    c = c / #list
    local best, bd
    for _, o in ipairs(list) do
        local d = #(GetEntityCoords(o) - c) + #(GetEntityCoords(o) - cfg.coords.xyz) * 0.01
        if not bd or d < bd then best, bd = o, d end
    end
    return best
end

-- Hvor hun skal stå ved kassa (pos + heading), og selve kasse-objektet hvis det finnes.
-- 1) Fast posisjon fra config (till = vector4) hvis satt
-- 2) Ellers: finner kassa selv og stiller seg på baksiden av den
local function getTillSpot(cfg, ped)
    if cfg.till then
        local pos = vec3(cfg.till.x, cfg.till.y, cfg.till.z)
        local h = math.rad(cfg.till.w)
        local front = vec3(pos.x - math.sin(h) * 0.6, pos.y + math.cos(h) * 0.6, pos.z + 0.5)
        return pos, cfg.till.w, findTillNear(front, 1.2)
    end

    local till = findStoreTill(cfg)
    if not till then
        if Config.Debug then print(('[shift_clothesrobbery] Fant ingen kasse ved %s - sett till = vector4(...) i config'):format(cfg.label)) end
        return nil
    end

    -- Kassa har en for- og bakside; hun skal stå på siden lengst unna deg (bak disken)
    local tc, fwd, d = GetEntityCoords(till), GetEntityForwardVector(till), Config.TillStandDistance
    local a = vec3(tc.x + fwd.x * d, tc.y + fwd.y * d, cfg.coords.z)
    local b = vec3(tc.x - fwd.x * d, tc.y - fwd.y * d, cfg.coords.z)
    local me = GetEntityCoords(PlayerPedId())
    local pos = #(a.xy - me.xy) > #(b.xy - me.xy) and a or b
    local h = GetHeadingFromVector_2d(tc.x - pos.x, tc.y - pos.y)
    -- Litt til venstre (sett fra henne) så armene treffer kassa
    local r = math.rad(h)
    local side = Config.TillSideOffset or 0.0
    local back = Config.TillBackOffset or 0.0
    local grabPos = vec3(pos.x - math.cos(r) * side + math.sin(r) * back, pos.y - math.sin(r) * side - math.cos(r) * back, pos.z)
    return grabPos, h, till, pos   -- pos = der hun legger posen over disken (uten sideforskyvning)
end

-- Går til et punkt og snur seg; gir opp etter en stund så hun ikke blir stående fast
local function walkTo(ped, pos, heading, cfg)
    TaskGoStraightToCoord(ped, pos.x, pos.y, pos.z, 1.2, 3000, heading, 0.1)
    local timeout = GetGameTimer() + 3000
    while GetGameTimer() < timeout do
        Wait(100)
        if IsEntityDead(ped) then return false end
        if #(GetEntityCoords(ped).xy - pos.xy) < 0.25 then break end
    end
    ClearPedTasks(ped)
    SetEntityHeading(ped, heading)
    return true
end


-- Åpen skuff = GTA sin "ranet"-versjon av kassa
local swaps = {}   -- [storeIndex] = { ... }

-- Blokkerer røyk/gnist-effektene til den åpne kassa før de starter (gir verken røyk eller knirkelyd).
-- Gjelder bare mens en kasse står åpen.
local blockedCount = 0
local function blockTillSmoke(on)
    if not Config.TillBlockSmoke then return end
    blockedCount = blockedCount + (on and 1 or -1)
    if on and blockedCount == 1 then
        if SetParticleFxOverride then for _, name in ipairs(Config.TillSmokeEffects) do SetParticleFxOverride(name, 'scr_clothesrob_none') end end
    elseif not on and blockedCount <= 0 then
        blockedCount = 0
        if ResetParticleFxOverride then for _, name in ipairs(Config.TillSmokeEffects) do ResetParticleFxOverride(name) end end
    end
end
-- GTA Online-kassa (p_till_01_s) med animert skuff: hel kasse, ingen røyk/lyd.
-- Skuffen fryses når den er litt åpen. Punktet måles automatisk første gang (finner hvor skuffen beveger seg).
local tillPhase
local function measureTillPhase(obj, T)
    local function bonePositions()
        local list = {}
        for b = 0, GetEntityBoneCount(obj) - 1 do list[b] = GetWorldPositionOfEntityBone(obj, b) end
        return list
    end
    local function setPhase(p)
        SetEntityAnimCurrentTime(obj, T.dict, T.anim, p)
        SetEntityAnimSpeed(obj, T.dict, T.anim, 0.0)
        Wait(0) Wait(0)
    end
    setPhase(0.0)
    local closed = bonePositions()
    -- Gå gjennom animasjonen og se hvor langt hvert ben flytter seg fra lukket stilling
    local samples, maxDisp, drawerBone = {}, 0.0, nil
    for n = 1, 30 do
        local p = n * 0.02
        setPhase(p)
        local now = bonePositions()
        for b, c in pairs(closed) do
            local d = #(now[b] - c)
            if d > maxDisp then maxDisp, drawerBone = d, b end
        end
        samples[n] = { p = p, pos = now }
    end
    if not drawerBone or maxDisp < 0.02 then return T.phase or 0.1 end
    -- Første punkt der skuffen er kommet "openAmount" av full åpning
    for _, sm in ipairs(samples) do
        if #(sm.pos[drawerBone] - closed[drawerBone]) >= maxDisp * T.openAmount then
            if Config.Debug then print(('[shift_clothesrobbery] Skuff litt åpen ved %.2f'):format(sm.p)) end
            return sm.p
        end
    end
    return T.phase or 0.1
end

local function spawnGtaoTill(c, rot)
    local T = Config.TillGtao
    local hash = loadModel(T.model)
    loadDict(T.dict)
    local obj = CreateObjectNoOffset(hash, c.x, c.y, c.z, false, false, false)
    SetEntityRotation(obj, rot.x, rot.y, rot.z, 2, false)
    if T.offset then
        local o = GetOffsetFromEntityInWorldCoords(obj, T.offset.x, T.offset.y, T.offset.z)
        SetEntityCoordsNoOffset(obj, o.x, o.y, o.z, false, false, false)
    end
    FreezeEntityPosition(obj, true)
    SetModelAsNoLongerNeeded(hash)
    PlayEntityAnim(obj, T.anim, T.dict, 1000.0, false, true, false, 0.0, 0)
    Wait(0)
    if not tillPhase then
        if T.phase then
            tillPhase = T.phase
        else
            SetEntityVisible(obj, false, false)
            tillPhase = measureTillPhase(obj, T)
            SetEntityVisible(obj, true, false)
        end
    end
    SetEntityAnimCurrentTime(obj, T.dict, T.anim, tillPhase)
    SetEntityAnimSpeed(obj, T.dict, T.anim, 0.0)
    return obj
end

-- Åpner kassa lokalt for denne spilleren (kalles på alle klienter når noen åpner kassa)
local function closeTill(i)
    local s = swaps[i]
    if not s then return end
    if s.obj then
        if DoesEntityExist(s.obj) then DeleteEntity(s.obj) end
        RemoveModelHide(s.c.x, s.c.y, s.c.z, 0.5, s.from, false)
    else
        RemoveModelSwap(s.c.x, s.c.y, s.c.z, 0.5, s.from, s.to, false)
    end
    if s.blocked then SetTimeout(1000, function() blockTillSmoke(false) end) end
    swaps[i] = nil
end

local function openTillAt(i, c, model, rot)
    closeTill(i)
    if Config.TillOpenMode == 'gtao' then
        local obj = spawnGtaoTill(c, rot)
        CreateModelHide(c.x, c.y, c.z, 0.5, model, true)
        swaps[i] = { c = c, from = model, obj = obj }
        return
    end
    local open = Config.TillOpenModels[model]
    if not open then return end
    local openHash = joaat(open)
    RequestModel(openHash)
    local t = GetGameTimer() + 2000
    while not HasModelLoaded(openHash) and GetGameTimer() < t do Wait(10) end
    blockTillSmoke(true)
    local swap = { c = c, from = model, to = openHash, blocked = true }
    if Config.TillOpenMode == 'spawn' then
        CreateModelHide(c.x, c.y, c.z, 0.5, model, true)
        local obj = CreateObjectNoOffset(openHash, c.x, c.y, c.z, false, false, false)
        SetEntityRotation(obj, rot.x, rot.y, rot.z, 2, false)
        FreezeEntityPosition(obj, true)
        swap.obj = obj
    else
        CreateModelSwap(c.x, c.y, c.z, 0.5, model, openHash, false)
    end
    SetModelAsNoLongerNeeded(openHash)
    swaps[i] = swap

    if Config.TillRemoveSmoke then
        CreateThread(function()
            local fast = GetGameTimer() + 3000
            while swaps[i] == swap do
                RemoveParticleFxInRange(c.x, c.y, c.z, 1.5)
                Wait(GetGameTimer() < fast and 0 or 100)
            end
        end)
    end
end

-- Åpen/lukket kasse sendes til alle, så alle ser skuffen
RegisterNetEvent('clothesrob:till', function(i, open, c, model, rot)
    local cfg = Config.Stores[i]
    if not cfg then return end
    if open then
        if #(GetEntityCoords(PlayerPedId()) - cfg.coords.xyz) > 100.0 then return end
        CreateThread(function() openTillAt(i, c, model, rot) end)
    else
        closeTill(i)
    end
end)

local function openTillAll(i, till)
    if not till or not DoesEntityExist(till) then return false end
    TriggerServerEvent('clothesrob:till', i, true, GetEntityCoords(till), GetEntityModel(till), GetEntityRotation(till, 2))
    return true
end

local function closeTillAll(i)
    TriggerServerEvent('clothesrob:till', i, false)
end

---------------------------------------------------------------------
-- Sikter du (omtrent) på henne?
---------------------------------------------------------------------
local function rotToDir(rot)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local n = math.abs(math.cos(x))
    return vec3(-math.sin(z) * n, math.cos(z) * n, math.sin(x))
end

local function isThreatening(ped)
    if GetSelectedPedWeapon(PlayerPedId()) == `WEAPON_UNARMED` then return false end
    if isAimingAt(ped) then return true end
    -- Sikter i området rundt henne (trenger ikke treffe henne nøyaktig)
    if IsPlayerFreeAiming(PlayerId()) then
        local camPos = GetGameplayCamCoord()
        local dir = rotToDir(GetGameplayCamRot(2))
        local to = GetEntityCoords(ped) + vec3(0.0, 0.0, 0.4) - camPos
        local len = #to
        if len > 0.01 and (dir.x * to.x + dir.y * to.y + dir.z * to.z) / len > math.cos(math.rad(Config.AimAngle)) then
            return true
        end
    end
    return false
end

---------------------------------------------------------------------
-- Politiet og på huk (kjøres av den som styrer henne)
---------------------------------------------------------------------
local function cowerHere(ped)
    removePhone(ped)
    ClearPedSecondaryTask(ped)
    ClearPedTasks(ped)
    TaskCower(ped, -1)
end

-- Sier "I'm calling the police" (med mindre hun nettopp har sagt det), tar frem telefonen og ringer,
-- og setter seg så på huk. Ringer ikke hvis politiet allerede er varslet for dette ranet.
local calling = {}
local function callPolice(i, warned)
    if calling[i] then return end
    local ped = getPed(i)
    if not ped or IsEntityDead(ped) then return end
    calling[i] = true
    CreateThread(function()
        local function alive() return ped and DoesEntityExist(ped) and not IsEntityDead(ped) end
        local function stop() removePhone(ped) setMigrate(ped, true) calling[i] = nil end
        if not storeState(i).alert then
            if not warned then
                sayAll(i, 'police', true)
                Wait(Config.WarnBeforeCall)
                if not alive() then return stop() end
            end
            if takeControl(ped) then
                playAnim(ped, 'cellphone@', 'cellphone_call_listen_base', 1)
                removePhone(ped)
                phones[ped] = attachProp('prop_npc_phone_02', ped, 28422, vec3(0.0, 0.0, 0.0), vec3(0.0, 0.0, 0.0))
            end
            Wait(1500)
            if not alive() then return stop() end
            TriggerServerEvent('clothesrob:requestAlert', i)
            Wait(6000)
            removePhone(ped)
            if not alive() then return stop() end
        end
        if takeControl(ped) then
            cowerHere(ped)
            setMigrate(ped, true)
        end
        if storeState(i).state ~= 'hurt' then TriggerServerEvent('clothesrob:cower', i) end
        calling[i] = nil
    end)
end

-- Kommandoer fra serveren til den som styrer henne (så animasjonen synes for alle)
RegisterNetEvent('clothesrob:cmd', function(i, action)
    local ped = getPed(i)
    if not ped then return end
    if action == 'cower' then
        if not IsEntityDead(ped) and takeControl(ped) then cowerHere(ped) end
    elseif action == 'callPolice' then
        callPolice(i)
    elseif action == 'recover' then
        CreateThread(function()
            local cfg = Config.Stores[i]
            if not IsEntityDead(ped) and takeControl(ped) then
                local home = cfg.coords
                ClearPedTasks(ped)
                walkTo(ped, vec3(home.x, home.y, home.z), home.w, cfg)
                SetEntityHeading(ped, home.w)
            end
            if localData[i] then localData[i].inside = nil end
            TriggerServerEvent('clothesrob:recovered', i)
        end)
    end
end)

---------------------------------------------------------------------
-- Selve ranet (kjøres av raneren, som styrer henne mens det pågår)
---------------------------------------------------------------------
local function startRobbery(i)
    local cfg = Config.Stores[i]
    local ped = getPed(i)
    if not ped then return end
    robbing = true

    if not takeControl(ped, 2000) or not askServer(i, 'clerk') then
        if pending[i] == 'denied' then notify(denyMsg[i] or 'Kassa er allerede tømt.', 'error') end
        localData[i] = localData[i] or {}
        localData[i].denyUntil = GetGameTimer() + 10000
        robbing = false
        return
    end

    setMigrate(ped, false)
    local maxHp = GetEntityMaxHealth(ped)
    local props = {}
    local tillOpen = false
    local r = { lastThreat = GetGameTimer() }

    local function finish(state)
        for _, p in pairs(props) do removeProp(p) end
        if tillOpen then closeTillAll(i) tillOpen = false end
        robbing = false
        if state == 'hurt' then
            setMigrate(ped, true)
            TriggerServerEvent('clothesrob:hurt', i)
        else
            TriggerServerEvent('clothesrob:scared', i)
        end
    end

    -- Sjekker om noe har skjedd: skadet, du gikk, eller du har sluttet å sikte
    local function guard()
        if IsEntityDead(ped) or GetEntityHealth(ped) < maxHp then return 'hurt' end
        local me = PlayerPedId()
        if IsEntityDead(me) or #(GetEntityCoords(me) - cfg.coords.xyz) > Config.MaxRobDistance then return 'left' end
        if isThreatening(ped) then r.lastThreat = GetGameTimer() return 'ok' end
        if GetGameTimer() - r.lastThreat < Config.StopAimTime then return 'ok' end
        return 'warn'
    end

    -- Du har sluttet å sikte: hun sier hun ringer politiet.
    -- Sikter du igjen før Config.CallGraceTime, fortsetter hun. Ellers ringer hun.
    local function warn()
        ClearPedSecondaryTask(ped)
        ClearPedTasks(ped)
        sayAll(i, 'police', true)
        local deadline = GetGameTimer() + Config.CallGraceTime
        while GetGameTimer() < deadline do
            Wait(100)
            if IsEntityDead(ped) or GetEntityHealth(ped) < maxHp then return 'hurt' end
            if isThreatening(ped) then
                handsUp(ped)
                sayAll(i, 'scared', true)
                Wait(1000)
                r.lastThreat = GetGameTimer()
                return 'resume'
            end
        end
        return 'police'
    end

    -- Felles håndtering når guard() melder noe. true = ranet er over.
    local function handle(result, resumeAnim)
        if result == 'ok' then return false end
        if result == 'warn' then
            result = warn()
            if result == 'resume' then
                if resumeAnim then resumeAnim() end
                return false
            end
        end
        if result == 'hurt' then
            finish('hurt')
        elseif result == 'left' then
            notify('Ranet ble avbrutt.', 'error')
            TriggerServerEvent('clothesrob:cancel')
            finish('scared')
            callPolice(i)
        elseif result == 'police' then
            finish('scared')
            callPolice(i, true)
        end
        return true
    end

    -- 1) Hendene opp og ber deg ikke skyte
    handsUp(ped)
    sayAll(i, 'scared', true)

    local t = GetGameTimer() + Config.HandsUpTime
    while GetGameTimer() < t do
        Wait(100)
        if handle(guard(), function() t = GetGameTimer() + 500 end) then return end
    end

    -- 2) Går bort til kassa, åpner den og plukker ut sedler
    sayAll(i, 'hurry', true)
    ClearPedSecondaryTask(ped)
    ClearPedTasks(ped)

    local pos, heading, till, bagBase = getTillSpot(cfg, ped)
    if pos and #(GetEntityCoords(ped).xy - pos.xy) > Config.MaxWalkToTill then
        SetEntityHeading(ped, heading)
        pos = nil
    end
    if pos and not walkTo(ped, pos, heading, cfg) then
        return finish('hurt')
    end

    local dict = 'oddjobs@shop_robbery@rob_till'
    loadDict(dict)
    if till then tillOpen = openTillAll(i, till) end
    local function backToTill()
        if pos and #(GetEntityCoords(ped).xy - pos.xy) > 0.4 then walkTo(ped, pos, heading, cfg) end
        if heading then SetEntityHeading(ped, heading) end
        ClearPedSecondaryTask(ped)
    end
    local function grabAnim()
        backToTill()
        TaskPlayAnim(ped, dict, 'loop', 4.0, -4.0, -1, 1, 0, false, false, false)
    end
    local H = Config.Holdup
    grabAnim()

    -- Tiden står stille mens hun venter på om du sikter igjen
    local remaining = Config.RobTime
    local last = GetGameTimer()
    while remaining > 0 do
        Wait(100)
        local res = guard()
        if res ~= 'ok' then
            if handle(res, grabAnim) then return end
            last = GetGameTimer()
        else
            local now = GetGameTimer()
            remaining = remaining - (now - last)
            last = now
        end
    end

    -- 3) Posen: slutten av GTA Online-ransanimasjonen, der hun gir posen over disken.
    -- Ferdig med pengene: lukk skuffen igjen
    if tillOpen then closeTillAll(i) tillOpen = false end
    loadDict(H.dict)
    removeProp(props.bag)
    local bag = attachProp(H.bagModel, ped, H.bagBone, H.bagPos, H.bagRot)
    props.bag = bag
    local phase = H.startAt

    -- Overleveringen skjer der hun står ved kassa, vendt over disken
    local bagSpot
    local function toCounter()
        backToTill()
        local h = heading or cfg.coords.w
        SetEntityHeading(ped, h)
        if not bagSpot then
            local base = bagBase or pos or GetEntityCoords(ped)
            local rr = math.rad(h)
            bagSpot = vec3(base.x - math.sin(rr) * H.forward, base.y + math.cos(rr) * H.forward, GetEntityCoords(ped).z)
        end
        SetEntityCoordsNoOffset(ped, bagSpot.x, bagSpot.y, bagSpot.z, false, false, false)
        SetEntityHeading(ped, h)
    end

    local function bagAnim()
        toCounter()
        -- startpunktet sendes med i animasjonen, så andre spillere ser samme del
        TaskPlayAnim(ped, H.dict, H.anim, 4.0, -4.0, -1, 0, phase, false, false, false)
        Wait(0)
        SetEntityAnimCurrentTime(ped, H.dict, H.anim, phase)
    end
    local function currentPhase()
        if IsEntityPlayingAnim(ped, H.dict, H.anim, 3) then
            SetEntityAnimSpeed(ped, H.dict, H.anim, H.speed)
            return GetEntityAnimCurrentTime(ped, H.dict, H.anim)
        end
    end
    bagAnim()

    local started = GetGameTimer()
    while true do
        Wait(0)
        local res = guard()
        if res ~= 'ok' then
            if handle(res, bagAnim) then return end
            started = GetGameTimer()
        else
            local p = currentPhase()
            if p then
                phase = p
                if phase >= H.release then break end
            elseif GetGameTimer() - started > 1500 then
                if phase >= H.release - 0.1 then break end
                bagAnim()
                started = GetGameTimer()
            end
        end
    end

    -- Legger posen ned på disken
    props.bag = nil
    DetachEntity(bag, true, true)
    SetEntityCollision(bag, true, true)
    ActivatePhysics(bag)
    do
        local f = GetEntityForwardVector(ped)
        SetEntityVelocity(bag, f.x * H.placePush, f.y * H.placePush, H.placeLift)
    end

    -- Pengene kommer med en gang posen ligger på disken; posen forsvinner litt etter
    TriggerServerEvent('clothesrob:reward', i)
    SetTimeout(H.bagStayTime, function() removeProp(bag) end)

    -- La henne fullføre bevegelsen før hun tar opp hendene igjen
    local endBy = GetGameTimer() + 2500
    while GetGameTimer() < endBy do
        local p = currentPhase()
        if not p or p >= 0.99 then break end
        Wait(50)
    end

    handsUp(ped)
    finish('scared')

    -- 4) Ca. 7 sek etter ranet: "I'm calling the police", ringer, og setter seg på huk
    SetTimeout(Config.CallPoliceDelay, function()
        if storeState(i).state == 'scared' then callPolice(i) end
    end)
end

---------------------------------------------------------------------
-- Tømme kassa selv (når ekspeditøren er skadet eller død)
---------------------------------------------------------------------
local function tillCoords(cfg)
    local till = findStoreTill(cfg)
    if cfg.till then
        local h = math.rad(cfg.till.w)
        local front = vec3(cfg.till.x - math.sin(h) * 0.6, cfg.till.y + math.cos(h) * 0.6, cfg.till.z + 0.5)
        till = findTillNear(front, 1.2)
        if not till then return front, nil end
    end
    if till then return GetEntityCoords(till), till end
    return cfg.coords.xyz, nil
end

local function hasLockpick()
    if not Config.SelfRobItem then return true end
    return (exports.ox_inventory:Search('count', Config.SelfRobItem) or 0) > 0
end

local function selfRob(i)
    local cfg = Config.Stores[i]
    if not hasLockpick() then
        return notify('Du trenger et dirkesett for å få opp kassa.', 'error')
    end
    robbing = true
    if not askServer(i, 'self') then
        notify(denyMsg[i] or 'Kassa er allerede tømt.', 'error')
        robbing = false
        return
    end

    local me = PlayerPedId()
    local tc, till = tillCoords(cfg)
    TaskTurnPedToFaceCoord(me, tc.x, tc.y, tc.z, 800)
    Wait(800)

    -- Skill check for å få opp kassa
    if Config.SelfRobSkillCheck then
        loadDict('oddjobs@shop_robbery@rob_till')
        TaskPlayAnim(me, 'oddjobs@shop_robbery@rob_till', 'loop', 4.0, -4.0, -1, 1, 0, false, false, false)
        local passed = lib.skillCheck(Config.SelfRobSkillCheck.difficulty, Config.SelfRobSkillCheck.keys)
        ClearPedTasks(me)
        if not passed then
            notify('Du klarte ikke å få opp kassa.', 'error')
            if Config.SelfRobItem and math.random() < Config.LockpickBreakChance then
                TriggerServerEvent('clothesrob:lockpickBroke')
                notify('Dirkesettet ble ødelagt.', 'error')
            end
            robbing = false
            return
        end
    end

    local tillOpen = openTillAll(i, till)

    -- Politiet varsles litt etter at du har begynt å tømme kassa (ikke hvis hun allerede rakk å ringe)
    SetTimeout(Config.SelfRobAlertDelay, function()
        if not storeState(i).alert then TriggerServerEvent('clothesrob:requestAlert', i) end
    end)

    local ok = lib.progressBar({
        duration = Config.SelfRobTime,
        label = 'Tømmer kassa...',
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'oddjobs@shop_robbery@rob_till', clip = 'loop', flag = 1 },
    })

    if tillOpen then closeTillAll(i) end
    if ok then TriggerServerEvent('clothesrob:reward', i) end
    robbing = false
end

---------------------------------------------------------------------
-- ox_target på kassa når ekspeditøren er skadet/død
---------------------------------------------------------------------
local tillZones = {}   -- [storeIndex] = zone id
local function removeTillZone(i)
    if tillZones[i] then
        exports.ox_target:removeZone(tillZones[i])
        tillZones[i] = nil
    end
end

local function canSelfRob(i)
    local st = storeState(i)
    return (st.state == 'hurt' or st.state == 'dead') and not st.robbed
end

local function addTillZone(i)
    if tillZones[i] then return end
    local pos = tillCoords(Config.Stores[i])
    tillZones[i] = exports.ox_target:addSphereZone({
        coords = vec3(pos.x, pos.y, pos.z + 0.15),
        radius = 0.45,
        debug = false,
        options = {{
            name = 'clothesrob_till',
            icon = 'fas fa-cash-register',
            label = 'Tøm kassa',
            distance = Config.SelfRobDistance,
            canInteract = function() return not robbing and canSelfRob(i) end,
            onSelect = function() CreateThread(function() selfRob(i) end) end,
        }},
    })
end

---------------------------------------------------------------------
-- Hovedløkke (sjekker sjelden når du er langt unna, ofte når du er i butikken)
---------------------------------------------------------------------
CreateThread(function()
    while true do
        local sleep = 1500
        local me = PlayerPedId()
        local myPos = GetEntityCoords(me)
        local myId = PlayerId()

        for i, cfg in ipairs(Config.Stores) do
            local dist = #(myPos - cfg.coords.xyz)
            local data = localData[i]

            if dist < Config.SpawnDistance then
                if not data then data = {} localData[i] = data end
                if sleep > 500 then sleep = 500 end
                local st = storeState(i)
                local ped = getPed(i)

                if ped then
                    -- Den som styrer henne setter opp oppførselen (gjøres på nytt hvis en annen tar over)
                    if NetworkGetEntityOwner(ped) == myId then
                        if not configured[ped] then
                            setupClerk(ped)
                            configured[ped] = true
                        end
                        -- Rolig: står på plassen sin
                        if st.state == 'idle' and not robbing and not IsEntityDead(ped) then
                            local p = GetEntityCoords(ped)
                            if #(p.xy - cfg.coords.xy) > 1.0 and GetScriptTaskStatus(ped, 0x7D8F4411) == 7 then
                                TaskGoStraightToCoord(ped, cfg.coords.x, cfg.coords.y, cfg.coords.z, 1.0, 5000, cfg.coords.w, 0.1)
                            end
                        end
                    else
                        configured[ped] = nil
                    end

                    if dist < 20.0 then
                        sleep = 100
                        if st.state == 'idle' then
                            -- "Welcome" / "Bye" når du går inn og ut døra (bare du hører det)
                            local clerkInt = GetInteriorFromEntity(ped)
                            local inside
                            if clerkInt ~= 0 then
                                inside = GetInteriorFromEntity(me) == clerkInt
                            else
                                inside = dist < Config.GreetDistance
                            end
                            if data.inside == nil then
                                data.inside = inside
                            elseif inside and not data.inside then
                                data.inside = true
                                say(ped, Config.Speech.hello)
                            elseif not inside and data.inside then
                                data.inside = false
                                say(ped, Config.Speech.bye)
                            end

                            -- Peker du våpen på henne?
                            if not robbing and dist < Config.MaxRobDistance and (data.denyUntil or 0) < GetGameTimer()
                                and not IsEntityDead(ped) and isAimingAt(ped) then
                                CreateThread(function() startRobbery(i) end)
                            end
                        else
                            data.inside = nil
                        end
                    end
                end

                -- Skadet/død: target på kassa så du kan tømme den selv
                if canSelfRob(i) then addTillZone(i) else removeTillZone(i) end
            elseif data then
                removeTillZone(i)
                closeTill(i)
                localData[i] = nil
            end
        end

        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for i in pairs(swaps) do closeTill(i) end
    for i in pairs(tillZones) do removeTillZone(i) end
    for ped in pairs(phones) do removePhone(ped) end
end)
