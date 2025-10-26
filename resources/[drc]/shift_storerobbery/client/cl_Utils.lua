local function AutoDetectFramework()
    if GetResourceState("es_extended") == "started" then
        return "ESX"
    elseif GetResourceState("qbx_core") == "started" then
        return "qbox"
    elseif GetResourceState("qb-core") == "started" then
        return "qbcore"
    elseif GetResourceState("ox_core") == "started" then
        return "ox"
    else
        return "standalone"
    end
end

local function AutoDetectInventory()
    if GetResourceState("ox_inventory") == "started" then
        return "ox"
    elseif GetResourceState("qb-inventory") == "started" or GetResourceState("lj-inventory") == "started" or GetResourceState("aj-inventory") == "started" then
        return "qb"
    elseif GetResourceState("qs-inventory") == "started" then
        return "quasar"
    elseif GetResourceState("inventory") == "started" then
        return "chezza"
    end
end

local function AutoDetectTarget()
    if GetResourceState("qtarget") == "started" then
        return "qtarget"
    elseif GetResourceState("qb-target") == "started" then
        return "qb-target"
    elseif GetResourceState("ox_target") == "started" then
        return "ox_target"
    end
end

if Config.Inventory == "auto-detect" then
    Config.Inventory = AutoDetectInventory()
end

if Config.Framework == "auto-detect" then
    Config.Framework = AutoDetectFramework()
end

if Config.Target == "auto-detect" then
    Config.Target = AutoDetectTarget()
end

if Config.Framework == "ESX" then
    if Config.NewESX then
        ESX = exports["es_extended"]:getSharedObject()
    else
        CreateThread(function()
            while ESX == nil do
                TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
                Wait(100)
            end
        end)
    end
elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
    QBCore = exports["qb-core"]:GetCoreObject()
elseif Config.Framework == "ox" then
    -- nothing to do here
elseif Config.Framework == "standalone" then
    -- ADD YOU FRAMEWORK
end

-- Your notification type settings
-- •» You can edit a type of notifications, with chaning type or triggering your own.
Notify = function(type, title, text)
    if Config.NotificationType == "ESX" then
        ESX.ShowNotification(text)
    elseif Config.NotificationType == "ox_lib" then
        if type == "info" then
            lib.notify({
                title = title,
                description = text,
                type = "inform"
            })
        elseif type == "error" then
            lib.notify({
                title = title,
                description = text,
                type = "error"
            })
        elseif type == "success" then
            lib.notify({
                title = title,
                description = text,
                type = "success"
            })
        end
    elseif Config.NotificationType == "qbcore" or Config.NotificationType == "qbox"  then
        if type == "success" then
            QBCore.Functions.Notify(text, "success")
        elseif type == "info" then
            QBCore.Functions.Notify(text, "primary")
        elseif type == "error" then
            QBCore.Functions.Notify(text, "error")
        end
    elseif Config.NotificationType == "mythic_notify" then
        local mythicType = "inform"
        if type == "error" then mythicType = "error"
        elseif type == "success" then mythicType = "success" end

        exports['mythic_notify']:DoCustomHudText(mythicType, text, 5000)
    elseif Config.NotificationType == "t_notify" then
        if type == "success" then
            exports['t-notify']:Alert({style = 'success', message = text})
        elseif type == "info" then
            exports['t-notify']:Alert({style = 'info', message = text})
        elseif type == "error" then
            exports['t-notify']:Alert({style = 'error', message = text})
        end

    elseif Config.NotificationType == "pNotify" then
        local pType = "info"
        if type == "error" then pType = "error"
        elseif type == "success" then pType = "success" end

        TriggerEvent("pNotify:SendNotification", {
            text = text,
            type = pType,
            queue = "lmao",
            timeout = 3000,
            layout = "centerRight"
        })

    elseif Config.NotificationType == "okokNotify" then
        if type == "success" then
            exports['okokNotify']:Alert(title, text, 3000, 'success')
        elseif type == "info" then
            exports['okokNotify']:Alert(title, text, 3000, 'info')
        elseif type == "error" then
            exports['okokNotify']:Alert(title, text, 3000, 'error')
        end
    elseif Config.NotificationType == "custom" then
        print("add your notification system! in cl_Utils.lua")
        -- ADD YOUR NOTIFICATION | TYPES ARE info, error, success
    end
end

ProgressBar = function(duration, label)
    local output = nil
    if Config.Progress == "ox_lib" then
        if lib.progressBar({
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = false
        }) then
            output = true
        else
            output = nil
        end
    elseif Config.Progress == "qbcore" or Config.Progress == "qbox" then
        QBCore.Functions.Progressbar(label, label, duration, false, true, {}, {}, {}, {}, function() end)
        Wait(duration)
        output = true
    elseif Config.Progress == "progressBars" then
        exports['progressBars']:startUI(duration, label)
        Wait(duration)
        output = true
    elseif Config.Progress == "mythic_progbar" then
        exports['mythic_progbar']:Progress({
            name = label,
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = false
        }, function(status)
            if not status then
                output = true
            end
        end)
        while output == nil do
            Wait(10)
        end
    elseif Config.Progress == "t0sic_progressbar" then
        exports['t0sic_loadingbar']:StartDelayedFunction(label, duration, function()
            output = true
        end)
        while output == nil do
            Wait(10)
        end
    elseif Config.Progress == "custom" then
        print("Add your custom progress bar logic here.")
        Wait(duration)
        output = true
    else
        Wait(duration)
        output = true
    end

    return output
end

IsProgressBarActive = function()
    if Config.Progress == "ox_lib" then
        return lib.progressActive()
    elseif Config.Progress == "qbcore" then
        return false
    elseif Config.Progress == "progressBars" then
        return false
    else
        return false
    end
end

TextUIShow = function(text)
    if Config.TextUI == "ox_lib" then
        lib.showTextUI(text)
    elseif Config.TextUI == "esx" then
        exports["esx_textui"]:TextUI(text)
    elseif Config.TextUI == "luke" then
        TriggerEvent('luke_textui:ShowUI', text)
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO SHOW
    end
end

IsTextUIShowed = function()
    if Config.TextUI == "ox_lib" then
        return lib.isTextUIOpen()
    elseif Config.TextUI == "esx" then

    elseif Config.TextUI == "luke" then

    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO SHOW
    end
end

TextUIHide = function()
    if Config.TextUI == "ox_lib" then
        lib.hideTextUI()
    elseif Config.TextUI == "esx" then
        exports["esx_textui"]:HideUI()
    elseif Config.TextUI == "luke" then
        TriggerEvent('luke_textui:HideUI')
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_Utils.lua")
        -- ADD YOUR TEXTUI | TO HIDE
    end
end

Draw3DText = function(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)

    if onScreen then
        SetTextFont(Config.FontId)
        SetTextScale(0.33, 0.30)
        SetTextDropshadow(10, 100, 100, 100, 255)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 255)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
        local factor = (string.len(text)) / 270
        DrawRect(_x,_y+0.0135, 0.025+ factor, 0.03, 0, 0, 0, 80)
    end
end

Target = function()
    if Config.Target == "qtarget" then
        return exports['qtarget']
    end
    if Config.Target == "qb-target" then
        return exports['qb-target']
    end
    if Config.Target == "ox_target" then
        return exports['qtarget']
    end
end


Minigame = function(storeID, robberyType, extraIndex)
    local success = nil
    local minigameData = nil

    if robberyType == "Cashier" or robberyType == "Safe" then
        minigameData = Config.Stores[storeID][robberyType].Minigame
    elseif robberyType == "ExtraCashier" then
        if not extraIndex then
            return false
        end
        minigameData = Config.Stores[storeID].ExtraCashier[extraIndex].Minigame
    end

    if not minigameData then
        return false
    end

    if minigameData.oxlib then
        success = lib.skillCheck({'easy'}, {'w', 'a', 's', 'd'})
    elseif minigameData.Memorygame then
        exports["memorygame"]:thermiteminigame(
            6, 3, 5, 10,
            function() success = true end,
            function() success = false end
        )
    elseif minigameData.qb then
        local difficulty = 'medium'
        success = exports['qb-minigames']:Skillbar(difficulty)
    elseif minigameData.lockpick then
        if Config.QuasarLockpickMinigame then
            local localSuccess = false
            local minigameFinished = nil
            TriggerEvent('lockpick:client:openLockpick', function(s)
                localSuccess = s
                minigameFinished = true
            end)
            repeat Wait(100) until minigameFinished ~= nil
            success = localSuccess
        else
            success = exports['lockpick']:startLockpick()
        end
    else
        success = true
    end

    repeat Wait(100) until success ~= nil
    return success
end


RequestAnimDictionary = function(dict)
    local loadTries = 500

    if HasAnimDictLoaded(dict) then
        return true
    end

    if not DoesAnimDictExist(dict) then
        return
    end

    RequestAnimDict(dict)

    while loadTries > 0 and not HasAnimDictLoaded(dict) do
        loadTries -= 1

        Wait(0)
    end

    return HasAnimDictLoaded(dict)
end

ModelRequest = function(model)
    local loadTries = 500

    if HasModelLoaded(model) then
        return true
    end

    if not IsModelValid(model) then
        return
    end

    RequestModel(model)

    while loadTries > 0 and not HasModelLoaded(model) do
        loadTries -= 1

        Wait(0)
    end

    return HasModelLoaded(model)
end

local messageCooldowns = {}

function HandleDispatchEvent(storeKey, robberyType, eventType)
    local storeConfig = Config.Stores[storeKey]
    if not storeConfig then return end

    local robberyConfig = storeConfig[robberyType]
    if not robberyConfig then return end

    local triggered = false

    if type(robberyConfig) == "table" and #robberyConfig > 0 then
        for _, config in ipairs(robberyConfig) do
            if config.DispatchEvents then
                local eventConfig = config.DispatchEvents[eventType]
                if eventConfig and not triggered then
                    local luck = math.random(1, 100)
                    if luck <= eventConfig.Chance then
                        local storeName = (Config.Stores.DispatchStoreNames and Config.Stores.DispatchStoreNames[storeKey]) or storeKey
                        local message = eventConfig.Message:format(storeName)
                        if not (messageCooldowns[message] and (GetGameTimer() - messageCooldowns[message] < 10000)) then
                            messageCooldowns[message] = GetGameTimer()
                            local label = eventConfig.Label or "Store Robbery"
                            if storeKey then
                                TriggerServerEvent('drc_storerobbery:serverAddAlert', storeKey, message)
                            end
                            local coords = config.coords or GetEntityCoords(PlayerPedId())
                            Dispatch(coords, "storerob", label, message)
                        end
                        triggered = true
                    end
                end
            end
        end
    else
        local config = robberyConfig
        if config.DispatchEvents then
            local eventConfig = config.DispatchEvents[eventType]
            if eventConfig then
                local luck = math.random(1, 100)
                if luck <= eventConfig.Chance then
                    local storeName = (Config.Stores.DispatchStoreNames and Config.Stores.DispatchStoreNames[storeKey]) or storeKey
                    local message = eventConfig.Message:format(storeName)

                    if not (messageCooldowns[message] and (GetGameTimer() - messageCooldowns[message] < 10000)) then
                        messageCooldowns[message] = GetGameTimer()

                        local label = eventConfig.Label or "Store Robbery"
                        if storeKey then
                            TriggerServerEvent('drc_storerobbery:serverAddAlert', storeKey, message)
                        end

                        local coords = config.coords or GetEntityCoords(PlayerPedId())
                        Dispatch(coords, "storerob", label, message)
                    end
                end
            end
        end
    end
end

Dispatch = function(coords, eventType, label, message)
    if Config.Dispatch.enabled then
        if Config.Dispatch.script == "cd_dispatch" then
            if eventType == "storerob" then
                local data = exports['cd_dispatch']:GetPlayerInfo()
                TriggerServerEvent('cd_dispatch:AddNotification', {
                    job_table = Config.PoliceJobs,
                    coords = coords,
                    title = label,
                    message = message,
                    flash = 0,
                    unique_id = tostring(math.random(0000000, 9999999)),
                    blip = {
                        sprite = 40,
                        scale = 1.2,
                        colour = 1,
                        flashes = false,
                        text = message,
                        time = (5 * 60 * 1000),
                        sound = 1,
                    }
                })
            end
        elseif Config.Dispatch.script == "linden_outlawalert" then
            if eventType == "storerob" then
                local data = {
                    displayCode = "10-90",
                    description = label,
                    isImportant = 1,
                    recipientList = Config.PoliceJobs,
                    length = '10000',
                    infoM = 'fa-info-circle',
                    info = message
                }
                local dispatchData = { dispatchData = data, caller = 'alarm', coords = coords }
                TriggerServerEvent('wf-alerts:svNotify', dispatchData)
            end
        elseif Config.Dispatch.script == "ps-dispatch" then
            if eventType == "storerob" then
                exports["ps-dispatch"]:CustomAlert({
                    coords = coords,
                    message = label,
                    dispatchCode = "10-90",
                    description = message,
                    radius = 0,
                    sprite = 40,
                    color = 1,
                    scale = 1.2,
                    length = 3,
                })
            end
        elseif Config.Dispatch.script == "core-dispatch" then
            if eventType == "storerob" then
                for k, v in pairs(Config.PoliceJobs) do
                    exports['core_dispatch']:addCall("10-90", label, {}, {coords.xyz}, v, 10000, 11, 5)
                end
            end
        elseif Config.Dispatch.script == "sonoran_dispatch" then
            if eventType == "storerob" then
                local pos = coords
                local s1, s2 = GetStreetNameAtCoord(pos.x, pos.y, pos.z)
                local street1 = GetStreetNameFromHashKey(s1)
                local street2 = GetStreetNameFromHashKey(s2)
                local streetLabel = street1
                if street2 and street2 ~= '' then
                    streetLabel = streetLabel .. ' ' .. street2
                end

                TriggerServerEvent('SonoranCAD::callcommands:SendCallApi',
                    true,         -- Emergency
                    label,        -- Caller
                    streetLabel,  -- Location
                    message,      -- Description
                    GetPlayerServerId(PlayerId()), -- Source
                    nil,          -- Silence alert
                    true,         -- Use call location for postal
                    '911'         -- Call type
                )

                RegisterNetEvent('SonoranCAD::callcommands:CallResponse')
                AddEventHandler('SonoranCAD::callcommands:CallResponse', function(response)
                    local callId = response.callId
                    if callId then
                        local postalCode = exports['nearest-postal']:getPostal(pos)
                        TriggerServerEvent('SonoranCAD::callcommands:SetPostal', callId, postalCode)
                    end
                end)
            end
        elseif Config.Dispatch.script == "qb-dispatch" then
            TriggerEvent('qb-dispatch:storeRobbery', coords)
        elseif Config.Dispatch.script == "qs-dispatch" then
            if eventType == "storerob" then
                TriggerServerEvent('qs-dispatch:server:CreateDispatchCall', {
                    job = Config.PoliceJobs,
                    callLocation = coords,
                    callCode = { code = '10-90', snippet = label },
                    message = message,
                    flashes = true,
                    image = nil,
                    blip = {
                        sprite = 40,
                        scale = 1.2,
                        colour = 1,
                        flashes = true,
                        text = label,
                        time = (5 * 60 * 1000),
                    },
                    otherData = {
                        {
                            text = message,
                            icon = 'fas fa-info-circle'
                        }
                    }
                })
            end
        elseif Config.Dispatch.script == "custom" then
            print("Add your dispatch system! in cl_Utils.lua")
        end
    end
end

local function EnumerateEntitiesWithinDistance(entities, isPlayerEntities, coords, maxDistance)
    local nearbyEntities = {}
    coords = coords and vector3(coords.x, coords.y, coords.z) or GetEntityCoords(cache.ped)

    for k, entity in pairs(entities) do
        local distance = #(coords - GetEntityCoords(entity))
        if distance <= maxDistance then
            nearbyEntities[#nearbyEntities + 1] = (isPlayerEntities and k or entity)
        end
    end
    return nearbyEntities
end

function GetVehicles()
    return GetGamePool('CVehicle')
end

function GetVehiclesInArea(coords, maxDistance)
    return EnumerateEntitiesWithinDistance(GetVehicles(), false, coords, maxDistance)
end

function IsSpawnPointClear(coords, radius)
    return #GetVehiclesInArea(coords, radius) == 0
end

function GetAvailableVehicleSpawnPoint(SpawnPoints)
    for i = 1, #SpawnPoints do
        if IsSpawnPointClear(SpawnPoints[i].Coords, SpawnPoints[i].Radius) then
            return true, SpawnPoints[i]
        end
    end
    Notify("error", locale("error"), locale("FreeSpace"))
    return false
end

SpawnVehicle = function(model, coords, heading)
    if Config.Framework == "ESX" then
        ESX.Game.SpawnVehicle(model, coords, heading, function(vehicle)
            SetEntityHeading(vehicle, heading)
        end)
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        QBCore.Functions.SpawnVehicle(model, function(vehicle)
            SetEntityHeading(vehicle, heading)
            TriggerEvent("vehiclekeys:client:SetOwner", QBCore.Functions.GetPlate(vehicle))
        end, coords, true)
    elseif Config.Framework == "ox" then
        local netId = exports.ox_core:spawnVehicle(model, {
            x = coords.x,
            y = coords.y,
            z = coords.z,
            heading = heading,
        })
        local vehicle = NetToVeh(netId)
        if DoesEntityExist(vehicle) then
            SetEntityHeading(vehicle, heading)
        end
    elseif Config.Framework == "standalone" then
    end
end

GetClosestCar = function(coords)
    if Config.Framework == "ESX" then
        return ESX.Game.GetClosestVehicle(coords)
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        return QBCore.Functions.GetClosestVehicle()
    elseif Config.Framework == "ox" then
        return GetClosestCar(coords, 30.0)
    elseif Config.Framework == "standalone" then
    end
end

WeaponHolster = function()
    SetCurrentPedWeapon(PlayerPedId(), GetHashKey("WEAPON_UNARMED"), true)
    if Config.Inventory == "ox" or Config.Framework == "qbox" then
        TriggerEvent("ox_inventory:disarm")
    end
end

function GetClosest(coords, maxDistance)
    if not coords then
        coords = GetEntityCoords(PlayerPedId())
    end

    local vehicles = GetGamePool('CVehicle')
    local closestVeh, closestDist = nil, -1

    for _, vehicle in ipairs(vehicles) do
        local dist = #(coords - GetEntityCoords(vehicle))
        if not maxDistance or dist <= maxDistance then
            if closestDist == -1 or dist < closestDist then
                closestVeh, closestDist = vehicle, dist
            end
        end
    end
    return closestVeh, closestDist
end