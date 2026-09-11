local sharedConfig = require 'config.shared'

local ox_inventory = exports.ox_inventory
local documentTable = 'shift_idcard_documents'
local tableReady = false

local function now()
    return os.time()
end

local function formatDate(timestamp)
    if not timestamp then return nil end
    return os.date('%d.%m.%Y', timestamp)
end

local function addDays(timestamp, days)
    return timestamp + (days * 24 * 60 * 60)
end

local function getLicences(player)
    player.PlayerData.metadata = player.PlayerData.metadata or {}
    player.PlayerData.metadata.licences = player.PlayerData.metadata.licences or {}
    return player.PlayerData.metadata.licences
end

local function hasCompletedDriverLicense(player)
    local licences = getLicences(player)
    for _, license in ipairs({ 'am', 'a1', 'a2', 'a', 'b', 'be', 'c1', 'c', 'd1', 'd' }) do
        if licences[license] == true then
            return true
        end
    end

    return false
end

local function randomDigits(length)
    local value = {}

    for i = 1, length do
        value[i] = tostring(math.random(0, 9))
    end

    return table.concat(value)
end

local function normalizeSex(gender)
    if gender == 1 or gender == '1' or gender == 'F' or gender == 'Dame' then
        return 'K/F'
    end

    return 'M'
end

local function toClassString(classes)
    if type(classes) == 'table' then
        return table.concat(classes, ' ')
    end

    if type(classes) == 'string' and classes ~= '' then
        return classes
    end

    return ''
end

local function getPlayer(src)
    return exports.qbx_core:GetPlayer(src)
end

local function getCharData(src)
    local player = getPlayer(src)
    if not player or not player.PlayerData then return nil end

    local charinfo = player.PlayerData.charinfo or {}

    return player, {
        citizenid = player.PlayerData.citizenid,
        firstname = charinfo.firstname or '',
        lastname = charinfo.lastname or '',
        birthdate = charinfo.birthdate or '',
        sex = normalizeSex(charinfo.gender),
        nationality = charinfo.nationality or 'Norwegian',
        height = charinfo.height or 180
    }
end

local function documentDefaults(itemName, overrides)
    overrides = overrides or {}

    local issuedAt = overrides.issuedAt or now()
    local expiresAt = overrides.expiresAt

    if not expiresAt then
        if itemName == 'id_card' then
            expiresAt = addDays(issuedAt, 365 * 16)
        elseif itemName == 'driver_license' then
            expiresAt = addDays(issuedAt, 365 * 15)
        elseif itemName == 'temporary_driver_permit' then
            expiresAt = addDays(issuedAt, 5)
        end
    end

    return issuedAt, expiresAt
end

local function ensureTable()
    if tableReady then return end

    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(64) NOT NULL,
            `document_type` VARCHAR(64) NOT NULL,
            `document_number` VARCHAR(32) NOT NULL,
            `issued_at` BIGINT NOT NULL,
            `expires_at` BIGINT DEFAULT NULL,
            `metadata` LONGTEXT DEFAULT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `citizen_document` (`citizenid`, `document_type`)
        )
    ]]):format(documentTable))

    tableReady = true

    MySQL.query.await(('ALTER TABLE `%s` MODIFY COLUMN `issued_at` BIGINT NOT NULL'):format(documentTable))
    MySQL.query.await(('ALTER TABLE `%s` MODIFY COLUMN `expires_at` BIGINT DEFAULT NULL'):format(documentTable))
end

CreateThread(function()
    math.randomseed(GetGameTimer() + os.time())
    ensureTable()
end)

local function getDocumentRow(citizenid, itemName)
    ensureTable()
    return MySQL.single.await(('SELECT * FROM `%s` WHERE citizenid = ? AND document_type = ?'):format(documentTable), { citizenid, itemName })
end

local function upsertDocument(citizenid, itemName, documentNumber, issuedAt, expiresAt, metadata)
    ensureTable()
    MySQL.update.await(([[
        INSERT INTO `%s` (citizenid, document_type, document_number, issued_at, expires_at, metadata)
        VALUES (?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            document_number = VALUES(document_number),
            issued_at = VALUES(issued_at),
            expires_at = VALUES(expires_at),
            metadata = VALUES(metadata)
    ]]):format(documentTable), {
        citizenid,
        itemName,
        documentNumber,
        issuedAt,
        expiresAt,
        json.encode(metadata)
    })
end

local function buildMetadata(src, itemName, overrides)
    overrides = overrides or {}

    local _, data = getCharData(src)
    if not data then return nil end

    local issuedAt, expiresAt = documentDefaults(itemName, overrides)
    local documentNumber = overrides.documentNumber or randomDigits(itemName == 'temporary_driver_permit' and 11 or 9)
    local row = getDocumentRow(data.citizenid, itemName)
    local stored = {}

    if row then
        stored = row.metadata and json.decode(row.metadata) or {}
        documentNumber = row.document_number or stored.documentNumber or documentNumber
        issuedAt = row.issued_at or stored.issuedAt or issuedAt
        expiresAt = row.expires_at or stored.expiresAt or expiresAt
    end

    if itemName == 'id_card' then
        local expectedExpiry = addDays(issuedAt, 365 * 16)
        if not expiresAt or expiresAt < expectedExpiry then
            expiresAt = expectedExpiry
        end
    end

    local classes = overrides.classes or overrides.type or stored.classes or stored.type
    if itemName == 'temporary_driver_permit' then
        classes = 'B'
    end

    local metadata = {
        cardtype = itemName,
        citizenid = data.citizenid,
        firstname = overrides.firstname or stored.firstname or data.firstname,
        lastname = overrides.lastname or stored.lastname or data.lastname,
        birthdate = overrides.birthdate or stored.birthdate or data.birthdate,
        sex = overrides.sex or stored.sex or data.sex,
        nationality = overrides.nationality or stored.nationality or data.nationality,
        height = overrides.height or stored.height or data.height,
        documentNumber = documentNumber,
        documentNo = documentNumber,
        can = overrides.can or stored.can or randomDigits(6),
        issuedAt = issuedAt,
        expiresAt = expiresAt,
        issued = formatDate(issuedAt),
        expires = formatDate(expiresAt),
        validFrom = formatDate(issuedAt),
        validTo = formatDate(expiresAt),
        authority = itemName == 'driver_license' and 'Statens vegvesen' or 'Politiet',
        classes = toClassString(classes),
        type = toClassString(classes),
        reason = overrides.reason or stored.reason or 'Nytt forerkort er under produksjon'
    }

    if stored.mugShot then
        metadata.mugShot = stored.mugShot
        metadata.portraitVersion = stored.portraitVersion
    end

    if overrides.mugShot then
        metadata.mugShot = overrides.mugShot
        metadata.portraitVersion = overrides.portraitVersion
    end

    upsertDocument(data.citizenid, itemName, documentNumber, issuedAt, expiresAt, metadata)

    return metadata
end

local function addDocumentItem(src, itemName, overrides)
    local metadata = buildMetadata(src, itemName, overrides)
    if not metadata then return false end

    return ox_inventory:AddItem(src, itemName, 1, metadata)
end

local function updateDocumentItem(src, itemName, overrides)
    local items = ox_inventory:Search(src, 'slots', itemName) or {}

    for _, item in pairs(items) do
        ox_inventory:RemoveItem(src, itemName, item.count or 1, item.metadata, item.slot)
    end

    return addDocumentItem(src, itemName, overrides)
end

local function ensureTemporaryPermit(src)
    local player, data = getCharData(src)
    if not player or not data then return end

    if hasCompletedDriverLicense(player) then
        local items = ox_inventory:Search(src, 'slots', 'temporary_driver_permit') or {}
        for _, item in pairs(items) do
            ox_inventory:RemoveItem(src, 'temporary_driver_permit', item.count or 1, item.metadata, item.slot)
        end

        local licences = getLicences(player)
        if licences.temporary_driver_permit ~= nil or licences.temporary_driver_permit_expires ~= nil then
            licences.temporary_driver_permit = nil
            licences.temporary_driver_permit_expires = nil
            player.Functions.SetMetaData('licences', licences)
        end
        return
    end

    local row = getDocumentRow(data.citizenid, 'temporary_driver_permit')
    if row and row.expires_at and row.expires_at <= now() then
        local items = ox_inventory:Search(src, 'slots', 'temporary_driver_permit') or {}
        for _, item in pairs(items) do
            ox_inventory:RemoveItem(src, 'temporary_driver_permit', item.count or 1, item.metadata, item.slot)
        end
        local licences = getLicences(player)
        if licences.temporary_driver_permit ~= nil or licences.temporary_driver_permit_expires ~= true then
            licences.temporary_driver_permit = nil
            licences.temporary_driver_permit_expires = true
            player.Functions.SetMetaData('licences', licences)
        end
        return
    end

    if row then
        local licences = getLicences(player)
        if licences.temporary_driver_permit ~= true or licences.temporary_driver_permit_expires ~= nil then
            licences.temporary_driver_permit = true
            licences.temporary_driver_permit_expires = nil
            player.Functions.SetMetaData('licences', licences)
        end
        return
    end

    local metadata = buildMetadata(src, 'temporary_driver_permit', {
        classes = 'B',
        reason = 'Nytt forerkort er under produksjon'
    })

    if not metadata then return end

    ox_inventory:AddItem(src, 'temporary_driver_permit', 1, metadata)

    local licences = getLicences(player)
    licences.temporary_driver_permit = true
    licences.temporary_driver_permit_expires = nil
    player.Functions.SetMetaData('licences', licences)
end

local function removeTemporaryPermit(src)
    local player = getPlayer(src)
    if not player then return false end

    local removed = false
    local items = ox_inventory:Search(src, 'slots', 'temporary_driver_permit') or {}
    for _, item in pairs(items) do
        ox_inventory:RemoveItem(src, 'temporary_driver_permit', item.count or 1, item.metadata, item.slot)
        removed = true
    end

    local licences = getLicences(player)
    if licences.temporary_driver_permit ~= nil or licences.temporary_driver_permit_expires ~= nil then
        licences.temporary_driver_permit = nil
        licences.temporary_driver_permit_expires = nil
        player.Functions.SetMetaData('licences', licences)
        removed = true
    end

    return removed
end

function NewMetaDataLicense(src, itemName, slot)
    local item = slot and ox_inventory:GetSlot(src, slot)
    if not item or item.name ~= itemName then return end
    local _, owner = getCharData(src)
    if not owner or (item.metadata and item.metadata.citizenid and item.metadata.citizenid ~= owner.citizenid) then return end
    local newMetaDataItem = item

    local metadata = buildMetadata(src, itemName, newMetaDataItem.metadata) or newMetaDataItem.metadata or {}
    local photo = lib.callback.await('um-idcard:client:callBack:getMugShot', src)
    if type(photo) ~= 'string' or not photo:match('^data:image/png;base64,') then
        TriggerClientEvent('um-idcard:client:notifyOx', src, {title='Kortbilde', desc='Kunne ikke ta et transparent bilde. Prøv igjen om litt.', icon='id-card', iconColor='red'})
        return
    end
    metadata.mugShot = photo
    metadata.portraitVersion = 2
    local current = ox_inventory:GetSlot(src, slot)
    local _, currentOwner = getCharData(src)
    if not currentOwner or currentOwner.citizenid ~= owner.citizenid or not current or current.name ~= itemName
        or (current.metadata and current.metadata.citizenid and current.metadata.citizenid ~= owner.citizenid) then return end

    local _, charData = getCharData(src)
    if charData then
        upsertDocument(charData.citizenid, itemName, metadata.documentNumber or randomDigits(9), metadata.issuedAt or now(), metadata.expiresAt, metadata)
    end

    ox_inventory:SetMetadata(src, newMetaDataItem.slot, metadata)
    TriggerEvent('um-idcard:server:sendData', src, itemName, metadata, newMetaDataItem.slot)
    return true
end

RegisterNetEvent('shift_idcard:server:ensureDocuments', function()
    ensureTemporaryPermit(source)
end)

CreateThread(function()
    while true do
        Wait(30 * 60 * 1000)

        local players = exports.qbx_core:GetQBPlayers()
        for source, _ in pairs(players) do
            ensureTemporaryPermit(source)
        end
    end
end)

-- Lokal event (IKKE nettverk): trigges kun server-side fra denne ressursen.
-- Registrering som RegisterNetEvent ville latt en klient fjerne items fra vilkårlige spillere.
AddEventHandler('um-idcard:server:sendData', function(src, item, metadata, slot)
    metadata = metadata or {}

    if metadata.expiresAt and metadata.expiresAt <= now() then
        if slot then
            ox_inventory:RemoveItem(src, item, 1, metadata, slot)
        end

        TriggerClientEvent('um-idcard:client:notifyOx', src, {
            title = 'Dokument utgatt',
            desc = 'Dette dokumentet er ikke lenger gyldig.',
            icon = 'id-card',
            iconColor = 'red'
        })
        return
    end

    local _, holder = getCharData(src)
    if metadata.mugShot and metadata.portraitVersion ~= 2 and holder and metadata.citizenid == holder.citizenid then
        if NewMetaDataLicense(src, item, slot) then return end
    end

    if metadata.mugShot then
        local source = src

        lib.callback('um-idcard:client:callBack:getClosestPlayer', src, function(player)
            if player ~= 0 then
                TriggerClientEvent('um-idcard:client:notifyOx', src, {
                    title = 'Du viste dokumentet',
                    desc = 'Du viser dokumentet til narmeste person.',
                    icon = 'id-card',
                    iconColor = 'green'
                })

                src = player
            end

            local _, charData = getCharData(source)
            local data = {}

            for key, value in pairs(metadata) do
                data[key] = value
            end

            if charData then
                data.citizenid = data.citizenid or charData.citizenid
                data.firstname = data.firstname or charData.firstname
                data.lastname = data.lastname or charData.lastname
                data.birthdate = data.birthdate or charData.birthdate
                data.sex = data.sex or charData.sex
                data.nationality = data.nationality or charData.nationality
                data.height = data.height or charData.height
            end

            data.cardtype = item or data.cardtype or 'id_card'
            data.mugShot = metadata.mugShot

            TriggerClientEvent('um-idcard:client:sendData', src, data)
        end)

        TriggerClientEvent('um-idcard:client:startAnim', src, item)
    else
        NewMetaDataLicense(src, item, slot)
    end
end)

exports('BuildDocumentMetadata', buildMetadata)
exports('CreateNorwegianDocument', addDocumentItem)
exports('UpdateNorwegianDocument', updateDocumentItem)
exports('EnsureTemporaryPermit', ensureTemporaryPermit)
exports('RemoveTemporaryPermit', removeTemporaryPermit)

for k, _ in pairs(sharedConfig.licenses) do
    CreateRegisterItem(k)
end
