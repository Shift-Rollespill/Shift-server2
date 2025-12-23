local QBCore = exports['qb-core']:GetCoreObject()

---------------------------------
--  BETALING / TEORI
---------------------------------

lib.callback.register('gg-drivingschool:payment', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

    if Player.Functions.RemoveMoney('cash', Config.TestCost) then
        TriggerClientEvent('gg-drivingschool:paymentSuccess', source)
    else
        TriggerClientEvent('QBCore:Notify', source, "Ikke nok penger", "error")
    end
end)

lib.callback.register('drivingschool:canAfford', function(source, cost)
    local Player = QBCore.Functions.GetPlayer(source)
    return Player and Player.PlayerData.money.cash >= cost
end)

lib.callback.register('drivingschool:setTeoriPassed', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end

    local meta = Player.PlayerData.metadata
    meta.licences = meta.licences or {}

    -- ✅ Gi teori og B-lisens samtidig
    local newLicenseGiven = false
    if not meta.licences.teori then
        meta.licences.teori = true
        newLicenseGiven = true
    end

    if not meta.licences.b then
        meta.licences.b = true
        newLicenseGiven = true
    end

    Player.Functions.SetMetaData('licences', meta.licences)

    if newLicenseGiven then
        TriggerClientEvent('QBCore:Notify', source, 'Teori og klasse B bestått!', 'success')
    end

    return true
end)


RegisterNetEvent('gg-drivingschool:setTheoryPassed', function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if Player then
        local meta = Player.PlayerData.metadata
        meta.licences = meta.licences or {}
        meta.licences.teori = true
        Player.Functions.SetMetaData('licences', meta.licences)
        TriggerClientEvent('QBCore:Notify', src, 'Du har bestått teoriprøven!', 'success')
    end
end)

---------------------------------
--  HENT / OPPDATER FØRERKORT
---------------------------------

lib.callback.register('gg-drivingschool:server:GetLicense', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

    local meta = Player.PlayerData.metadata.licences or {}
    if not meta.teori or (not meta.b and not meta.a and not meta.d) then
        exports.ox_inventory:RemoveItem(source, 'driver_license', 999)
        TriggerClientEvent('QBCore:Notify', source, 'Du har mistet førerkortet. Gå til DMV for å oppdatere.', 'error')
        return
    end

    local inv = exports.ox_inventory:Search(source, 'slots', 'driver_license')
    local typeList = {}
if meta.b then table.insert(typeList, 'B') end
if meta.a then table.insert(typeList, 'A') end
if meta.c then table.insert(typeList, 'C') end
if meta.d then table.insert(typeList, 'D') end
    local typeStr = table.concat(typeList, ' ')
    local slot, needsUpdate = nil, true

    for _, item in pairs(inv) do
        if item.metadata and item.metadata.type == typeStr then
            needsUpdate = false
        elseif item.metadata then
            slot = item.slot
        end
    end

    if not needsUpdate then
        TriggerClientEvent('QBCore:Notify', source, 'Du har allerede førerkortet ditt.', 'error')
        return
    end

    local data = {
        firstname = Player.PlayerData.charinfo.firstname,
        lastname = Player.PlayerData.charinfo.lastname,
        birthdate = Player.PlayerData.charinfo.birthdate,
        type = typeStr,
        slot = slot
    }

    if slot then
        TriggerClientEvent('gg-drivingschool:client:confirmLicenseReplace', source, data)
    else
        exports.ox_inventory:AddItem(source, 'driver_license', 1, data)
        TriggerClientEvent('QBCore:Notify', source, 'Du har fått førerkortet ditt.', 'success')
    end
end)

lib.callback.register('gg-drivingschool:server:ReplaceLicense', function(source, data)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end

    if not Player.Functions.RemoveMoney('cash', 700) then return false end

    local inventory = exports.ox_inventory:Search(source, 'slots', 'driver_license')
for _, item in pairs(inventory or {}) do
    exports.ox_inventory:RemoveItem(source, 'driver_license', item.count, item.metadata, item.slot)
end


    exports.ox_inventory:AddItem(source, 'driver_license', 1, {
        firstname = data.firstname,
        lastname = data.lastname,
        birthdate = data.birthdate,
        type = data.type
    })

    return true
end)


---------------------------------
--  LISENSER OG KLASSER
---------------------------------

lib.callback.register('drivingschool:test:checkLicenses', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    return Player and Player.PlayerData.metadata.licences or {}
end)

lib.callback.register('drivingschool:payAndSetLicense', function(source, class, cost)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
 
    local meta = Player.PlayerData.metadata
    meta.licences = meta.licences or {}

    if meta.licences[class] then
        TriggerClientEvent('QBCore:Notify', source, "Du har allerede denne klassen.", "error")
        return false
    end

    if not Player.Functions.RemoveMoney('cash', cost) then
        TriggerClientEvent('QBCore:Notify', source, "Ikke nok penger", "error")
        return false
    end

    meta.licences[class] = true
    Player.Functions.SetMetaData('licences', meta.licences)
    return true
end)

---------------------------------
--  MANUELLE / ADMIN KOMMANDOER
---------------------------------

-- RegisterCommand('fullførFørerkort', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if not Player then return end

--     local meta = Player.PlayerData.metadata
--     meta.licences = { teori = true, b = true }
--     Player.Functions.SetMetaData('licences', meta.licences)

--     exports.ox_inventory:RemoveItem(source, 'driver_license', 999)
--     exports.ox_inventory:AddItem(source, 'driver_license', 1, {
--         firstname = Player.PlayerData.charinfo.firstname,
--         lastname = Player.PlayerData.charinfo.lastname,
--         birthdate = Player.PlayerData.charinfo.birthdate,
--         type = "B"
--     })

--     TriggerClientEvent('QBCore:Notify', source, 'Teori og oppkjøring fullført. Førerkort utstedt.', 'success')
-- end)

-- RegisterCommand('nullstillLisenser', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if Player then
--         Player.Functions.SetMetaData('licences', {})
--         TriggerClientEvent('QBCore:Notify', source, 'Alle lisenser er nullstilt.', 'success')
--     end
-- end)

-- RegisterCommand('giTeori', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if Player then
--         local meta = Player.PlayerData.metadata
--         meta.licences = meta.licences or {}
--         meta.licences.teori = true
--         Player.Functions.SetMetaData('licences', meta.licences)
--         TriggerClientEvent('QBCore:Notify', source, 'Teori-lisens lagt til.', 'success')
--     end
-- end)

-- RegisterCommand('giB', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if Player then
--         local meta = Player.PlayerData.metadata
--         meta.licences = meta.licences or {}
--         meta.licences.b = true
--         Player.Functions.SetMetaData('licences', meta.licences)
--         TriggerClientEvent('QBCore:Notify', source, 'Du har fått B-lisens (bil)', 'success')
--     end
-- end)

-- RegisterCommand('giA', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if Player then
--         local meta = Player.PlayerData.metadata
--         meta.licences = meta.licences or {}
--         meta.licences.a = true
--         Player.Functions.SetMetaData('licences', meta.licences)
--         TriggerClientEvent('QBCore:Notify', source, 'Du har fått A-lisens (motorsykkel)', 'success')
--     end
-- end)

-- RegisterCommand('giD', function(source)
--     local Player = QBCore.Functions.GetPlayer(source)
--     if Player then
--         local meta = Player.PlayerData.metadata
--         meta.licences = meta.licences or {}
--         meta.licences.d = true
--         Player.Functions.SetMetaData('licences', meta.licences)
--         TriggerClientEvent('QBCore:Notify', source, 'Du har fått D-lisens (buss)', 'success')
--     end
-- end)
