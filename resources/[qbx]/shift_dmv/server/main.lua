local QBCore = exports['qb-core']:GetCoreObject()

local ActiveTheoryTests = {}
local ActiveDriveTests = {}

local function getClass(class)
    class = tostring(class or ''):lower()
    return class, Config.LicenseClasses[class]
end

local function getLicences(Player)
    local metadata = Player.PlayerData.metadata or {}
    metadata.licences = metadata.licences or {}
    return metadata.licences
end

local function getTheory(Player)
    local metadata = Player.PlayerData.metadata or {}
    metadata.dmv_theory = metadata.dmv_theory or {}
    return metadata.dmv_theory
end

local function getLicenseStatus(Player)
    local licences = getLicences(Player)
    local status = {}

    for key, value in pairs(licences) do
        status[key] = value
    end

    for class, classConfig in pairs(Config.LicenseClasses) do
        if classConfig.theory then
            status[classConfig.theory] = licences[classConfig.theory] == true
        end
    end

    return status
end

local function normalizeTheory(Player)
    local licences = getLicences(Player)
    local theory = getTheory(Player)
    local changed = false

    for _, obsoleteLicense in ipairs({ 'ce', 'teori_ce' }) do
        if licences[obsoleteLicense] ~= nil then
            licences[obsoleteLicense] = nil
            changed = true
        end
    end

    if theory.ce ~= nil then
        theory.ce = nil
        changed = true
    end

    for class, classConfig in pairs(Config.LicenseClasses) do
        if classConfig.theory and licences[classConfig.theory] then
            if not theory[class] or not licences[classConfig.theory] or not licences.teori then
                changed = true
            end

            theory[class] = true
            licences[classConfig.theory] = true
            licences.teori = true
        end
    end

    if changed then
        Player.Functions.SetMetaData('licences', licences)
        Player.Functions.SetMetaData('dmv_theory', theory)
    end
end

-- klasser som automatisk gir "Førerkort" når de tildeles (se lb-tablet/server/custom/frameworks/qbox/licenses.lua)
local CLASS_LICENSES_GRANT_FORERKORT = {
    am = true, a1 = true, a2 = true, a = true, b = true,
    be = true, c1 = true, c = true, d1 = true, d = true,
}

local function setLicense(Player, key, value)
    local licences = getLicences(Player)
    licences[key] = value

    if value and CLASS_LICENSES_GRANT_FORERKORT[key] then
        licences.forerkort = true
    end

    Player.Functions.SetMetaData('licences', licences)
end

local function removeAllItems(source, itemName)
    local inventory = exports.ox_inventory:Search(source, 'slots', itemName) or {}
    local removed = false

    for _, item in pairs(inventory) do
        exports.ox_inventory:RemoveItem(source, itemName, item.count or 1, item.metadata, item.slot)
        removed = true
    end

    return removed
end

local function getLicenseTypeString(licences)
    local typeList = {}

    for _, class in ipairs(Config.LicenseOrder or {}) do
        local classConfig = Config.LicenseClasses[class]
        if classConfig and licences[classConfig.license] then
            typeList[#typeList + 1] = classConfig.license:upper()
        end
    end

    return table.concat(typeList, ' ')
end

local function createDriverLicenseItem(source, Player, typeStr)
    local data = {
        firstname = Player.PlayerData.charinfo.firstname,
        lastname = Player.PlayerData.charinfo.lastname,
        birthdate = Player.PlayerData.charinfo.birthdate,
        type = typeStr,
        classes = typeStr
    }

    removeAllItems(source, 'driver_license')

    if GetResourceState('shift_idcard') == 'started' then
        exports.shift_idcard:CreateNorwegianDocument(source, 'driver_license', data)
    else
        exports.ox_inventory:AddItem(source, 'driver_license', 1, data)
    end
end

local function finishTemporaryPermit(source, Player)
    local licences = getLicences(Player)
    local removedItem = removeAllItems(source, 'temporary_driver_permit')
    local hadPermit = licences.temporary_driver_permit == true or removedItem

    if licences.temporary_driver_permit ~= nil or licences.temporary_driver_permit_expires ~= nil then
        licences.temporary_driver_permit = nil
        licences.temporary_driver_permit_expires = nil
        Player.Functions.SetMetaData('licences', licences)
    end

    if GetResourceState('shift_idcard') == 'started' then
        exports.shift_idcard:RemoveTemporaryPermit(source)
    end

    if hadPermit then
        TriggerClientEvent('QBCore:Notify', source, 'Du leverte inn det midlertidige forerbeviset til Statens vegvesen.', 'success', 6500)
    end
end

local function canPay(Player, cost)
    cost = tonumber(cost) or 0
    return cost <= 0 or Player.PlayerData.money.cash >= cost
end

local function takePayment(Player, cost)
    cost = tonumber(cost) or 0
    if cost <= 0 then return true end
    return Player.Functions.RemoveMoney('cash', cost)
end

local function takeFine(Player, amount, reason)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return true end

    if Player.PlayerData.money.cash >= amount then
        return Player.Functions.RemoveMoney('cash', amount, reason or 'dmv-fine')
    end

    return Player.Functions.RemoveMoney('bank', amount, reason or 'dmv-fine')
end

lib.callback.register('drivingschool:canAfford', function(source, cost)
    local Player = QBCore.Functions.GetPlayer(source)
    return Player and canPay(Player, cost)
end)

lib.callback.register('drivingschool:payDrivePenalties', function(source, penalties)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not ActiveDriveTests[source] then return false end

    penalties = type(penalties) == 'table' and penalties or {}
    local crashes = math.max(0, math.min(tonumber(penalties.crashes) or 0, 50))
    local crashFine = crashes * (Config.CrashFinePerCrash or 0)
    local wrongVehicleFine = penalties.wrongVehicle and (Config.WrongVehicleFine or 0) or 0
    local total = crashFine + wrongVehicleFine

    if total <= 0 then return true end

    takeFine(Player, total, 'dmv-drive-penalty')

    if crashFine > 0 then
        TriggerClientEvent('QBCore:Notify', source, ('Skadegebyr for %s krasj: %s kr.'):format(crashes, crashFine), 'error', 6500)
    end

    if wrongVehicleFine > 0 then
        TriggerClientEvent('QBCore:Notify', source, ('Bot for a ikke levere tilbake samme oppkjoringsbil: %s kr.'):format(wrongVehicleFine), 'error', 6500)
    end

    return true
end)

lib.callback.register('drivingschool:test:checkLicenses', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then normalizeTheory(Player) end
    return Player and getLicenseStatus(Player) or {}
end)

lib.callback.register('drivingschool:payTheoryTest', function(source, class)
    local Player = QBCore.Functions.GetPlayer(source)
    local className, classConfig = getClass(class)
    if not Player or not classConfig then return false end
    normalizeTheory(Player)

    local licences = getLicences(Player)
    if classConfig.requiresLicense and not licences[classConfig.requiresLicense] then
        TriggerClientEvent('QBCore:Notify', source, 'Du mangler forerkortklassen som kreves for denne utvidelsen.', 'error')
        return false
    end

    if classConfig.requiresTheory == false then
        TriggerClientEvent('QBCore:Notify', source, 'Denne klassen krever ikke egen teori.', 'error')
        return false
    end

    if classConfig.theory and licences[classConfig.theory] then
        TriggerClientEvent('QBCore:Notify', source, 'Du har allerede bestatt teori for denne klassen.', 'error')
        return false
    end

    if not takePayment(Player, classConfig.theoryCost) then
        TriggerClientEvent('QBCore:Notify', source, 'Ikke nok penger', 'error')
        return false
    end

    ActiveTheoryTests[source] = { class = className, startedAt = os.time() }
    return true
end)

lib.callback.register('drivingschool:setTeoriPassed', function(source, class)
    local Player = QBCore.Functions.GetPlayer(source)
    local className, classConfig = getClass(class)
    if not Player or not classConfig then return false end
    normalizeTheory(Player)

    local activeTheory = ActiveTheoryTests[source]
    if type(activeTheory) ~= 'table' or activeTheory.class ~= className then
        return false
    end

    -- Teoriprøven kan ikke fullføres på under 15 sekunder
    if os.time() - activeTheory.startedAt < 15 then
        return false
    end

    ActiveTheoryTests[source] = nil

    local licences = getLicences(Player)
    local theory = getTheory(Player)
    licences.teori = true
    licences[classConfig.theory] = true
    theory[className] = true
    if classConfig.requiresDriveTest == false then
        licences[classConfig.license] = true

        if CLASS_LICENSES_GRANT_FORERKORT[classConfig.license] then
            licences.forerkort = true
        end
    end
    Player.Functions.SetMetaData('licences', licences)
    Player.Functions.SetMetaData('dmv_theory', theory)

    if classConfig.requiresDriveTest == false then
        local typeStr = getLicenseTypeString(licences)
        createDriverLicenseItem(source, Player, typeStr)
        finishTemporaryPermit(source, Player)
        TriggerClientEvent('QBCore:Notify', source, 'Forerkortet ditt er utstedt.', 'success')
    end

    local message = classConfig.requiresDriveTest == false
        and ('Teori bestatt for %s. Lisensen er utstedt.'):format(classConfig.label)
        or ('Teori bestatt for %s. Velg oppkjoring nar du er klar.'):format(classConfig.label)

    TriggerClientEvent('QBCore:Notify', source, message, 'success')
    return true
end)

lib.callback.register('drivingschool:payDriveTest', function(source, class)
    local Player = QBCore.Functions.GetPlayer(source)
    local className, classConfig = getClass(class)
    if not Player or not classConfig then return false end
    normalizeTheory(Player)

    local licences = getLicences(Player)
    if licences[classConfig.license] then
        TriggerClientEvent('QBCore:Notify', source, 'Du har allerede denne klassen.', 'error')
        return false
    end

    if classConfig.requiresLicense and not licences[classConfig.requiresLicense] then
        TriggerClientEvent('QBCore:Notify', source, 'Du mangler forerkortklassen som kreves for denne utvidelsen.', 'error')
        return false
    end

    if classConfig.requiresTheory ~= false and (not classConfig.theory or not licences[classConfig.theory]) then
        TriggerClientEvent('QBCore:Notify', source, 'Du ma bestatte teori for denne klassen forst.', 'error')
        return false
    end

    if not takePayment(Player, classConfig.driveCost) then
        TriggerClientEvent('QBCore:Notify', source, 'Ikke nok penger', 'error')
        return false
    end

    ActiveDriveTests[source] = { class = className, startedAt = os.time() }
    return true
end)

lib.callback.register('drivingschool:completeDriveTest', function(source, class)
    local Player = QBCore.Functions.GetPlayer(source)
    local className, classConfig = getClass(class)
    if not Player or not classConfig then return false end

    local activeDrive = ActiveDriveTests[source]
    if type(activeDrive) ~= 'table' or activeDrive.class ~= className then
        return false
    end

    -- Oppkjøring kan ikke fullføres på under 60 sekunder
    if os.time() - activeDrive.startedAt < 60 then
        return false
    end

    ActiveDriveTests[source] = nil
    setLicense(Player, classConfig.license, true)
    local licences = getLicences(Player)
    local typeStr = getLicenseTypeString(licences)
    createDriverLicenseItem(source, Player, typeStr)
    finishTemporaryPermit(source, Player)
    TriggerClientEvent('QBCore:Notify', source, ('Oppkjoring bestatt. Du har fatt %s.'):format(classConfig.label), 'success')
    TriggerClientEvent('QBCore:Notify', source, 'Forerkortet ditt er utstedt.', 'success')
    return true
end)

RegisterNetEvent('drivingschool:cancelDriveTest', function()
    ActiveDriveTests[source] = nil
end)

RegisterNetEvent('drivingschool:cancelTheoryTest', function()
    ActiveTheoryTests[source] = nil
end)

AddEventHandler('playerDropped', function()
    ActiveTheoryTests[source] = nil
    ActiveDriveTests[source] = nil
end)

lib.callback.register('gg-drivingschool:server:GetLicense', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

    local licences = getLicences(Player)
    local typeStr = getLicenseTypeString(licences)

    if typeStr == '' then
        TriggerClientEvent('QBCore:Notify', source, 'Du har ingen fullforte forerkortklasser enda.', 'error')
        return
    end

    local inventory = exports.ox_inventory:Search(source, 'slots', 'driver_license') or {}
    local needsUpdate, slot = true, nil

    for _, item in pairs(inventory) do
        if item.metadata and item.metadata.type == typeStr then
            needsUpdate = false
        elseif item.metadata then
            slot = item.slot
        end
    end

    if not needsUpdate then
        TriggerClientEvent('QBCore:Notify', source, 'Du har allerede oppdatert forerkort.', 'error')
        return
    end

    local data = {
        firstname = Player.PlayerData.charinfo.firstname,
        lastname = Player.PlayerData.charinfo.lastname,
        birthdate = Player.PlayerData.charinfo.birthdate,
        type = typeStr,
        classes = typeStr,
        slot = slot
    }

    if slot then
        TriggerClientEvent('gg-drivingschool:client:confirmLicenseReplace', source, data)
    else
        if GetResourceState('shift_idcard') == 'started' then
            exports.shift_idcard:CreateNorwegianDocument(source, 'driver_license', data)
        else
            exports.ox_inventory:AddItem(source, 'driver_license', 1, data)
        end
        TriggerClientEvent('QBCore:Notify', source, 'Du har fatt forerkortet ditt.', 'success')
    end
end)

lib.callback.register('gg-drivingschool:server:ReplaceLicense', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end

    -- Bygg all lisensdata server-side; klientdata kan ikke stoles på
    local licences = getLicences(Player)
    local typeStr = getLicenseTypeString(licences)
    if typeStr == '' then return false end

    if not takePayment(Player, 700) then return false end

    -- createDriverLicenseItem fjerner gamle førerkort selv
    createDriverLicenseItem(source, Player, typeStr)

    return true
end)
