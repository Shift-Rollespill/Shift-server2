-- shift_dialog: karakterer man snakker med (samtale, kjøp og jobber)

local J = Config.Job

local peds = {}            -- [karakter-id] = ped
local dialogOpen = false
local activeChar           -- karakteren man snakker med nå
local cam

-- Jobb-tilstand på klienten
local job                  -- state fra serveren (job.char = karakteren jobben er for)
local jobType              -- Config.JobTypes[job.type]
local zoneBlip
local carrying             -- { obj = entity }
local working = false
local worked = {}          -- punkter jeg allerede har gjort denne jobben

local workSpot             -- (defineres lenger ned)
local buildSpotZones, clearSpotZones
local CARRY_DICT, CARRY_CLIP = 'anim@heists@box_carry@', 'idle'

---------------------------------------------------------------------------
-- Hjelpere
---------------------------------------------------------------------------

local function jobChar()
    return job and Config.Characters[job.char]
end

local function notify(msg, kind)
    local ch = jobChar() or (activeChar and Config.Characters[activeChar])
    lib.notify({ title = ch and ch.name or 'Jobb', description = msg, type = kind or 'inform' })
end

local function nui(action, data)
    SendNUIMessage({ action = action, data = data })
end

local function charVec3(ch)
    return vec3(ch.coords.x, ch.coords.y, ch.coords.z)
end

-- Stegene med navnet på karakteren satt inn
local function stepsFor(ch)
    local list = {}
    for i, s in ipairs(Config.Steps) do
        list[i] = s:find('%%s') and s:format(ch and ch.name or '') or s
    end
    return list
end

---------------------------------------------------------------------------
-- Karakterene (person + target)
---------------------------------------------------------------------------

local openDialog

local function spawnCharacter(id)
    local ch = Config.Characters[id]
    if peds[id] and DoesEntityExist(peds[id]) then return end
    local c = ch.coords
    local model = lib.requestModel(ch.model)
    local ped = CreatePed(4, model, c.x, c.y, c.z - 1.0, c.w, false, true)
    SetModelAsNoLongerNeeded(model)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanRagdoll(ped, false)
    SetEntityCoordsNoOffset(ped, c.x, c.y, c.z + (ch.zOffset or 0.0), false, false, false)
    SetEntityHeading(ped, c.w)
    FreezeEntityPosition(ped, true)

    if ch.anim then
        lib.requestAnimDict(ch.anim.dict)
        TaskPlayAnim(ped, ch.anim.dict, ch.anim.clip, 8.0, 8.0, -1, 1, 0.0, false, false, false)
        RemoveAnimDict(ch.anim.dict)
    end

    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'shift_dialog:talk',
            label = ch.targetLabel or ('Snakk med ' .. ch.name),
            icon = 'fas fa-comments',
            distance = 2.5,
            onSelect = function() openDialog(id) end,
        }
    })

    peds[id] = ped
end

local function despawnCharacter(id)
    local ped = peds[id]
    if ped and DoesEntityExist(ped) then
        exports.ox_target:removeLocalEntity(ped)
        DeletePed(ped)
    end
    peds[id] = nil
end

for id, ch in pairs(Config.Characters) do
    lib.points.new({
        coords = charVec3(ch),
        distance = 60,
        onEnter = function() spawnCharacter(id) end,
        onExit = function() despawnCharacter(id) end,
    })
end

---------------------------------------------------------------------------
-- Dialog
---------------------------------------------------------------------------

local function startCamera(ped)
    if not ped or not DoesEntityExist(ped) then return end
    local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
    local fwd = GetEntityForwardVector(ped)
    local right = vec3(fwd.y, -fwd.x, 0.0)
    local pos = head + fwd * 1.35 + right * 0.45 + vec3(0.0, 0.0, 0.05)

    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', pos.x, pos.y, pos.z, 0.0, 0.0, 0.0, 45.0, false, 0)
    PointCamAtCoord(cam, head.x, head.y, head.z - 0.05)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 600, true, true)
end

local function stopCamera()
    if cam then
        RenderScriptCams(false, true, 600, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
end

function openDialog(id)
    if dialogOpen then return end
    local ch = Config.Characters[id]
    local status = lib.callback.await('shift_dialog:getStatus', false, id)
    if not status then return end

    dialogOpen = true
    activeChar = id
    startCamera(peds[id])
    SetNuiFocus(true, true)
    if status.job and status.job.areas then
        for _, a in ipairs(status.job.areas) do
            a.label = GetLabelText(GetNameOfZone(a.coords.x, a.coords.y, a.coords.z))
            a.spots = nil
        end
    end
    status.character = id
    status.name = ch.name
    status.place = ch.place
    status.steps = stepsFor(ch)
    nui('openDialog', status)
end

local function closeDialog()
    if not dialogOpen then return end
    dialogOpen = false
    SetNuiFocus(false, false)
    nui('closeDialog')
    stopCamera()
end

---------------------------------------------------------------------------
-- Jobb: rute og ikoner
---------------------------------------------------------------------------

-- Vanlig navigasjon, samme som PDM-importen i shift_bilforhandler: et vanlig
-- GPS-punkt, satt én gang per steg, nøyaktig på målet.
local navKey, navPending = nil, nil

local function clearRoute()
    if navKey and IsWaypointActive() then SetWaypointOff() end
    navKey = nil
end

local function routeTo(coords, key)
    if navKey == key then return end
    navKey = key
    if #(GetEntityCoords(cache.ped).xy - vec2(coords.x, coords.y)) < 15.0 then return end
    -- Punktet settes nøyaktig der blipen er
    SetNewWaypoint(coords.x, coords.y)
    -- Skjul selve GPS-markøren, så bare jobb-ikonet vises
    CreateThread(function()
        Wait(100)
        local wp = GetFirstBlipInfoId(8)
        if DoesBlipExist(wp) then SetBlipAlpha(wp, 0) end
    end)
end

local function clearBlip()
    if zoneBlip then RemoveBlip(zoneBlip) zoneBlip = nil end
    navPending = nil
    clearRoute()
end

local function setRoute(coords, label, blip, key)
    if zoneBlip then RemoveBlip(zoneBlip) zoneBlip = nil end
    key = key or label
    -- GPS-punktet settes først når man sitter bak rattet i varebilen
    if navKey and navKey ~= key then clearRoute() end
    navPending = { coords = coords, key = key }
    if not blip then return end   -- i jobbområdet vises bare punktene, ikke et eget ikon
    zoneBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(zoneBlip, blip.sprite)
    SetBlipColour(zoneBlip, blip.colour)
    SetBlipScale(zoneBlip, blip.scale or 1.0)
    SetBlipPriority(zoneBlip, 12)
    SetBlipAsShortRange(zoneBlip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(zoneBlip)
end

CreateThread(function()
    while true do
        local sleep = 1000
        if navPending and job and job.netId and NetworkDoesNetworkIdExist(job.netId) then
            local van = NetToVeh(job.netId)
            if van ~= 0 and cache.vehicle == van and GetPedInVehicleSeat(van, -1) == cache.ped then
                sleep = 300
                routeTo(navPending.coords, navPending.key)
            end
        end
        Wait(sleep)
    end
end)

local function stopCarrying()
    if not carrying then return end
    if carrying.obj and DoesEntityExist(carrying.obj) then DeleteEntity(carrying.obj) end
    ClearPedTasks(cache.ped)
    carrying = nil
end

local function startCarrying()
    local model = lib.requestModel(J.carryModel)
    local obj = CreateObject(model, 0.0, 0.0, 0.0, false, false, false)
    SetModelAsNoLongerNeeded(model)
    AttachEntityToEntity(obj, cache.ped, GetPedBoneIndex(cache.ped, 60309),
        0.025, 0.08, 0.255, -145.0, 290.0, 0.0, true, true, false, true, 1, true)

    lib.requestAnimDict(CARRY_DICT)
    TaskPlayAnim(cache.ped, CARRY_DICT, CARRY_CLIP, 8.0, 8.0, -1, 49, 0.0, false, false, false)
    carrying = { obj = obj }
end

local function currentArea()
    return job and job.areas[job.current]
end

local function propKey(c)
    return ('%d:%d:%d'):format(math.floor(c.x + 0.5), math.floor(c.y + 0.5), math.floor(c.z + 0.5))
end

-- Alle punktene i jobben som gjenstår (i alle områdene)
local function remainingSpots()
    local list = {}
    if not job or job.done then return list end
    for _, a in ipairs(job.areas) do
        for _, sp in ipairs(a.spots or {}) do
            local c = vec3(sp.x, sp.y, sp.z)
            if not worked[propKey(c)] then list[#list + 1] = { coords = c, area = a } end
        end
    end
    return list
end

local function nearestSpot()
    local me = GetEntityCoords(cache.ped)
    local best, bestD
    for _, s in ipairs(remainingSpots()) do
        local d = #(me - s.coords)
        if not bestD or d < bestD then best, bestD = s, d end
    end
    return best
end

-- Områdene lages fra punktene, så navnet hentes fra kartet (samme som HUD-en viser)
local function labelAreas()
    if not job then return end
    for _, a in ipairs(job.areas) do
        if not a.label or a.label == '' then
            a.label = GetLabelText(GetNameOfZone(a.coords.x, a.coords.y, a.coords.z))
        end
    end
end

local targetArea   -- området til punktet GPS-en peker mot nå

local function updateTracker()
    if not job then nui('tracker', false) return end
    local ch = jobChar()
    nui('tracker', {
        title = jobType and jobType.label or 'Jobb',
        steps = stepsFor(ch),
        step = job.done and 5 or (carrying and 4 or 3),
        loaded = job.loaded,
        total = job.total,
        place = job.done and (ch and ch.name or '') or (targetArea and targetArea.label or ''),
    })
end

-- GPS til nærmeste punkt som gjenstår (eller tilbake til karakteren når alt er gjort)
local function refreshRoute()
    if not job then clearBlip() return end
    local ch = jobChar()
    if job.done then
        targetArea = nil
        setRoute(charVec3(ch), 'Tilbake til ' .. ch.name, ch.blip)
    else
        local s = nearestSpot()
        if s then
            targetArea = s.area
            setRoute(s.coords, ('%s (%s)'):format(jobType.workLabel, s.area.label), nil, propKey(s.coords))
        end
    end
    if buildSpotZones then buildSpotZones() end
end

-- Kjører et minispill fra tgg-minigames. Returnerer true ved suksess.
local function playMinigame(game)
    local ok, res = pcall(function()
        return exports['tgg-minigames'][game.name](exports['tgg-minigames'], game.options or {})
    end)
    if not ok then
        print(('[shift_dialog] tgg-minigames %s feilet: %s'):format(game.name, tostring(res)))
        return false
    end
    if type(res) == 'table' then return res.success == true or res.result == true or res.won == true end
    return res == true
end

function workSpot(coords, entry)
    if working or carrying or not job or job.done then return end

    working = true
    TaskTurnPedToFaceCoord(cache.ped, coords.x, coords.y, coords.z, 700)
    Wait(700)

    lib.requestAnimDict(jobType.anim.dict)
    TaskPlayAnim(cache.ped, jobType.anim.dict, jobType.anim.clip, 8.0, 8.0, -1, 1, 0.0, false, false, false)

    local list = jobType.minigames
    local success = playMinigame(list[math.random(#list)])
    ClearPedTasks(cache.ped)

    if not success then
        working = false
        TriggerServerEvent('shift_dialog:failed')
        notify('Det gikk ikke. Prøv igjen.', 'error')
        return
    end

    local ok, res, alert = lib.callback.await('shift_dialog:work', false, coords)
    working = false

    if not ok then
        notify(res or 'Det gikk ikke. Prøv igjen.', 'error')
        return
    end

    job = res
    labelAreas()

    -- Sjelden: noen så deg og ringte politiet
    if alert and jobType.alert then
        pcall(function()
            exports['ps-dispatch']:CustomAlert({
                coords = coords,
                message = jobType.alert.message,
                dispatchCode = 'shift_dialog',
                code = '10-66',
                icon = 'fas fa-user-secret',
                priority = 2,
                sprite = 1,
                color = 1,
                scale = 1.0,
                length = 3,
            })
        end)
    end

    worked[propKey(coords)] = true
    if entry then
        if entry.zone then pcall(function() exports.ox_target:removeZone(entry.zone) end) entry.zone = nil end
        if entry.blip and DoesBlipExist(entry.blip) then RemoveBlip(entry.blip) entry.blip = nil end
    end

    refreshRoute()
    if job.done then
        notify(jobType.carryLabel .. '. Det var det siste. Kjør bilen tilbake.', 'success')
    else
        notify(('%s. %d igjen.'):format(jobType.carryLabel, job.total - job.loaded))
    end
    updateTracker()
end

-- Target og en blå sirkel på kartet for alle punktene i jobben som gjenstår
local spotZones = {}

function clearSpotZones()
    for _, z in ipairs(spotZones) do
        if z.zone then pcall(function() exports.ox_target:removeZone(z.zone) end) end
        if z.blip and DoesBlipExist(z.blip) then RemoveBlip(z.blip) end
    end
    spotZones = {}
end

function buildSpotZones()
    clearSpotZones()
    for _, spot in ipairs(remainingSpots()) do
        local c = spot.coords
        local entry = {}
        do
            entry.zone = exports.ox_target:addSphereZone({
                coords = c,
                radius = 0.75,
                options = {
                    {
                        name = 'shift_dialog:spot',
                        label = jobType.workLabel,
                        icon = 'fas fa-screwdriver-wrench',
                        distance = 2.0,
                        canInteract = function()
                            if not job or job.done or carrying or working then return false end
                            if IsPedInAnyVehicle(cache.ped, false) then return false end
                            return not worked[propKey(c)]
                        end,
                        onSelect = function() workSpot(c, entry) end,
                    }
                }
            })
            entry.blip = AddBlipForCoord(c.x, c.y, c.z)
            SetBlipSprite(entry.blip, 1)
            SetBlipColour(entry.blip, 0x00B4C8FF) -- Shift-blå (RGBA)
            SetBlipScale(entry.blip, 0.7)
            SetBlipAsShortRange(entry.blip, false)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentSubstringPlayerName(jobType.workLabel)
            EndTextCommandSetBlipName(entry.blip)
        end
        spotZones[#spotZones + 1] = entry
    end
end

-- Liten pil over punktene som gjenstår når man er i nærheten
CreateThread(function()
    while true do
        local sleep = 1000
        -- Ikke tegn noe mens et minispill er åpent, så det ikke stjeler ytelse
        if job and not job.done and jobType and not working then
            local me = GetEntityCoords(cache.ped)
            local col = { 0, 180, 200 }   -- Shift-blå
            for _, spot in ipairs(remainingSpots()) do
                local c = spot.coords
                do
                    local d = #(me - c)
                    if d < 60.0 then
                        sleep = 0
                        DrawMarker(2, c.x, c.y, c.z + 1.1, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3,
                            col[1], col[2], col[3], 200, true, true, 2, false, nil, nil, false)
                    elseif d < 150.0 and sleep > 250 then
                        sleep = 250
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

local function endJob()
    stopCarrying()
    clearBlip()
    clearSpotZones()
    worked = {}
    job, jobType = nil, nil
    updateTracker()
end

-- Har man en av eskene fra bagasjerommet i inventory-et, bærer man den i hendene
CreateThread(function()
    while true do
        local has = job and (exports.ox_inventory:Search('count', Config.BoxItem) or 0) > 0
        if has and not IsPedInAnyVehicle(cache.ped, false) and not working then
            if not carrying then startCarrying() updateTracker() end
        elseif carrying then
            stopCarrying()
            updateTracker()
        end
        Wait(500)
    end
end)

-- Bærer man, blokkeres løping, hopp, bil og våpen
CreateThread(function()
    while true do
        if carrying then
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 23, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            if not IsEntityPlayingAnim(cache.ped, CARRY_DICT, CARRY_CLIP, 3) then
                TaskPlayAnim(cache.ped, CARRY_DICT, CARRY_CLIP, 8.0, 8.0, -1, 49, 0.0, false, false, false)
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)

---------------------------------------------------------------------------
-- Handlinger fra samtalen
---------------------------------------------------------------------------

local function findSpawn(ch)
    local c = ch.coords
    local found, pos, heading = GetClosestVehicleNodeWithHeading(c.x, c.y, c.z, 1, 3.0, 0)
    if found then return vec4(pos.x, pos.y, pos.z, heading) end
end

local actions = {}

function actions.craft(data)
    local ok, res, recipes = lib.callback.await('shift_dialog:craft', false, activeChar, data.index)
    if not ok then return { error = res, recipes = recipes } end
    return { ok = true, result = res, recipes = recipes }
end

function actions.startJob(data)
    local ok, res = lib.callback.await('shift_dialog:startJob', false, activeChar, data.type, findSpawn(Config.Characters[activeChar]))
    if not ok then return { error = res } end

    job = res
    jobType = Config.JobTypes[job.type]
    labelAreas()
    refreshRoute()
    updateTracker()
    return { ok = true }
end

function actions.deliver()
    local ok, res = lib.callback.await('shift_dialog:deliver', false, activeChar)
    if not ok then return { error = res } end
    endJob()
    return { ok = true, delivered = res }
end

function actions.collect()
    local ok, given, full, pending, cooldown = lib.callback.await('shift_dialog:collect', false, activeChar)
    if not ok then return { error = given } end
    return { ok = true, given = given, full = full, pending = pending, cooldown = cooldown }
end

function actions.cancelJob()
    local ok = lib.callback.await('shift_dialog:cancelJob', false)
    if not ok then return { error = 'Du har ingen jobb å avbryte.' } end
    endJob()
    return { ok = true }
end

RegisterNUICallback('action', function(data, cb)
    local fn = actions[data and data.id]
    if not fn then cb({ error = 'Ukjent valg.' }) return end
    cb(fn(data) or { ok = true })
end)

RegisterNUICallback('close', function(_, cb)
    closeDialog()
    cb(1)
end)

---------------------------------------------------------------------------
-- Opprydding
---------------------------------------------------------------------------

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if dialogOpen then SetNuiFocus(false, false) end
    stopCamera()
    endJob()
    for id in pairs(peds) do despawnCharacter(id) end
end)

---------------------------------------------------------------------------
-- Merking av punkter (admin): /jobbpunkt kobber | fyrverkeri | elektronikk | fjern | vis | skjul
---------------------------------------------------------------------------

local allSpots = {}
local showSpots = false

RegisterNetEvent('shift_dialog:spots', function(data)
    allSpots = data or {}
end)

RegisterNetEvent('shift_dialog:markSpot', function(typeId)
    local cast = lib.raycast.fromCamera or lib.raycast.cam
    local hit, _, endCoords = cast(511, 4, 8.0)
    if not hit or not endCoords then
        lib.notify({ title = 'Jobbpunkt', description = 'Sikt rett på skapet/objektet (maks 8 m unna).', type = 'error' })
        return
    end
    showSpots = true
    TriggerServerEvent('shift_dialog:saveSpot', typeId, endCoords)
end)

RegisterNetEvent('shift_dialog:showSpots', function(state)
    showSpots = state
end)

CreateThread(function()
    while true do
        if not showSpots then
            Wait(1000)
        else
            Wait(0)
            local me = GetEntityCoords(cache.ped)
            for id, list in pairs(allSpots) do
                local t = Config.JobTypes[id]
                local col = t and t.markerColour or { 255, 255, 255 }
                local label = t and t.label or id
                for i, sp in ipairs(list) do
                    local c = vec3(sp.x, sp.y, sp.z)
                    if #(me - c) < 60.0 then
                        DrawMarker(28, c.x, c.y, c.z, 0, 0, 0, 0, 0, 0, 0.25, 0.25, 0.25, col[1], col[2], col[3], 170, false, false, 2, false, nil, nil, false)
                        local onScreen, sx, sy = GetScreenCoordFromWorldCoord(c.x, c.y, c.z + 0.35)
                        if onScreen then
                            SetTextScale(0.32, 0.32)
                            SetTextFont(4)
                            SetTextCentre(true)
                            SetTextOutline()
                            SetTextColour(col[1], col[2], col[3], 255)
                            BeginTextCommandDisplayText('STRING')
                            AddTextComponentSubstringPlayerName(('%s #%d'):format(label, i))
                            EndTextCommandDisplayText(sx, sy)
                        end
                    end
                end
            end
        end
    end
end)

