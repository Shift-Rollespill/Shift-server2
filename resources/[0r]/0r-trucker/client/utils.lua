MissionStarted = false
resource = GetCurrentResourceName()
local truckerped = 0

CreateThread(function()
    local pedhash = Config.Ped
    while not HasModelLoaded(pedhash) do
        RequestModel(pedhash)
        Wait(0) 
    end
    local coord = Config.PedCoords
    local ped = CreatePed(4, pedhash, coord.x, coord.y, coord.z-1, coord.w, false, false)
    truckerped = ped
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetModelAsNoLongerNeeded(pedhash)

    local blip = AddBlipForCoord(coord.x, coord.y, coord.z)
    SetBlipSprite(blip, Config.Blips.Sprite)
    SetBlipColour(blip, Config.Blips.Colour)
    SetBlipScale (blip, Config.Blips.Scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.Blips.Name)
    EndTextCommandSetBlipName(blip)


    if Config.Commands.OpenMenu.active then
        RegisterCommand(Config.Commands.OpenMenu.command, function()
            if MissionStarted then
                OpenTablet()
            end
        end)
    end

    if Config.InteractionType == 'drawtext' then
        while true do
            local ms = 1000
            local ped = PlayerPedId()
            local pedc = GetEntityCoords(ped)

            local dist = #(pedc - vector3(Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z))
            
            if dist <= 3.0 then
                ms = 0
                if not MissionStarted then
                    DrawText3D(Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z+1, Locs.startmission_drawtext)
                    if IsControlJustPressed(0, 38) then
                        lib.callback(_e('get-rep'), false, function(rep, canOpen)
                            if canOpen then
                                TriggerEvent('0r-truckerjob-open-tablet')
                                MissionStarted = true
                                TriggerServerEvent(_e('server:mission'), true)
                            else
                                Config.Notify(Locs.otherteamonmission, 'error')
                            end
                        end)
                    end
                else
                    DrawText3D(Config.PedCoords.x, Config.PedCoords.y, Config.PedCoords.z+1, Locs.stopmission_drawtext)
                    if IsControlJustPressed(0, 38) then
                        TriggerServerEvent('0r-truckerjob-stop-working')
                        Config.Notify(Locs.mission_stopped, 'error')
                        MissionStarted = false
                        TriggerServerEvent(_e('server:mission'), false)
                        local lobbyid = nil 
                        if Lobby ~= nil then
                            if Lobby.lobbyid then 
                                TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
                            end
                        end
                    end
                end
            end
            Wait(ms)
        end
    elseif Config.InteractionType == 'qb-target' then
        exports['qb-target']:AddTargetEntity(truckerped, {
            options = {
                {
                    label = Locs.startmission_target,
                    icon = 'fas fa-tasks',
                    action = function()
                        if not MissionStarted then
                            lib.callback(_e('get-rep'), false, function(rep, canOpen)
                                if canOpen then
                                    TriggerEvent('0r-truckerjob-open-tablet')
                                    MissionStarted = true
                                    TriggerServerEvent(_e('server:mission'), true)
                                else
                                    Config.Notify(Locs.otherteamonmission, 'error')
                                end
                            end)
                        else
                            TriggerServerEvent('0r-truckerjob-stop-working')
                            Config.Notify(Locs.mission_stopped, 'error')
                            MissionStarted = false
                            TriggerServerEvent(_e('server:mission'), false)
                            local lobbyid = nil 
                            if Lobby ~= nil then
                                if Lobby.lobbyid then 
                                    TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
                                end
                            end
                        end
                    end
                }
            },
            distance = 2.0
        })
    elseif Config.InteractionType == 'ox_target' then
        exports.ox_target:addLocalEntity(truckerped, {
			{
				name = 'fak_eid_card',
				onSelect = function()
                    if not MissionStarted then
                        lib.callback(_e('get-rep'), false, function(rep, canOpen)
                            if canOpen then
                                TriggerEvent('0r-truckerjob-open-tablet')
                                MissionStarted = true
                                TriggerServerEvent(_e('server:mission'), true)
                            else
                                Config.Notify(Locs.otherteamonmission, 'error')
                            end
                        end)
                    else
                        Config.Notify(Locs.mission_stopped, 'error')
                        MissionStarted = false
                        TriggerServerEvent(_e('server:mission'), false)
                        local lobbyid = nil 
                        if Lobby ~= nil then
                            if Lobby.lobbyid then 
                                TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
                            end
                        end
                    end
				end,
				icon = 'fas fa-tasks',
				label = Locs.startmission_target,
                distance = 2.0
			}
		})
    end
end)

RegisterNetEvent('0r-truckerjob-open-tablet', function()
    OpenTablet()
end)

function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(0)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 370
    DrawRect(0.0, 0.0 + 0.0125, 0.037 + factor, 0.03, 0, 0, 0, 75)
    ClearDrawOrigin()
end

RegisterNetEvent('esx:playerLoaded', function()
    TriggerServerEvent('0r-truckerjob-firstlogin')
end)

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    TriggerServerEvent('0r-truckerjob-firstlogin')
end)

AddEventHandler('playerDropped', function (reason, resourceName, clientDropReason)
    TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() == resourceName) then
        TriggerServerEvent('0r-truckerjob-firstlogin')
    end
end)

function GetClosestObject(coords)
    local ped = PlayerPedId()
    local objects = GetGamePool('CObject')
    local closestDistance = -1
    local closestObject = -1
    if coords then
        coords = type(coords) == 'table' and vec3(coords.x, coords.y, coords.z) or coords
    else
        coords = GetEntityCoords(ped)
    end
    for i = 1, #objects, 1 do
        local objectCoords = GetEntityCoords(objects[i])
        local distance = #(objectCoords - coords)
        if closestDistance == -1 or closestDistance > distance then
            closestObject = objects[i]
            closestDistance = distance
        end
    end
    return closestObject, closestDistance
end

function GetObjects(coords)
    local table = {}
    local ped = PlayerPedId()
    local objects = GetGamePool('CObject')
    for i = 1, #objects, 1 do
        table[#table+1] = objects[i]
    end
    return table
end

function GiveKeys()
    while Lobby.trucks == nil do Wait(10) end
    while not NetworkDoesNetworkIdExist(Lobby.trucks?[1]) do Wait(10) end
    if GetResourceState('qb-vehiclekeys') == 'started' then
        TriggerServerEvent('qb-vehiclekeys:server:AcquireVehicleKeys', GetVehicleNumberPlateText(NetToVeh(Lobby.trucks?[1])))
    elseif GetResourceState('Renewed-Vehiclekeys') == 'started' then
        exports["Renewed-Vehiclekeys"]:addKey(GetVehicleNumberPlateText(NetToVeh(Lobby.trucks?[1])))
    elseif GetResourceState('wasabi_carlock') == 'started' then
        exports["wasabi_carlock"]:GiveKey(GetVehicleNumberPlateText(NetToVeh(Lobby.trucks?[1])))
    elseif GetResourceState('cd_garage') == 'started' then
        TriggerEvent("cd_garage:AddKeys", GetVehicleNumberPlateText(NetToVeh(Lobby.trucks?[1])))
    end
    
    for i=1, #Lobby.members, 1 do
        if GetResourceState('qb-vehiclekeys') == 'started' then
            TriggerServerEvent('qb-vehiclekeys:server:AcquireVehicleKeys', 'FORKLIF'..i)
        elseif GetResourceState('Renewed-Vehiclekeys') == 'started' then
            exports["Renewed-Vehiclekeys"]:addKey('FORKLIF'..i)
        elseif GetResourceState('wasabi_carlock') == 'started' then
            exports["wasabi_carlock"]:GiveKey('FORKLIF'..i)
        elseif GetResourceState('cd_garage') == 'started' then
            TriggerEvent("cd_garage:AddKeys", 'FORKLIF'..i)
        end
    end
    for k,v in pairs(Lobby.objects) do 
        if GetResourceState('qb-vehiclekeys') == 'started' then
            TriggerServerEvent('qb-vehiclekeys:server:AcquireVehicleKeys', GetVehicleNumberPlateText(NetToVeh(v)))
        elseif GetResourceState('Renewed-Vehiclekeys') == 'started' then
            exports["Renewed-Vehiclekeys"]:addKey(GetVehicleNumberPlateText(NetToVeh(v)))
        elseif GetResourceState('wasabi_carlock') == 'started' then
            exports["wasabi_carlock"]:GiveKey(GetVehicleNumberPlateText(NetToVeh(v)))
        elseif GetResourceState('cd_garage') == 'started' then
            TriggerEvent("cd_garage:AddKeys", GetVehicleNumberPlateText(NetToVeh(v)))
        end
    end
end

function SetFuel(veh)
    if GetResourceState('LegacyFuel') == 'started' then
        exports['LegacyFuel']:SetFuel(veh, 100)
    elseif GetResourceState('x-fuel') == 'started' then
        exports['x-fuel']:SetFuel(veh, 100)
    elseif GetResourceState('ps-fuel') == 'started' then
        exports['ps-fuel']:SetFuel(veh, 100)
    elseif GetResourceState('ox_fuel') == 'started' then
        Entity(veh).state.fuel = fuelAmount
    end
end

function _e(event)
    return resource .. ':' .. event
end

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() == resourceName) then
        if truckerped then
            DeleteEntity(truckerped)
        end
    end
end)