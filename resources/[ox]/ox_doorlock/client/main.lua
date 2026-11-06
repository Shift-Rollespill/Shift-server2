if not LoadResourceFile(cache.resource, 'web/build/index.html') then
    error(
    'Unable to load UI. Build ox_doorlock or download the latest release.\n	^3https://github.com/overextended/ox_doorlock/releases/latest/download/ox_doorlock.zip^0')
end

if not lib.checkDependency('ox_lib', '3.30.4', true) then return end

local function createDoor(door)
    local double = door.doors
    door.zone = GetLabelText(GetNameOfZone(door.coords.x, door.coords.y, door.coords.z))

    if double then
        for i = 1, 2 do
            AddDoorToSystem(double[i].hash, double[i].model, double[i].coords.x, double[i].coords.y, double[i].coords.z,
                false, false, false)
            DoorSystemSetDoorState(double[i].hash, 4, false, false)
            DoorSystemSetDoorState(double[i].hash, door.state, false, false)

            if door.doorRate or not door.auto then
                DoorSystemSetAutomaticRate(double[i].hash, door.doorRate or 10.0, false, false)
            end
        end
    else
        AddDoorToSystem(door.hash, door.model, door.coords.x, door.coords.y, door.coords.z, false, false, false)
        DoorSystemSetDoorState(door.hash, 4, false, false)
        DoorSystemSetDoorState(door.hash, door.state, false, false)

        if door.doorRate or not door.auto then
            DoorSystemSetAutomaticRate(door.hash, door.doorRate or 10.0, false, false)
        end
    end
end

local nearbyDoors = {}
-- Ytelse: når neste avstandsskanning kjører, så tegne-løkka kan sove til da.
local nextDoorScan = 0
local Entity = Entity

lib.callback('ox_doorlock:getDoors', false, function(data)
    doors = data

    for _, door in pairs(data) do
        createDoor(door)
    end

    while true do
        table.wipe(nearbyDoors)
        local coords = GetEntityCoords(cache.ped)

        for _, door in pairs(doors) do
            local double = door.doors
            door.distance = #(coords - door.coords)

            if double then
                if door.distance < 80 then
                    for i = 1, 2 do
                        if not double[i].entity and IsModelValid(double[i].model) then
                            local entity = GetClosestObjectOfType(double[i].coords.x, double[i].coords.y,
                                double[i].coords.z, 1.0, double[i].model, false, false, false)

                            if entity ~= 0 then
                                double[i].entity = entity
                                Entity(entity).state.doorId = door.id
                            end
                        end
                    end

                    if door.distance < 20 then
                        nearbyDoors[#nearbyDoors + 1] = door
                    end
                else
                    for i = 1, 2 do
                        double[i].entity = nil
                    end
                end
            elseif door.distance < 80 then
                if not door.entity and IsModelValid(door.model) then
                    local entity = GetClosestObjectOfType(door.coords.x, door.coords.y, door.coords.z, 1.0, door.model,
                        false, false, false)

                    if entity ~= 0 then
                        local min, max = GetModelDimensions(door.model)
                        local points = {
                            GetOffsetFromEntityInWorldCoords(entity, min.x, min.y, min.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, min.x, min.y, max.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, min.x, max.y, max.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, min.x, max.y, min.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, max.x, min.y, min.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, max.x, min.y, max.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, max.x, max.y, max.z).xy,
                            GetOffsetFromEntityInWorldCoords(entity, max.x, max.y, min.z).xy
                        }

                        local centroid = vec2(0, 0)

                        for i = 1, 8 do
                            centroid += points[i]
                        end

                        centroid = centroid / 8
                        door.coords = vec3(centroid.x, centroid.y, door.coords.z)
                        door.entity = entity
                        Entity(entity).state.doorId = door.id
                    end
                end

                if door.distance < 20 then
                    nearbyDoors[#nearbyDoors + 1] = door
                end
            elseif door.entity then
                door.entity = nil
            end
        end

        nextDoorScan = GetGameTimer() + 500
        Wait(500)
    end
end)

RegisterNetEvent('ox_doorlock:setState', function(id, state, source, data)
    if not doors then return end

    if data then
        doors[id] = data
        createDoor(data)

        if NuiHasLoaded then
            SendNuiMessage(json.encode({
                action = 'updateDoorData',
                data = data
            }))
        end
    end

    if Config.Notify and source == cache.serverId then
        if state == 0 then
            lib.notify({
                type = 'success',
                icon = 'unlock',
                description = locale('unlocked_door')
            })
        else
            lib.notify({
                type = 'success',
                icon = 'lock',
                description = locale('locked_door')
            })
        end
    end

    local door = data or doors[id]
    local double = door.doors
    door.state = state

    if double then
        DoorSystemSetDoorState(double[1].hash, door.state, false, false)
        DoorSystemSetDoorState(double[2].hash, door.state, false, false)

        if door.holdOpen then
            DoorSystemSetHoldOpen(double[1].hash, door.state == 0)
            DoorSystemSetHoldOpen(double[2].hash, door.state == 0)
        end
    else
        DoorSystemSetDoorState(door.hash, door.state, false, false)

        if door.holdOpen then DoorSystemSetHoldOpen(door.hash, door.state == 0) end
    end

    -- Ytelse: upstream ventet her hver frame (Wait(0)) til døra var lukket når den ble
    -- låst, for å spille låse-lyden. Her spilles bare opplåsings-lyd (state == 0 under),
    -- så ventingen hadde ingen effekt - men den kjørte hos alle spillere for hver dør som
    -- ble låst hvor som helst på kartet. Legges låse-lyden tilbake, må ventingen også det.

    if door.state == state and door.distance and door.distance < 20 and state == 0 then
        if Config.NativeAudio then
            RequestScriptAudioBank('dlc_oxdoorlock/oxdoorlock', false)
            local sound = door.unlockSound or 'door_bolt'
            local soundId = GetSoundId()

            PlaySoundFromCoord(soundId, sound, door.coords.x, door.coords.y, door.coords.z, 'DLC_OXDOORLOCK_SET', false,
                0, false)
            ReleaseSoundId(soundId)
            ReleaseNamedScriptAudioBank('dlc_oxdoorlock/oxdoorlock')
        else
            local volume = (0.01 * GetProfileSetting(300)) / (door.distance / 2)
            if volume > 1 then volume = 1 end
            local sound = door.unlockSound or 'door-bolt-4'

            SendNUIMessage({
                action = 'playSound',
                data = {
                    sound = sound,
                    volume = volume
                }
            })
        end
    end
end)

RegisterNetEvent('ox_doorlock:editDoorlock', function(id, data)
    if source == '' then return end

    local door = doors[id]
    local double = door.doors
    local doorState = data and data.state or 0

    if data then
        data.zone = door.zone or GetLabelText(GetNameOfZone(door.coords.x, door.coords.y, door.coords.z))

        -- hacky method to resolve a bug with "closest door" by forcing a distance recalculation
        if door.distance < 20 then door.distance = 80 end
    elseif ClosestDoor?.id == id then
        ClosestDoor = nil
    end

    if double then
        for i = 1, 2 do
            local doorHash = double[i].hash

            if data then
                if data.doorRate or door.doorRate or not data.auto then
                    DoorSystemSetAutomaticRate(doorHash, data.doorRate or door.doorRate and 0.0 or 10.0, false, false)
                end

                DoorSystemSetDoorState(doorHash, doorState, false, false)

                if data.holdOpen then DoorSystemSetHoldOpen(doorHash, doorState == 0) end
            else
                DoorSystemSetDoorState(doorHash, 4, false, false)
                DoorSystemSetDoorState(doorHash, 0, false, false)

                if double[i].entity then
                    Entity(double[i].entity).state.doorId = nil
                end
            end
        end
    else
        if data then
            if data.doorRate or door.doorRate or not data.auto then
                DoorSystemSetAutomaticRate(door.hash, data.doorRate or door.doorRate and 0.0 or 10.0, false, false)
            end

            DoorSystemSetDoorState(door.hash, doorState, false, false)

            if data.holdOpen then DoorSystemSetHoldOpen(door.hash, doorState == 0) end
        else
            DoorSystemSetDoorState(door.hash, 4, false, false)
            DoorSystemSetDoorState(door.hash, 0, false, false)

            if door.entity then
                Entity(door.entity).state.doorId = nil
            end
        end
    end

    doors[id] = data

    if NuiHasLoaded then
        SendNuiMessage(json.encode({
            action = 'updateDoorData',
            data = data or id
        }))
    end
end)

ClosestDoor = nil

lib.callback.register('ox_doorlock:inputPassCode', function()
    return ClosestDoor?.passcode and lib.inputDialog(locale('door_lock'), {
        {
            type = 'input',
            label = locale('passcode'),
            password = true,
            icon = 'lock'
        },
    })?[1]
end)

local lastTriggered = 0

local function useClosestDoor()
    if not ClosestDoor then return false end

    local gameTimer = GetGameTimer()

    if gameTimer - lastTriggered > 500 then
        lastTriggered = gameTimer
        TriggerServerEvent('ox_doorlock:setState', ClosestDoor.id, ClosestDoor.state == 1 and 0 or 1)
    end
end

-- "[E] LÅST / ULÅST" prompt (same look as ox_target) shown on every door
-- within Config.PromptDistance - no ring, no targeting. Press E within the
-- door's own maxDistance to use it. Reuses ox_target's prompt.html via DUI.
local PROMPT_TXD = 'ox_doorlock_prompt'
local PROMPT_DUI_W, PROMPT_DUI_H = 1024, 512
local PROMPT_DRAW_SCALE = 0.5
local PROMPT_ANCHOR_X, PROMPT_ANCHOR_Y = 42, 42

-- One DUI per state, so several doors can show different labels at once.
local promptDuis = {}
local promptLabels = {}
local promptTexturesReady
local nextPromptResend = 0

local function ensurePromptTextures()
    if promptTexturesReady then return true end
    if GetResourceState('ox_target') ~= 'started' then return false end

    if not promptDuis[0] then
        local url = 'https://cfx-nui-ox_target/web/v2/prompt.html?v=' .. GetGameTimer()
        promptDuis[0] = CreateDui(url, PROMPT_DUI_W, PROMPT_DUI_H)
        promptDuis[1] = CreateDui(url, PROMPT_DUI_W, PROMPT_DUI_H)
    end

    if not IsDuiAvailable(promptDuis[0]) or not IsDuiAvailable(promptDuis[1]) then return false end

    local txd = CreateRuntimeTxd(PROMPT_TXD)
    CreateRuntimeTextureFromDuiHandle(txd, 'state0', GetDuiHandle(promptDuis[0]))
    CreateRuntimeTextureFromDuiHandle(txd, 'state1', GetDuiHandle(promptDuis[1]))
    promptTexturesReady = true

    return true
end

-- The labels never change, but are resent now and then in case the DUI page
-- wasn't listening yet the first time.
local function refreshPromptLabels()
    local now = GetGameTimer()
    if now < nextPromptResend then return end
    nextPromptResend = now + 2000

    for state = 0, 1 do
        SendDuiMessage(promptDuis[state], json.encode({ rows = { { key = 'E', label = promptLabels[state] } } }))
    end
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    if promptDuis[0] then DestroyDui(promptDuis[0]) end
    if promptDuis[1] then DestroyDui(promptDuis[1]) end
end)

-- Centre of a door leaf (same height as its origin) in the leaf's own local
-- space, cached per model - so the prompt follows the door as it swings.
local modelCentres = {}

local function getLeafEntity(leaf)
    local entity = leaf.entity

    -- The door object can be recreated by the game; look it up again if the
    -- stored handle is gone.
    if not entity or not DoesEntityExist(entity) then
        entity = GetClosestObjectOfType(leaf.coords.x, leaf.coords.y, leaf.coords.z, 1.5, leaf.model, false, false, false)
        if entity == 0 then return end
        leaf.entity = entity
    end

    return entity
end

local function getLeafCentre(leaf)
    if not leaf.model or not IsModelValid(leaf.model) then return end

    local entity = getLeafEntity(leaf)
    if not entity then return end

    local centre = modelCentres[leaf.model]

    if not centre then
        local min, max = GetModelDimensions(leaf.model)
        centre = vec3((min.x + max.x) * 0.5, (min.y + max.y) * 0.5, 0.0)
        modelCentres[leaf.model] = centre
    end

    return GetOffsetFromEntityInWorldCoords(entity, centre.x, centre.y, centre.z)
end

-- Weak keys: door tables replaced by editDoorlock/setState are dropped by GC.
-- Kept outside the door tables so nothing extra is sent to the NUI/server.
local singleLeaves = setmetatable({}, { __mode = 'k' })

local function getPromptCoords(door)
    local double = door.doors

    if double then
        -- Follow the leaf that is open the most; both closed -> between them.
        local r1 = math.abs(DoorSystemGetOpenRatio(double[1].hash))
        local r2 = math.abs(DoorSystemGetOpenRatio(double[2].hash))
        local a = getLeafCentre(double[1])
        local b = getLeafCentre(double[2])

        if a and b then
            if math.max(r1, r2) < 0.05 then return (a + b) * 0.5 end
            return r1 >= r2 and a or b
        end

        return a or b or door.coords
    end

    -- Single doors: door.coords is the closed-door centre, door.hash/model/
    -- entity describe the leaf. The original coords are needed for lookup.
    -- Ytelse: én gjenbrukt leaf-tabell per dør i stedet for en ny hver frame, og
    -- et oppslått dør-objekt huskes, så GetClosestObjectOfType ikke kjøres hver
    -- frame når door.entity er utdatert. door.entity brukes fortsatt når den finnes.
    local leaf = singleLeaves[door]

    if not leaf then
        leaf = {}
        singleLeaves[door] = leaf
    end

    leaf.model, leaf.coords = door.model, door.coords

    if door.entity and DoesEntityExist(door.entity) then
        leaf.entity = door.entity
    end

    local c = getLeafCentre(leaf)
    return c or door.coords
end

local function drawPrompt(door, screenW, screenH)
    local k = PROMPT_DRAW_SCALE
    local coords = getPromptCoords(door)

    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    DrawSprite(PROMPT_TXD, door.state == 1 and 'state1' or 'state0',
        (PROMPT_DUI_W * 0.5 - PROMPT_ANCHOR_X) * k / screenW,
        (PROMPT_DUI_H * 0.5 - PROMPT_ANCHOR_Y) * k / screenH,
        PROMPT_DUI_W * k / screenW, PROMPT_DUI_H * k / screenH,
        0.0, 255, 255, 255, 255)
    ClearDrawOrigin()
end

CreateThread(function()
    local lockDoor = locale('lock_door')
    local unlockDoor = locale('unlock_door')
    promptLabels[0] = locale('prompt_unlocked')
    promptLabels[1] = locale('prompt_locked')
    local showUI
    local drawSprite = Config.DrawSprite
    local targetStyle = Config.TargetStyle
    local promptDistance = Config.PromptDistance or 3.0

    if drawSprite then
        local sprite1 = drawSprite[0]?[1]
        local sprite2 = drawSprite[1]?[1]

        if sprite1 then
            RequestStreamedTextureDict(sprite1, true)
        end

        if sprite2 then
            RequestStreamedTextureDict(sprite2, true)
        end
    end

    local SetDrawOrigin = SetDrawOrigin
    local ClearDrawOrigin = ClearDrawOrigin
    local DrawSprite = drawSprite and DrawSprite

    while true do
        local num = #nearbyDoors
        -- Ytelse: true når denne framen tegnet noe eller må lytte etter E. Ellers
        -- kan ingenting endre seg før neste avstandsskanning (avstandene oppdateres
        -- bare der), så løkka sover til da i stedet for å kjøre hver frame.
        local active = false

        if num > 0 then
            for i = 1, num do
                local door = nearbyDoors[i]

                if door.distance < door.maxDistance and door.distance < (ClosestDoor?.distance or 10) then
                    ClosestDoor = door
                end
            end

            local usePrompt = targetStyle and ensurePromptTextures()
            local ratio = drawSprite and not usePrompt and GetAspectRatio(true)
            local screenW, screenH

            if usePrompt then
                refreshPromptLabels()
                screenW, screenH = GetActiveScreenResolution()
            elseif targetStyle then
                -- DUI-teksturene lastes fortsatt: sjekk hver frame som før.
                active = true
            end

            for i = 1, num do
                local door = nearbyDoors[i]

                if not door.hideUi then
                    if usePrompt then
                        if door.distance < math.max(promptDistance, door.maxDistance) then
                            drawPrompt(door, screenW, screenH)
                            active = true
                        end
                    elseif drawSprite and door.distance < door.maxDistance then
                        active = true
                        local sprite = drawSprite[door.state]

                        if sprite then
                            SetDrawOrigin(door.coords.x, door.coords.y, door.coords.z)
                            DrawSprite(sprite[1], sprite[2], sprite[3], sprite[4], sprite[5], sprite[6] * ratio,
                                sprite[7], sprite[8], sprite[9], sprite[10], sprite[11])
                            ClearDrawOrigin()
                        end
                    end
                end
            end
        else
            ClosestDoor = nil
        end

        if ClosestDoor and ClosestDoor.distance < ClosestDoor.maxDistance then
            active = true

            if Config.DrawTextUI and not ClosestDoor.hideUi and ClosestDoor.state ~= showUI then
                lib.showTextUI(ClosestDoor.state == 0 and lockDoor or unlockDoor)
                showUI = ClosestDoor.state
            end

            if not PickingLock and IsDisabledControlJustReleased(0, 38) then
                useClosestDoor()
            end
        elseif showUI then
            lib.hideTextUI()
            showUI = nil
        end

        if active then
            Wait(0)
        elseif num > 0 then
            Wait(math.max(0, nextDoorScan - GetGameTimer()))
        else
            Wait(500)
        end
    end
end)

exports('useClosestDoor', useClosestDoor)
exports('getClosestDoor', function() return ClosestDoor end)
