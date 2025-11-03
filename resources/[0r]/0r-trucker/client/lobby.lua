Lobby = {}
local invite_received = false
local invited_lobby = 0
local lastActionTime = 0

freez = false
freezzz = false
progfix = false

blip = nil

RegisterNetEvent(_e('client:deleted'), function()
    freez = false
    Lobby = {}
    progfix = false
    bussy = false
    jobstarted = false
    rampobjects = {}
    createdforkliftnet = {}
    created = false
    created2 = false
    created3 = false
    MissionStarted = false
    SendNUIMessage({
        action = 'infostate',
        state = false,
    })
    SendNUIMessage({
        action = 'refresh_lobby'
    })
end)

function CreateBlip(coords)
    blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, Config.DeliveryBlips.sprite)
    SetBlipColour(blip, Config.DeliveryBlips.color)
    SetBlipScale(blip, Config.DeliveryBlips.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName(Config.DeliveryBlips.name)
    EndTextCommandSetBlipName(blip)
end

function DeleteBlip()
    if DoesBlipExist(blip) then
        RemoveBlip(blip)
    end
end

RegisterNetEvent(_e('updateLobby'), function(lby, jobstart, givekeys, startthread)
    SendNUIMessage({
        action = 'update_lobby',
        data = lby
    })

    jobstarted = jobstart
    Lobby = lby

    if not Lobby then
        notifyAttim = false
        DeleteBlip()
    end

    if givekeys then
        GiveKeys()
    end

    if Lobby ~= nil then
        if Lobby.current_task == 2 then
            if Lobby.tasktype == 'cargo' then
                UpdateInfo({
                    header = Locs.PutForklifts,
                    info = Locs.PutForklifts2
                })
            elseif Lobby.tasktype == 'container' then
                UpdateInfo({
                    header = Locs.DeliverTruck,
                    info = Locs.DeliverTruck2
                })
                SetNewWaypoint(Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].y)
                CreateBlip(Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1])

                TaskLeaveAnyVehicle(ped)
                Wait(1500)
                local veh = GetVehiclePedIsIn(PlayerPedId())
                for k,v in pairs(Lobby.forklifts) do
                    local fork = NetToVeh(v)
                    if fork == veh then
                        DeleteVehicle(veh)
                    end
                end

                FreezeEntityPosition(No1Trailer, false)
                No1Trailer = nil
            else
                UpdateInfo({
                    header = Locs.DeliverTruck,
                    info = Locs.DeliverTruck2
                })
                SetNewWaypoint(Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].y)
                CreateBlip(Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1])
            end
        elseif Lobby.current_task == 3 then
            for k,v in pairs(rampobjects) do
                DeleteEntity(v)
            end
            if Lobby.tasktype == 'cargo' then
                for k,v in pairs(rampobjects) do
                    DeleteEntity(v)
                end
                UpdateInfo({
                    header = Locs.DeliverTruck,
                    info = Locs.DeliverTruck2
                })

                FreezeEntityPosition(No1Trailer, false)
                No1Trailer = nil
                
                SetNewWaypoint(Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].y)
                CreateBlip(Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1])
            elseif Lobby.tasktype == 'container' then
                if not progfix then
                    progfix = true
                    UpdateInfo({
                        header = string.format(Locs.Progress, '(0/2)'),
                        info = Locs.PutObjects
                    })
                end
                if Lobby.leader == GetPlayerServerId(PlayerId()) then
                    CreateDeliverObjects()
                    CreateForks()
                end
            end
        elseif Lobby.current_task == 4 then
            if Lobby.tasktype == 'cargo' then
                if Lobby.leader == GetPlayerServerId(PlayerId()) then
                    CreateDeliverObjects()
                end
                
                for k,v in pairs(Lobby.forklifts) do
                    local fork = NetToVeh(v)
                    if IsEntityAttached(fork) then
                        FreezeEntityPosition(fork, true)
                        DetachEntity(fork)
                        Wait(150)
                        FreezeEntityPosition(fork, false)
                    end
                end

                if not progfix then
                    progfix = true
                    UpdateInfo({
                        header = string.format(Locs.Progress, '(0/4)'),
                        info = Locs.PutObjects
                    })
                end
            elseif Lobby.tasktype == 'container' then
                TaskLeaveAnyVehicle(ped)
                Wait(1500)
                local veh = GetVehiclePedIsIn(PlayerPedId())
                for k,v in pairs(Lobby.forklifts) do
                    local fork = NetToVeh(v)
                    if fork == veh then
                        DeleteVehicle(veh)
                    end
                end
                UpdateInfo({
                    header = Locs.finish,
                    info = Locs.finish2
                })
                SetNewWaypoint(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y)
            else
                UpdateInfo({
                    header = Locs.finish,
                    info = Locs.finish2
                })
                SetNewWaypoint(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y)
            end
        elseif Lobby.current_task == 5 then
            Wait(250)
            if Lobby == nil then return end
            if Lobby.tasktype == 'cargo' then
                for k,v in pairs(rampobjects) do
                    DeleteEntity(v)
                end
                UpdateInfo({
                    header = Locs.finish,
                    info = Locs.finish2
                })
                SetNewWaypoint(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y)

                for k,v in pairs(rampobjects) do
                    DeleteEntity(v)
                end

                for k,v in pairs(Lobby.forklifts) do
                    local fork = NetToVeh(v)
                    DeleteVehicle(fork)
                end
                for k,v in pairs(rampobjects) do
                    DeleteEntity(v)
                end
            end
        end
        
        if Lobby ~= nil then
            if Lobby.trucks?[1] then
                while not NetworkDoesNetworkIdExist(Lobby.trucks?[1]) do Wait(10) end 
                SetVehicleOnGroundProperly(NetToVeh(Lobby.trucks?[1]))
                if Lobby.trucks?[2] then
                    while not NetworkDoesNetworkIdExist(Lobby.trucks?[2]) do Wait(10) end 
                    SetVehicleOnGroundProperly(NetToVeh(Lobby.trucks?[2]))
                end
            end
        end
    end
    if jobstarted and startthread then TaskThread() end
end)

RegisterNetEvent(_e('updateLobby-finish'), function(lby, jobstart, givekeys, startthread)
    local leaderId = tonumber(Lobby.leader)
    local playerId = tonumber(GetPlayerServerId(PlayerId()))
    
    created = false
    created2 = false
    created3 = false
    if leaderId and playerId and leaderId == playerId then
        TriggerServerEvent(_e('finish'), Lobby.lobbyid)
        Lobby = {}
        return
    end
end)

local invited = {}

RegisterNUICallback('InviteMember', function(data, cb)
    local id = tonumber(data.id)

    if not invited[id] ~= nil then
        invited[id] = true
        TriggerServerEvent(_e('inviteMember'), id)
        Citizen.SetTimeout(11000, function()
            invited[id] = false
        end)
    elseif invited[id] == false then
        invited[id] = true
        TriggerServerEvent(_e('inviteMember'), id)
        Citizen.SetTimeout(11000, function()
            invited[id] = false
        end)
    end
end)

RegisterNetEvent(_e('receiveInvite'), function(lobby_id, plyname)
    invite_received = true
    lastActionTime = GetGameTimer()
    invited_lobby = lobby_id
    Config.Notify(string.format(Locs.received_invite, plyname), 'success')

    local alert = lib.alertDialog({
        header = 'Trucker Job Invitation',
        content = 'You invited to job session',
        centered = true,
        cancel = true
    })
     
    
    if alert == 'confirm' then
        TriggerServerEvent(_e('acceptInvite'), invited_lobby)
    end
end)