local config = require 'config.client'
local VEHICLES = exports.qbx_core:GetVehiclesByName()
local currentVehicles = {}
local currentCategories = {}
local emailSent = false
local isBusy = false
local isLoggedIn = LocalPlayer.state.isLoggedIn
local scrapyardPed
local initialized = false

local function setLocationsBlip()
    if not config.useBlips then return end
    for _, value in pairs(config.locations) do
        local blip = AddBlipForCoord(value.coords.x, value.coords.y, value.coords.z)
        SetBlipSprite(blip, value.blipIcon)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        SetBlipColour(blip, 9)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(value.blipName)
        EndTextCommandSetBlipName(blip)
    end
end

local function removeScrapyardPed()
    if scrapyardPed and DoesEntityExist(scrapyardPed) then
        DeleteEntity(scrapyardPed)
    end

    scrapyardPed = nil
end

local function scrapVehicleAnim(time)
    time /= 1000
    lib.playAnim(cache.ped, 'mp_car_bomb', 'car_bomb_mechanic', 3.0, 3.0, -1, 16, 0, false, false, false)
    local openingDoor = true
    CreateThread(function()
        while openingDoor do
            lib.playAnim(cache.ped, 'mp_car_bomb', 'car_bomb_mechanic', 3.0, 3.0, -1, 16, 0, false, false, false)
            Wait(2000)
            time -= 2
            if time <= 0 or not isBusy then
                openingDoor = false
                StopAnimTask(cache.ped, 'mp_car_bomb', 'car_bomb_mechanic', 1.0)
            end
        end
    end)
end

local function getVehicleKey(vehicleModel)
    local vehicleData = exports.qbx_core:GetVehiclesByHash(vehicleModel)
    return vehicleData and vehicleData.category or nil
end

local function rebuildCurrentCategories()
    currentCategories = {}

    if not currentVehicles or table.type(currentVehicles) == 'empty' then
        return
    end

    for _, vehicleName in pairs(currentVehicles) do
        local vehicleInfo = VEHICLES[vehicleName]
        if vehicleInfo and vehicleInfo.category then
            currentCategories[vehicleInfo.category] = true
        end
    end
end

local function getCategoryLabel(category)
    local ok, label = pcall(locale, ('categories.%s'):format(category))
    return ok and label or category
end

local function isVehicleValid(vehicleModel)
    local vehicleData = exports.qbx_core:GetVehiclesByHash(vehicleModel)
    return vehicleData and vehicleData.category and currentCategories[vehicleData.category] or false
end

local function scrapVehicle()
    local vehicle = cache.vehicle
    if not vehicle or isBusy then return end

    if cache.seat ~= -1 then
        return exports.qbx_core:Notify(locale('error.not_driver'), 'error')
    end

    if not isVehicleValid(GetEntityModel(vehicle)) then
        return exports.qbx_core:Notify(locale('error.cannot_scrap'), 'error')
    end

    local vehiclePlate = qbx.getVehiclePlate(vehicle)

    local isOwned = lib.callback.await('qbx_scrapyard:server:checkVehicleOwner', false, vehiclePlate)
    if isOwned then
        return exports.qbx_core:Notify(locale('error.scrap_owned'), 'error')
    end

    isBusy = true
    local scrapTime = math.random(28000, 37000)
    scrapVehicleAnim(scrapTime)
    if lib.progressBar({
        duration = scrapTime,
        label = locale('text.scrap_vehicle'),
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            mouse = false,
            combat = true
        }
    }) then
        local category = getVehicleKey(GetEntityModel(vehicle))
        if category then
            TriggerServerEvent('qbx_scrapyard:server:scrapVehicle', category, NetworkGetNetworkIdFromEntity(vehicle))
        end
    end
    isBusy = false
end

local function createListEmail()
    if cache.vehicle then return end
    if not currentVehicles or table.type(currentVehicles) == 'empty' then
        exports.qbx_core:Notify(locale('error.no_list_available'), 'error')
        return
    end

    if GetResourceState('lb-phone') ~= 'started' then
        exports.qbx_core:Notify(locale('error.phone_unavailable'), 'error')
        return
    end

    emailSent = true
    local categoryList = ''
    local addedCategories = {}

    for _, vehicleName in pairs(currentVehicles) do
        local vehicleInfo = VEHICLES[vehicleName]
        local category = vehicleInfo and vehicleInfo.category

        if category and not addedCategories[category] then
            addedCategories[category] = true
            categoryList = categoryList .. ('- %s<br />'):format(getCategoryLabel(category))
        end
    end

    exports.qbx_core:Notify(locale('text.email_sent'), 'success')
    SetTimeout(math.random(15000, 20000), function()
        emailSent = false
        TriggerServerEvent('qbx_scrapyard:server:sendVehicleListMail', locale('email.message') .. categoryList)
    end)
end

local function deliverZones()
    local function onEnter()
        if cache.vehicle and not isBusy then
            lib.showTextUI(locale('text.disassemble_vehicle'))
        end
    end

    local function onExit()
        lib.hideTextUI()
    end

    local function inside()
        if IsControlJustPressed(0, 38) and not isBusy then
            lib.hideTextUI()
            scrapVehicle()
            return
        end
    end

    lib.zones.box({
        coords = config.locations.deliver.coords,
        size = vec3(4, 4, 4),
        rotation = 77.63,
        debug = config.debugPoly,
        inside = inside,
        onEnter = onEnter,
        onExit = onExit
    })
end

local function listZone()
    if config.useTarget then
        local model = config.locations.main.pedModel
        local coords = config.locations.main.coords
        lib.requestModel(model, 5000)

        removeScrapyardPed()

        scrapyardPed = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
        SetModelAsNoLongerNeeded(model)
        SetEntityAsMissionEntity(scrapyardPed, true, true)
        FreezeEntityPosition(scrapyardPed, true)
        SetEntityInvincible(scrapyardPed, true)
        SetBlockingOfNonTemporaryEvents(scrapyardPed, true)
        TaskStartScenarioInPlace(scrapyardPed, config.locations.main.pedScenario or 'WORLD_HUMAN_CLIPBOARD', 0, true)

        exports.ox_target:addLocalEntity(scrapyardPed, {
            {
                name = 'scrapyard_list',
                label = config.locations.main.pedLabel or locale('text.email_list_target'),
                icon = config.locations.main.pedIcon or 'fas fa-list-ul',
                distance = 2.0,
                onSelect = createListEmail,
                canInteract = function()
                    return not cache.vehicle and not emailSent
                end,
            }
        })
    else
        local function onEnter()
            if not cache.vehicle and not isBusy then
                lib.showTextUI(locale('text.email_list'))
            end
        end

        local function onExit()
            lib.hideTextUI()
        end

        local function inside()
            if IsControlJustPressed(0, 38) and not emailSent then
                lib.hideTextUI()
                createListEmail()
                return
            end
        end

        lib.zones.box({
            coords = config.locations.main.coords,
            size = vec3(2, 2, 2),
            rotation = 65,
            debug = config.debugPoly,
            inside = inside,
            onEnter = onEnter,
            onExit = onExit
        })
    end
end

local function init()
    if initialized then return end

    initialized = true
    setLocationsBlip()
    deliverZones()
    listZone()
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    isLoggedIn = true
    init()
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    isLoggedIn = false
    initialized = false
    removeScrapyardPed()
end)

RegisterNetEvent('qbx_scrapyard:client:setNewVehicles', function(vehicleList)
    currentVehicles = vehicleList
    rebuildCurrentCategories()
end)

CreateThread(function()
    if not isLoggedIn then return end
    init()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    removeScrapyardPed()
end)
