QBCore = exports['qb-core']:GetCoreObject()

local timeOut = false
local Cooldown = false
local nextrob = 0
local start = false
local lastrob = 0
local itemdelete = false

-- Throttle for belønnings-events: hindrer at en cheater spammer AddItem/AddMoney
-- mens en annen spiller har startet ranet (start == true).
local rewardThrottle = {}
local function canClaimReward(src, key, minSeconds)
    local nowMs = GetGameTimer()
    rewardThrottle[src] = rewardThrottle[src] or {}
    local last = rewardThrottle[src][key] or 0
    if nowMs - last < (minSeconds or 1) * 1000 then
        return false
    end
    rewardThrottle[src][key] = nowMs
    return true
end

AddEventHandler('playerDropped', function()
    rewardThrottle[source] = nil
end)

-- Webhook ligger kun på serveren (shared/config.lua sendes til alle klienter).
local WEBHOOK_URL = "https://discord.com/api/webhooks/1452638159845462168/y1cGvMOReTAPOohrW6HNEykL-CWFz365ezIGW-MdzBRCc5e8XRdlUbm2B5OX9_0Moy_B"

-- Hvem som startet ranet (brukes for å hindre at andre kan nullstille cooldown)
local robberSrc = nil
local robId = 0 -- øker for hvert nytt ran, så en gammel nedtelling ikke nullstiller et nytt ran

-- Tak på hvor mye som kan hentes ut per ran (hindrer spam av belønnings-events)
local BANK_CENTER = vector3(985.0, 2650.0, 39.7)
local MAX_REWARD_DISTANCE = 60.0
local claims = { trolley = 0, box = 0, vitrine = 0 }
local function resetClaims()
    claims = { trolley = 0, box = 0, vitrine = 0 }
end

local function nearBank(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - BANK_CENTER) <= MAX_REWARD_DISTANCE
end

local function canClaim(kind, max)
    if claims[kind] >= max then return false end
    claims[kind] = claims[kind] + 1
    return true
end

---------------------------------------------------------------------------
-- Bankdørene (402-411) styres nå av dette scriptet selv (client/doors.lua),
-- ikke av estrp-DoorSystem. Serveren husker hvilke dører som er åpne og
-- sender det til alle spillere. Alt som ikke står her er LÅST.
---------------------------------------------------------------------------
local DoorState = {} -- ['406'] = true betyr åpen

-- Hvilke dører hvert steg i ranet åpner
local SyncDoors = {
    doortovault = { 406 },
    tomanagers = { 407 },
    enablepanel3 = { 408 },
    togarage = { 403, 404, 405 },
    firstmelted = { 410 },
    secondmelted = { 411 },
    openvault = { 409 },
    vaultblown = { 409 },
}

local function broadcastDoors()
    TriggerClientEvent('estrp-r68robbery:client:doors', -1, DoorState)
end

local function lockBankDoors()
    DoorState = {}
    broadcastDoors()
    TriggerClientEvent('estrp-r68robbery:client:lockdoors', -1)
end

QBCore.Functions.CreateCallback('estrp-r68robbery:server:getDoors', function(source, cb)
    cb(DoorState)
end)

local function resetRobbery()
    lockBankDoors()
    start = false
    robberSrc = nil
    resetClaims()
    -- NB: lastrob nullstilles IKKE her, ellers blir Config.cooldown ignorert
    TriggerClientEvent('estrp-r68robbery:client:synced', -1, "finishheist")
end

RegisterNetEvent('estrp-r68robbery:server:bankrefresh', function()
    if not start then return end
    if itemdelete == false then
    itemdelete = true
        local myId = robId
        local timer = Config.Bankclear * 60000
        while timer > 0 do
            Wait(1000)
            timer = timer - 1000
            if robId ~= myId then break end -- et nytt ran har startet
        end
        if robId == myId then
            RemoveGuards()
            resetRobbery()
            guardsspawned = false
        end
        itemdelete = false
    end
end)

-- Kun lokal (ikke net-event), så klienter ikke kan nullstille ranet selv
AddEventHandler('estrp-r68robbery:server:reset', function()
    resetRobbery()
end)

QBCore.Functions.CreateCallback('estrp-r68robbery:server:isActive', function(source, cb)
    cb(start)
end)

-- Lås dørene når scriptet starter (f.eks. etter serverrestart)
AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetTimeout(5000, function()
        if not start then lockBankDoors() end
    end)
end)

RegisterNetEvent('estrp-r68robbery:server:spawnguards', function()
    if not guardsspawned then
        if Config.EnableGuards then
        SpawnGuards()
        guardsspawned = true
    end
    end
    end)

-- Server-Side Event to Create Guards, Remove them and Loot them.
spawnedGuards = {}

--- @return nil
RemoveGuards = function()
    for i=1, #spawnedGuards, 1 do
        if DoesEntityExist(spawnedGuards[i]) then
            DeleteEntity(spawnedGuards[i])
        end
    end
    spawnedGuards = {}
end

SpawnGuards = function()
    local netIds = {}
    local netId
        for _, v in pairs(Config.Guards) do
            for _, coord in pairs(v.coords) do
                local ped = Config.PedParameters.Ped or "s_m_y_blackops_03"
                local weapon = Config.PedParameters.Weapon[math.random(1, #Config.PedParameters.Weapon)] or GetHashKey("WEAPON_UNARMED")
                local guard = CreatePed(30, GetHashKey(ped), coord.x, coord.y, coord.z, coord.w, true, false)
                GiveWeaponToPed(guard, weapon, 255, false, true)
                local armor = math.random(Config.PedParameters.MinArmor, Config.PedParameters.MaxArmor) or 0
                SetPedArmour(guard, armor)
                spawnedGuards[#spawnedGuards+1] = guard
                while not DoesEntityExist(guard) do Wait(25) end
                netId = NetworkGetNetworkIdFromEntity(guard)
                netIds[#netIds+1] = netId
                Wait(25)
            end
        end
        TriggerClientEvent('estrp-r68robbery:client:SpawnGuards', -1 ,netIds)
end

--Syncing Events for Trolleys..
RegisterNetEvent('estrp-r68robbery:server:TrolleySync', function(type, trolleyid, arg1, arg2)
    TriggerClientEvent('estrp-r68robbery:client:TrolleySync', -1, type, trolleyid, arg1, arg2)
end)

RegisterServerEvent('estrp-r68robbery:addTrolleyZone')
AddEventHandler('estrp-r68robbery:addTrolleyZone', function(trolleyNetId, event)
    TriggerClientEvent('estrp-r68robbery:addTrolleyZoneClient', -1, trolleyNetId, event)
end)

RegisterServerEvent('estrp-r68robbery:removeTrolleyZone')
AddEventHandler('estrp-r68robbery:removeTrolleyZone', function(trolleyNetId)
    TriggerClientEvent('estrp-r68robbery:removeTrolleyZoneClient', -1, trolleyNetId)
end)

RegisterNetEvent('estrp-r68robbery:server:rewardItem', function()
    if not start then return end  -- ✅ Only proceed if start == true
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if not xPlayer then return end
    if not nearBank(src) then return end
    if not canClaimReward(src, 'box', 10) then return end
    if not canClaim('box', #Config.Targets) then return end

    local citizenID = xPlayer.PlayerData.citizenid  -- Assuming citizenid is stored here
    local characterName = xPlayer.PlayerData.charinfo.firstname .. " " .. xPlayer.PlayerData.charinfo.lastname

    local itemIndex = math.random(1, #Config.BoxRewards)
    local rewardItem = Config.BoxRewards[itemIndex]["item"]
    local minAmount = Config.BoxRewards[itemIndex]["amount"]["min"]
    local maxAmount = Config.BoxRewards[itemIndex]["amount"]["max"]
    local amount = math.random(minAmount, maxAmount)

    -- Construct the message
    local discordColor = 762640
    local message = Text("Citizenid") .. ": " .. citizenID .. "\n" ..
                    Text("Name") .. ": " .. characterName .. "\n" ..
                    Text("safetydepositbox") .. "\n" .. rewardItem .. " x" .. amount

    if Config.inventory == 'ox' then
        if exports.ox_inventory:CanCarryItem(src, rewardItem, amount) then
            exports.ox_inventory:AddItem(src, rewardItem, amount) -- Fixed to include src parameter
            sendToDiscord(message, discordColor)
        else
            NotifiServ(src, { text = Text("cantcarry"), icon = 'fa-solid fa-x', color = '#ff0000' })
        end
    elseif Config.inventory == 'other' then
        xPlayer.Functions.AddItem(rewardItem, amount)
        sendToDiscord(message, discordColor)
    else
        -- Handle other inventory types or default case if needed
    end
end)

RegisterNetEvent('estrp-r68robbery:server:rewardItemtrolley')
AddEventHandler('estrp-r68robbery:server:rewardItemtrolley', function()
    if not start then return end  -- ✅ Only proceed if start == true
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if not xPlayer then return end
    if not nearBank(src) then return end
    if not canClaimReward(src, 'trolley', 30) then return end
    if not canClaim('trolley', Config.MaxTrolleys) then return end

    local citizenID = xPlayer.PlayerData.citizenid  -- Assuming citizenid is stored here
    local characterName = xPlayer.PlayerData.charinfo.firstname .. " " .. xPlayer.PlayerData.charinfo.lastname

    local itemIndex = math.random(1, #Config.GoldTrolley)
    local rewardItem = Config.GoldTrolley[itemIndex]["item"]
    local minAmount = Config.GoldTrolley[itemIndex]["amount"]["min"]
    local maxAmount = Config.GoldTrolley[itemIndex]["amount"]["max"]
    local amount = math.random(minAmount, maxAmount)
    local discordColor = 762640
    local message = Text("Citizenid") .. ": " .. citizenID .. "\n" ..
    Text("Name") .. ": " .. characterName .. "\n" ..
    Text("goldtrolly") .. "\n" .. rewardItem .. " x" .. amount

    if Config.inventory == 'ox' then
        if exports.ox_inventory:CanCarryItem(src, rewardItem, amount) then
            exports.ox_inventory:AddItem(src, rewardItem, amount) -- Fixed to include src parameter
            sendToDiscord(message, discordColor)
           else
            NotifiServ(src, { text = Text("cantcarry"), icon = 'fa-solid fa-x', color = '#ff0000' })
        end
    elseif Config.inventory == 'other' then
        xPlayer.Functions.AddItem(rewardItem, amount)
        sendToDiscord(message, discordColor)
    else
    end
end)

RegisterNetEvent('estrp-r68robbery:rewardCash')
AddEventHandler('estrp-r68robbery:rewardCash', function()
    if not start then return end  -- ✅ Only proceed if start == true
    local _source = source
    local xPlayer = QBCore.Functions.GetPlayer(_source)
    if not xPlayer then return end
    if not nearBank(_source) then return end
    if not canClaimReward(_source, 'trolley', 30) then return end
    if not canClaim('trolley', Config.MaxTrolleys) then return end

    local reward
    local markedreward
    local discordColor = 16711680
    
    if Config.Marked then
        markedreward = {worth = math.random(Config.Trollymin, Config.Trollymax)}
        reward = math.random(Config.Trollymin, Config.Trollymax)
    else
        reward = math.random(Config.Trollymin, Config.Trollymax)
    end

    local X = math.random(1, 8)

    local citizenID = xPlayer.PlayerData.citizenid  -- Assuming citizenid is stored here
    local characterName = xPlayer.PlayerData.charinfo.firstname .. " " .. xPlayer.PlayerData.charinfo.lastname

    local messagedirty = Text("Citizenid") .. ": " .. citizenID .. "\n" .. 
                         Text("Name") .. ": " .. characterName .. "\n" .. 
                         Text("dirtymoney") .. "\n" .. reward .. "$"

    local messageclean = Text("Citizenid") .. ": " .. citizenID .. "\n" .. 
                         Text("Name") .. ": " .. characterName .. "\n" .. 
                         Text("cleanmoney") .. "\n" .. reward .. "$"

    if Config.inventory == 'ox' then
        if Config.dirty then
             if Config.Marked then
                xPlayer.Functions.AddItem('markedbills', 1, false, markedreward)
                    local messagemarked = Text("Citizenid") .. ": " .. citizenID .. "\n" .. 
                    Text("Name") .. ": " .. characterName .. "\n" .. 
                    Text("dirtymoney") .. "\n" .. markedreward.worth .. "$"
                    sendToDiscord(messagemarked, discordColor)
            else
                if Config.Blackmoneytoitem then
                    xPlayer.Functions.AddItem(Config.Moneyitem, reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                else
                    xPlayer.Functions.AddMoney("black_money", reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                end
            end
        elseif Config.clean then
            xPlayer.Functions.AddMoney("cash", reward)
            local discordColor = 16711680
            sendToDiscord(messageclean, discordColor)
        end
    elseif Config.inventory == 'qb' then
        if Config.dirty then
             if Config.Marked then
                xPlayer.Functions.AddItem('markedbills', 1, false, markedreward)
                    local messagemarked = Text("Citizenid") .. ": " .. citizenID .. "\n" .. 
                    Text("Name") .. ": " .. characterName .. "\n" .. 
                    Text("dirtymoney") .. "\n" .. markedreward.worth .. "$"
                    sendToDiscord(messagemarked, discordColor)
            else
                if Config.Blackmoneytoitem then
                    xPlayer.Functions.AddItem(Config.Moneyitem, reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                else
                    xPlayer.Functions.AddMoney("black_money", reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                end
            end
        elseif Config.clean then
            xPlayer.Functions.AddMoney("cash", reward)
            local discordColor = 16711680
            sendToDiscord(messageclean, discordColor)
        end
    elseif Config.inventory == 'other' then
        if Config.dirty then
             if Config.Marked then
                xPlayer.Functions.AddItem('markedbills', 1, false, markedreward)
                    local messagemarked = Text("Citizenid") .. ": " .. citizenID .. "\n" .. 
                    Text("Name") .. ": " .. characterName .. "\n" .. 
                    Text("dirtymoney") .. "\n" .. markedreward.worth .. "$"
                    sendToDiscord(messagemarked, discordColor)
            else
                if Config.Blackmoneytoitem then
                    xPlayer.Functions.AddItem(Config.Moneyitem, reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                else
                    xPlayer.Functions.AddMoney("black_money", reward)
                    local discordColor = 16711680
                    sendToDiscord(messagedirty, discordColor)
                end
            end
        elseif Config.clean then
            xPlayer.Functions.AddMoney("cash", reward)
            local discordColor = 16711680
            sendToDiscord(messageclean, discordColor)
        end
    end
end)

RegisterServerEvent('estrp-r68robbery:server:CutrewardItem')
AddEventHandler('estrp-r68robbery:server:CutrewardItem', function(reward, count, type)
    if not start then return end  -- ✅ Only proceed if start == true
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if not xPlayer then return end
    if not nearBank(src) then return end
    if not canClaimReward(src, 'cut', 10) then return end
    if not canClaim('vitrine', 1) then return end
    local whitelistItems = {}
    local sourcePed = GetPlayerPed(src)
    local sourceCoords = GetEntityCoords(sourcePed)
    local citizenID = xPlayer.PlayerData.citizenid  -- Assuming citizenid is stored here
    local characterName = xPlayer.PlayerData.charinfo.firstname .. " " .. xPlayer.PlayerData.charinfo.lastname
    
    
    -- Load whitelist items from the new Config.Safesetup
    for k, v in pairs(Config.Safesetup.Vitrine.rewards) do
        whitelistItems[v.reward] = true
    end
    
    if whitelistItems[reward] then
        if Config.inventory == 'ox' then
            if exports.ox_inventory:CanCarryItem(src, reward, 1) then
                exports.ox_inventory:AddItem(src, reward, 1) -- Fixed to include src parameter
                local discordColor = 762640
                local message = Text("Citizenid") .. ": " .. citizenID .. "\n" ..
                Text("Name") .. ": " .. characterName .. "\n" ..
                Text("vitrinereward") .. "\n" .. reward .. " x 1"
                        sendToDiscord(message, discordColor)
            else
                NotifiServ(src, { text = Text("cantcarry"), icon = 'fa-solid fa-x', color = '#ff0000' })
            end
        elseif Config.inventory == 'other' then
            xPlayer.Functions.AddItem(reward, 1)
            local discordColor = 762640
            local message = Text("Citizenid") .. ": " .. citizenID .. "\n" ..
            Text("Name") .. ": " .. characterName .. "\n" ..
            Text("vitrinereward") .. "\n" .. reward .. " x 1"
                    sendToDiscord(message, discordColor)
        end
    end
end)

RegisterNetEvent('estrp-r68robbery:server:setVitrineState', function(stateType, state, k)
    Config.Targets[k][stateType] = state
    TriggerClientEvent('estrp-r68robbery:client:setVitrineState', -1, stateType, state, k)
end)

RegisterNetEvent('estrp-r68robbery:server:setPCState', function(stateType, state, k)
    Config.PCS[k][stateType] = state
    TriggerClientEvent('estrp-r68robbery:client:setPCState', -1, stateType, state, k)
end)

RegisterNetEvent('estrp-r68robbery:server:setPanelState', function(stateType, state, k)
    Config.Panels[k][stateType] = state
    TriggerClientEvent('estrp-r68robbery:client:setPanelState', -1, stateType, state, k)
end)

RegisterNetEvent('estrp-r68robbery:server:setThermiteState', function(stateType, state, k)
    Config.ThermiteLocations[k][stateType] = state
    TriggerClientEvent('estrp-r68robbery:client:setThermiteState', -1, stateType, state, k)
end)

QBCore.Functions.CreateCallback('estrp-r68robbery:server:checkPoliceCount', function(source, cb) 
    if Config.CopsNeeded == 0 then
    cb(true)
    return
end

    local copcount = 0
    local Players = QBCore.Functions.GetPlayers()

    for i = 1, #Players, 1 do
        local xPlayer = QBCore.Functions.GetPlayer(Players[i])

       -- Check if the player's job is in the police jobs list
       for _, policeJob in ipairs(Config.PoliceJobs) do
        local job = xPlayer and xPlayer.PlayerData and xPlayer.PlayerData.job
        if job and job.name == policeJob and job.onduty then
            copcount = copcount + 1
                
                -- If enough police are found, trigger callback and return early
                if copcount >= Config.CopsNeeded then
                    cb(true)
                    return -- Exit the function, stopping the loop
                end
            end
        end
    end

    -- If not enough police officers are found
    cb(false)
    -- Notify the player who tried to start the robbery
    NotifiServ(source, { title = Config.title, text = Text('nocops'), icon = 'fa-solid fa-building-shield', color = '#ff0000' })
end)

QBCore.Functions.CreateCallback('estrp-r68robbery:server:checkTime', function(source, cb)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)
    if (os.time() - lastrob) < Config.cooldown and lastrob ~= 0 then
        local seconds = Config.cooldown - (os.time() - lastrob)
       NotifiServ(src, { title = Config.title, text = Text('vaultrobbery') .. " " .. math.floor(seconds / 60) .. '' .. Text('minutes'), icon = 'key', color = '#ff0000' })
        cb(false)
    elseif start then
        -- Et ran pågår allerede
        NotifiServ(src, { title = Config.title, text = Text('cantdo'), icon = 'key', color = '#ff0000' })
        cb(false)
    else
        lastrob = os.time()
        start = true
        robId = robId + 1
        robberSrc = src
        resetClaims()
        cb(true)
    end
end)

--- On robbery fail (kun den som startet ranet kan avbryte det)
RegisterServerEvent("estrp-r68robbery:server:failedrobbery")
AddEventHandler("estrp-r68robbery:server:failedrobbery", function()
    local src = source
    if src ~= robberSrc then return end
    lastrob = 0
    start = false
    robberSrc = nil
end)

QBCore.Functions.CreateCallback('estrp-r68robbery:getitem', function(source, cb, itemName)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then
        cb(false)
        return
    end

    local item = Player.Functions.GetItemByName(itemName)
    if item and item.amount > 0 then
        cb(true)
    else
        cb(false)
    end
end)


RegisterServerEvent("estrp-r68robbery:removec4")
AddEventHandler("estrp-r68robbery:removec4", function()
    local src = source
    local xPlayer = QBCore.Functions.GetPlayer(src)
    if xPlayer then
        xPlayer.Functions.RemoveItem('c4_bomb', 1)
    end
end)


RegisterServerEvent('estrp-r68robbery:server:removethermite')
AddEventHandler('estrp-r68robbery:server:removethermite', function(item)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        player.Functions.RemoveItem("thermite", 1)
    end
end)

RegisterServerEvent('estrp-r68robbery:server:removeusb')
AddEventHandler('estrp-r68robbery:server:removeusb', function(item)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        player.Functions.RemoveItem("hack_usb", 1)
    end
end)

RegisterServerEvent('estrp-r68robbery:server:removedrill')
AddEventHandler('estrp-r68robbery:server:removedrill', function(item)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        player.Functions.RemoveItem("drill", 1)
    end
end)

RegisterServerEvent('estrp-r68robbery:server:removethermal')
AddEventHandler('estrp-r68robbery:server:removethermal', function(item)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        player.Functions.RemoveItem("thermaldrill", 1)
    end
end)

RegisterServerEvent('estrp-r68robbery:server:removecutter')
AddEventHandler('estrp-r68robbery:server:removecutter', function(item)
    local src = source
    local player = QBCore.Functions.GetPlayer(src)

    if player then
        player.Functions.RemoveItem("glass_cutter", 1)
    end
end)


RegisterServerEvent('estrp-r68robbery:server:particleFx')
AddEventHandler('estrp-r68robbery:server:particleFx', function(pos)
    TriggerClientEvent('estrp-r68robbery:client:particleFx', -1, pos)
end)

--- Main door
RegisterNetEvent('estrp-r68robbery:server:syncopen', function(doorCoords)
    TriggerClientEvent('estrp-r68robbery:client:Syncopen', -1, doorCoords)
    local xPlayer = QBCore.Functions.GetPlayer(source)
    if not xPlayer then return end
    local discordColor = 762640
    local name = xPlayer.PlayerData.charinfo.firstname .. " " .. xPlayer.PlayerData.charinfo.lastname
    sendToDiscord(Text("Citizenid") .. xPlayer.PlayerData.citizenid .. "\n" ..Text("Name") .. name .. "\n" .. Text("hasstarted"), discordColor)
end)

RegisterServerEvent('estrp-r68robbery:server:synced')
AddEventHandler('estrp-r68robbery:server:synced', function(syncevent, index, index2)
    local doors = SyncDoors[syncevent]
    if doors then
        -- Dører kan bare åpnes mens et ran pågår
        if not start then return end
        for _, id in ipairs(doors) do DoorState[tostring(id)] = true end
        broadcastDoors()
    end
    TriggerClientEvent('estrp-r68robbery:client:synced', -1, syncevent, index, index2)
end)

RegisterServerEvent("estrp-r68robbery:resetRobberyForAll")
AddEventHandler("estrp-r68robbery:resetRobberyForAll", function()
    TriggerClientEvent("estrp-r68robbery:resetRobberyClient", -1)
end)

RegisterServerEvent('estrp-r68robbery:server:globalObject')
AddEventHandler('estrp-r68robbery:server:globalObject', function(object, item)
    TriggerClientEvent('estrp-r68robbery:client:globalObject', -1, object, item)
end)


AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then return end
    RemoveGuards()
end)

RegisterServerEvent("estrp-r68robbery:removeguards")
AddEventHandler('estrp-r68robbery:removeguards', function()
RemoveGuards()
end)


function sendToDiscord(message, color, imageUrl)
    local webHook = WEBHOOK_URL
    local embedData = {
        {
            ["title"] = "estrp-r68robbery",
            ["footer"] = {
                ["text"] = os.date("%c"),
                ["icon_url"] = "https://dunb17ur4ymx4.cloudfront.net/webstore/logos/a5f11b3a00f23659bf0a0d8b64f1932abaff3eba.png"
            },
            ["description"] = message,
            ["color"] = color or 16711680, -- Default to red if no color is provided
        }
    }

    PerformHttpRequest(webHook, function(err, text, headers)
        if err ~= 200 then
            --print("Error sending to Discord:", err)
        end
    end, 'POST', json.encode({
        username = "estrp-r68robbery",
        embeds = embedData
    }), { ['Content-Type'] = 'application/json' })
end
