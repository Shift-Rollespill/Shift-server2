Core, FW = GetCore()

started = false
mission = false
missions = {
    vehicle = false,
    cargo = false,
    container = false
}

RegisterNetEvent(_e('server:mission'), function(x)
    mission = false
end)

lib.callback.register(_e('get-leaderboard'), function(source)
    local data = ExecuteSql("SELECT * FROM 0r_trucker ORDER BY level DESC, rep ASC")
    return data
end)

lib.callback.register(_e('get-rep'), function(source)
    if started or mission then
        return 0, false
    else
        local user = GetPlayer(source)
        local identifier = GetIdentifier(user)
        local data = ExecuteSql("SELECT * FROM 0r_trucker WHERE identifier = ?", {
            identifier
        })
        if data[1] then
            return data[1].rep, data[1].level, true
        else
            return 0,1, true
        end
    end
end)

function checkmission(mis)
    for k,_ in pairs(missions) do
        if missions[mis] then
            return false
        else
            return true
        end
    end
end

lib.callback.register(_e('checkLevels'), function(source, unique_id, taskType)
    local src = source
    local cando = true
    local plyid = 0
    local lobbyid = FindLobbyIdByUserId(src)
    
    if Lobby[lobbyid] and Lobby[lobbyid].members then
        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            if unique_id then
                if GetPlayerLevel(id) < Config.Tasks[unique_id].level then
                    cando = false
                    plyid = id
                end
            end
        end
    end

    if not cando then
        local ply = GetPlayer(plyid)
        local name = GetName(ply)
        Config.Notify(string.format(Locs.thismemberlevelisnotforthisjob, name), 'error', src)
        return false
    else
        if checkmission(taskType) then
            return true
        else
            return false
        end
    end
end)

lib.callback.register(_e('server-create-lobby'), function(source, type, unique_id)
    local src = source
    local created = OpenLobby(src, type, unique_id)
    
    local lobbyid = FindLobbyIdByUserId(src)
    return created, Lobby[lobbyid]
end)

RegisterServerEvent(_e('server-attachobject'), function(i, obj, trailer, loaded, k)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    local members = GetLobbyMembersById(src)

    if Lobby[lobbyid]?.tasktype == 'cargo' then
        if loaded then
            
            Lobby[lobbyid].trailerobjects[trailer][i].loaded = true
        end
    elseif Lobby[lobbyid]?.tasktype == 'container' then
        if loaded then
            Lobby[lobbyid].trailerobjects[trailer][i].loaded = true
        end
    end

    for _,id in pairs(members) do
        TriggerClientEvent(_e('client-attachobject'), id, i, obj, trailer)
    end
end)

RegisterServerEvent(_e('server-attachobject2'), function(i, obj, trailer, loaded)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    local members = GetLobbyMembersById(src)

    if Lobby[lobbyid].tasktype == 'cargo' then
        if loaded then
            Lobby[lobbyid].trailerobjects[i].loaded = true
        end
    elseif Lobby[lobbyid].tasktype == 'container' then
        if loaded then
            Lobby[lobbyid].trailerobjects[i].loaded = true
        end
    end

    for _,id in pairs(members) do
        TriggerClientEvent(_e('client-attachobject2'), id, i, obj, trailer)
    end
end)


function GetPlayerLevel(src) 
    local user = GetPlayer(src)
    local identifier = GetIdentifier(user)

    local data = ExecuteSql("SELECT level FROM 0r_trucker WHERE identifier = @identifier", { 
        ["@identifier"] = identifier 
    })

    if data[1] then
        return data[1].level
    else
        return 1
    end
end

RegisterServerEvent(_e('info-state'), function(src, bool, data)
    local members = GetLobbyMembersById(src)
    for _,id in pairs(members) do
        TriggerClientEvent(_e('info-state'), id, bool, data)
    end
end)

RegisterServerEvent(_e('server:syncDraws'), function(obj, bool, delete, k)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    local members = GetLobbyMembersById(src)
    
    if delete then
        table.remove(Lobby[lobbyid].delivery_objects, k)
    end

    for _,id in pairs(members) do
        TriggerClientEvent(_e('client:syncDraws'), id, obj, bool, delete)
    end
end)

RegisterServerEvent(_e('updateObjects'), function(objects, trailer)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        
        Lobby[lobbyid].trailerobjects[trailer] = objects

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true, false, true)
        end
    end
end)

RegisterServerEvent(_e('updateForklifts'), function(forklifts)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].forklifts = forklifts

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true, false, true)
        end
    end
end)

RegisterServerEvent(_e('server:OnTaskVehicleCreated'), function(table, tasktype, unique_id)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        if tasktype == 'vehicle' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '(0/3)'),
                info = Locs.LoadTruck
            })
        elseif tasktype == 'cargo' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '(0/4)'),
                info = Locs.LoadTruck
            })
        elseif tasktype == 'container' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '(0/2)'),
                info = Locs.LoadTruck
            })
        end
        UpdateLobby(lobbyid, 'difficulty', Config.Tasks[unique_id].difficulty)
        Lobby[lobbyid].tasktype = tasktype
        Lobby[lobbyid].trucks = table.trucks
        Lobby[lobbyid].trailers = table.trailers

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
        missions[tasktype] = true
    end
end)

RegisterServerEvent(_e('updateCurrentObjects'), function(table)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].objects = table

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby, true, true)
        end
    end
end)


RegisterServerEvent(_e('updateDeliveryObjects'), function(table)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].delivery_objects = table

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
    end
end)

RegisterServerEvent(_e('migrateCurrentObjectValue'), function(table)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].current_object += 1

        if Lobby[lobbyid].tasktype == 'vehicle' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '('..Lobby[lobbyid].current_object-1 ..'/3)'),
                info = Locs.LoadTruck
            })
        elseif Lobby[lobbyid].tasktype == 'cargo' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '('..Lobby[lobbyid].current_object-1 ..'/4)'),
                info = Locs.LoadTruck
            })
        elseif Lobby[lobbyid].tasktype == 'container' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '('..Lobby[lobbyid].current_object-1 ..'/2)'),
                info = Locs.LoadTruck
            })
        end

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
    end
end)

RegisterServerEvent(_e('migrateCurrentTaskValue'), function(table)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].current_task += 1


        if Lobby[lobbyid].current_task == 2 then
            if Lobby[lobbyid].tasktype == 'cargo' then
                TriggerClientEvent(_e('createramp'), Lobby[lobbyid].leader)
            end
        end
        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
    end
end)

RegisterServerEvent(_e('updateLobbyForkliftAttach'), function()
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].fork_attach += 1

        if #Lobby[lobbyid].members == Lobby[lobbyid].fork_attach then
            Lobby[lobbyid].current_task += 1
        end


        if Lobby[lobbyid].current_task-1 == 2 then
            local members = GetLobbyMembersById(src)
            for _,id in pairs(members) do
                
                TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
            end
        end
    end
end)

RegisterServerEvent(_e('migrateDeliveredTruckValue'), function(finish)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        if finish then 
            if Lobby[lobbyid].current_task ~= 5 then
                if Lobby[lobbyid].current_task ~= 4 then
                    if Lobby[lobbyid].delivered_trucks > 0 then
                        Lobby[lobbyid].delivered_trucks = 0
                    end
                end
            end
        end

        Lobby[lobbyid].delivered_trucks += 1

        local members = GetLobbyMembersById(src)
        if finish then
            Lobby[lobbyid].current_task += 1
            Lobby[lobbyid].delivered_trucks = 0
            TriggerClientEvent(_e('updateLobby-finish'), Lobby[lobbyid].leader, Lobby[lobbyid], true)
            return
        else
            if Lobby[lobbyid].tasktype == 'cargo' then
                if Lobby[lobbyid].current_task == 3 then
                    Lobby[lobbyid].current_task += 1
                    Lobby[lobbyid].delivered_trucks = 0
                    
                    if Lobby[lobbyid].tasktype == 'cargo' then
                        TriggerClientEvent(_e('createramp'), Lobby[lobbyid].leader)
                    end
                    for _,id in pairs(members) do
                        TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
                    end
                end
            else
                if Lobby[lobbyid].current_task == 2 then
                    Lobby[lobbyid].current_task += 1
                    Lobby[lobbyid].delivered_trucks = 0
                    for _,id in pairs(members) do
                        if Lobby[lobbyid].tasktype == 'vehicle' then
                            TriggerClientEvent(_e('updatevehicles'), id)
                        end
                        TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
                    end
                end
            end
        end
    end
end)


RegisterServerEvent(_e('migrateDeliveredObjectValue'), function(table_id)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        Lobby[lobbyid].delivered_objects += 1

        local members = GetLobbyMembersById(src)
        if Lobby[lobbyid].tasktype == 'vehicle' then
            if Lobby[lobbyid].delivered_objects == 3 then
                for k,v in pairs(Lobby[lobbyid].trailerobjects) do
                    local obj = NetworkGetEntityFromNetworkId(v.netid)
                    DeleteEntity(obj)
                end

                for k,v in pairs(Lobby[lobbyid].objects) do
                    local obj = NetworkGetEntityFromNetworkId(v)
                    DeleteEntity(obj)
                end
                Lobby[lobbyid].current_task += 1
            end
        elseif Lobby[lobbyid].tasktype == 'cargo' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '('..Lobby[lobbyid].delivered_objects ..'/4)'),
                info = Locs.PutObjects
            })
            if Lobby[lobbyid].delivered_objects == 4 then
                for k,v in pairs(Lobby[lobbyid].trailerobjects) do
                    local obj = NetworkGetEntityFromNetworkId(v.netid)
                    DeleteEntity(obj)
                end

                for k,v in pairs(Lobby[lobbyid].objects) do
                    local obj = NetworkGetEntityFromNetworkId(v)
                    DeleteEntity(obj)
                end
                Lobby[lobbyid].current_task += 1
            end
        elseif Lobby[lobbyid].tasktype == 'container' then
            TriggerEvent(_e('server:info-state'), src, true, {
                header = string.format(Locs.Progress, '('..Lobby[lobbyid].delivered_objects ..'/2)'),
                info = Locs.PutObjects
            })
            if Lobby[lobbyid].delivered_objects == 2 then
                for k,v in pairs(Lobby[lobbyid].trailerobjects) do
                    local obj = NetworkGetEntityFromNetworkId(v.netid)
                    DeleteEntity(obj)
                end

                for k,v in pairs(Lobby[lobbyid].objects) do
                    local obj = NetworkGetEntityFromNetworkId(v)
                    DeleteEntity(obj)
                end
                Lobby[lobbyid].current_task += 1
            end
        end
        for _,id in pairs(members) do
            if table_id then
                TriggerClientEvent(_e('update-deliverylocation-config'), id, table_id)
            end
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
    end
end)

RegisterServerEvent(_e('updateLobbyKeyValue'), function(data, key, datakey, value)
    local src = source
    local lobbyid = FindLobbyIdByUserId(src)
    if Lobby[lobbyid] then
        if data == 'trailerobjects' then
            Lobby[lobbyid].trailerobjects[key][datakey].loaded = value
        else
            if Lobby[lobbyid][data][key] then
                Lobby[lobbyid][data][key][datakey] = value
            end
        end

        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], true)
        end
    end
end)

RegisterServerEvent(_e('server:info-state'), function(src, bool, data)
    local members = GetLobbyMembersById(src)
    for _,id in pairs(members) do
        TriggerClientEvent(_e('info-state'), id, bool, data)
    end
end)

RegisterServerEvent(_e('finish'), function(lobbyid)
    started = false
    mission = false
    local src = source

    missions[Lobby[lobbyid].tasktype] = false
    if Lobby[lobbyid].trucks then
        for k,v in pairs(Lobby[lobbyid].trucks) do
            local obj = NetworkGetEntityFromNetworkId(v)
            DeleteEntity(obj)
        end
    end

    if Lobby[lobbyid].trailers then
        for k,v in pairs(Lobby[lobbyid].trailers) do
            local obj = NetworkGetEntityFromNetworkId(v.netid)
            DeleteEntity(obj)
        end
    end

    local members = GetLobbyMembersById(src)
    for _,id in pairs(members) do
        TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], false)
    end

    local config = Config.Tasks[Lobby[lobbyid].unique_id]
    TriggerEvent(_e('server:info-state'), src, false, {})
    for _,id in pairs(members) do
        local user = GetPlayer(id)
        AddMoney(user, 'cash', config.reward)
        Config.Notify(string.format(Locs.yougotreward, config.reward), 'success', id)
        local identifier = GetIdentifier(user)
        local data = ExecuteSql("SELECT * FROM 0r_trucker WHERE identifier = @identifier", { 
            ["@identifier"] = identifier 
        })

        if data[1] == nil then
            ExecuteSql("INSERT INTO 0r_trucker (identifier, level, rep, name) VALUES (@identifier, @level, @rep, @name)", { 
                ["@identifier"] = identifier,
                ["@level"] = 1,
                ["@rep"] = config.exp,
                ["@name"] = GetName(user)
            })
        else
            local oldrep = data[1].rep
            local level = data[1].level
            local newrep = oldrep+config.exp

            if level == 0 then level = 1 end
            if newrep >= 100 then 
                newrep = 0 
                level = level + 1
            end

            ExecuteSql("UPDATE 0r_trucker SET rep = @rep, level = @level WHERE identifier = @identifier", { 
                ["@rep"] = newrep, 
                ["@level"] = level,
                ["@identifier"] = identifier
            })
        end
    end
    TriggerEvent(_e('delete:server'), lobbyid)
    DeleteLobby(lobbyid)
end)

RegisterServerEvent(_e('delete:server'), function(lobbyid2)
    if lobbyid2 then
        if Lobby[lobbyid2] then
            TriggerEvent(_e('server:info-state'), Lobby[lobbyid2].leader, false, {})

            missions[Lobby[lobbyid2].tasktype] = false
            if Lobby[lobbyid2].trailerobjects then
                for k,v in pairs(Lobby[lobbyid2].trailerobjects) do
                    for i=1, #Lobby[lobbyid2].trailerobjects[k], 1 do
                        if Lobby[lobbyid2].trailerobjects[k][i].netid then
                            local obj = NetworkGetEntityFromNetworkId(Lobby[lobbyid2].trailerobjects[k][i].netid)
                            DeleteEntity(obj)
                        end
                    end
                end
            end

            if Lobby[lobbyid2].trailers then
                for k,v in pairs(Lobby[lobbyid2].trailers) do
                    if v.netid then
                        local obj = NetworkGetEntityFromNetworkId(v.netid)
                        DeleteEntity(obj)
                    end
                end
            end

            if Lobby[lobbyid2].objects then
                for k,v in pairs(Lobby[lobbyid2].objects) do
                    if v then
                        local obj = NetworkGetEntityFromNetworkId(v)
                        DeleteEntity(obj)
                    end
                end
            end

            if Lobby[lobbyid2].trucks then
                for k,v in pairs(Lobby[lobbyid2].trucks) do
                    local obj = NetworkGetEntityFromNetworkId(v)
                    DeleteEntity(obj)
                end
            end

            if Lobby[lobbyid2].forklifts then
                for k,v in pairs(Lobby[lobbyid2].forklifts) do
                    local obj = NetworkGetEntityFromNetworkId(v)
                    DeleteEntity(obj)
                end
            end
            local members = GetLobbyMembersById(Lobby[lobbyid2].leader)
            for _,srrrrc in pairs(members) do
                TriggerClientEvent(_e('client:deleted'), srrrrc)
                TriggerClientEvent(_e('updateLobby'), srrrrc, Lobby[lobbyid], false)
            end
            table.remove(Lobby, lobbyid2)
        end
    else
        for lobbyid, _ in pairs(Lobby) do
            if Lobby[lobbyid] then
                TriggerEvent(_e('server:info-state'), Lobby[lobbyid].leader, false, {})
                if Lobby[lobbyid].trailerobjects then
                    for k,v in pairs(Lobby[lobbyid].trailerobjects) do
                        for i=1, #Lobby[lobbyid].trailerobjects[k], 1 do
                            if Lobby[lobbyid].trailerobjects[k][i].netid then
                                local obj = NetworkGetEntityFromNetworkId(Lobby[lobbyid].trailerobjects[k][i].netid)
                                DeleteEntity(obj)
                            end
                        end
                    end
                end


                if Lobby[lobbyid].trailers then
                    for k,v in pairs(Lobby[lobbyid].trailers) do
                        if v.netid then
                            local obj = NetworkGetEntityFromNetworkId(v.netid)
                            DeleteEntity(obj)
                        end
                    end
                end
                if Lobby[lobbyid].objects then
                    for k,v in pairs(Lobby[lobbyid].objects) do
                        if v then
                            local obj = NetworkGetEntityFromNetworkId(v)
                            DeleteEntity(obj)
                        end
                    end
                end

                if Lobby[lobbyid].trucks then
                    for k,v in pairs(Lobby[lobbyid].trucks) do
                        local obj = NetworkGetEntityFromNetworkId(v)
                        DeleteEntity(obj)
                    end
                end

                if Lobby[lobbyid].forklifts then
                    for k,v in pairs(Lobby[lobbyid].forklifts) do
                        local obj = NetworkGetEntityFromNetworkId(v)
                        DeleteEntity(obj)
                    end
                end
            end
            started = false
            mission = false
            TriggerClientEvent(_e('client:deleted'), -1)
        end
        missions.vehicle = false
        missions.cargo = false
        missions.container = false
        Lobby = {}
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() == resourceName) then
        TriggerEvent(_e('delete:server'))
        DeleteLobbys()
    end
end)