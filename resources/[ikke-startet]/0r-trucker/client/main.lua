Core, FW = GetCore()


bussy = false
jobstarted = false
rampobjects = {}
createdforkliftnet = {}
created = false
created2 = false
created3 = false

No1Trailer = nil

local mytaskvalue = 0

RegisterNUICallback('timeout', function()
    if Lobby?.lobbyid then 
        TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
    end
end)

local function checkForklift(veh)
    for k,v in pairs(Lobby.forklifts) do
        local fork = NetToVeh(v)
        if fork == veh then
            return true 
        end
    end
    return false
end

local function GetObject(veh)
    while Lobby.objects == nil do Wait(0) end
    local coords = GetModelDimensions(GetEntityModel(veh))
    local position = GetOffsetFromEntityInWorldCoords(veh, coords.x+.65, coords.y+4, coords.z+0.7)
    local dst = 1.2
    if Lobby.tasktype == 'container' then
        position = GetOffsetFromEntityInWorldCoords(veh, coords.x+3.5, coords.y+10.0, coords.z+1)
        dst = 1.9
    end
    
    for k,v in pairs(Lobby.objects) do
        while not NetworkDoesNetworkIdExist(v) do Wait(10) end 
        local object = NetToObj(v)
        SetEntityCollision(object, false, true)
        local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(object))
        if dist < dst and not IsEntityAttached(object) then
            SetEntityDrawOutline(object, false)
            return object, v, k
        end
    end

    return 0
end

local function GetObject2(veh)
    while Lobby.objects == nil do Wait(0) end
    local coords = GetModelDimensions(GetEntityModel(veh))
    local position = GetOffsetFromEntityInWorldCoords(veh, coords.x+.65, coords.y+4, coords.z+0.7)
    local dst = 1.2
    if Lobby.tasktype == 'container' then
        position = GetOffsetFromEntityInWorldCoords(veh, coords.x+3.5, coords.y+10.0, coords.z+1)
        dst = 2.1
    end
    for k,v in pairs(Lobby.objects) do
        while not NetworkDoesNetworkIdExist(v) do Wait(10) end 
        local object = NetToObj(v)
        SetEntityCollision(object, false, true)
        local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(object))
        if dist < dst and IsEntityAttached(object) then
            SetEntityDrawOutline(object, false)
            return object, v, k
        end
    end

    return 0
end

local function GetClosestTrailer()
    if Lobby.trailers then
        for k,v in pairs(Lobby.trailers) do
            while not NetworkDoesNetworkIdExist(v.netid) do Wait(10) end 
            local trailer = NetToVeh(v.netid)
            local dist = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(trailer))

            if dist <= 9.35 then
                return trailer, k
            end
        end
    end
    return false
end

function CreateDeliverObjects()
    if not created2 then
        created2 = true
        local createdobjectsnet = {}
        if Lobby then
            if Lobby.tasktype == 'cargo' then
                local model = '3fe_lj_woodbox'
                lib.requestModel(model)
                for i=1, 4, 1 do
                    local obj = CreateObject(model, Config.DeliveryLocations.Cargos[Lobby.difficulty][i].x, Config.DeliveryLocations.Cargos[Lobby.difficulty][i].y, Config.DeliveryLocations.Cargos[Lobby.difficulty][i].z, true, false)
                    SetEntityHeading(obj, Config.DeliveryLocations.Cargos[Lobby.difficulty][i].w)
                    local objnet = ObjToNet(obj)
                    while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
                    SetEntityVisible(obj, false, false)
                    TriggerServerEvent(_e('server:syncDraws'), objnet, true)
                    SetModelAsNoLongerNeeded(model)
                    createdobjectsnet[#createdobjectsnet+1] = {
                        netid = objnet,
                        loaded = false
                    }
                    Wait(50)
                end
                TriggerServerEvent(_e('updateDeliveryObjects'), createdobjectsnet)
            elseif Lobby.tasktype == 'container' then        
                local model = 'prop_container_03a'
                lib.requestModel(model)
        
                local max = 2
        
                for i=1, max, 1 do
                    local obj = CreateObject(model, Config.DeliveryLocations.Containers[Lobby.difficulty][i].x, Config.DeliveryLocations.Containers[Lobby.difficulty][i].y, Config.DeliveryLocations.Containers[Lobby.difficulty][i].z, true, false)
                    local objnet = ObjToNet(obj)
                    while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
                    SetEntityHeading(obj, Config.DeliveryLocations.Containers[Lobby.difficulty][i].w)
                    TriggerServerEvent(_e('server:syncDraws'), objnet, true)
                    FreezeEntityPosition(obj, true)
                    SetModelAsNoLongerNeeded(model)
                    createdobjectsnet[#createdobjectsnet+1] = {
                        netid = objnet,
                        loaded = false
                    }
                end
                TriggerServerEvent(_e('updateDeliveryObjects'), createdobjectsnet)
            end
        end
    end
end

RegisterNetEvent(_e('client:syncDraws'), function(obj, bool, delete)
    while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
    local xobj = NetToObj(obj)
    if bool then
        SetEntityDrawOutline(xobj, true)
        SetEntityDrawOutlineColor(255, 165, 0, 255)
        SetEntityDrawOutlineShader(1)
    else
        SetEntityDrawOutline(xobj, false)
    end

    
    if delete then
        SetEntityDrawOutline(xobj, false)
        SetEntityAsMissionEntity(xobj, true, true)
    end
end)

RegisterNetEvent(_e('client-attachobject2'), function(i, obj, trailer)
    while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
    while not NetworkDoesNetworkIdExist(trailer) do Wait(10) end 
    trailer = NetToVeh(trailer)
    obj = NetToObj(obj)
    if Lobby.tasktype == 'cargo' then
        AttachEntityToEntity(obj, trailer, 4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 2, true)
        while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 2, true) end
        Wait(1000)
    elseif Lobby.tasktype == 'container' then
        AttachEntityToEntity(obj, trailer, 17, 3.35, -1.25, -2.65, 0.0, 0.0, 90.0, true, true, false, true, 1, true)
        while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 17, 3.35, -1.25, -2.65, 0.0, 0.0, 90.0, true, true, false, true, 1, true) end
        Wait(1000)
    end
    bussy = false
end)

RegisterNetEvent(_e('client-attachobject'), function(i, obj, trailer)
    if Lobby.tasktype == 'cargo' then
        if i == 'forklift1' or i == 'forklift2' or i == 'object' then
            while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
            SetForkliftForkHeight(obj, 1.0)
            SetEntityCoordsNoOffset(obj, GetEntityCoords(obj))
            SetEntityVelocity(obj, 0.0, 0.0, 0.0)
            Wait(75)
            while not NetworkDoesNetworkIdExist(trailer) do Wait(10) end 
            trailer = NetToVeh(trailer)
            if i == 'forklift1' then
                obj = NetToVeh(obj)
                AttachEntityToEntity(obj, trailer, 0, 0, -3.35, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -3.35, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
                Wait(500)
                obj = NetToVeh(obj)
                AttachEntityToEntity(obj, trailer, 0, 0, -3.35, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -3.35, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 'forklift2' then
                obj = NetToVeh(obj)
                AttachEntityToEntity(obj, trailer, 0, 0, -7.7, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -7.7, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
                Wait(500)
                obj = NetToVeh(obj)
                AttachEntityToEntity(obj, trailer, 0, 0, -7.7, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -7.7, -0.65, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 'object' then
                obj = NetToObj(obj)
                AttachEntityToEntity(obj, trailer, 4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 2, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 4, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 2, true) end
                bussy = false
            end
        else
            while not NetworkDoesNetworkIdExist(obj) do Wait(10)  end 
            obj = NetToObj(obj)
            DetachEntity(obj)
            trailer = NetToVeh(trailer)
            SetEntityCollision(obj, false, false)
            Wait(50)
            
            if i == 1 then
                AttachEntityToEntity(obj, trailer, 0, 0, 8.0, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 8.0, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 2 then
                AttachEntityToEntity(obj, trailer, 0, 0, 5.7, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 5.7, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 3 then
                AttachEntityToEntity(obj, trailer, 0, 0, 3.3, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 3.3, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 4 then
                AttachEntityToEntity(obj, trailer, 0, 0, 0.9, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 0.9, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            end
            Wait(450)
            if i == 1 then
                AttachEntityToEntity(obj, trailer, 0, 0, 8.0, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 8.0, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 2 then
                AttachEntityToEntity(obj, trailer, 0, 0, 5.7, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 5.7, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 3 then
                AttachEntityToEntity(obj, trailer, 0, 0, 3.3, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 3.3, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 4 then
                AttachEntityToEntity(obj, trailer, 0, 0, 0.9, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) SetEntityCollision(obj, false, false) AttachEntityToEntity(obj, trailer, 0, 0, 0.9, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            end
        end
    elseif Lobby.tasktype == 'vehicle' then
        while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
        obj = NetToVeh(obj)
        trailer = NetToVeh(trailer)
        if i == 1 then
            AttachEntityToEntity(obj, trailer, 0, 0, 4.85, 0.84, 0.0, 0.0, 0.0, true, true, true, true, 1, true)
            while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, 4.85, 0.84, 0.0, 0.0, 0.0, true, true, true, true, 1, true) end
            FreezeEntityPosition(obj, true)
            SetVehicleTyreFixed(obj, 0)
            SetVehicleTyreFixed(obj, 1)
            SetVehicleTyreFixed(obj, 2)
            SetVehicleTyreFixed(obj, 3)
            SetVehicleTyreFixed(obj, 4)
            SetEntityCoordsNoOffset(obj, GetEntityCoords(obj).x, GetEntityCoords(obj).y, GetEntityCoords(obj).z+0.4)
            SetEntityVelocity(veh, 0.0, 0.0, 0.0)
        elseif i == 2 then
            AttachEntityToEntity(obj, trailer, 0, 0, 0.25, 0.95, -3.5, 0.0, 0.0, true, true, true, true, 1, true)
            while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, 0.25, 0.95, -3.5, 0.0, 0.0, true, true, true, true, 1, true) end
            FreezeEntityPosition(obj, true)
            SetVehicleTyreFixed(obj, 0)
            SetVehicleTyreFixed(obj, 1)
            SetVehicleTyreFixed(obj, 2)
            SetVehicleTyreFixed(obj, 3)
            SetVehicleTyreFixed(obj, 4)
            SetEntityCoordsNoOffset(obj, GetEntityCoords(obj).x, GetEntityCoords(obj).y, GetEntityCoords(obj).z+0.4)
        elseif i == 3 then
            AttachEntityToEntity(obj, trailer, 0, 0, -4.7, 1.1, 3.0, 0.0, 0.0, true, true, true, true, 1, true)
            while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -4.7, 1.1, 3.0, 0.0, 0.0, true, true, true, true, 1, true) end
            FreezeEntityPosition(obj, true)
            SetVehicleTyreFixed(obj, 0)
            SetVehicleTyreFixed(obj, 1)
            SetVehicleTyreFixed(obj, 2)
            SetVehicleTyreFixed(obj, 3)
            SetVehicleTyreFixed(obj, 4)
            SetEntityCoordsNoOffset(obj, GetEntityCoords(obj).x, GetEntityCoords(obj).y, GetEntityCoords(obj).z+0.4)
        end
    elseif Lobby.tasktype == 'container' then
        if i == 'object' then
            while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
            SetForkliftForkHeight(obj, 1.0)
            SetEntityCoordsNoOffset(obj, GetEntityCoords(obj))
            SetEntityVelocity(obj, 0.0, 0.0, 0.0)
            Wait(75)
            while not NetworkDoesNetworkIdExist(trailer) do Wait(10) end 
            trailer = NetToVeh(trailer)
            obj = NetToObj(obj)
            AttachEntityToEntity(obj, trailer, 17, 3.35, -1.25, -2.65, 0.0, 0.0, 90.0, true, true, false, true, 1, true)
            while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 17, 3.35, -1.25, -2.65, 0.0, 0.0, 90.0, true, true, false, true, 1, true) end
            bussy = false
        else
            while not NetworkDoesNetworkIdExist(obj) do Wait(10) end 
            obj = NetToObj(obj)
            DetachEntity(obj)
            trailer = NetToVeh(trailer)
            SetEntityCollision(obj, false, false)
            Wait(50)

            if i == 1 then
                AttachEntityToEntity(obj, trailer, 0, 0, 4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, 4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 2 then
                AttachEntityToEntity(obj, trailer, 0, 0, -4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            end
            Wait(450)
            if i == 1 then
                AttachEntityToEntity(obj, trailer, 0, 0, 4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, 4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            elseif i == 2 then
                AttachEntityToEntity(obj, trailer, 0, 0, -4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                while not IsEntityAttached(obj) do Wait(50) AttachEntityToEntity(obj, trailer, 0, 0, -4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true) end
            end
        end
    end
end)

local attached = false
attached_object = 0
notifyAttim = false

function TaskThread()
    CreateThread(function()
        SendNUIMessage({
            action = 'cooldown',
            cooldown = Config.Cooldown,
        })

        if not notifyAttim then
            SendNUIMessage({
                action = 'cooldown2',
                cooldown2 = Config.FirstStep,
            })
            Config.Notify(Locs.firstStep, 'error')
            notifyAttim = true
        end

        SetTimeout(1000 * 60 * Config.FirstStep, function()
            if not Lobby or not Lobby.trucks or #Lobby.trucks < 1 then return end

            if (Lobby.tasktype == 'container' and Lobby.current_task >= 2) or (Lobby.tasktype == 'cargo' and Lobby.current_task >= 3) or (Lobby.tasktype == 'vehicle' and Lobby.current_task >= 2) then
                return false
            end

            for k, v in pairs(Lobby.trucks) do
                for x, y in pairs (Config.TruckCoords) do
                    while not NetworkDoesNetworkIdExist(v) do 
                        Wait(10) 
                    end 

                    local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                    if vehicle == 0 then return TriggerServerEvent(_e('delete:server'), Lobby.lobbyid) end

                    if vehicle ~= NetToVeh(v) then return TriggerServerEvent(_e('delete:server'), Lobby.lobbyid) end

                    local coords = GetEntityCoords(vehicle)

                    local distance = #(vector3(y.x, y.y, y.z) - coords)
                    
                    if distance < 100 then
                        TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
                    end
                end
            end
        end)

        while true do
            Wait(0)
            local ped = PlayerPedId()
            if not bussy and Lobby ~= nil then
                if Lobby.current_task == 1 then
                    if Lobby.tasktype == 'vehicle' then
                        if Lobby.trailers?[1] then
                            while not NetworkDoesNetworkIdExist(Lobby.trailers[1].netid) do Wait(10) end 
                            SetVehicleDoorOpen(NetToVeh(Lobby.trailers[1].netid), 5, false, true)
                            if Lobby.trailers?[2] then
                                while not NetworkDoesNetworkIdExist(Lobby.trailers[2].netid) do Wait(10) end 
                                SetVehicleDoorOpen(NetToVeh(Lobby.trailers[2].netid), 5, false, true)
                            end
                        end
                        for k,v in pairs(Lobby.trailerobjects) do
                            for i=1, #Lobby.trailerobjects[k], 1 do
                                if not Lobby.trailerobjects[k][i].loaded then
                                    Lobby.trailerobjects[k][i].netid = tonumber(Lobby.trailerobjects[k][i].netid)
                                    local veh = NetToVeh(Lobby.trailerobjects[k][i].netid)
                                    local coords = GetEntityCoords(veh)
                                    SetEntityVisible(veh, false, false)
                                    SetEntityCollision(veh, false, true)
                                    DrawMarker(20, coords.x ,coords.y, coords.z+0.6, 0, 0.50, 0, 0, 0, 0, .6,.6,.6, 255, 165, 0, 200, 1, 0.10, 0, 1, 0, 0.0, 0)
                                    local myveh = GetVehiclePedIsIn(ped)
    
                                    if myveh and IsPedInAnyVehicle(cache.ped) then
                                        local trailer, trailerid = GetClosestTrailer()
                                        if trailer then
                                            while not NetworkDoesNetworkIdExist(Lobby.trailerobjects[k]?[Lobby.trailers[trailerid].trailer_task]?.netid) do Wait(10) end 
                                            local veh2 = NetToVeh(Lobby.trailerobjects[k]?[Lobby.trailers[trailerid].trailer_task]?.netid)
                                            local dist = #(GetEntityCoords(veh2) - GetEntityCoords(ped))
                                            if dist <= 1.0 then
                                                SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                                TaskLeaveAnyVehicle(ped)
                                                SetVehicleDoorsShut(myveh, true)
                                                local coords = GetModelDimensions(GetEntityModel(trailer))
                                                local position = GetOffsetFromEntityInWorldCoords(trailer, coords.x-.8, coords.y-2.25, coords.z+1.5)
                                                SetEntityCoords(ped, position.x, position.y, position.z)
                                                TriggerServerEvent(_e('server-attachobject'), Lobby.trailers[trailerid].trailer_task, VehToNet(myveh), VehToNet(trailer))
                                                Lobby.trailers[trailerid].trailer_task += 1
                                                TriggerServerEvent(_e('migrateCurrentObjectValue'))
                                                TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailers', trailerid, 'trailer_task', Lobby.trailers[trailerid].trailer_task)
                                                TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailerobjects', k, i, true)
                                                local max = 3
                                                if Lobby.current_object == max then
                                                    TriggerServerEvent(_e('migrateCurrentTaskValue'))
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    elseif Lobby.tasktype == 'cargo' then
                        if Lobby.trailers?[1] then
                            while not NetworkDoesNetworkIdExist(Lobby.trailers[1].netid) do Wait(10) end 
                            if Lobby.trailers?[1] then
                                SetEntityVelocity(NetToVeh(Lobby.trailers[1].netid), 0.0, 0.0, 0.0)
                                if Lobby.trailers?[2] then
                                    while not NetworkDoesNetworkIdExist(Lobby.trailers[2].netid) do Wait(10) end 
                                    SetEntityVelocity(NetToVeh(Lobby.trailers[2].netid), 0.0, 0.0, 0.0)
                                end
                            end
                        end
                        for k,v in pairs(Lobby.trailerobjects) do
                            for i=1, #Lobby.trailerobjects[k], 1 do
                                if not Lobby.trailerobjects[k][i].loaded then
                                    while not NetworkDoesNetworkIdExist(Lobby.trailerobjects[k][i].netid) do Wait(10) end 
                                    local obj = NetToObj(Lobby.trailerobjects[k][i].netid)
                                    local coords = GetEntityCoords(obj)
                                    SetEntityVisible(obj, false, false)
                                    SetEntityCollision(obj, false, false)

                                    local myveh = GetVehiclePedIsIn(ped)

                                    if checkForklift(myveh) then
                                        if not attached then
                                            local trailer, trailerid = GetClosestTrailer()
                                            if not trailer then
                                                local obj2, netid = GetObject(myveh)
                                                if obj2 ~= 0 then
                                                    if DoesEntityExist(myveh) and DoesEntityExist(obj2) then
                                                        attached = true
                                                        TriggerServerEvent(_e('server:syncDraws'), netid, false)
                                                        attached_object = obj2
                                                        TriggerServerEvent(_e('server-attachobject'), 'object', netid, VehToNet(myveh))
                                                        bussy = true
                                                    end
                                                end
                                            end
                                        else
                                            if not Lobby.trailerobjects[k][i].loaded then
                                                local xobj = obj
                                                local trailer, trailerid = GetClosestTrailer()
                                                if trailer then
                                                    local coords = GetModelDimensions(GetEntityModel(myveh))
                                                    local position = GetOffsetFromEntityInWorldCoords(myveh, coords.x+.65, coords.y+4, coords.z+0.7)
                                                    local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(xobj))
                                                    if dist < 1.8 and IsEntityAttached(xobj) then
                                                        Lobby.trailerobjects[k][i].loaded = true
                                                        bussy = true
                                                        DetachEntity(attached_object)
                                                        TriggerServerEvent(_e('server:syncDraws'), ObjToNet(xobj), false)
                                                        TriggerServerEvent(_e('server-attachobject'), Lobby.trailerobjects[k][i].id, ObjToNet(attached_object), VehToNet(trailer), true)
                                                        attached_object = 0
                                                        attached = false

                                                        TriggerServerEvent(_e('migrateCurrentObjectValue'))
                                                        local max = 4
                                                        if Lobby.current_object == max then
                                                            TriggerServerEvent(_e('migrateCurrentTaskValue'))
                                                        end
                                                        Wait(500)
                                                        bussy = false
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    elseif Lobby.tasktype == 'container' then
                        if Lobby.trailers?[1] then
                            while not NetworkDoesNetworkIdExist(Lobby.trailers[1].netid) do Wait(10) end 
                            if Lobby.trailers?[1] then
                                SetEntityVelocity(NetToVeh(Lobby.trailers[1].netid), 0.0, 0.0, 0.0)
                                if Lobby.trailers?[2] then
                                    while not NetworkDoesNetworkIdExist(Lobby.trailers[2].netid) do Wait(10) end 
                                    SetEntityVelocity(NetToVeh(Lobby.trailers[2].netid), 0.0, 0.0, 0.0)
                                end
                            end
                        end
                        for k,v in pairs(Lobby.trailerobjects) do
                            for i=1, #Lobby.trailerobjects[k], 1 do
                                if not Lobby.trailerobjects[k][i].loaded then
                                    while not NetworkDoesNetworkIdExist(Lobby.trailerobjects[k][i].netid) do Wait(10) end 
                                    local obj = NetToObj(Lobby.trailerobjects[k][i].netid)
                                    local coords = GetEntityCoords(obj)
                                    SetEntityVisible(obj, false, false)
                                    SetEntityCollision(obj, false, false)

                                    local myveh = GetVehiclePedIsIn(ped)

                                    if checkForklift(myveh) then
                                        if not attached then
                                            local trailer, trailerid = GetClosestTrailer()
                                            if not trailer then
                                                local obj2, netid = GetObject(myveh)
                                                if obj2 ~= 0 then
                                                    if DoesEntityExist(myveh) and DoesEntityExist(obj2) then
                                                        attached = true
                                                        TriggerServerEvent(_e('server:syncDraws'), netid, false)
                                                        attached_object = obj2
                                                        TriggerServerEvent(_e('server-attachobject'), 'object', netid, VehToNet(myveh))
                                                        bussy = true
                                                    end
                                                end
                                            end
                                        else
                                            if not Lobby.trailerobjects[k][i].loaded then
                                                local xobj = obj
                                                local trailer, trailerid = GetClosestTrailer()
                                                if trailer then
                                                    local coords = GetModelDimensions(GetEntityModel(myveh))
                                                    local position = GetOffsetFromEntityInWorldCoords(myveh, coords.x+3.5, coords.y+10.0, coords.z+1)
                                                    local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(xobj))
                                                    if dist < 1.8 and IsEntityAttached(xobj) then
                                                        Lobby.trailerobjects[k][i].loaded = true
                                                        bussy = true
                                                        DetachEntity(attached_object)
                                                        TriggerServerEvent(_e('server:syncDraws'), ObjToNet(xobj), false)
                                                        TriggerServerEvent(_e('server-attachobject'), Lobby.trailerobjects[k][i].id, ObjToNet(attached_object), VehToNet(trailer), true)
                                                        attached_object = 0
                                                        attached = false

                                                        TriggerServerEvent(_e('migrateCurrentObjectValue'))
                                                        local max = 2
                                                        if Lobby.current_object == max then
                                                            TriggerServerEvent(_e('migrateCurrentTaskValue'))
                                                        end
                                                        Wait(500)
                                                        bussy = false
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                elseif Lobby.current_task == 2 then
                    if Lobby.tasktype == 'vehicle' then
                        if Lobby.trailers?[1] then
                            SetVehicleDoorShut(NetToVeh(Lobby.trailers[1].netid), 5, true)
                            if Lobby.trailers?[2] then
                                SetVehicleDoorShut(NetToVeh(Lobby.trailers[2].netid), 5, true)
                            end
                        end

                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1] - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.VehicleDeliveryLocation[Lobby.difficulty][1].z+1.7, 0.0, 0.50, 0, .0, 1, 7, 1.7, 1.7, 2.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 0)
                     
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                bussy = true
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                if driverPed == PlayerPedId() then
                                    SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                    TaskLeaveAnyVehicle(PlayerPedId())
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'))
                                end
                                Wait(2000)
                                bussy = false
                            end
                        end
                    elseif Lobby.tasktype == 'cargo' then
                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        if checkForklift(myveh) then
                            local trailer, trailerid = GetClosestTrailer()
                            if trailer then
                                local which = Lobby.trailers[trailerid].trailer_task
                                local coords = GetModelDimensions(GetEntityModel(trailer))
                                local pedcoords = GetEntityCoords(PlayerPedId())
                                if which == 1 or which == 3 then
                                    local position = GetOffsetFromEntityInWorldCoords(trailer, coords.x+1.8, coords.y+6.0, coords.z+1.7)
                                    DrawMarker(20, position.x, position.y, position.z+0.6, 0, 0.50, 0, 0, 0, 0, 0.6, 0.6, 0.6, 255, 165, 0, 200, 1, 0.10, 0, 1, 0, 0.0, 0)
                                    local dist = #(vector3(position.x, position.y, position.z) - vector3(pedcoords.x, pedcoords.y, pedcoords.z))

                                    if dist < 2.0 then
                                        bussy = true
                                        Lobby.trailers[trailerid].trailer_task += 1
                                        TriggerServerEvent(_e('server-attachobject'), 'forklift1', VehToNet(myveh), VehToNet(trailer))
                                        TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailers', trailerid, 'trailer_task', Lobby.trailers[trailerid].trailer_task)
                                        TriggerServerEvent(_e('updateLobbyForkliftAttach'))
                                        TaskLeaveAnyVehicle(PlayerPedId())
                                        SetEntityCoordsNoOffset(forklift, GetEntityCoords(myveh))
                                        SetEntityVelocity(forklift, 0.0, 0.0, 0.0)
                                        Wait(2000)
                                        bussy = false
                                    end
                                elseif which == 2 or which == 4 then
                                    local position = GetOffsetFromEntityInWorldCoords(trailer, coords.x+1.8, coords.y+1.7, coords.z+1.7)
                                    DrawMarker(20, position.x, position.y, position.z+0.6, 0, 0.50, 0, 0, 0, 0, 0.6, 0.6, 0.6, 255, 165, 0, 200, 1, 0.10, 0, 1, 0, 0.0, 0)
                                    local dist = #(vector3(position.x, position.y, position.z) - vector3(pedcoords.x, pedcoords.y, pedcoords.z))

                                    if dist < 2.0 then
                                        bussy = true
                                        Lobby.trailers[trailerid].trailer_task += 1
                                        TriggerServerEvent(_e('server-attachobject'), 'forklift2', VehToNet(myveh), VehToNet(trailer))
                                        TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailers', trailerid, 'trailer_task', Lobby.trailers[trailerid].trailer_task)
                                        TriggerServerEvent(_e('updateLobbyForkliftAttach'))
                                        TaskLeaveAnyVehicle(PlayerPedId())
                                        SetEntityCoordsNoOffset(forklift, GetEntityCoords(myveh))
                                        SetEntityVelocity(forklift, 0.0, 0.0, 0.0)
                                        Wait(2000)
                                        bussy = false
                                    end
                                end
                            end
                        end
                    elseif Lobby.tasktype == 'container' then
                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1] - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.ContainerDeliveryLocation[Lobby.difficulty][1].z+1.7, 0.0, 0.50, 0, .0, 1, 7, 1.7, 1.7, 2.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 00)
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                TaskLeaveAnyVehicle(PlayerPedId())
                                if driverPed == PlayerPedId() then
                                    bussy = true
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'))
                                end
                                Wait(2000)
                                bussy = false
                            end
                        end
                    end
                elseif Lobby.current_task == 3 then
                    if Lobby.tasktype == 'vehicle' then
                        if Lobby.trailers?[1] then
                            SetVehicleDoorOpen(NetToVeh(Lobby.trailers[1].netid), 5, false, true)
                            if Lobby.trailers?[2] then
                                SetVehicleDoorOpen(NetToVeh(Lobby.trailers[2].netid), 5, false, true)
                            end
                        end

                        local myveh = GetVehiclePedIsIn(PlayerPedId())

                        local max = 3 
                        for i=1, max, 1 do
                            local table = Config.DeliveryLocations.Vehicles[Lobby.difficulty]
                            if not table[i].loaded then
                                DrawMarker(20, table[i].coords.x, table[i].coords.y, table[i].coords.z+1.5, 0, 0.50, 0, 0, 0, 0, .6,.6,.6, 255, 165, 0, 200, 1, 0.10, 0, 1, 0, 0.0, 0)
                                if IsPedInAnyVehicle(ped) then
                                    local dist = #(GetEntityCoords(PlayerPedId()) - vector3(table[i].coords.x, table[i].coords.y, table[i].coords.z))
                                    if dist < 1.5 then
                                        bussy = true
                                        FreezeEntityPosition(myveh, true)
                                        SetEntityCoords(myveh, table[i].coords.x, table[i].coords.y, table[i].coords.z)
                                        SetEntityHeading(myveh, table[i].coords.w)
                                        TaskLeaveAnyVehicle(PlayerPedId())
                                        SetVehicleDoorsLocked(myveh, 10)
                                        SetVehicleDoorsShut(myveh, true)
                                        TriggerServerEvent(_e('migrateDeliveredObjectValue'), table[i].unique_id)
                                        Wait(2000)
                                        bussy = false
                                    end
                                end
                            end
                        end
                    elseif Lobby.tasktype == 'cargo' then
                        for k,v in pairs(Lobby.forklifts) do
                            if v then
                                local fork = NetToVeh(v)

                            end
                        end

                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1] - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].x, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].y, Config.DeliveryLocations.DeliveryLocation[Lobby.difficulty][1].z+1.7, 0.0, 0.50, 0, .0, 1, 7, 1.7, 1.7, 2.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 0)
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                bussy = true
                                SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                TaskLeaveAnyVehicle(PlayerPedId())
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                if driverPed == PlayerPedId() then
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'))
                                end
                                Wait(2000)
                                bussy = false
                            end
                        end
                    elseif Lobby.tasktype == 'container' then                        
                        for k,v in pairs(Lobby.delivery_objects) do
                            while not NetworkDoesNetworkIdExist(v.netid) do Wait(10) end 
                            local obj = NetToObj(v.netid)
                            SetEntityCollision(obj, false, true)
                            SetEntityVisible(obj, false, false)
                            FreezeEntityPosition(obj, true)
                        end

                        local myveh = GetVehiclePedIsIn(ped)

                        if checkForklift(myveh) then
                            if not attached then
                                local trailer, trailerid = GetClosestTrailer()
                                if trailer then
                                    local obj2, netid = GetObject2(myveh)
                                    if obj2 ~= 0 then
                                        if DoesEntityExist(myveh) and DoesEntityExist(obj2) then
                                            bussy = true
                                            attached = true
                                            TriggerServerEvent(_e('server:syncDraws'), netid, false)
                                            attached_object = obj2
                                            TriggerServerEvent(_e('server-attachobject2'), 'object', netid, VehToNet(myveh))
                                        end
                                    end
                                end
                            else
                                if GetEntityAttachedTo(attached_object) ~= myveh then
                                    TriggerServerEvent(_e('server-attachobject2'), 'object', ObjToNet(attached_object), VehToNet(myveh))
                                    Wait(350)
                                end

                                for k,v in pairs(Lobby.delivery_objects) do
                                    if not v.loaded then
                                        while not NetworkDoesNetworkIdExist(v.netid) do Wait(10) end
                                        local obj = NetToObj(v.netid)
                                        local coords = GetModelDimensions(GetEntityModel(myveh))
                                        local position = GetOffsetFromEntityInWorldCoords(myveh, coords.x+3.5, coords.y+10.0, coords.z+1)
                                        local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(obj))

                                        if dist < 1.8 then
                                            bussy = true
                                            TriggerServerEvent(_e('server:syncDraws'), v.netid, false, true, k)
                                            DetachEntity(attached_object)
                                            local co = GetEntityCoords(obj)
                                            local he = GetEntityHeading(obj)
                                            Wait(50)
                                            SetEntityCoords(attached_object, co.x, co.y, co.z)
                                            SetEntityHeading(co, he)
                                            attached_object = 0
                                            attached = false
                                            TriggerServerEvent(_e('migrateDeliveredObjectValue'))
                                            Wait(1000)
                                            bussy = false
                                        end
                                    end
                                end
                            end
                        end
                    end
                elseif Lobby.current_task == 4 then
                    if Lobby.tasktype == 'vehicle' then
                        if Lobby.trailers?[1] then
                            SetVehicleDoorShut(NetToVeh(Lobby.trailers[1].netid), 5, true)
                            if Lobby.trailers?[2] then
                                SetVehicleDoorShut(NetToVeh(Lobby.trailers[2].netid), 5, true)
                            end
                        end

                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z) - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z+1.7, 0.0, 0.50, 0, .0, 1, 7, 1.7, 1.7, 2.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 0)
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                TaskLeaveAnyVehicle(PlayerPedId())
                                FreezeEntityPosition(myveh, true)
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                if driverPed == PlayerPedId() then
                                    bussy = true
                                    Lobby.current_task += 1
                                    SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'), true)
                                    Wait(2000)
                                    bussy = false
                                end
                                return
                            end
                        end
                    elseif Lobby.tasktype == 'cargo' then
                        for k,v in pairs(Lobby.delivery_objects) do
                            while not NetworkDoesNetworkIdExist(v.netid) do Wait(10) end 
                            local obj = NetToObj(v.netid)
                            SetEntityCollision(obj, false, true)
                            SetEntityVisible(obj, false, false)
                            FreezeEntityPosition(obj, true)
                        end

                        local myveh = GetVehiclePedIsIn(ped)

                        if checkForklift(myveh) then
                            if not attached then
                                local trailer, trailerid = GetClosestTrailer()
                                if trailer then
                                    local obj2, netid = GetObject2(myveh)
                                    if obj2 ~= 0 then
                                        if DoesEntityExist(myveh) and DoesEntityExist(obj2) then
                                            bussy = true
                                            attached = true
                                            TriggerServerEvent(_e('server:syncDraws'), netid, false)
                                            attached_object = obj2
                                            TriggerServerEvent(_e('server-attachobject2'), 'object', netid, VehToNet(myveh))
                                        end
                                    end
                                end
                            else
                                if GetEntityAttachedTo(attached_object) ~= myveh then
                                    TriggerServerEvent(_e('server-attachobject2'), 'object', ObjToNet(attached_object), VehToNet(myveh))
                                    Wait(350)
                                end

                                for k,v in pairs(Lobby.delivery_objects) do
                                    if not v.loaded then
                                        while not NetworkDoesNetworkIdExist(v.netid) do Wait(10) end
                                        local obj = NetToObj(v.netid)
                                        local coords = GetModelDimensions(GetEntityModel(myveh))
                                        local position = GetOffsetFromEntityInWorldCoords(myveh, coords.x+.65, coords.y+4, coords.z+0.7)
                                        local dist = #(vector3(position.x, position.y, position.z) - GetEntityCoords(obj))

                                        if dist < 1.0 then
                                            bussy = true
                                            TriggerServerEvent(_e('server:syncDraws'), v.netid, false, true, k)
                                            DetachEntity(attached_object)
                                            local co = GetEntityCoords(obj)
                                            Wait(50)
                                            SetEntityCoords(attached_object, co.x, co.y, co.z)
                                            attached_object = 0
                                            attached = false
                                            TriggerServerEvent(_e('migrateDeliveredObjectValue'))
                                            Wait(1000)
                                            bussy = false
                                        end
                                    end
                                end
                            end
                        end
                    elseif Lobby.tasktype == 'container' then
                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z) - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z-1, 220.0, 220.0, 0, 90.0, 0, 0, 2.0, 1.0, 7.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 0)
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                TaskLeaveAnyVehicle(PlayerPedId())
                                FreezeEntityPosition(myveh, true)
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                if driverPed == PlayerPedId() then
                                    bussy = true
                                    SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'), true)
                                    Wait(2500)
                                    bussy = false
                                end
                            end
                        end
                    end
                elseif Lobby.current_task == 5 then
                    if Lobby.tasktype == 'cargo' then
                        local myveh = GetVehiclePedIsIn(PlayerPedId())
                        local dist = #(vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z) - GetEntityCoords(myveh))
                        local first = GetEntityCoords(myveh)
                        local second = vector3(Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z)
                        local dist =  math.floor(255-(#(first-second)*20))
                        local r = 255-dist
                        local b = 0
                        DrawMarker(30, Config.DeliveryLocations.FinishLocation[1].x, Config.DeliveryLocations.FinishLocation[1].y, Config.DeliveryLocations.FinishLocation[1].z-1, 220.0, 220.0, 0, 90.0, 0, 0, 2.0, 1.0, 7.6, r, dist, b, 255, 0, 0, 0, 0, 0, 0.0, 0)
                        if IsPedInAnyVehicle(ped) then
                            if dist >= 240 then
                                TaskLeaveAnyVehicle(PlayerPedId())
                                FreezeEntityPosition(myveh, true)
                                local driverPed = GetPedInVehicleSeat(myveh, -1)
                                if driverPed == PlayerPedId() then
                                    Lobby.current_task += 1
                                    bussy = true
                                    SetEntityVelocity(myveh, 0.0, 0.0, 0.0)
                                    TriggerServerEvent(_e('migrateDeliveredTruckValue'), true)
                                    Wait(2500)
                                    bussy = false
                                end
                                return
                            end
                        end
                    end
                end
                if not jobstarted then break end
            end
        end
    end)
end

RegisterNetEvent(_e('updatevehicles'), function()
    Wait(500)
    for k,v in pairs(Lobby.objects) do
        while not NetworkDoesNetworkIdExist(v) do Wait(10) end 
        local veh = NetToVeh(v)
        SetEntityCollision(veh, false, false)
        FreezeEntityPosition(veh, true)
        SetVehicleTyreFixed(veh, 0)
        SetVehicleTyreFixed(veh, 1)
        SetVehicleTyreFixed(veh, 2)
        SetVehicleTyreFixed(veh, 3)
        SetVehicleTyreFixed(veh, 4)
        -- SetEntityCoordsNoOffset(veh, GetEntityCoords(veh).x, GetEntityCoords(veh).y, GetEntityCoords(veh).z+0.4)
        SetEntityVelocity(veh, 0.0, 0.0, 0.0)
        DetachEntity(veh)
        FreezeEntityPosition(veh, false)
        SetEntityCollision(veh, true, true)
        SetVehicleTyreFixed(veh, 0)
        SetVehicleTyreFixed(veh, 1)
        SetVehicleTyreFixed(veh, 2)
        SetVehicleTyreFixed(veh, 3)
        SetVehicleTyreFixed(veh, 4)
    end
end)

RegisterNetEvent(_e('update-deliverylocation-config'), function(i)
    Config.DeliveryLocations.Vehicles[Lobby.difficulty][i].loaded = true
end)

local function AttachTrailerObj(trailer, type)
    local createdobjects = {}
    local createdobjectsnet = {}
    local trailercoords = GetEntityCoords(trailer)
    NetworkRegisterEntityAsNetworked(trailer)
    NetworkSetEntityInvisibleToNetwork(trailer, false)
    local trnet = VehToNet(trailer)
    while not NetworkDoesNetworkIdExist(trnet) do NetworkRegisterEntityAsNetworked(trailer) trnet = VehToNet(trailer) Wait(10) end 
    SetNetworkIdExistsOnAllMachines(trnet, true)
    SetNetworkIdCanMigrate(trnet, true)

    if type == 'vehicle' then
        local model = 'sultan'
        lib.requestModel(model)
        for i=1, 3, 1 do
            local veh = CreateVehicle(model, trailercoords.x, trailercoords.y, trailercoords.z+5, 30, true, false)
            SetFuel(veh)
            NetworkRegisterEntityAsNetworked(veh)
            NetworkSetEntityInvisibleToNetwork(veh, false)
            local vehnet = VehToNet(veh)
            SetNetworkIdExistsOnAllMachines(vehnet, true)
            SetNetworkIdCanMigrate(vehnet, true)
            while not NetworkDoesNetworkIdExist(vehnet) do NetworkRegisterEntityAsNetworked(veh) vehnet = VehToNet(veh) Wait(10) end 
            SetModelAsNoLongerNeeded(model)
            createdobjects[#createdobjects+1] = veh
            createdobjectsnet[#createdobjectsnet+1] = {
                netid = vehnet,
                loaded = false
            }
            Wait(50)
        end

        for i=1, #createdobjects, 1 do
            SetEntityCollision(createdobjects[i], false, true)
            if i == 1 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 4.85, 0.84, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 2 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 0.25, 0.95, -3.5, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 3 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, -4.85, 1.1, 3.5, 0.0, 0.0, true, true, false, true, 1, true)
            end
        end
    elseif type == 'cargo' then
        local model = '3fe_lj_woodbox'
        lib.requestModel(model)
        for i=1, 4, 1 do
            local obj = CreateObject(model, trailercoords.x, trailercoords.y, trailercoords.z+5, true, false)
            NetworkRegisterEntityAsNetworked(obj)
            NetworkSetEntityInvisibleToNetwork(obj, false)
            local objnet = ObjToNet(obj)
            while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
            SetNetworkIdExistsOnAllMachines(objnet, true)
            SetNetworkIdCanMigrate(objnet, true)
            TriggerServerEvent(_e('server:syncDraws'), objnet, true)
            SetModelAsNoLongerNeeded(model)
            createdobjects[#createdobjects+1] = obj
            createdobjectsnet[#createdobjectsnet+1] = {
                netid = objnet,
                loaded = false,
                id = #createdobjectsnet+1
            }
            Wait(50)
        end

        for i=1, #createdobjects, 1 do
            SetEntityCollision(createdobjects[i], false, false)
            if i == 1 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 8.0, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 2 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 5.7, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 3 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 3.3, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 4 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 0.9, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            end
        end

        if not created3 then
            created3 = true
            local model = 'forklift'
            lib.requestModel(model)
            while Lobby.members == nil do Wait(0) end
            for i=1, #Lobby.members, 1 do
                local veh = CreateVehicle(model, Config.ForkliftCoords[i].x, Config.ForkliftCoords[i].y, Config.ForkliftCoords[i].z, 30, true, false)
                SetVehicleNumberPlateText(veh, 'FORKLIF'..i)
                SetFuel(veh)
                NetworkRegisterEntityAsNetworked(veh)
                NetworkSetEntityInvisibleToNetwork(veh, false)
                SetEntityHeading(veh, Config.ForkliftCoords[i].w)
                local vehnet = VehToNet(veh)
                while not NetworkDoesNetworkIdExist(vehnet) do NetworkRegisterEntityAsNetworked(veh) vehnet = VehToNet(veh) Wait(0) end 
                SetNetworkIdExistsOnAllMachines(vehnet, true)
                SetNetworkIdCanMigrate(vehnet, true)
                SetModelAsNoLongerNeeded(model)
                createdforkliftnet[#createdforkliftnet+1] = vehnet
                TriggerServerEvent(_e('updateForklifts'), createdforkliftnet)
            end
        end
    elseif type == 'container' then
        local model = 'prop_container_03a'
        lib.requestModel(model)
        for i=1, 2, 1 do
            local obj = CreateObject(model, trailercoords.x, trailercoords.y, trailercoords.z+5, true, false)
            NetworkRegisterEntityAsNetworked(obj)
            NetworkSetEntityInvisibleToNetwork(obj, false)
            local objnet = ObjToNet(obj)
            while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
            SetNetworkIdExistsOnAllMachines(objnet, true)
            SetNetworkIdCanMigrate(objnet, true)
            TriggerServerEvent(_e('server:syncDraws'), objnet, true)
            SetModelAsNoLongerNeeded(model)
            createdobjects[#createdobjects+1] = obj
            createdobjectsnet[#createdobjectsnet+1] = {
                netid = objnet,
                loaded = false,
                id = #createdobjectsnet+1
            }
            Wait(50)
        end

        for i=1, #createdobjects, 1 do
            SetEntityCollision(createdobjects[i], false, false)
            if i == 1 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, 4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            elseif i == 2 then
                AttachEntityToEntity(createdobjects[i], trailer, 0, 0, -4.5, -1.25, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            end
        end
        
        if not created3 then
            created3 = true
            local model = 'handler'
            lib.requestModel(model)

            local max = 1

            for i=1, max, 1 do
                local veh = CreateVehicle(model, Config.ContainerForkliftCoords[i].x, Config.ContainerForkliftCoords[i].y, Config.ContainerForkliftCoords[i].z, 30, true, false)
                SetVehicleNumberPlateText(veh, 'FORKLIF'..i)
                
                NetworkRegisterEntityAsNetworked(veh)
                NetworkSetEntityInvisibleToNetwork(veh, false)
                SetEntityHeading(veh, Config.ContainerForkliftCoords[i].w)
                local vehnet = VehToNet(veh)
                while not NetworkDoesNetworkIdExist(vehnet) do NetworkRegisterEntityAsNetworked(veh) vehnet = VehToNet(veh) Wait(0) end 
                SetNetworkIdExistsOnAllMachines(vehnet, true)
                SetNetworkIdCanMigrate(vehnet, true)
                SetModelAsNoLongerNeeded(model)
                createdforkliftnet[#createdforkliftnet+1] = vehnet
                TriggerServerEvent(_e('updateForklifts'), createdforkliftnet)
            end
        end
    end
    TriggerServerEvent(_e('updateObjects'), createdobjectsnet, trnet)
end

local function createTaskVehicle(type)
    local function findClearSpawnCoord(coords)
        for _, v in pairs(coords) do
            if not IsAnyVehicleNearPoint(v.x, v.y, v.z, 25.0) then
                return vector4(v.x, v.y, v.z, v.w)
            end
        end
        return nil
    end

    local model = Config.Truck
    local trailermodel = Config.Trailer[1]
    if type == 'vehicle' then trailermodel = Config.Trailer[2] end

    lib.requestModel(model)
    lib.requestModel(trailermodel)

    local vehtable = {
        trucks = {},
        trailers = {}
    }
    
    local trucknumber = 1


    for i=1, trucknumber, 1 do
        local spawnPoint = findClearSpawnCoord(Config.TruckCoords)
        if not spawnPoint then return false end
        local veh = CreateVehicle(model, spawnPoint.x, spawnPoint.y, spawnPoint.z, spawnPoint.w, true, false)
        if not DoesEntityExist(veh) then return false end
    
        SetFuel(veh)
        local vehicleNetId = VehToNet(veh)
        SetEntityCoords(veh, spawnPoint.x, spawnPoint.y, spawnPoint.z)
        SetVehicleHasBeenOwnedByPlayer(veh, true)
        SetVehicleOnGroundProperly(veh)
        SetVehicleNeedsToBeHotwired(veh, false)
        if plate then
            SetVehicleNumberPlateText(veh, plate)
        end
        SetVehicleFuelLevel(veh, 100.0)
        SetVehicleDirtLevel(veh, 0.0)
        SetVehicleDeformationFixed(veh)
        SetModelAsNoLongerNeeded(model)
        vehtable.trucks[#vehtable.trucks+1] = vehicleNetId

        local trailer = CreateVehicle(trailermodel, spawnPoint.x-2, spawnPoint.y-2, spawnPoint.z, spawnPoint.w, true, false)
        if not DoesEntityExist(trailer) then return false end
        if type ~= 'vehicle' then FreezeEntityPosition(trailer, true) No1Trailer = trailer end
        local netId = NetworkGetNetworkIdFromEntity(trailer)
        SetNetworkIdCanMigrate(netId, false)

        local trailerNetId = VehToNet(trailer)
        while not NetworkDoesNetworkIdExist(trailerNetId) do NetworkRegisterEntityAsNetworked(trailer) trailerNetId = VehToNet(trailer) Wait(0) end 
        vehtable.trailers[#vehtable.trailers+1] = {
            trailer_task = 1,
            netid = trailerNetId
        }

        AttachVehicleToTrailer(veh, trailer, 1.1)
        AttachTrailerObj(trailer, type)

        CreateThread(function()
            while true do
                Wait(500)
        
                if DoesEntityExist(veh) and DoesEntityExist(trailer) then
                    if not IsVehicleAttachedToTrailer(veh) then
                        local distance = #(GetEntityCoords(veh) - GetEntityCoords(trailer))

                        if distance >= 30 then
                            Config.Notify(Locs.trailerBroke, 'error')
                            TriggerServerEvent(_e('delete:server'), Lobby.lobbyid)
                            break
                        end
                    end
                end
            end
        end)
        
    end

    return vehtable
end

local function SetupTaskObjects(taskType)
    if taskType == 'vehicle' then
        local createdobjects = {}
        local createdobjectsnet = {}

        local model = 'sultan'
        lib.requestModel(model)

        local max = 3

        for i=1, max, 1 do
            local veh = CreateVehicle(model, Config.ObjectCoords.Vehicles[i].x, Config.ObjectCoords.Vehicles[i].y, Config.ObjectCoords.Vehicles[i].z, 30, true, false)
            SetFuel(veh)
            SetEntityHeading(veh, Config.ObjectCoords.Vehicles[i].w)
            local vehnet = VehToNet(veh)
            while not NetworkDoesNetworkIdExist(vehnet) do NetworkRegisterEntityAsNetworked(veh) vehnet = VehToNet(veh) Wait(0) end 
            SetModelAsNoLongerNeeded(model)
            createdobjectsnet[#createdobjectsnet+1] = vehnet
        end

        TriggerServerEvent(_e('updateCurrentObjects'), createdobjectsnet)
    elseif taskType == 'cargo' then
        local createdobjects = {}
        local createdobjectsnet = {}

        local model = '3fe_lj_woodbox'
        lib.requestModel(model)

        local max = 4

        for i=1, max, 1 do
            local obj = CreateObject(model, Config.ObjectCoords.Cargos[i].x, Config.ObjectCoords.Cargos[i].y, Config.ObjectCoords.Cargos[i].z, true, false)
            local objnet = ObjToNet(obj)
            while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
            TriggerServerEvent(_e('server:syncDraws'), objnet, true)
            FreezeEntityPosition(obj, true)
            SetEntityHeading(obj, Config.ObjectCoords.Cargos[i].w)
            SetModelAsNoLongerNeeded(model)
            createdobjectsnet[#createdobjectsnet+1] = objnet
        end

        TriggerServerEvent(_e('updateCurrentObjects'), createdobjectsnet)
    elseif taskType == 'container' then
        local createdobjects = {}
        local createdobjectsnet = {}

        local model = 'prop_container_03a'
        lib.requestModel(model)

        local max = 2

        for i=1, max, 1 do
            local obj = CreateObject(model, Config.ObjectCoords.Containers[i].x, Config.ObjectCoords.Containers[i].y, Config.ObjectCoords.Containers[i].z, true, false)
            local objnet = ObjToNet(obj)
            while not NetworkDoesNetworkIdExist(objnet) do NetworkRegisterEntityAsNetworked(obj) objnet = ObjToNet(obj) Wait(0) end 
            TriggerServerEvent(_e('server:syncDraws'), objnet, true)
            FreezeEntityPosition(obj, true)
            SetEntityHeading(obj, Config.ObjectCoords.Containers[i].w)
            SetModelAsNoLongerNeeded(model)
            createdobjectsnet[#createdobjectsnet+1] = objnet
        end

        TriggerServerEvent(_e('updateCurrentObjects'), createdobjectsnet)
    end
end

local function SetupTask(taskType, unique_id)
    if Lobby == nil or Lobby.leader == nil then
        lib.callback(_e('server-create-lobby'), false, function(created, created_lobby)
            if created then Lobby = created_lobby end
            return SetupTask(taskType, unique_id)
        end, taskType, unique_id)
    end
    while Lobby == nil do Wait(0) end
    local leaderId = tonumber(Lobby.leader)
    local playerId = tonumber(GetPlayerServerId(PlayerId()))

    if leaderId and playerId and leaderId == playerId then
        lib.callback(_e('checkLevels'), false, function(data)
            if data then
                if not freez then
                    freez = true
                    local vehtable = createTaskVehicle(taskType)
                    if not vehtable then
                        Config.Notify(Locs.no_slot_for_task_veh, 'error')
                        Citizen.Wait(3000)
                        return SetupTask(taskType)
                    end
            
                    SetupTaskObjects(taskType)
                    SendNUIMessage({
                        action = 'close'
                    })
                    SetNuiFocus(false, false)
                    Citizen.Wait(777)
                    TriggerServerEvent(_e('server:OnTaskVehicleCreated'), vehtable, taskType, unique_id, Lobby.lobbyid)
                end
            else
                Config.Notify(string.format(Locs.thismissionisnotempty, name), 'error')
            end
        end, unique_id, taskType)
    else
        lib.callback(_e('server-create-lobby'), false, function(created, created_lobby)
            if created then Lobby = created_lobby end
            return SetupTask(taskType, unique_id)
        end, taskType, unique_id)
    end
end

function OpenTablet()
    if jobstarted then return end
    lib.callback(_e('get-rep'), false, function(rep, level, canOpen)
        if MissionStarted then
            SetNuiFocus(true, true)
            SendNUIMessage({
                action = 'open',
                data = Config.Tasks,
                rep = rep, 
                level = level
            })
        else
            if canOpen then
                SetNuiFocus(true, true)
                SendNUIMessage({
                    action = 'open',
                    data = Config.Tasks,
                    rep = rep, 
                    level = level
                })
            else
                Config.Notify(Locs.otherteamonmission, 'error')
            end
        end
    end)
end

RegisterNUICallback('close', function()
    SetNuiFocus(false, false)
end)

RegisterNUICallback('SelectJob', function(data, cb)
    local id = tonumber(data.id)
    local level = data.level
    local type = Config.Tasks[id].jobtype
    local unique_id = Config.Tasks[id].unique_id

    SetupTask(type, unique_id)
end)

RegisterNUICallback('GetLeaderBoard', function(_, cb)
    lib.callback(_e('get-leaderboard'), false, function(data)
        cb(data)
    end)
end)


local function CreateObjects(invissible)
    while Lobby.objects[1] == nil do Wait(0) end
    if Lobby.tasktype == 'vehicle1' or Lobby.tasktype == 'vehicle2' then
        for k,v in pairs(Lobby.objects) do
            while not NetworkDoesNetworkIdExist(v.entity) do Wait(10) end
            if NetworkDoesNetworkIdExist(v.entity) then
                TriggerServerEvent('vehiclekeys:client:SetOwner', v.plate)
                local object = NetworkGetEntityFromNetworkId(v.entity)
                SetEntityAsMissionEntity(object, true, true)
                if invissible then
                    SetEntityVisible(object, false, false)
                    SetEntityCollision(object, false, true)
                end
            end
        end
    else
        for k,v in pairs(Lobby.objects) do
            while not NetworkDoesNetworkIdExist(v) do Wait(10) end
            if NetworkDoesNetworkIdExist(v) then
                local object = NetworkGetEntityFromNetworkId(v)
                SetEntityAsMissionEntity(object, true, true)
                SetEntityCollision(object, false, true)
                if invissible then
                    SetEntityVisible(object, false, false)
                    SetEntityCollision(object, false, true)
                else
                    TriggerServerEvent('syncDraws', object, true)
                end
            end
        end
    end
end

RegisterNetEvent(_e('notify'), function(text, type)
    Config.Notify(text, type)
end)

function InfoState(bool, data)
    if not bool then
        for k,v in pairs(Config.DeliveryLocations.Vehicles) do
            for i=1, #v, 1 do
                v[i].loaded = false
            end
        end
    end

    SendNUIMessage({
        action = 'infostate',
        state = bool,
        data = data
    })
end RegisterNetEvent(_e('info-state'), InfoState)

function UpdateInfo(data)
    SendNUIMessage({
        action = 'updateinfo',
        data = data
    })
end RegisterNetEvent('0r-trucker-update-info', UpdateInfo)

RegisterNetEvent(_e('createramp'), function()
    lib.requestModel('3fe_carramp')
    local leaderId = tonumber(Lobby.leader)
    local playerId = tonumber(GetPlayerServerId(PlayerId()))
    if leaderId and playerId and leaderId == playerId then
        if Lobby.trailers?[1] then
            TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailers', 1, 'trailer_task', 1)
            while not NetworkDoesNetworkIdExist(Lobby.trailers[1].netid) do Wait(10) end
            local coords = GetModelDimensions(GetEntityModel(NetToVeh(Lobby.trailers[1].netid)))
            local position = GetOffsetFromEntityInWorldCoords(NetToVeh(Lobby.trailers[1].netid), coords.x+1.45, coords.y-2.7, coords.z+0.7)
            local ramp = CreateObject('3fe_carramp', -523.61, -2843.37, 6.0, true, false, false)
            SetEntityCollision(ramp, false, true)
            rampobjects[#rampobjects+1] = ramp
            FreezeEntityPosition(ramp, true)
            AttachEntityToEntity(ramp, NetToVeh(Lobby.trailers[1].netid), 0, 0, -3.25, -2.832, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
            Wait(500)
            SetEntityCollision(ramp, true, true)
            if Lobby.trailers?[2] then
                TriggerServerEvent(_e('updateLobbyKeyValue'), 'trailers', 2, 'trailer_task', 1)
                while not NetworkDoesNetworkIdExist(Lobby.trailers[2].netid) do Wait(10) end
                local coords = GetModelDimensions(GetEntityModel(NetToVeh(Lobby.trailers[2].netid)))
                local position = GetOffsetFromEntityInWorldCoords(NetToVeh(Lobby.trailers[2].netid), coords.x+1.45, coords.y-2.7, coords.z+0.7)
                local ramp = CreateObject('3fe_carramp', -523.61, -2843.37, 6.0, true, false, false)
                SetEntityCollision(ramp, false, true)
                rampobjects[#rampobjects+1] = ramp
                FreezeEntityPosition(ramp, true)
                AttachEntityToEntity(ramp, NetToVeh(Lobby.trailers[2].netid), 0, 0, -3.25, -2.832, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                Wait(500)
                SetEntityCollision(ramp, true, true)
            end
        end
    end
end)

function CreateForks()
    if not created then
        created = true
        local model = 'handler'
        lib.requestModel(model)

        createdforkliftnet = {}
        
        local max = 1 

        for i=1, max, 1 do
            local veh = CreateVehicle(model, Config.DeliveryLocations.ContainerForklifts[Lobby.difficulty][i].x, Config.DeliveryLocations.ContainerForklifts[Lobby.difficulty][i].y,Config.DeliveryLocations.ContainerForklifts[Lobby.difficulty][i].z, 30, true, false)
            SetFuel(veh)
            
            SetVehicleNumberPlateText(veh, 'FORKLIF'..i)
            SetEntityHeading(veh, Config.DeliveryLocations.ContainerForklifts[Lobby.difficulty][i].w)
            local vehnet = VehToNet(veh)
            while not NetworkDoesNetworkIdExist(vehnet) do Wait(0) end 
            SetModelAsNoLongerNeeded(model)
            createdforkliftnet[#createdforkliftnet+1] = vehnet
            TriggerServerEvent(_e('updateForklifts'), createdforkliftnet)
        end
    end
end