if cfg.framework == 'auto' then
    if not GetResourceState('qb-core'):find('start') then
        return
    end
elseif cfg.framework ~= 'qb' then
    return
end

local QBCore = exports['qb-core']:GetCoreObject()

local qbInv = GetResourceState('qb-inventory'):find('start')
local oxInv = GetResourceState('ox_inventory'):find('start')

local policeCount = 0
local polices = {}
if cfg.requiredPoliceCount > 0 then
    if not cfg.enableOldMethodForPoliceCount then
        AddEventHandler('onServerResourceStart', function(resourceName)
            if resourceName == cache.resource then
                SetTimeout(1000, function()
                    local players = QBCore.Functions.GetQBPlayers()
                    for _, player in pairs(players) do
                        local job = player.PlayerData.job
                        if job.type == 'leo' and job.onduty then
                            polices[player.PlayerData.source] = true
                            policeCount += 1
                        end
                    end
                end)
            end
        end)

        AddEventHandler('QBCore:Server:OnJobUpdate', function(playerId, job)
            if job.type == 'leo' and job.onduty and not polices[playerId] then
                polices[playerId] = true
                policeCount += 1
            elseif polices[playerId] then
                polices[playerId] = nil
                policeCount -= 1
            end
        end)

        AddEventHandler('QBCore:Server:SetDuty', function(playerId, onDuty)
            if polices[playerId] then
                if not onDuty then
                    polices[playerId] = nil
                    policeCount -= 1
                end
            elseif onDuty then
                local player = QBCore.Functions.GetPlayer(playerId)
                local job = player.PlayerData.job
                if job.type == 'leo' then
                    polices[playerId] = true
                    policeCount += 1
                end
            end
        end)

        function getPoliceCount()
            return policeCount
        end
    else
        function getPoliceCount()
            policeCount = 0
            local players = QBCore.Functions.GetQBPlayers()
            for _, player in pairs(players) do
                local job = player.PlayerData.job
                if job.type == 'leo' and job.onduty then
                    policeCount += 1
                end
            end
            return policeCount
        end
    end
end

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    local playerId = source
    local player = QBCore.Functions.GetPlayer(playerId)

    if cfg.requiredPoliceCount > 0 and not cfg.enableOldMethodForPoliceCount then
        local job = player.PlayerData.job
        if job.type == 'leo' and job.onduty then
            polices[playerId] = true
            policeCount += 1
        end
    end

    if player.PlayerData.metadata.inside.hr_houseId then
        exitHouse(playerId, player.PlayerData.metadata.inside.hr_houseId)
    end
end)

AddEventHandler('QBCore:Server:OnPlayerUnload', function(playerId)
    if cfg.requiredPoliceCount > 0 and not cfg.enableOldMethodForPoliceCount then
        if polices[playerId] then
            polices[playerId] = nil
            policeCount -= 1
        end
    end

    if onPlayerLogout then onPlayerLogout(playerId) end
end)

AddEventHandler('playerDropped', function()
    local playerId = source

    if cfg.requiredPoliceCount > 0 and not cfg.enableOldMethodForPoliceCount then
        if polices[playerId] then
            polices[playerId] = nil
            policeCount -= 1
        end
    end

    if onPlayerLogout then onPlayerLogout(playerId) end
end)

function setInsideMeta(playerId, houseId)
    local player = QBCore.Functions.GetPlayer(playerId)
    if not player then return end

    player.PlayerData.metadata.inside.hr_houseId = houseId
    player.Functions.SetMetaData('inside', player.PlayerData.metadata.inside)
end

local function qbInvShowItembox(playerId, item, amount, type)
    local itemData = QBCore.Shared.Items[item]
    if itemData then
        TriggerClientEvent('inventory:client:ItemBox', playerId, itemData, type)
        TriggerClientEvent('qb-inventory:client:ItemBox', playerId, itemData, type, amount)
    end
end

function getPlayer(playerId)
    local _player = QBCore.Functions.GetPlayer(playerId)

    local player = {}
    player.getItemAmount = function(item)
        if oxInv then
            return exports.ox_inventory:Search(playerId, 'count', item)
        else
            local amount = 0
            local items = _player.Functions.GetItemsByName(item)
            for i = 1, #items do
                local item = items[i]
                amount += (item.amount or item.count)
            end
            return amount
        end
    end

    player.addItem = function(item, amount, metadata)
        if _player.Functions.AddItem(item, amount, nil, metadata) then
            if qbInv then qbInvShowItembox(playerId, item, amount, 'add') end
            return true
        else
            return false
        end
    end

    player.removeItem = function(item, amount)
        if oxInv or QBCore.Functions.HasItem(playerId, item, amount) then
            if _player.Functions.RemoveItem(item, amount) then
                if qbInv then qbInvShowItembox(playerId, item, amount, 'remove') end
                return true
            else
                return false
            end
        else
            return false
        end
    end

    player.addMoney = function(amount, type)
        type = type or 'cash'
        if type == 'black_money' then
            return player.addItem('black_money', amount)
        else
            return _player.Functions.AddMoney(type, amount, cache.resource)
        end
    end

    player.removeMoney = function(amount, type)
        type = type or 'cash'
        if type == 'black_money' then
            return player.removeItem('black_money', amount)
        else
            return _player.Functions.RemoveMoney(type, amount, cache.resource)
        end
    end

    if cfg.dispatch == 'default_dispatch' then
        player.job = _player.PlayerData.job
    end

    if discordLog and discordLog.enabled then
        player.name = _player.PlayerData.charinfo.firstname .. ' ' .. _player.PlayerData.charinfo.lastname
        player.identifier = _player.PlayerData.citizenid
    end

    return player
end
