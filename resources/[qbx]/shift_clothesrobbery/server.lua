local QBCore, ESX, QBX
local cooldowns = {}   -- [storeIndex] = os.time() når den er klar igjen
local active = {}      -- [src] = { store, started }
local playerCooldowns = {}   -- [license] = os.time() når spilleren kan rane igjen

CreateThread(function()
    local fw = Config.Framework
    if (fw == 'auto' or fw == 'qbx') and GetResourceState('qbx_core') == 'started' then
        QBX = true
        print('[shift_clothesrobbery] Bruker Qbox')
    elseif (fw == 'auto' or fw == 'qb') and GetResourceState('qb-core') == 'started' then
        QBCore = exports['qb-core']:GetCoreObject()
        print('[shift_clothesrobbery] Bruker QBCore')
    elseif (fw == 'auto' or fw == 'esx') and GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
        print('[shift_clothesrobbery] Bruker ESX')
    else
        print('[shift_clothesrobbery] Standalone - ingen penger blir gitt, kun varsel')
    end
end)

local function addMoney(src, amount)
    if QBX then
        return exports.qbx_core:AddMoney(src, Config.MoneyType, amount, 'clothes-robbery') ~= false
    elseif QBCore then
        local p = QBCore.Functions.GetPlayer(src)
        if p then p.Functions.AddMoney(Config.MoneyType, amount, 'clothes-robbery') return true end
    elseif ESX then
        local p = ESX.GetPlayerFromId(src)
        if p then
            if Config.MoneyType == 'money' or Config.MoneyType == 'cash' then p.addMoney(amount)
            else p.addAccountMoney(Config.MoneyType, amount) end
            return true
        end
    end
    return false
end

local function isPolice(src)
    local job
    if QBX then
        local p = exports.qbx_core:GetPlayer(src)
        if p and p.PlayerData.job.onduty then job = p.PlayerData.job.name end
    elseif QBCore then
        local p = QBCore.Functions.GetPlayer(src)
        if p and p.PlayerData.job.onduty ~= false then job = p.PlayerData.job.name end
    elseif ESX then
        local p = ESX.GetPlayerFromId(src)
        if p then job = p.job.name end
    end
    if not job then return false end
    for _, j in ipairs(Config.PoliceJobs) do
        if j == job then return true end
    end
    return false
end

local function policeCount()
    if QBX then return exports.qbx_core:GetDutyCountType('leo') end
    local count = 0
    for _, id in ipairs(GetPlayers()) do
        if isPolice(tonumber(id)) then count = count + 1 end
    end
    return count
end

RegisterNetEvent('clothesrob:tryStart', function(i)
    local src = source
    local store = Config.Stores[i]
    if not store then return end

    local dist = #(GetEntityCoords(GetPlayerPed(src)) - store.coords.xyz)
    local now = os.time()
    if dist > Config.MaxRobDistance + 5.0 then
        TriggerClientEvent('clothesrob:denied', src, i, 'Du er for langt unna.')
        return
    end

    -- Samme spiller fortsetter et ran som ikke ble fullført (f.eks. skjøt ekspeditøren og tømmer kassa selv)
    if active[src] and active[src].store == i then
        active[src].started = now
        TriggerClientEvent('clothesrob:approved', src, i)
        return
    end

    if (Config.PoliceRequired or 0) > 0 and policeCount() < Config.PoliceRequired then
        TriggerClientEvent('clothesrob:denied', src, i, 'Det er ikke nok politi på vakt.')
        return
    end

    if cooldowns[i] and cooldowns[i] > now then
        TriggerClientEvent('clothesrob:denied', src, i, 'Kassa er allerede tømt.')
        return
    end

    -- Ventetid per spiller før neste klesbutikkran (gjelder alle klesbutikker)
    local id = GetPlayerIdentifierByType(src, 'license') or tostring(src)
    if playerCooldowns[id] and playerCooldowns[id] > now then
        local min = math.ceil((playerCooldowns[id] - now) / 60)
        TriggerClientEvent('clothesrob:denied', src, i, ('Du må vente %d min før du kan rane en ny klesbutikk.'):format(min))
        return
    end

    cooldowns[i] = now + Config.Cooldown
    playerCooldowns[id] = now + Config.PlayerCooldown
    active[src] = { store = i, started = now }
    TriggerClientEvent('clothesrob:approved', src, i)
end)

RegisterNetEvent('clothesrob:cancel', function()
    active[source] = nil
end)

RegisterNetEvent('clothesrob:reward', function(i)
    local src = source
    local a = active[src]
    active[src] = nil
    if not a or a.store ~= i then return end

    -- Enkel juksesperre: må ha gått tid nok og stå i butikken
    if os.time() - a.started < math.floor(Config.RobTime / 1000) - 2 then return end
    local dist = #(GetEntityCoords(GetPlayerPed(src)) - Config.Stores[i].coords.xyz)
    if dist > Config.MaxRobDistance + 5.0 then return end

    local amount = math.random(Config.Reward.min, Config.Reward.max)
    if addMoney(src, amount) then
        TriggerClientEvent('clothesrob:notify', src, ('Du fikk $%d fra kassa.'):format(amount), 'success')
    end
end)

RegisterNetEvent('clothesrob:alertPolice', function(label, coords)
    for _, id in ipairs(GetPlayers()) do
        local pid = tonumber(id)
        if isPolice(pid) then
            TriggerClientEvent('clothesrob:policeAlert', pid, label, coords)
        end
    end
end)

RegisterNetEvent('clothesrob:lockpickBroke', function()
    if not Config.SelfRobItem then return end
    exports.ox_inventory:RemoveItem(source, Config.SelfRobItem, 1)
end)

AddEventHandler('playerDropped', function()
    active[source] = nil
end)
