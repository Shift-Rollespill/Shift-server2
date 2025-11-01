local ver = GetResourceMetadata(GetCurrentResourceName(), "version", 0) or "1.2"

local MoneyTable = {"cash", "money"}

CreateThread(
    function() print('DRC_STOREROBBERY STARTED ON VERSION: ' .. ver) end)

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

if Config.Framework == "auto-detect" then
    Config.Framework = AutoDetectFramework()
end

local function AutoDetectInventory()
    if GetResourceState("ox_inventory") == "started" then
        return "ox"
    elseif GetResourceState("qb-inventory") == "started" or
        GetResourceState("lj-inventory") == "started" or
        GetResourceState("aj-inventory") == "started" then
        return "qb"
    elseif GetResourceState("qs-inventory") == "started" then
        return "quasar"
    elseif GetResourceState("inventory") == "started" then
        return "chezza"
    end
end

if Config.Inventory == "auto-detect" then
    Config.Inventory = AutoDetectInventory()
end

if Config.Framework == "ESX" then
    if Config.NewESX then
        ESX = exports["es_extended"]:getSharedObject()
        RegisterUsable = ESX.RegisterUsableItem
    else
        ESX = nil
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        RegisterUsable = ESX.RegisterUsableItem
    end

    AddEventHandler('esx:playerLoaded', function(client) SyncStores(client) end)
elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
    QBCore = exports['qb-core']:GetCoreObject()
    RegisterUsable = QBCore.Functions.CreateUseableItem

    RegisterNetEvent("QBCore:Server:OnPlayerLoaded",
                     function() SyncStores(source) end)
elseif Config.Framework == "ox" then
    RegisterUsable = function(item, cb)
        return exports(item, function(_, _, inventory) cb(inventory.id) end)
    end

    AddEventHandler('ox:playerLoaded', function(client) SyncStores(source) end)
elseif Config.Framework == "standalone" then
    -- ADD YOU FRAMEWORK
end

function BanPlayer(source, message)
    if Config.AnticheatBan then
        -- Example of usage for SQZ ANTICHEAT (Higly recommended Anticheat!)
        -- exports['youranticheat']:ban(source, message)
    end
end

function CheckJob()
    local PoliceCount = 0
    if Config.Framework == "ESX" then
        local xPlayers = ESX.GetPlayers()
        for i = 1, #xPlayers do
            local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
            for _, job in pairs(Config.PoliceJobs) do
                if xPlayer and xPlayer.job.name == job then
                    PoliceCount = PoliceCount + 1
                end
            end
        end
        return PoliceCount
    elseif Config.Framework == "qbcore" or  Config.Framework == "qbox" then
        local xPlayers = QBCore.Functions.GetPlayers()
        for i = 1, #xPlayers do
            local xPlayer = QBCore.Functions.GetPlayer(xPlayers[i])
            for _, job in pairs(Config.PoliceJobs) do
                if xPlayer and xPlayer.PlayerData.job.name == job then
                    PoliceCount = PoliceCount + 1
                end
            end
        end
        return PoliceCount
    elseif Config.Framework == "standalone" then
        -- ADD YOU FRAMEWORK
    end
end

local webhook = "YOUR_WEBHOOK"
function Logs(source, message)
    if message ~= nil then
        if Config.Logs.enabled then
            local license = nil

            xpcall(function()
                license = GetPlayerIdentifierByType(source, "license")
            end, function()
                for _, v in pairs(GetPlayerIdentifiers(source)) do
                    if string.sub(v, 1, string.len("license:")) == "license:" then
                        license = v
                    end
                end
            end)

            if Config.Logs.type == "ox_lib" then
                lib.logger(source, "StoreRobbery", message)
            elseif Config.Logs.type == "webhook" then
                local embed = {
                    {
                        ["color"] = 2600155,
                        ["title"] = "Player: **" .. GetPlayerName(source) ..
                            " | License: " .. license .. " **",
                        ["description"] = message,
                        ["footer"] = {
                            ["text"] = "Logs by DRC SCRIPTS for DRC STOREROBBERY!"
                        }
                    }
                }
                PerformHttpRequest(webhook, function(err, text, headers) end,
                                   'POST', json.encode({
                    username = "DRC STOREROBBERY",
                    embeds = embed,
                    avatar_url = "https://i.imgur.com/RclET8O.png"
                }), {['Content-Type'] = 'application/json'})
            end
        end
    end
end

function AddMoney(count, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        if Config.DirtyMoney.enabled then
            if Config.DirtyMoney.item == "framework" then
                xPlayer.addAccountMoney("black_money", count)
            else
                xPlayer.addAccountMoney(Config.DirtyMoney.item, count)
            end
        else
            xPlayer.addMoney(count)
        end
    elseif Config.Framework == "qbcore" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        if Config.DirtyMoney.enabled then
            if Config.DirtyMoney.item == "framework" then
                local info = {worth = count}
                xPlayer.Functions.AddItem('markedbills', 1, false, info)
            else
                xPlayer.Functions.AddItem(Config.DirtyMoney.item, count, false, nil)
            end
        else
            xPlayer.Functions.AddMoney('cash', count)
        end
    elseif Config.Framework == "ox" or Config.Framework == "qbox" then
        if Config.DirtyMoney.enabled then
            if Config.DirtyMoney.item == "framework" then
                exports.ox_inventory:AddItem(source, "black_money", count)
            else
                exports.ox_inventory:AddItem(source, Config.DirtyMoney.item,
                                             count)
            end
        else
            exports.ox_inventory:AddItem(source, "money", count)
        end
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function GetItem(name, count, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer.getInventoryItem(name).count >= count then
            return true
        else
            return false
        end
    elseif Config.Framework == "qbcore" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        if xPlayer.Functions.GetItemByName(name) ~= nil then
            if xPlayer.Functions.GetItemByName(name).amount >= count then
                return true
            else
                return false
            end
        else
            return false
        end
    elseif Config.Framework == "ox" or Config.Framework == "qbox" then
        local item = exports.ox_inventory:GetItem(source, name, nil, false)
        if item and item.count >= count then return true end
        return false
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function RemoveItem(name, count, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        xPlayer.removeInventoryItem(name, count)
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        xPlayer.Functions.RemoveItem(name, count, nil, nil)
        TriggerClientEvent("inventory:client:ItemBox", source,
                           QBCore.Shared.Items[name], "remove", count)
    elseif Config.Framework == "ox" then
        exports.ox_inventory:RemoveItem(source, name, count)
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function GetItemCount(name, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer.getInventoryItem(name).count
    elseif Config.Framework == "qbcore" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        if xPlayer.Functions.GetItemByName(name) ~= nil then
            return xPlayer.Functions.GetItemByName(name).amount
        end
    elseif Config.Framework == "ox" or Config.Framework == "qbox" then
        local item = exports.ox_inventory:GetItem(source, name, nil, false)
        if item and item.count then return item.count end
        return false
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function GetMoney(count, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer.getMoney() >= count then
            return true
        else
            return false
        end
    elseif Config.Framework == "qbcore" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        if xPlayer.Functions.GetMoney('cash') >= count then
            return true
        else
            return false
        end
    elseif Config.Framework == "ox" or Config.Framework == "qbox" then
        local item = exports.ox_inventory:GetItem(source, 'money', nil, false)
        if item and item.count >= count then return true end
        return false
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function GetItemLabel(name)
    if Config.Inventory == "ox" or Config.Framework == "qbox" then
        return exports.ox_inventory:Items(name).label or
                   name:gsub("^%l", string.upper)
    elseif Config.Inventory == "qs-inventory" then
        return exports['qs-inventory']:GetItemLabel(name) or
                   name:gsub("^%l", string.upper)
    elseif Config.Framework == "ESX" then
        return ESX.GetItemLabel(name) or name:gsub("^%l", string.upper)
    elseif Config.Framework == "qbcore" then
        local item = QBCore.Shared.Items[name]
        if item and item.label then
            return item.label
        else
            return name:gsub("^%l", string.upper)
        end
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function GetCurrencyLabel(name)
    if Config.Framework == "ESX" then
        return ESX.GetConfig().Accounts[name].label or
                   name:gsub("^%l", string.upper)
    elseif Config.Framework == "qbcore" then
        return name:gsub("^%l", string.upper)
    elseif Config.Framework == "ox" or Config.Framework == "qbox" then
        return exports.ox_inventory:Items(name).label or
                   name:gsub("^%l", string.upper)
    elseif Config.Framework == "standalone" then
        name:gsub("^%l", string.upper)
        -- ADD YOUR FRAMEWORK
    end
end

function RemoveMoney(count, source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        xPlayer.removeMoney(count)
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        xPlayer.Functions.RemoveMoney('cash', count)
    elseif Config.Framework == "ox" then
        exports.ox_inventory:RemoveItem(source, 'money', count)
    elseif Config.Framework == "standalone" then
        -- ADD YOUR FRAMEWORK
    end
end

function AddItem(name, count, source)
    local src = source
    local ismoney = false
    for _, v in pairs(MoneyTable) do
        if v == name then
            ismoney = true
            AddMoney(count, src)
        end
    end
    if not ismoney then
        if Config.Framework == "ESX" then
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then
                if Config.WeaponsAsItems then
                    xPlayer.addInventoryItem(name, count)
                else
                    if string.find(name, 'WEAPON_') then
                        xPlayer.addWeapon(name, count)
                    else
                        xPlayer.addInventoryItem(name, count)
                    end
                end
            end
        elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
            local xPlayer = QBCore.Functions.GetPlayer(src)
            if xPlayer then
                xPlayer.Functions.AddItem(name, count, nil, nil)
                TriggerClientEvent("inventory:client:ItemBox", src,
                                   QBCore.Shared.Items[name], "add", count)
            end
        elseif Config.Framework == "ox" then
            if Config.WeaponsAsItems then
                exports.ox_inventory:AddItem(src, name, count)
            else
                if string.find(name, 'WEAPON_') then
                    exports.ox_inventory:AddItem(src, name, 1, {ammo = count})
                else
                    exports.ox_inventory:AddItem(src, name, count)
                end
            end
        elseif Config.Framework == "standalone" then
            -- ADD YOUR FRAMEWORK
        end
    end
end

RegisterUsable('plan', function(source)
    local src = source
    TriggerClientEvent('drc_storerobbery:open_plan', src)
end)

function isAuthorized(source)
    local job = GetJobName(source)
    for _, allowedJob in ipairs(Config.PoliceJobs) do
        if job == allowedJob then return true end
    end
    return false
end

function GetJobName(source)
    local src = tonumber(source)
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then
            return nil
        end
        return xPlayer.job and xPlayer.job.name or nil
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        local xPlayer = QBCore.Functions.GetPlayer(src)
        if not xPlayer then
            return nil
        end
        return xPlayer.PlayerData and xPlayer.PlayerData.job and xPlayer.PlayerData.job.name or nil
    elseif Config.Framework == "ox" then
        local oxPlayer = exports.ox_core:GetPlayer(src)
        if not oxPlayer then
            return nil
        end
        local job = oxPlayer.job
        return job and job.name or nil
    elseif Config.Framework == "standalone" then
        -- ADD YOU FRAMEWORK
        return nil
    end
    return nil
end

if Config.Tablet.Command.enabled then
    RegisterCommand(Config.Tablet.Command.command,
                    function(source, args, rawCommand)
        if isAuthorized(source) then
            TriggerClientEvent('drc_storerobbery:useTablet', source)
        end
    end, false)
end

if Config.Tablet.Item.enabled then
    RegisterUsable(Config.Tablet.Item.name, function(source)
        if isAuthorized(source) then
            TriggerClientEvent('drc_storerobbery:useTablet', source)
        end
    end)
end

lib.callback.register('drc_storerobbery:getPlayerInfo',
                      function(source, targetServerId)
    local suspect = targetServerId
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(suspect)
        if xPlayer then
            local name = xPlayer.getName()
            local birthdate = xPlayer.get('dateofbirth') or 'Unknown date'
            return {name = name, birthdate = birthdate}
        end
    elseif Config.Framework == "qbcore" or Config.Framework == "qbox" then
        local xPlayer = QBCore.Functions.GetPlayer(suspect)
        if xPlayer then
            local data = {
                name = xPlayer.PlayerData.charinfo.firstname .. ' ' ..
                    xPlayer.PlayerData.charinfo.lastname,
                birthdate = xPlayer.PlayerData.charinfo.birthdate
            }
            return data
        end
    elseif Config.Framework == "ox" then
        local oxPlayer = exports.ox_core:GetPlayer(suspect)
        if oxPlayer then
            local name = oxPlayer.getName and oxPlayer.getName() or
                             oxPlayer.name or 'Unknown'
            local birthdate = (oxPlayer.get and oxPlayer.get('dateofbirth')) or
                                  oxPlayer.birthdate or 'Unknown date'
            return {name = name, birthdate = birthdate}
        end
    end
end)

lib.callback.register('drc_storerobbery:getLockpick', function(source)
    local src = source
    if Config.Lockpick.enabled then
        if GetItem(Config.Lockpick.item, 1, src) then
            if Config.Lockpick.remove then
                local roll = math.random(1, 100)
                if roll <= Config.Lockpick.chance then
                    RemoveItem(Config.Lockpick.item, 1, src)
                end
            end
            return true
        else
            return false
        end
    else
        return true
    end
end)
