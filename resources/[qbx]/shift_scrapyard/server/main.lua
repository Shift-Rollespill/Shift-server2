local config = require 'config.server'
local currentVehicles = {}

local function isInList(name)
    if next(currentVehicles) then
        for i = 1, #currentVehicles do
            if currentVehicles[i] == name then
                return true
            end
        end
    end
    return false
end

local function generateVehicleList()
    table.wipe(currentVehicles)
    while #currentVehicles < 40 do
        local randVehicle = config.vehicles[math.random(1, #config.vehicles)]
        if not isInList(randVehicle) then
            currentVehicles[#currentVehicles + 1] = randVehicle
        end
    end

    TriggerClientEvent('qbx_scrapyard:client:setNewVehicles', -1, currentVehicles)
end

lib.callback.register('qbx_scrapyard:server:checkVehicleOwner', function(_, plate)
    local vehicle = MySQL.single.await('SELECT * FROM player_vehicles WHERE plate = ?', {plate})
    return vehicle and true or false
end)

RegisterNetEvent('qbx_scrapyard:server:sendVehicleListMail', function(message)
    local src = source
    if GetResourceState('lb-phone') ~= 'started' then
        return TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'lb-phone er ikke startet.'
        })
    end

    local player = exports.qbx_core:GetPlayer(src)
    local citizenId = player?.PlayerData?.citizenid
    if not citizenId then return end

    local phoneNumber = MySQL.scalar.await('SELECT phone_number FROM phone_phones WHERE owner_id = ? ORDER BY last_seen DESC LIMIT 1', { citizenId })
    if not phoneNumber then
        return TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'Fant ingen telefon koblet til lb-phone.'
        })
    end

    local address = exports['lb-phone']:GetEmailAddress(phoneNumber)
    if not address then
        return TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            description = 'Fant ingen e-postadresse for telefonen din.'
        })
    end

    exports['lb-phone']:SendMail({
        to = address,
        sender = locale('email.sender'),
        subject = locale('email.subject'),
        message = message
    })
end)

RegisterNetEvent('QBCore:Server:OnPlayerLoaded', function()
    TriggerClientEvent('qbx_scrapyard:client:setNewVehicles', source, currentVehicles)
end)

RegisterNetEvent('qbx_scrapyard:server:scrapVehicle', function(listKey, netId)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    local entity = NetworkGetEntityFromNetworkId(netId)
    if not player or not listKey or not DoesEntityExist(entity) then return end

    -- Spilleren må faktisk stå ved kjøretøyet
    local playerCoords = GetEntityCoords(GetPlayerPed(src))
    if #(playerCoords - GetEntityCoords(entity)) > 15.0 then return end

    -- Eide kjøretøy kan ikke skrotes
    local plate = GetVehicleNumberPlateText(entity)
    if plate then
        local owned = MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1', { plate:gsub('^%s+', ''):gsub('%s+$', '') })
        if owned then return end
    end

    local model = GetEntityModel(entity)
    local vehicleData = exports.qbx_core:GetVehiclesByHash(model)
    if not vehicleData or vehicleData.category ~= listKey then return end

    local listIndex
    for i = 1, #currentVehicles do
        local listVehicleData = exports.qbx_core:GetVehiclesByName(currentVehicles[i])
        if listVehicleData and listVehicleData.category == listKey then
            listIndex = i
            break
        end
    end

    if not listIndex then return end

    DeleteEntity(entity)
    
    for _ = 1, math.random(2, 4), 1 do
        local item = config.items[math.random(1, #config.items)]
        exports.ox_inventory:AddItem(src, item, math.random(25, 45))
        Wait(500)
    end

    local luck = math.random(1, 8)
    local odd = math.random(1, 8)
    if luck == odd then
        local random = math.random(10, 20)
        exports.ox_inventory:AddItem(src, 'rubber', random)
    end

    table.remove(currentVehicles, listIndex)
    TriggerClientEvent('qbx_scrapyard:client:setNewVehicles', -1, currentVehicles)
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    SetTimeout(2000, generateVehicleList)
end)

SetInterval(generateVehicleList, 60 * 60000)
