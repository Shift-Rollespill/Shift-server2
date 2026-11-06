local starterPeds    = {}
local starterPedByIdx = {}
local washerPed
local washerTarget
local activeOffer
local stashZones     = {}
local contactBlip
local stashBlip
local stashCenterBlip
local machineEntities = {}
local machineStates   = {}

-- Dialog / camera state
local dialogOpen    = false
local dialogPed     = nil
local dialogNpcIdx  = nil
local dialogCam     = nil

local function phoneFeedback(message)
    if not message or message == '' then return end
    lib.notify({ description = message, type = 'info' })
end

local function isNpcMode()
    return (Config.Mode or 'npc') ~= 'machine'
end

local function isMachineMode()
    return (Config.Mode or 'npc') == 'machine'
end

-- ========== NPC Dialogue Camera ==========

local function createDialogCamera(ped)
    if not ped or not DoesEntityExist(ped) then return nil end

    local pedCoords = GetEntityCoords(ped)
    local fwd       = GetEntityForwardVector(ped)

    local camX = pedCoords.x + fwd.x * 1.1
    local camY = pedCoords.y + fwd.y * 1.1
    local camZ = pedCoords.z + 0.65

    local cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA',
        camX, camY, camZ,
        0.0, 0.0, GetEntityHeading(ped) + 180.0,
        55.0, false, 0)

    PointCamAtEntity(cam, ped, 0.0, 0.0, 0.6, true)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 700, true, false)

    return cam
end

local function destroyDialogCamera()
    RenderScriptCams(false, true, 500, true, false)
    Wait(550)
    if dialogCam then
        DestroyCam(dialogCam, false)
        dialogCam = nil
    end
end

local function playNpcTalkAnim(ped)
    if not ped or not DoesEntityExist(ped) then return end
    CreateThread(function()
        ClearPedTasks(ped)
        Wait(80)
        RequestAnimDict('mp_facial')
        local t = GetGameTimer() + 3000
        while not HasAnimDictLoaded('mp_facial') do
            Wait(10)
            if GetGameTimer() > t then break end
        end
        if HasAnimDictLoaded('mp_facial') then
            TaskPlayAnim(ped, 'mp_facial', 'mic_chatter_long', 8.0, -8.0, 3200, 49, 0, false, false, false)
        end
    end)
end

local function closeContactDialog()
    if not dialogOpen then return end
    dialogOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeDialog' })
    Wait(320)
    destroyDialogCamera()
    -- Resume NPC scenario
    if dialogPed and DoesEntityExist(dialogPed) and dialogNpcIdx then
        local npcData = Config.StarterNPCs[dialogNpcIdx]
        if npcData and npcData.scenario then
            TaskStartScenarioInPlace(dialogPed, npcData.scenario, 0, true)
        end
    end
    dialogPed    = nil
    dialogNpcIdx = nil
end

local function openContactDialog(idx, ped)
    if dialogOpen then return end
    dialogOpen   = true
    dialogPed    = ped
    dialogNpcIdx = idx

    local npcData = Config.StarterNPCs[idx]
    dialogCam = createDialogCamera(ped)

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openDialog',
        name   = npcData and npcData.name or 'Ukjent',
    })
end

RegisterNUICallback('selectWash', function(_, cb)
    if not dialogOpen then cb({}); return end

    local idx = dialogNpcIdx
    local ped = dialogPed

    playNpcTalkAnim(ped)

    local result = lib.callback.await('shift_moneywash:confirmContact', false, idx)

    if result and result.ok then
        SendNUIMessage({ action = 'showResponse', message = result.npcResponse })
        Wait(3200)
        closeContactDialog()
        lib.notify({ description = 'Sjekk telefonen.', type = 'info', duration = 5000 })
    else
        SendNUIMessage({ action = 'showResponse', message = result and result.message or 'Noe gikk galt.' })
        Wait(2200)
        closeContactDialog()
    end

    cb({})
end)

RegisterNUICallback('leave', function(_, cb)
    closeContactDialog()
    cb({})
end)

RegisterNUICallback('selectShare', function(_, cb)
    closeContactDialog()
    cb({})

    CreateThread(function()
        local players = lib.callback.await('shift_moneywash:getShareablePlayers', false)
        if not players or #players == 0 then
            lib.notify({ description = 'Ingen andre spillere online.', type = 'error', duration = 4000 })
            return
        end

        local options = {}
        for i = 1, #players do
            options[#options + 1] = {
                title = players[i].name,
                value = players[i].id,
            }
        end

        local selected = lib.inputDialog('Del pakke', {
            { type = 'select', label = 'Velg spiller', options = options, required = true },
        })

        if not selected or not selected[1] then return end

        TriggerServerEvent('shift_moneywash:setShareWith', selected[1])
    end)
end)

-- ========== End NPC Dialogue ==========

local function loadModel(model)
    if type(model) == 'string' then
        model = joaat(model)
    end

    if not IsModelInCdimage(model) then return false end
    RequestModel(model)

    local timeout = GetGameTimer() + 5000
    while not HasModelLoaded(model) do
        Wait(10)
        if GetGameTimer() > timeout then return false end
    end

    return true
end

local function createPed(data)
    local model = type(data.model) == 'string' and joaat(data.model) or data.model
    if not loadModel(model) then return nil end

    local coords = data.coords
    local ped = CreatePed(0, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)

    if data.scenario then
        TaskStartScenarioInPlace(ped, data.scenario, 0, true)
    end

    SetModelAsNoLongerNeeded(model)
    return ped
end

local function removeWasher()
    if washerTarget and washerPed then
        exports.ox_target:removeLocalEntity(washerPed, washerTarget)
    end

    if washerPed and DoesEntityExist(washerPed) then
        DeleteEntity(washerPed)
    end

    washerTarget = nil
    washerPed = nil
    activeOffer = nil
end

local function removeOwnerBlip()
    if contactBlip and DoesBlipExist(contactBlip) then
        RemoveBlip(contactBlip)
    end

    if stashBlip and DoesBlipExist(stashBlip) then
        RemoveBlip(stashBlip)
    end

    if stashCenterBlip and DoesBlipExist(stashCenterBlip) then
        RemoveBlip(stashCenterBlip)
    end

    contactBlip = nil
    stashBlip = nil
    stashCenterBlip = nil
end

local function addContactBlip(coords, radius, color)
    if contactBlip and DoesBlipExist(contactBlip) then
        RemoveBlip(contactBlip)
    end

    contactBlip = AddBlipForRadius(coords.x, coords.y, coords.z, radius + 0.0)
    SetBlipColour(contactBlip, color or 5)
    SetBlipAlpha(contactBlip, 115)
end

local function addStashBlip(coords, radius, label, color)
    if stashBlip and DoesBlipExist(stashBlip) then
        RemoveBlip(stashBlip)
    end

    if stashCenterBlip and DoesBlipExist(stashCenterBlip) then
        RemoveBlip(stashCenterBlip)
    end

    stashBlip = AddBlipForRadius(coords.x, coords.y, coords.z, radius + 0.0)
    SetBlipColour(stashBlip, color or 46)
    SetBlipAlpha(stashBlip, 115)

    stashCenterBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(stashCenterBlip, 501)
    SetBlipColour(stashCenterBlip, color or 46)
    SetBlipScale(stashCenterBlip, 0.68)
    SetBlipAsShortRange(stashCenterBlip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(label or 'Mulig stash')
    EndTextCommandSetBlipName(stashCenterBlip)
end

local function fleeWasher()
    if not washerPed or not DoesEntityExist(washerPed) then return end

    if washerTarget then
        exports.ox_target:removeLocalEntity(washerPed, washerTarget)
    end

    removeOwnerBlip()

    ClearPedTasks(washerPed)
    FreezeEntityPosition(washerPed, false)
    SetBlockingOfNonTemporaryEvents(washerPed, false)
    SetEntityInvincible(washerPed, false)
    SetPedKeepTask(washerPed, true)

    local escapePoint = activeOffer and activeOffer.escapePoint
    if escapePoint then
        TaskGoToCoordAnyMeans(washerPed, escapePoint.x, escapePoint.y, escapePoint.z, 1.6, 0, false, 786603, 0)
    else
        TaskSmartFleePed(washerPed, PlayerPedId(), 250.0, -1, false, false)
    end

    CreateThread(function()
        Wait(12000)
        if washerPed and DoesEntityExist(washerPed) then
            DeleteEntity(washerPed)
        end

        washerPed = nil
        washerTarget = nil
        activeOffer = nil
    end)
end

local function spawnStarters(burnedList)
    local burnedSet = {}
    for i = 1, #(burnedList or {}) do
        burnedSet[burnedList[i]] = true
    end

    for _, ped in pairs(starterPedByIdx) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    starterPeds    = {}
    starterPedByIdx = {}

    for i = 1, #Config.StarterNPCs do
        local npcData = Config.StarterNPCs[i]
        local npcNum  = tostring(npcData.number or ''):gsub('%D', '')

        if not burnedSet[npcNum] then
            local idx = i
            local ped = createPed(npcData)
            if ped then
                starterPeds[#starterPeds + 1] = ped
                starterPedByIdx[idx] = ped
                exports.ox_target:addLocalEntity(ped, {
                    {
                        name     = 'shift_moneywash:starter:' .. idx,
                        icon     = 'fa-solid fa-user-secret',
                        label    = 'Spør etter kontakt',
                        distance = 2.0,
                        onSelect = function()
                            openContactDialog(idx, ped)
                        end,
                    },
                })
            end
        end
    end
end

local function openWasherMenu()
    local offer = lib.callback.await('shift_moneywash:getWasherOffer', false)
    if not offer or not offer.ok then
        phoneFeedback(offer and offer.message or 'Kontakten er ikke tilgjengelig.')
        return
    end

    removeOwnerBlip()

    local options = {
        {
            title = 'Vask alle markerte sedler',
            description = ('Tax: %s%% | Ventetid: ca. %s min | Maks: %s'):format(offer.tax, offer.waitMinutes, offer.maxAmount),
            icon = 'money-bill-transfer',
            onSelect = function()
                local result = lib.callback.await('shift_moneywash:startWash', false, {
                    token = offer.token,
                    mode = 'all',
                })

                phoneFeedback(result and result.message or 'Kunne ikke starte vask.')

                if result and result.ok then
                    fleeWasher()
                end
            end,
        },
        {
            title = 'Vask spesifikt beløp',
            description = 'Velg hvor mange markerte sedler du vil levere.',
            icon = 'keyboard',
            onSelect = function()
                local input = lib.inputDialog('Velg beløp', {
                    {
                        type = 'number',
                        label = 'Beløp',
                        description = ('Maks %s'):format(offer.maxAmount),
                        min = 1,
                        max = offer.maxAmount,
                        required = true,
                    },
                })

                if not input then return end

                local result = lib.callback.await('shift_moneywash:startWash', false, {
                    token = offer.token,
                    mode = 'amount',
                    amount = input[1],
                })

                phoneFeedback(result and result.message or 'Kunne ikke starte vask.')

                if result and result.ok then
                    fleeWasher()
                end
            end,
        },
    }

    lib.registerContext({
        id = 'shift_moneywash_menu',
        title = offer.label,
        options = {
            {
                title = 'Status',
                description = ('Tax %s%% | Risiko %s%% | Heat %s | Rep %s'):format(offer.tax, offer.risk, offer.heat, offer.reputation),
                icon = 'circle-info',
                readOnly = true,
            },
            table.unpack(options),
        },
    })

    lib.showContext('shift_moneywash_menu')
end

RegisterNetEvent('shift_moneywash:client:setContact', function(data)
    removeWasher()
    activeOffer = data

    washerPed = createPed({
        coords = data.coords,
        model = data.model,
        scenario = 'WORLD_HUMAN_SMOKING',
    })

    if not washerPed then
        phoneFeedback('Kunne ikke opprette kontakt.')
        return
    end

    washerTarget = 'shift_moneywash:washer'
    exports.ox_target:addLocalEntity(washerPed, {
        {
            name = washerTarget,
            icon = 'fa-solid fa-handshake',
            label = 'Snakk om vask',
            distance = 2.0,
            onSelect = openWasherMenu,
        },
    })

    addContactBlip(data.coords, data.radius, 5)

    phoneFeedback('Kontakten er i området. Finn personen og snakk lavt.')
end)

RegisterNetEvent('shift_moneywash:client:removeContact', function()
    removeWasher()
    removeOwnerBlip()
end)

RegisterNetEvent('shift_moneywash:client:rebuildStarters', function(burnedList)
    spawnStarters(burnedList or {})
end)

RegisterNetEvent('shift_moneywash:client:stashArea', function(data)
    addStashBlip(data.coords, data.radius, 'Mulig stash', 46)
end)

RegisterNetEvent('shift_moneywash:client:removeStashBlip', function()
    removeOwnerBlip()
end)

local function deleteStashZone(idx)
    if not stashZones[idx] then return end
    exports.ox_target:removeZone(stashZones[idx])
    stashZones[idx] = nil
end

local function createStashZone(idx)
    if stashZones[idx] then return end
    local coords = Config.StashLocations[idx]
    if not coords then return end

    local zoneId = exports.ox_target:addSphereZone({
        coords = vec3(coords.x, coords.y, coords.z),
        radius = Config.Stash.interactionDistance,
        options = {
            {
                name = 'mw_stash_open_' .. idx,
                icon = 'fa-solid fa-box-open',
                label = 'Sjekk stash',
                onSelect = function()
                    lib.callback.await('shift_moneywash:openStash', false, idx)
                end,
            },
        },
    })
    stashZones[idx] = zoneId
end

RegisterNetEvent('shift_moneywash:client:syncStashes', function(stashes)
    local keepIdx = {}

    for i = 1, #(stashes or {}) do
        local idx = stashes[i].locationIdx
        if idx then
            keepIdx[idx] = true
            createStashZone(idx)
        end
    end

    for idx in pairs(stashZones) do
        if not keepIdx[idx] then
            deleteStashZone(idx)
        end
    end
end)

CreateThread(function()
    Wait(1500)

    if isNpcMode() then
        local burned = lib.callback.await('shift_moneywash:getBurnedNpcs', false)
        spawnStarters(burned or {})

        local stashes = lib.callback.await('shift_moneywash:getReadyStashes', false)
        if stashes then
            TriggerEvent('shift_moneywash:client:syncStashes', stashes)
        end
    end

    if (isNpcMode() and Config.PortableWasher.enabled) or isMachineMode() then
        local machines = lib.callback.await('shift_moneywash:getMachines', false)
        if machines then
            TriggerEvent('shift_moneywash:client:syncMachines', machines)
        end
    end
end)

RegisterNetEvent('shift_moneywash:client:traceResult', function(data)
    local coords = data.coords
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 351)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.0)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Siste kjente posisjon')
    EndTextCommandSetBlipName(blip)

    SetTimeout(300000, function()
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end)
end)

-- ========== Portable Washer ==========

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) do
        Wait(10)
        if GetGameTimer() > timeout then return false end
    end
    return true
end

local function playPlaceAnimation()
    local ped = PlayerPedId()
    if not loadAnimDict('pickup_object') then return end
    TaskPlayAnim(ped, 'pickup_object', 'putdown_low', 8.0, -8.0, 1400, 0, 0, false, false, false)
    Wait(1300)
    ClearPedTasks(ped)
    RemoveAnimDict('pickup_object')
end

local function playPickupAnimation()
    local ped = PlayerPedId()
    if not loadAnimDict('pickup_object') then return end
    TaskPlayAnim(ped, 'pickup_object', 'pickup_low', 8.0, -8.0, 1400, 0, 0, false, false, false)
    Wait(1300)
    ClearPedTasks(ped)
    RemoveAnimDict('pickup_object')
end


local function removeMachineEntity(id)
    local entity = machineEntities[id]
    if type(entity) == 'table' then
        exports.ox_target:removeZone(entity.zone)
    elseif entity and DoesEntityExist(entity) then
        exports.ox_target:removeLocalEntity(entity, {
            'mw_wash_' .. id,
            'mw_pickup_' .. id,
            'mw_status_' .. id,
            'mw_collect_' .. id,
        })
        DeleteEntity(entity)
    end
    machineEntities[id] = nil
end

local function createMachineEntity(machine)
    local isFixed = machine.isFixed
    if isFixed then
        if not isMachineMode() then return end
    else
        if not (isNpcMode() and Config.PortableWasher.enabled) then return end
    end

    removeMachineEntity(machine.id)

    local id = machine.id
    local cfg = isFixed and Config.FixedWashers or Config.PortableWasher
    local c = machine.coords
    -- Maskinen står allerede i MLO-et: bare en target-sone, ingen prop.
    local zoneOnly = isFixed and not cfg.propModel
    local entity

    if not zoneOnly then
        local model = type(cfg.propModel) == 'string' and joaat(cfg.propModel) or cfg.propModel
        if not loadModel(model) then return end

        entity = CreateObject(model, c.x, c.y, c.z - 1.0, false, true, false)
        SetEntityHeading(entity, c.w or 0.0)
        FreezeEntityPosition(entity, true)
        SetModelAsNoLongerNeeded(model)

        machineEntities[id] = entity
    end

    local options = {
        {
            name = 'mw_wash_' .. id,
            icon = 'fa-solid fa-rotate',
            label = 'Vask penger',
            distance = cfg.interactionDistance,
            canInteract = function()
                local s = machineStates[id]
                return s ~= nil and s.state == 'idle'
            end,
            onSelect = function()
                local info = lib.callback.await('shift_moneywash:getPortableWashInfo', false, id)
                if not info or not info.ok then
                    lib.notify({ description = info and info.message or 'Maskinen er ikke tilgjengelig.', type = 'error' })
                    return
                end

                if info.dirty <= 0 then
                    lib.notify({ description = 'Du har ingen markerte sedler.', type = 'error' })
                    return
                end

                local input = lib.inputDialog('Vaskemaskin', {
                    {
                        type        = 'number',
                        label       = 'Markerte sedler',
                        description = ('Maks %s | Du har %s | Obs: maskinen kan spise noen lapper'):format(
                            info.maxAmount, info.dirty
                        ),
                        min         = 1,
                        max         = math.min(info.dirty, info.maxAmount),
                        required    = true,
                    },
                })

                if not input or not input[1] then return end
                local amount = math.floor(tonumber(input[1]) or 0)
                if amount <= 0 then return end

                local result = lib.callback.await('shift_moneywash:startPortableWash', false, {
                    machineId = id,
                    amount    = amount,
                })
                lib.notify({
                    description = result and result.message or 'Feil.',
                    type        = (result and result.ok) and 'success' or 'error',
                })
            end,
        },
        {
            name = 'mw_status_' .. id,
            icon = 'fa-solid fa-clock',
            label = 'Sjekk timer',
            distance = cfg.interactionDistance,
            canInteract = function()
                local s = machineStates[id]
                return s ~= nil and s.state == 'washing'
            end,
            onSelect = function()
                local result = lib.callback.await('shift_moneywash:getMachineStatus', false, id)
                if not result then
                    lib.notify({ description = 'Finner ikke maskinen.', type = 'error' })
                    return
                end

                local mins = math.ceil(result.remainingSeconds / 60)
                if result.state == 'washing' then
                    lib.notify({ description = ('Vasker... ca. %s min gjenstår.'):format(mins), type = 'info' })
                elseif result.state == 'done' then
                    lib.notify({ description = ('Ferdig! %s rene penger klare.'):format(result.amountClean), type = 'success' })
                else
                    lib.notify({ description = 'Maskinen er ledig.', type = 'info' })
                end
            end,
        },
        {
            name = 'mw_collect_' .. id,
            icon = 'fa-solid fa-money-bill-wave',
            label = 'Hent pengene',
            distance = cfg.interactionDistance,
            canInteract = function()
                local s = machineStates[id]
                return s ~= nil and s.state == 'done'
            end,
            onSelect = function()
                local result = lib.callback.await('shift_moneywash:claimPortableWash', false, id)
                lib.notify({
                    description = result and result.message or 'Feil.',
                    type = (result and result.ok) and 'success' or 'error',
                })
            end,
        },
    }

    if not isFixed then
        options[#options + 1] = {
            name = 'mw_pickup_' .. id,
            icon = 'fa-solid fa-hand',
            label = 'Plukk opp',
            distance = cfg.interactionDistance,
            canInteract = function()
                local s = machineStates[id]
                return s ~= nil and s.state ~= 'washing'
            end,
            onSelect = function()
                playPickupAnimation()
                TriggerServerEvent('shift_moneywash:server:pickupMachine', id)
            end,
        }
    end

    if zoneOnly then
        machineEntities[id] = {
            zone = exports.ox_target:addSphereZone({
                coords = vec3(c.x, c.y, c.z - 0.2),
                radius = cfg.zoneRadius or 0.8,
                options = options,
            }),
        }
        return
    end

    exports.ox_target:addLocalEntity(entity, options)
end

RegisterNetEvent('shift_moneywash:client:usePortableWasher', function()
    if not (isNpcMode() and Config.PortableWasher.enabled) then return end
    local ped = PlayerPedId()
    playPlaceAnimation()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local forward = GetEntityForwardVector(ped)
    TriggerServerEvent('shift_moneywash:server:placeMachine', {
        x = coords.x + forward.x * 0.8,
        y = coords.y + forward.y * 0.8,
        z = coords.z,
        w = heading,
    })
end)

RegisterNetEvent('shift_moneywash:client:syncMachines', function(machines)
    if not ((isNpcMode() and Config.PortableWasher.enabled) or isMachineMode()) then return end

    local keepIds = {}
    for i = 1, #machines do keepIds[machines[i].id] = true end

    for id in pairs(machineEntities) do
        if not keepIds[id] then
            removeMachineEntity(id)
            machineStates[id] = nil
        end
    end

    for i = 1, #machines do
        local m = machines[i]
        machineStates[m.id] = m
        if not machineEntities[m.id] then
            createMachineEntity(m)
        end
    end
end)

-- ========== End Portable Washer ==========

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    removeWasher()
    removeOwnerBlip()

    for i = 1, #starterPeds do
        if DoesEntityExist(starterPeds[i]) then DeleteEntity(starterPeds[i]) end
    end

    for idx in pairs(stashZones) do
        deleteStashZone(idx)
    end

    for id in pairs(machineEntities) do
        removeMachineEntity(id)
    end
end)
