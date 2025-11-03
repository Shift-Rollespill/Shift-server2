Lobby = {}

function IsPlayerFree(source)
    for key, lobby in pairs(Lobby) do
        for key, member in pairs(lobby.members) do
            if member.src == source then
                return false
            end
        end
    end
    return true
end

function UpdateLobby(lobby_id, key, value)
    if Lobby[lobby_id] then
        Lobby[lobby_id][key] = value
    end
end

function GetLobbyMembersById(src)
    local id = 0
    for i = 1, #Lobby, 1 do
        for k,v in pairs(Lobby[i].members) do
            if v.src == src then
                id = i
                break
            end
        end
    end
    local members = {}
    if id > 0 then
        for k,v in pairs(Lobby[id].members) do
            members[#members+1] = v.src
        end
    end

    return members
end

function OpenLobby(source, type, unique_id)
    if unique_id == nil then unique_id = 1 end
    local src = source
    local user = GetPlayer(src)
    if not IsPlayerFree(src) then return false end
    if user then
        local lobbyid = #Lobby+1
        Lobby[lobbyid] = {
            leader = src,
            lobbyid = lobbyid,
            unique_id = unique_id,
            tasktype = type,
            difficulty = Config.Tasks[unique_id].difficulty,
            current_task = 1,
            current_object = 1,
            delivered_objects = 0,
            delivered_trucks = 0,
            fork_attach = 0,
            trailerobjects = {},
            delivery_objects = {},
            trucks = {},
            forklifts = {},
            trailers = {},
            objects = {},
            members = {
                {
                    src = src
                }
            }
        }
        return true
    end

    return false
end

function JoinLobby(source, id)
    local src = source
    local user = GetPlayer(src)
    if user then
        if Lobby[id] then
            if #Lobby[id].members == 1 then
                Lobby[id].members[#Lobby[id].members+1] = {
                    src = src
                }
                return true
            else
                return false
            end
        end
    end

    return false
end

function FindLobbyIdByUserId(src)
    local id = 0
    for i = 1, #Lobby, 1 do
        for k,v in pairs(Lobby[i].members) do
            if v.src == src then
                return i
            end
        end
    end

    return false
end

function LeaveLobby(source, lobby_id)
    local lobby_id = FindLobbyIdByUserId(source)

    if lobby_id then
        table.remove(Lobby[lobby_id].members, source)
    end
end

function DeleteLobby(lobby_id)
    if Lobby[lobby_id] then
        table.remove(Lobby, lobby_id)
    end
end

function DeleteLobbys()
    for i=1, #Lobby, 1 do
        table.remove(Lobby, i)
    end
end

RegisterServerEvent(_e('inviteMember'), function(id, lobbyid)
    local src = source
    local me = GetPlayer(src)
    local free = IsPlayerFree(src)

    if free then
        if OpenLobby(src, 'unknown') then
            if src ~= id then
                local user = GetPlayer(id)
                if user then
                    if IsPlayerFree(id) then
                        local user_name = GetName(user)
                        local myname = GetName(me)
                        local lobbyid = FindLobbyIdByUserId(src)
                        Config.Notify(string.format(Locs.invited, user_name), 'success', src)
                        TriggerClientEvent(_e('receiveInvite'), id, lobbyid, myname)
                    else
                        Config.Notify(string.format(Locs.in_other_lobby, user_name), 'error', src)
                    end
                else
                    Config.Notify(Locs.offline, 'error', src)
                end
            else
                Config.Notify(Locs.cant_invite_yourself, 'error', src)
            end
        end
    else
        if src ~= id then
            local user = GetPlayer(id)
            if user then
                if IsPlayerFree(id) then
                    local lobbyid = FindLobbyIdByUserId(src)
                    local user_name = GetName(user)
                    local myname = GetName(me)
                    Config.Notify(string.format(Locs.invited, user_name), 'success', src)
                    TriggerClientEvent(_e('receiveInvite'), id, lobbyid, myname)
                else
                    Config.Notify(string.format(Locs.in_other_lobby, user_name), 'error', src)
                end
            else
                Config.Notify(Locs.offline, 'error', src)
            end
        end
    end
end)

RegisterServerEvent(_e('acceptInvite'), function(lobbyid)
    local src = source

    if JoinLobby(src, lobbyid) then
        local members = GetLobbyMembersById(src)
        for _,id in pairs(members) do 
            TriggerClientEvent(_e('updateLobby'), id, Lobby[lobbyid], false)
        end
    end
end)