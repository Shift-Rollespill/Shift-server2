resource = GetCurrentResourceName()

RegisterNetEvent('0r-truckerjob-firstlogin', function()
    local src = source
    while Core == nil do Wait(200) end
    FirstLoginCheck(src)
end)

CreateThread(function()
    while Core == nil do Wait(200) end
    if not Config.Commands.OpenMenu.active then
        registerItem(Config.Commands.OpenMenu.item_name, function(src, item, xx)
            TriggerClientEvent('0r-truckerjob-open-tablet', src)
        end)
    end
end)

function registerItem(...)
    if Config.Framework == "qb" then
        Core.Functions.CreateUseableItem(...)
    else
        Core.RegisterUsableItem(...)
    end
end

function GetPlayer(src)
    if FW == 'qb' then
        return Core.Functions.GetPlayer(src)
    elseif FW == 'esx' then
        return Core.GetPlayerFromId(src)
    end
end

function AddMoney(user, type, amount)
    if FW == 'qb' or FW == 'oldqb' then
        user.Functions.AddMoney(type, amount)
    elseif FW == 'esx' or FW == 'oldesx' then
        if type == 'cash' then
            return user.addAccountMoney('money', amount)
        else
            return user.addAccountMoney('bank', amount)
        end
    end
end

function GetIdentifier(user)
    if FW == 'qb' then
        return user.PlayerData.citizenid
    elseif FW == 'esx' then
        return user.identifier
    end
end

function GetName(user)
    if FW == 'qb' then
        return user.PlayerData.charinfo.firstname ..' '..user.PlayerData.charinfo.lastname
    elseif FW == 'esx' then
        return user.getName()
    end
end

function ExecuteSql(query, parameters)
    local IsBusy = true
    local result = nil
    if Config.SQL == "oxmysql" then
        if parameters then
            exports.oxmysql:execute(query, parameters, function(data)
                result = data
                IsBusy = false
            end)
        else
            exports.oxmysql:execute(query, function(data)
                result = data
                IsBusy = false
            end)
        end

    elseif Config.SQL == "ghmattimysql" then
        if parameters then
            exports.ghmattimysql:execute(query, parameters, function(data)
                result = data
                IsBusy = false
            end)
        else
            exports.ghmattimysql:execute(query, {}, function(data)
                result = data
                IsBusy = false
            end)
        end
    elseif Config.SQL == "mysql-async" then
        if parameters then
            MySQL.Async.fetchAll(query, parameters, function(data)
                result = data
                IsBusy = false
            end)
        else
            MySQL.Async.fetchAll(query, {}, function(data)
                result = data
                IsBusy = false
            end)
        end
    end
    while IsBusy do
        Citizen.Wait(0)
    end
    return result
end

function _e(event)
    return resource .. ':' .. event
end

function FirstLoginCheck(src)
    local user = GetPlayer(src)
    local identifier = GetIdentifier(user)
    local data = ExecuteSql("SELECT * FROM 0r_trucker WHERE identifier = @identifier", { 
        ["@identifier"] = identifier 
    })

    if data[1] == nil then
        ExecuteSql("INSERT INTO 0r_trucker (identifier, level, rep, name) VALUES (@identifier, @level, @rep, @name)", { 
            ["@identifier"] = identifier,
            ["@level"] = 1,
            ["@rep"] = 0,
            ["@name"] = GetName(user)
        })
    end
end