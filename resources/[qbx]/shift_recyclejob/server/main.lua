local config = require 'config.server'
local clientConfig = require 'config.client'
local lastDelivery = {}

RegisterNetEvent('qbx_recycle:server:getItem', function()
    local src = source

    -- Spilleren må stå ved leveringspunktet
    local coords = GetEntityCoords(GetPlayerPed(src))
    local drop = clientConfig.dropLocation
    if #(coords - vec3(drop.x, drop.y, drop.z)) > 10.0 then return end

    -- Leveringer tar minst ~9 sek (plukk + lever); blokker spam
    local nowTime = os.time()
    if lastDelivery[src] and nowTime - lastDelivery[src] < 5 then return end
    lastDelivery[src] = nowTime

    for _ = 1, math.random(1, config.maxItemsReceived), 1 do
        local randItem = config.itemTable[math.random(1, #config.itemTable)]
        local amount = math.random(config.minItemReceivedQty, config.maxItemReceivedQty)
        if exports.ox_inventory:CanCarryItem(src, randItem, amount) then
            exports.ox_inventory:AddItem(src, randItem, amount)
            Wait(500)
        else
            exports.qbx_core:Notify(src, locale('error.overweight_check'), 'error')
        end
    end

    local chance = math.random(1, 100)
    if chance < 7 then
        if exports.ox_inventory:CanCarryItem(src, config.chanceItem, 1) then
            exports.ox_inventory:AddItem(src, config.chanceItem, 1)
        else
            exports.qbx_core:Notify(src, locale('error.overweight_check'), 'error')
        end
    end

    local luck = math.random(1, 10)
    local odd = math.random(1, 10)
    if luck == odd then
        local random = math.random(1, 3)
        if exports.ox_inventory:CanCarryItem(src, config.luckyItem, random) then
            exports.ox_inventory:AddItem(src, config.luckyItem, random)
        else
            exports.qbx_core:Notify(src, locale('error.overweight_check'), 'error')
        end
    end

    -- Veldig liten sjanse for å finne et vanlig blueprint (ikke våpen-spesifikt)
    local rareRoll = math.random(1, 100)
    if rareRoll <= config.rareItemChance then
        if exports.ox_inventory:CanCarryItem(src, config.rareItem, 1) then
            exports.ox_inventory:AddItem(src, config.rareItem, 1)
        else
            exports.qbx_core:Notify(src, locale('error.overweight_check'), 'error')
        end
    end
end)

AddEventHandler('playerDropped', function()
    lastDelivery[source] = nil
end)