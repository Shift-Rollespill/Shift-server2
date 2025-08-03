if cfg.framework == 'auto' then
    if not GetResourceState('es_extended'):find('start') then
        return
    end
elseif cfg.framework ~= 'esx' then
    return
end

local ESX = exports['es_extended']:getSharedObject()

local policeJobs = { 'police', 'sasp', 'bcso', 'sheriff' }
if cfg.requiredPoliceCount > 0 then
    if not cfg.enableOldMethodForPoliceCount then
        function getPoliceCount()
            local count = 0
            for i = 1, #policeJobs do
                local stateKey = policeJobs[i] .. ':count'
                local jobCount = (GlobalState[stateKey] or 0)
                count += jobCount
            end
            return count
        end
    else
        function getPoliceCount()
            local count = 0
            local players = ESX.GetExtendedPlayers()
            for i = 1, #players do
                local player = players[i]
                if lib.table.contains(policeJobs, player.job.name) then
                    count += 1
                end
            end
            return count
        end
    end
end

AddEventHandler('esx:playerLoaded', function(playerId, player)
    if player.metadata?.hr_houseId then
        Wait(2500)
        exitHouse(playerId, player.metadata.hr_houseId)
    end
end)

AddEventHandler('playerDropped', function()
    local playerId = source

    if onPlayerLogout then onPlayerLogout(playerId) end
end)

function setInsideMeta(playerId, houseId)
    local player = ESX.GetPlayerFromId(playerId)
    if not player then return end

    if houseId then
        if player.setMeta then
            player.setMeta('hr_houseId', houseId)
        end
    else
        if player.clearMeta then
            player.clearMeta('hr_houseId')
        end
    end
end

function getPlayer(playerId)
    local _player = ESX.GetPlayerFromId(playerId)

    local player = {}
    player.getItemAmount = function(item)
        local data = _player.getInventoryItem(item)
        if not data then return 0 end

        return data.count or data.amount or 0
    end

    player.addItem = function(item, amount, metadata)
        return _player.addInventoryItem(item, amount, metadata)
    end

    player.removeItem = function(item, amount)
        if player.getItemAmount(item) >= amount then
            return _player.removeInventoryItem(item, amount)
        else
            return false
        end
    end

    player.addMoney = function(amount, type)
        type = type or 'money'
        if type == 'cash' then type = 'money' end
        _player.addAccountMoney(type, amount, cache.resource)
        return true
    end

    player.removeMoney = function(amount, type)
        type = type or 'money'
        if type == 'cash' then type = 'money' end
        local account = _player.getAccount(type)
        if account and account.money >= amount then
            _player.removeAccountMoney(type, amount, cache.resource)
            return true
        end
        return false
    end

    if cfg.dispatch == 'default_dispatch' then
        player.job = _player.job
    end

    if discordLog and discordLog.enabled then
        player.name = _player.name
        player.identifier = _player.identifier
    end

    return player
end
