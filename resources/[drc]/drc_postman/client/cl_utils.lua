
local function AutoDetectFramework()
    if GetResourceState("es_extended") == "started" then
        return "ESX"
    elseif GetResourceState("qb-core") == "started" then
        return "qbcore"
    else
        return "standalone"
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

local function AutoDetectClothing()
    if GetResourceState("esx_skin") == "started" and GetResourceState("ox_appearance") ~= "started" and GetResourceState("fivem-appearance") ~= "started" then
        return "esx_skin"
    elseif GetResourceState("qb-clothing") == "started" then
        return "qb-clothing"
    elseif GetResourceState("ox_appearance") == "started" then
        return "ox_appearance"
    elseif GetResourceState("fivem-appearance") == "started" then
        return "fivem-appearance"
    end
end

if Config.Framework == "auto-detect" then
    Config.Framework = AutoDetectFramework()
end

if Config.Target == "auto-detect" then
    Config.Target = AutoDetectTarget()
end


if Config.Clothing == "auto-detect" then
    Config.Clothing = AutoDetectClothing()
end


if Config.Framework == "esx" then
    if Config.NewESX then
        ESX = exports["es_extended"]:getSharedObject()
    else
        ESX = nil
        CreateThread(function()
            while ESX == nil do
                TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
                Wait(100)
            end
        end)
    end

    AddEventHandler("esx:setJob", function()
        updateBlip()
    end)
elseif Config.Framework == "qbcore" then
    QBCore = nil
    QBCore = exports["qb-core"]:GetCoreObject()

    AddEventHandler("QBCore:Client:OnJobUpdate", function()
        updateBlip()
    end)
elseif Config.Framework == "standalone" then
    -- ADD YOU FRAMEWORK
end

function showNotification(message, type)
    -- use the type parameter to determine the style of the notification
    if type == 'error' then
        -- use your preferred way of showing error notifications here
        lib.notify({
            title = 'Notification',
            description = message,
            type = 'error'
        })
    elseif type == 'success' then
        -- use your preferred way of showing success notifications here
        lib.notify({
            title = 'Notification',
            description = message,
            type = 'success'
        })
    elseif type == 'info' then
        -- use your preferred way of showing success notifications here
        lib.notify({
            title = 'Notification',
            description = message,
            type = 'info'
        })
    end
end

ProgressBar = function(duration, label)
    if Config.Progress == "ox_lib" then
        lib.progressBar({
            duration = duration,
            label = label,
            useWhileDead = false,
            canCancel = false
        })
    elseif Config.Progress == "qbcore" then
        QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.Progressbar(label, label, duration - 500, false, true, {
        }, {}, {}, {}, function()
        end)
        Wait(duration)
    elseif Config.Progress == "progressBars" then
        exports['progressBars']:startUI(duration, label)
        Wait(duration)
    end
end


Citizen.CreateThread(function()
    while true do
        local playerJob = GetPlayerJob()

        while not playerJob do
            playerJob = GetPlayerJob()
            Citizen.Wait(500)
        end
        Citizen.Wait(1000)

        if blip then
            RemoveBlip(blip)
        end

        if not Config.RequireJob or (playerJob == Config.Job) then
            local blipPos = vector3(Config.Blip.Pos[1], Config.Blip.Pos[2], Config.Blip.Pos[3])
            blip = AddBlipForCoord(blipPos.x, blipPos.y, blipPos.z)

            SetBlipSprite(blip, Config.Blip.Sprite)
            SetBlipDisplay(blip, Config.Blip.Display)
            SetBlipScale(blip, Config.Blip.Scale)
            SetBlipColour(blip, Config.Blip.Colour)
            SetBlipAsShortRange(blip, Config.Blip.ShortRange)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(Config.Blip.Name)
            EndTextCommandSetBlipName(blip)
        end

        Citizen.Wait(5000)
    end
end)


function AddCircleZone(name, coords, radius, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:AddCircleZone(name, vec3(coords[1], coords[2], coords[3]), radius, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:AddCircleZone(name, vec3(coords[1], coords[2], coords[3]), radius, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:AddCircleZone(name, vec3(coords[1], coords[2], coords[3]), radius, options, eventOptions)
    end
end


function AddTargetModel(name, model, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:AddTargetModel(name, model, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
            exports.qtarget:AddTargetModel(name, model, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
exports['qb-target']:AddTargetModel(name, model, options, eventOptions)
    end
end

function AddTargetEntity(name, model, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:AddTargetEntity(name, model, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
            exports.qtarget:AddTargetEntity(name, model, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
exports['qb-target']:AddTargetEntity(name, model, options, eventOptions)
    end
end




function AddTargetVehicle(name, vehicle, options, eventOptions)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:Vehicle(name, vehicle, options, eventOptions)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:Vehicle(name, vehicle, options, eventOptions)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:AddGlobalVehicle(name, vehicle, options, eventOptions)
    end
end





function GetPlayerJob()
    if Config.Framework == 'esx' then
        if ESX and ESX.GetPlayerData and ESX.GetPlayerData().job then
            return ESX.GetPlayerData().job.name
        end
    elseif Config.Framework == 'qbcore' then
        local playerData = QBCore.Functions.GetPlayerData()
        if playerData and playerData.job then
            return playerData.job.name
        end
    end
    return nil
end

function RemoveZoneCircle(name)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:RemoveZone(name)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:RemoveZone(name)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:RemoveZone(name)
    end
end

function RemoveVehicleZone(name)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:RemoveVehicle(name)
    elseif Config.FrameworkTarget == 'ox_target' then
        exports.qtarget:RemoveVehicle(name)
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:RemoveGlobalVehicle(name)
    end
end

function RemoveZone(models, name)
    if Config.FrameworkTarget == 'qtarget' then
        exports.qtarget:RemoveTargetModel(models, {name})
    elseif Config.FrameworkTarget == 'ox_target' then
            exports.qtarget:RemoveTargetModel(models, {name})
    elseif Config.FrameworkTarget == 'qb-target' then
        exports['qb-target']:RemoveTargetModel(models, {name})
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
        print("add your textui system! in cl_lua")
        -- ADD YOUR TEXTUI | TO SHOW
    end
end

IsTextUIShowed = function()
    if Config.TextUI == "ox_lib" then
        return lib.isTextUIOpen()
    elseif Config.TextUI == "esx" then
        --exports["esx_textui"]:TextUI(text)
    elseif Config.TextUI == "luke" then
        --TriggerEvent('luke_textui:ShowUI', text)
    elseif Config.TextUI == "custom" then
        print("add your textui system! in cl_lua")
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
        print("add your textui system! in cl_lua")
        -- ADD YOUR TEXTUI | TO HIDE
    end
end

Draw3DText = function(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    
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
        local factor = (string.len(text)) / 350
        DrawRect(_x,_y+0.0135, 0.025+ factor, 0.03, 0, 0, 0, 10)
    end
end


function SpawnVehicleAndWarpPlayer(model, zoneCoords)
    local playerPed = PlayerPedId()

    local vehicle = CreateVehicle(model, zoneCoords.x, zoneCoords.y, zoneCoords.z, Config.Heading, true, false)
    SetVehicleOnGroundProperly(vehicle)
    SetModelAsNoLongerNeeded(model)
    TaskWarpPedIntoVehicle(playerPed, vehicle, -1)
    
    if Config.qsKeys then
        exports['qs-vehiclekeys']:GetKeyAuto()
        exports['qs-vehiclekeys']:GiveKeysAuto()
    end

    if Config.FuelType == 'legacy_fuel' then
        exports["LegacyFuel"]:SetFuel(vehicle, 100)
    elseif Config.FuelType == 'ps_fuel' then
        exports["ps-fuel"]:SetFuel(vehicle, 100)
    elseif Config.FuelType == 'ox_fuel' then
        Entity(vehicle).state.fuel = 100
    end

    if Config.Framework == 'esx' then
        ESX = exports["es_extended"]:getSharedObject()
    elseif Config.Framework == 'qbcore' then
        QBCore = exports['qb-core']:GetCoreObject()
        TriggerEvent("vehiclekeys:client:SetOwner", QBCore.Functions.GetPlate(vehicle))
    end

    return vehicle
end


function BeforeVehicleRemoved()
if Config.qsKeys then
    exports['qs-vehiclekeys']:GetKeyAuto()
    exports['qs-vehiclekeys']:RemoveKeysAuto()
    end
end

return {
    showNotification = showNotification,
    Utils
}

