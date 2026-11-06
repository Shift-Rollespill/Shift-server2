local QBCore, ESX, QBX
local cooldowns = {}         -- [storeIndex] = os.time() når den er klar igjen
local active = {}            -- [src] = { store, started }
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

local function distTo(src, i)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return 9999.0 end
    return #(GetEntityCoords(ped) - Config.Stores[i].coords.xyz)
end

---------------------------------------------------------------------
-- Felles ekspeditører (én nettverkssynket ped per butikk, alle ser det samme)
---------------------------------------------------------------------
local clerks = {}   -- [i] = ped
local info = {}     -- [i] = { state, robbed, alert, net, robber, since }
-- state: idle | robbing | scared | cower | hurt | dead

local function publish(i)
    local inf = info[i]
    GlobalState['clothesrob:' .. i] = { state = inf.state, robbed = inf.robbed, alert = inf.alert, net = inf.net }
end

local function setState(i, state)
    local inf = info[i]
    if not inf then return end
    inf.state = state
    inf.since = os.time()
    if state ~= 'robbing' then inf.robber = nil end
    publish(i)
end

local function ownerOf(i)
    local ped = clerks[i]
    if not ped or not DoesEntityExist(ped) then return nil end
    local owner = NetworkGetEntityOwner(ped)
    if owner and owner > 0 then return owner end
    return nil
end

-- Sender en kommando til spilleren som styrer (eier) ekspeditøren, så animasjonen synes for alle
local function commandOwner(i, action)
    local owner = ownerOf(i)
    if owner then TriggerClientEvent('clothesrob:cmd', owner, i, action) end
    return owner ~= nil
end

local function despawnClerk(i)
    local ped = clerks[i]
    if ped and DoesEntityExist(ped) then DeleteEntity(ped) end
    clerks[i] = nil
end

local function spawnClerk(i)
    despawnClerk(i)
    local cfg = Config.Stores[i]
    local c = cfg.coords
    local ped = CreatePed(4, joaat(cfg.model), c.x, c.y, c.z - 1.0, c.w, true, true)
    local timeout = GetGameTimer() + 5000
    while not DoesEntityExist(ped) and GetGameTimer() < timeout do Wait(50) end
    if not DoesEntityExist(ped) then
        print(('[shift_clothesrobbery] Klarte ikke å lage ekspeditør i %s'):format(cfg.label))
        return
    end
    if SetEntityOrphanMode then SetEntityOrphanMode(ped, 2) end   -- blir værende selv uten spillere i nærheten
    SetEntityHeading(ped, c.w)
    clerks[i] = ped
    info[i] = { state = 'idle', robbed = false, alert = false, net = NetworkGetNetworkIdFromEntity(ped), since = os.time() }
    publish(i)
end

-- Skadet eller drept (oppdages av serveren selv)
local function onHurt(i, dead)
    local inf = info[i]
    if inf.state == 'hurt' or inf.state == 'dead' then
        if dead and inf.state ~= 'dead' then setState(i, 'dead') end
        return
    end
    setState(i, dead and 'dead' or 'hurt')
    if dead then return end
    commandOwner(i, 'cower')
    -- Overlever hun, ringer hun politiet etter en stund (hvis ingen allerede har varslet)
    SetTimeout(Config.CallPoliceDelay, function()
        local ped = clerks[i]
        if not ped or not DoesEntityExist(ped) or GetEntityHealth(ped) <= 0 then return end
        if info[i].state == 'hurt' and not info[i].alert then commandOwner(i, 'callPolice') end
    end)
end

-- Ferdig på huk: tilbake bak kassa
local function finishRecover(i)
    local inf = info[i]
    if not inf or (inf.state ~= 'cower' and inf.state ~= 'recovering') then return end
    inf.robbed = false
    inf.alert = false
    setState(i, 'idle')
end

local function recover(i)
    local inf = info[i]
    setState(i, 'recovering')
    if not commandOwner(i, 'recover') then
        -- Ingen spillere i nærheten: flytt henne rett tilbake
        local ped, c = clerks[i], Config.Stores[i].coords
        if ped and DoesEntityExist(ped) then
            ClearPedTasksImmediately(ped)
            SetEntityCoords(ped, c.x, c.y, c.z - 1.0, false, false, false, false)
            SetEntityHeading(ped, c.w)
        end
        finishRecover(i)
        return
    end
    SetTimeout(20000, function() finishRecover(i) end)   -- reserve hvis eieren ikke svarer
end

CreateThread(function()
    for i = 1, #Config.Stores do
        spawnClerk(i)
        Wait(100)
    end

    while true do
        Wait(1000)
        local now = os.time()
        for i = 1, #Config.Stores do
            local ped, inf = clerks[i], info[i]
            if not ped or not DoesEntityExist(ped) then
                spawnClerk(i)
                Wait(100)
            elseif inf then
                -- Helse kan bare leses når en spiller er i nærheten og styrer henne
                local owner = NetworkGetEntityOwner(ped)
                local maxHp = (owner and owner > 0) and GetEntityMaxHealth(ped) or 0
                if maxHp > 0 then
                    local hp = GetEntityHealth(ped)
                    if hp <= 0 then
                        onHurt(i, true)
                    elseif hp < maxHp and inf.state ~= 'hurt' and inf.state ~= 'dead' then
                        onHurt(i, false)
                    end
                end

                if (inf.state == 'hurt' or inf.state == 'dead') and now - inf.since > Config.ClerkRespawnTime then
                    spawnClerk(i)   -- ny ekspeditør etter en stund
                elseif inf.state == 'cower' and now - inf.since > Config.RecoverTime then
                    recover(i)
                elseif inf.state == 'scared' and now - inf.since > 60 then
                    setState(i, 'cower')   -- reserve hvis raneren forsvant før hun ringte
                    commandOwner(i, 'cower')
                elseif inf.state == 'robbing' and (not inf.robber or not GetPlayerName(inf.robber)) then
                    setState(i, 'cower')
                    commandOwner(i, 'cower')
                end
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for i in pairs(clerks) do despawnClerk(i) end
end)

---------------------------------------------------------------------
-- Ranet
---------------------------------------------------------------------
-- kind = 'clerk' (sikter på henne) eller 'self' (tømmer kassa selv når hun er skadet/død)
RegisterNetEvent('clothesrob:tryStart', function(i, kind)
    local src = source
    local store, inf = Config.Stores[i], info[i]
    if not store or not inf then return end
    local now = os.time()

    if distTo(src, i) > Config.MaxRobDistance + 5.0 then
        TriggerClientEvent('clothesrob:denied', src, i, 'Du er for langt unna.')
        return
    end

    if kind == 'self' then
        if (inf.state ~= 'hurt' and inf.state ~= 'dead') or inf.robbed then
            TriggerClientEvent('clothesrob:denied', src, i, 'Kassa er allerede tømt.')
            return
        end
    elseif inf.state ~= 'idle' then
        TriggerClientEvent('clothesrob:denied', src, i, 'Kassa er allerede tømt.')
        return
    end

    -- Samme spiller fortsetter et ran som ikke ble fullført (f.eks. skjøt ekspeditøren og tømmer kassa selv)
    if active[src] and active[src].store == i then
        active[src].started = now
        if kind ~= 'self' then
            setState(i, 'robbing')
            inf.robber = src
        end
        TriggerClientEvent('clothesrob:approved', src, i)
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
    if kind ~= 'self' then
        setState(i, 'robbing')
        inf.robber = src
    end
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
    if distTo(src, i) > Config.MaxRobDistance + 5.0 then return end

    info[i].robbed = true
    publish(i)

    local amount = math.random(Config.Reward.min, Config.Reward.max)
    if addMoney(src, amount) then
        TriggerClientEvent('clothesrob:notify', src, ('Du fikk $%d fra kassa.'):format(amount), 'success')
    end
end)

-- Raneren er ferdig med sin del (hun står med hendene opp)
RegisterNetEvent('clothesrob:scared', function(i)
    local inf = info[i]
    if inf and inf.state == 'robbing' and inf.robber == source then setState(i, 'scared') end
end)

-- Hun har ringt og setter seg på huk
RegisterNetEvent('clothesrob:cower', function(i)
    local inf = info[i]
    if inf and (inf.state == 'scared' or inf.state == 'robbing') then setState(i, 'cower') end
end)

-- Klienten la merke til skade før serveren
RegisterNetEvent('clothesrob:hurt', function(i)
    local ped = clerks[i]
    if not ped or not DoesEntityExist(ped) then return end
    local maxHp = GetEntityMaxHealth(ped)
    if maxHp <= 0 then return end
    local hp = GetEntityHealth(ped)
    if hp <= 0 then onHurt(i, true)
    elseif hp < maxHp then onHurt(i, false) end
end)

RegisterNetEvent('clothesrob:recovered', function(i)
    finishRecover(i)
end)

---------------------------------------------------------------------
-- Ting alle skal se/høre: replikker og åpen kasse
---------------------------------------------------------------------
local lastSay = {}
RegisterNetEvent('clothesrob:say', function(i, key, shout)
    local src = source
    if not info[i] or not Config.Speech[key] or distTo(src, i) > 30.0 then return end
    local t = GetGameTimer()
    if lastSay[src] and t - lastSay[src] < 400 then return end
    lastSay[src] = t
    TriggerClientEvent('clothesrob:say', -1, i, key, shout)
end)

RegisterNetEvent('clothesrob:till', function(i, open, c, model, rot)
    local src = source
    if not info[i] or distTo(src, i) > 30.0 then return end
    TriggerClientEvent('clothesrob:till', -1, i, open, c, model, rot)
end)

---------------------------------------------------------------------
-- Politiet (bare ett varsel per ran)
---------------------------------------------------------------------
RegisterNetEvent('clothesrob:requestAlert', function(i)
    local src = source
    local inf = info[i]
    if not inf or inf.alert or distTo(src, i) > 60.0 then return end
    inf.alert = true
    publish(i)
    TriggerClientEvent('clothesrob:doAlert', src, i)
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
    local src = source
    active[src] = nil
    lastSay[src] = nil
    for i, inf in pairs(info) do
        if inf.robber == src and inf.state == 'robbing' then
            setState(i, 'cower')
            commandOwner(i, 'cower')
        end
    end
end)
