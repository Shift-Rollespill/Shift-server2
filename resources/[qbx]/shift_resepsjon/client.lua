local activeCam
local currentPedConfig
local spawnedEntities = {}

local function notify(title, description, notifyType)
    lib.notify({
        title = title,
        description = description,
        type = notifyType or 'inform'
    })
end

local function ensureCallbackResult(result, fallbackMessage)
    if type(result) == 'table' then
        return result
    end

    return {
        ok = false,
        message = fallbackMessage or 'Serveren svarte ikke. Sjekk serverkonsollen for feil.'
    }
end

local function getPlayerData()
    return exports.qbx_core:GetPlayerData() or {}
end

local function loadModel(model)
    local hash = type(model) == 'number' and model or joaat(model)

    if not IsModelValid(hash) then
        return nil
    end

    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(0)
    end

    return hash
end

local function closeReception()
    lib.hideTextUI()

    if activeCam then
        RenderScriptCams(false, true, 350, true, true)
        DestroyCam(activeCam, false)
        activeCam = nil
    end
end

local function openPedCamera(ped, offset)
    closeReception()

    local coords = GetEntityCoords(ped)
    local camCoords = coords + (offset or vec3(0.0, -0.75, 0.65))
    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)

    SetCamCoord(cam, camCoords.x, camCoords.y, camCoords.z)
    PointCamAtCoord(cam, coords.x, coords.y, coords.z + 0.85)
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 350, true, true)

    activeCam = cam
end

local function playConfiguredAudio(key)
    if not Config.Audio.enabled then return end

    TriggerEvent('shift_resepsjon:client:playAudio', key, Config.Audio[key])
end

local function playPedGreeting(ped)
    if Config.Audio.enabled then
        playConfiguredAudio('intro')
        return
    end

    PlayPedAmbientSpeechNative(ped, 'GENERIC_HI', 'SPEECH_PARAMS_FORCE_NORMAL_CLEAR')
end

local function runReportScene()
    local scene = Config.Report.printerScene
    if not scene or not scene.enabled then return end

    local ped = PlayerPedId()
    local prop

    lib.requestAnimDict(scene.animDict)
    TaskPlayAnim(ped, scene.animDict, scene.animClip, 2.0, 2.0, scene.duration, 49, 0, false, false, false)

    if scene.prop then
        local model = loadModel(scene.prop)
        if model then
            prop = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
            AttachEntityToEntity(
                prop,
                ped,
                GetPedBoneIndex(ped, scene.propBone or 18905),
                scene.propOffset.x,
                scene.propOffset.y,
                scene.propOffset.z,
                scene.propRotation.x,
                scene.propRotation.y,
                scene.propRotation.z,
                true,
                true,
                false,
                true,
                1,
                true
            )
        end
    end

    playConfiguredAudio('report')
    Wait(scene.duration)
    ClearPedTasks(ped)

    if prop and DoesEntityExist(prop) then
        DeleteEntity(prop)
    end
end

local function callDispatch()
    local dispatch = Config.Dispatch
    if not dispatch.enabled then
        notify('Resepsjon', 'Tilkalling av betjent er skrudd av.', 'error')
        return
    end

    if GetResourceState(dispatch.resource) ~= 'started' then
        notify('Resepsjon', 'Dispatch-systemet er ikke startet.', 'error')
        return
    end

    local ok, err = pcall(function()
        exports[dispatch.resource][dispatch.export]()
    end)

    if not ok then
        notify('Resepsjon', ('Klarte ikke a varsle betjent: %s'):format(err), 'error')
        return
    end

    notify('Betjent tilkalt', 'En betjent er varslet og kommer sa snart som mulig.', 'success')
end

local function showMainMenu(data)
    currentPedConfig = data

    local state = ensureCallbackResult(lib.callback.await('shift_resepsjon:getReceptionState', false))
    local callDisabled = state.dispatchCooldown and state.dispatchCooldown > 0
    local callDescription

    if callDisabled then
        local minutes = math.floor(state.dispatchCooldown / 60)
        local seconds = state.dispatchCooldown % 60
        callDescription = ('Tilgjengelig igjen om %d min %02d sek.'):format(minutes, seconds)
    end

    lib.registerContext({
        id = ('shift_resepsjon:main:%s'):format(data.id),
        title = data.title or 'Politiets resepsjon',
        canClose = true,
        onExit = closeReception,
        options = {
            {
                title = 'Skriv anmeldelse',
                description = 'Send inn en anmeldelse til politiet.',
                icon = 'file-pen',
                onSelect = function()
                    playConfiguredAudio('report')
                    TriggerEvent('shift_resepsjon:client:createReport')
                end
            },
            {
                title = 'Intervju-tider',
                description = 'Se planlagte intervjuer.',
                icon = 'calendar-days',
                onSelect = function()
                    playConfiguredAudio('interviews')
                    TriggerEvent('shift_resepsjon:client:openInterviews')
                end
            },
            {
                title = 'Kjop lisenser',
                description = 'Bestill fysiske bevis for godkjente lisenser.',
                icon = 'id-card',
                onSelect = function()
                    playConfiguredAudio('licenses')
                    TriggerEvent('shift_resepsjon:client:openLicenses')
                end
            },
            {
                title = 'Tilkall betjent',
                description = callDescription,
                icon = 'bell',
                disabled = callDisabled,
                onSelect = function()
                    local response = ensureCallbackResult(lib.callback.await('shift_resepsjon:requestOfficer', false), 'Kunne ikke tilkalle betjent.')
                    if not response.ok then
                        notify('Resepsjon', response.message or 'Kunne ikke tilkalle betjent.', 'error')
                        showMainMenu(data)
                        return
                    end

                    callDispatch()
                    closeReception()
                end
            }
        }
    })

    lib.showContext(('shift_resepsjon:main:%s'):format(data.id))
end

RegisterNetEvent('shift_resepsjon:client:createReport', function()
    local player = getPlayerData()
    local charinfo = player.charinfo or {}
    local defaultName = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''):gsub('^%s*(.-)%s*$', '%1')

    local input = lib.inputDialog('Anmeldelse', {
        { type = 'input', label = 'Navn', required = true, default = defaultName ~= '' and defaultName or nil },
        { type = 'number', label = 'Telefonnummer', description = 'Skriv kun tall.', required = true },
        { type = 'textarea', label = 'Hendelsesforlop', required = true, min = Config.Report.minReasonLength, max = Config.Report.maxReasonLength },
        { type = 'input', label = 'Tidspunkt', description = 'F.eks. 14:30 eller i gar kveld.', required = true },
        { type = 'input', label = 'Hvor skjedde det?', required = true }
    })

    if not input then
        if currentPedConfig then showMainMenu(currentPedConfig) end
        return
    end

    runReportScene()

    local response = ensureCallbackResult(lib.callback.await('shift_resepsjon:submitReport', false, {
        name = input[1],
        phone = tostring(input[2]),
        reason = input[3],
        timeplace = input[4],
        location = input[5]
    }), 'Kunne ikke sende anmeldelsen. Sjekk serverkonsollen.')

    if response.ok then
        notify('Anmeldelse sendt', response.message or 'Politiet har mottatt anmeldelsen.', 'success')
        closeReception()
    else
        notify('Anmeldelse', response.message or 'Kunne ikke sende anmeldelsen.', 'error')
        if currentPedConfig then showMainMenu(currentPedConfig) end
    end
end)

RegisterNetEvent('shift_resepsjon:client:openLicenses', function()
    local response = ensureCallbackResult(lib.callback.await('shift_resepsjon:getLicenses', false), 'Kunne ikke hente lisenser.')
    local options = {}

    for _, product in ipairs(response.products or {}) do
        local price = product.price or 0
        local canBuy = product.canBuy
        local status = product.status

        options[#options + 1] = {
            title = product.label,
            description = ('%s\nPris: %s kr%s'):format(product.description, price, status and ('\n' .. status) or ''),
            icon = 'id-card',
            disabled = not canBuy,
            onSelect = function()
                local paymentOptions = {}

                for _, method in ipairs(Config.PaymentMethods) do
                    paymentOptions[#paymentOptions + 1] = {
                        label = method.label,
                        value = method.value
                    }
                end

                local input = lib.inputDialog(('Kjop %s'):format(product.label), {
                    { type = 'select', label = 'Betalingsmate', required = true, options = paymentOptions }
                })

                if not input then
                    TriggerEvent('shift_resepsjon:client:openLicenses')
                    return
                end

                local purchase = ensureCallbackResult(lib.callback.await('shift_resepsjon:buyLicense', false, product.item, input[1]), 'Kunne ikke kjop lisensen.')

                notify('Lisenser', purchase.message or 'Ferdig.', purchase.ok and 'success' or 'error')

                if purchase.ok then
                    closeReception()
                else
                    TriggerEvent('shift_resepsjon:client:openLicenses')
                end
            end
        }
    end

    options[#options + 1] = {
        title = 'Tilbake',
        icon = 'arrow-left',
        onSelect = function()
            if currentPedConfig then
                showMainMenu(currentPedConfig)
            else
                closeReception()
            end
        end
    }

    lib.registerContext({
        id = 'shift_resepsjon:licenses',
        title = 'Lisenser',
        canClose = true,
        onExit = closeReception,
        options = options
    })

    lib.showContext('shift_resepsjon:licenses')
end)

RegisterNetEvent('shift_resepsjon:client:openInterviews', function()
    local interviews = lib.callback.await('shift_resepsjon:getInterviews', false)
    local options = {}

    if not interviews or #interviews == 0 then
        options[#options + 1] = {
            title = 'Ingen planlagte intervjuer',
            icon = 'circle-xmark',
            readOnly = true
        }
    else
        for _, interview in ipairs(interviews) do
            options[#options + 1] = {
                title = ('%s kl %s'):format(interview.date, interview.time),
                description = interview.location,
                icon = 'calendar',
                readOnly = true
            }
        end
    end

    options[#options + 1] = {
        title = 'Tilbake',
        icon = 'arrow-left',
        onSelect = function()
            if currentPedConfig then
                showMainMenu(currentPedConfig)
            else
                closeReception()
            end
        end
    }

    lib.registerContext({
        id = 'shift_resepsjon:interviews',
        title = 'Intervju-tider',
        canClose = true,
        onExit = closeReception,
        options = options
    })

    lib.showContext('shift_resepsjon:interviews')
end)

-- ---------------------------------------------------------------------------
-- Resepsjonsterminalen er en app i FruitOS (shift_fruitos). Hvilke maskiner som
-- har den, står i maskinoppsettene i shift_fruitos/config.lua (politi).
-- Serveren sjekker politijobb på alle kallene under.
-- ---------------------------------------------------------------------------
local function registerFruitOSApp()
    if GetResourceState('shift_fruitos') ~= 'started' then return end
    local resource = GetCurrentResourceName()
    exports.shift_fruitos:RegisterApp({
        id = 'resepsjon',
        label = 'Resepsjon',
        icon = ('nui://%s/html/icon.svg'):format(resource),
        color = { '#4f9bff', '#1747d1' },
        url = ('nui://%s/html/terminal.html'):format(resource),
        width = 920,
        height = 540,
        login = {
            background = '#0e1c38', surface = '#132549', field = '#0b1730', line = '#24375f',
            accent = '#1f6fff', accentText = '#ffffff', text = '#e6ecf7', muted = '#8c9ab5'
        }
    })
end

AddEventHandler('shift_fruitos:ready', registerFruitOSApp)
CreateThread(function()
    Wait(1000)
    registerFruitOSApp()
end)

RegisterNUICallback('getTerminal', function(_, cb)
    cb({
        reports = lib.callback.await('shift_resepsjon:getReports', false) or {},
        interviews = lib.callback.await('shift_resepsjon:getInterviews', false) or {}
    })
end)

RegisterNUICallback('deleteReport', function(data, cb)
    cb(ensureCallbackResult(lib.callback.await('shift_resepsjon:deleteReport', false, data and data.id), 'Kunne ikke slette anmeldelsen.'))
end)

RegisterNUICallback('deleteInterview', function(data, cb)
    cb(ensureCallbackResult(lib.callback.await('shift_resepsjon:deleteInterview', false, data and data.id), 'Kunne ikke slette intervjuet.'))
end)

RegisterNUICallback('addInterview', function(data, cb)
    data = type(data) == 'table' and data or {}
    cb(ensureCallbackResult(lib.callback.await('shift_resepsjon:addInterview', false, {
        date = data.date,
        startTime = data.startTime,
        endTime = data.endTime,
        location = data.location
    }), 'Kunne ikke legge til intervjuet.'))
end)

CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(0)
    end

    for _, data in ipairs(Config.Peds) do
        local model = loadModel(data.model)
        if model then
            local ped = CreatePed(0, model, data.coords.x, data.coords.y, data.coords.z - 1.0, data.coords.w, false, true)

            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)

            spawnedEntities[#spawnedEntities + 1] = ped

            exports.ox_target:addLocalEntity(ped, {
                {
                    label = data.label,
                    icon = 'fa-solid fa-user-shield',
                    distance = data.targetDistance or 2.0,
                    markerDistance = data.targetDistance,
                    onSelect = function()
                        currentPedConfig = data
                        openPedCamera(ped, data.camOffset)
                        playPedGreeting(ped)
                        showMainMenu(data)
                    end
                }
            })

            SetModelAsNoLongerNeeded(model)
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    closeReception()

    for _, entity in ipairs(spawnedEntities) do
        if DoesEntityExist(entity) then
            DeleteEntity(entity)
        end
    end
end)
