local offers = {}
local readyStashes = {}
local contactSessions = {}
local contactRotation = 0
local activeContactPlug
local burnedNpcNumbers = {}
local activeMachines = {}

local function now()
    return os.time()
end

-- Fallback-nummer når ingen aktiv kontakt finnes (phone.lua sin getSystemNumber er lokal der)
local function getSystemNumber()
    return tostring(Config.Phone.systemNumber or '47912345'):gsub('%D', '')
end

local function clamp(value, min, max)
    value = tonumber(value) or 0
    if value < min then return min end
    if value > max then return max end
    return value
end

local function randomRange(range)
    return math.random(range.min, range.max)
end

local function round(value)
    return math.floor((tonumber(value) or 0) + 0.5)
end

local function isDebugSeconds()
    return Config.Debug == true and Config.DebugSeconds == true
end

local function isNpcMode()
    return (Config.Mode or 'npc') ~= 'machine'
end

local function isMachineMode()
    return (Config.Mode or 'npc') == 'machine'
end

local function washerConfigFor(isFixed)
    return isFixed and Config.FixedWashers or Config.PortableWasher
end

local function machineSystemEnabled(isFixed)
    if isFixed then return isMachineMode() end
    return isNpcMode() and Config.PortableWasher.enabled
end

local function toDuration(value)
    value = tonumber(value) or 0
    if isDebugSeconds() then
        return math.max(1, math.floor(value))
    end

    return math.floor(value * 60)
end

local function normalizeText(value)
    value = tostring(value or ''):lower()
    value = value:gsub('[%z\1-\31]', '')
    return value
end

local function containsAny(text, entries)
    text = normalizeText(text)

    for i = 1, #entries do
        if text:find(normalizeText(entries[i]), 1, true) then
            return true
        end
    end

    return false
end

local function pickText(list)
    if type(list) ~= 'table' or #list == 0 then
        return ''
    end

    return list[math.random(1, #list)]
end

local function generateNorwegianNumber()
    local firstDigit = math.random(1, 2) == 1 and 4 or 9
    return tostring(firstDigit) .. string.format('%07d', math.random(0, 9999999))
end

local function formatContactNumber(number)
    number = tostring(number or ''):gsub('%D', '')
    if number == '' then
        return ''
    end

    while #number < 8 do
        number = '0' .. number
    end

    number = number:sub(1, 8)
    return ('%s %s %s'):format(number:sub(1, 3), number:sub(4, 5), number:sub(6, 8))
end

local function generateContactName()
    return pickText(Config.Phone.senders)
end

local function normalizeContactRow(row)
    if not row then return nil end

    row.phone_number = tostring(row.phone_number or row.contact_number or ''):gsub('%D', '')
    row.display_number = tostring(row.display_number or formatContactNumber(row.phone_number))
    row.contact_name = tostring(row.contact_name or row.name or pickText(Config.Phone.senders))

    return row
end

local function chooseEscapePoint()
    return Config.Contact.escapePoints[math.random(1, #Config.Contact.escapePoints)]
end

local function getCitizenPhoneNumber(citizenid)
    return MySQL.scalar.await([[
        SELECT phone_number
        FROM phone_last_phone
        WHERE id = ?
        LIMIT 1
    ]], { citizenid }) or MySQL.scalar.await([[
        SELECT phone_number
        FROM phone_phones
        WHERE owner_id = ?
        ORDER BY last_seen DESC
        LIMIT 1
    ]], { citizenid }) or MySQL.scalar.await([[
        SELECT JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.phone'))
        FROM players
        WHERE citizenid = ?
        LIMIT 1
    ]], { citizenid })
end

local function encodeCoords(coords)
    return json.encode({
        x = coords.x,
        y = coords.y,
        z = coords.z,
        w = coords.w or 0.0,
    })
end

local function decodeCoords(value)
    local decoded = value and json.decode(value) or {}
    return vec4(decoded.x or 0.0, decoded.y or 0.0, decoded.z or 0.0, decoded.w or 0.0)
end

local function getPlayer(source)
    return exports.qbx_core:GetPlayer(source)
end

local function getCitizenid(source)
    local player = getPlayer(source)
    return player and player.PlayerData and player.PlayerData.citizenid or nil, player
end

local function getFullName(player)
    local charinfo = player and player.PlayerData and player.PlayerData.charinfo or {}
    local first = tostring(charinfo.firstname or '')
    local last = tostring(charinfo.lastname or '')
    local name = (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')
    return name ~= '' and name or 'Ukjent'
end

local function isAdmin(source)
    if source == 0 then return true end
    if Config.DebugAllowEveryone then return true end

    local permissions = exports.qbx_core:GetPermission(source) or {}
    local adminPermissions = Config.AdminPermissions or { 'god', 'admin' }

    for i = 1, #adminPermissions do
        local permission = adminPermissions[i]
        if permissions[permission] or IsPlayerAceAllowed(source, permission) then
            return true
        end
    end

    if Config.AdminAce and Config.AdminAce ~= '' and IsPlayerAceAllowed(source, Config.AdminAce) then
        return true
    end

    return false
end

local function notify(source, message, notifyType)
    if source and source > 0 then
        TriggerClientEvent('ox_lib:notify', source, {
            type = notifyType or 'info',
            description = message,
        })
    else
        print(('[Money wash] %s'):format(message))
    end
end

local function logAction(citizenid, action, amount, metadata)
    MySQL.insert.await([[
        INSERT INTO shift_moneywash_logs (citizenid, action, amount, metadata, created_at)
        VALUES (?, ?, ?, ?, ?)
    ]], {
        citizenid,
        action,
        amount or 0,
        metadata and json.encode(metadata) or nil,
        now(),
    })

    if Config.Webhook.enabled and Config.Webhook.url ~= '' then
        local source = citizenid and (exports.qbx_core:GetPlayerByCitizenId(citizenid) or {}).PlayerData
        local src = source and source.source
        local fullName = 'Ukjent'
        local discordId = 'ukjent'
        local licenseId = 'ukjent'

        if src and src > 0 then
            local p = getPlayer(src)
            if p then fullName = getFullName(p) end
            discordId = GetPlayerIdentifierByType(src, 'discord') or 'ukjent'
            licenseId = GetPlayerIdentifierByType(src, 'license') or 'ukjent'
        end

        PerformHttpRequest(Config.Webhook.url, function() end, 'POST', json.encode({
            username = 'Shift Moneywash',
            embeds = {
                {
                    title = action,
                    description = ('👤 %s\n🪪 Citizenid: %s\n💬 Discord: %s\n🔑 License: %s\n💰 Beløp: %s'):format(
                        fullName, citizenid or 'ukjent', discordId, licenseId, amount or 0
                    ),
                    color = 16766720,
                    footer = { text = os.date('%Y-%m-%d %H:%M:%S') },
                },
            },
        }), { ['Content-Type'] = 'application/json' })
    end
end

local function ensureTables()
    if not Config.Database.autoCreateTables then return end

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_moneywash_profiles` (
            `citizenid` VARCHAR(64) NOT NULL,
            `heat` INT NOT NULL DEFAULT 0,
            `reputation` INT NOT NULL DEFAULT 0,
            `cooldown_until` INT NOT NULL DEFAULT 0,
            `updated_at` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`citizenid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_moneywash_washes` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `owner_citizenid` VARCHAR(64) NOT NULL,
            `owner_name` VARCHAR(128) NOT NULL DEFAULT '',
            `contact_number` VARCHAR(16) NOT NULL DEFAULT '',
            `contact_name` VARCHAR(128) NOT NULL DEFAULT '',
            `washer_type` VARCHAR(32) NOT NULL,
            `amount_dirty` INT NOT NULL,
            `amount_clean` INT NOT NULL,
            `tax_rate` INT NOT NULL,
            `status` VARCHAR(32) NOT NULL DEFAULT 'pending',
            `stash_coords` LONGTEXT NULL,
            `area_coords` LONGTEXT NULL,
            `radius` FLOAT NOT NULL DEFAULT 250,
            `ready_at` INT NOT NULL,
            `expires_at` INT NOT NULL,
            `claimed_by` VARCHAR(64) NULL,
            `robbed_by` VARCHAR(64) NULL,
            `event_state` LONGTEXT NULL,
            `created_at` INT NOT NULL,
            `updated_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_owner_status` (`owner_citizenid`, `status`),
            KEY `idx_status_ready` (`status`, `ready_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])

    MySQL.query.await([[ALTER TABLE `shift_moneywash_washes` ADD COLUMN IF NOT EXISTS `contact_number` VARCHAR(16) NOT NULL DEFAULT '']])
    MySQL.query.await([[ALTER TABLE `shift_moneywash_washes` ADD COLUMN IF NOT EXISTS `contact_name` VARCHAR(128) NOT NULL DEFAULT '']])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_moneywash_contacts` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `phone_number` VARCHAR(16) NOT NULL,
            `display_number` VARCHAR(16) NOT NULL,
            `contact_name` VARCHAR(128) NOT NULL,
            `status` VARCHAR(32) NOT NULL DEFAULT 'active',
            `traceable` TINYINT(1) NOT NULL DEFAULT 1,
            `reason` VARCHAR(64) NOT NULL DEFAULT 'auto',
            `burned_at` INT NOT NULL DEFAULT 0,
            `created_at` INT NOT NULL DEFAULT 0,
            `updated_at` INT NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `uniq_phone_number` (`phone_number`),
            KEY `idx_status` (`status`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `shift_moneywash_logs` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(64) NULL,
            `action` VARCHAR(64) NOT NULL,
            `amount` INT NOT NULL DEFAULT 0,
            `metadata` LONGTEXT NULL,
            `created_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_citizenid` (`citizenid`),
            KEY `idx_action` (`action`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end

local function getProfile(citizenid)
    local row = MySQL.single.await('SELECT * FROM shift_moneywash_profiles WHERE citizenid = ? LIMIT 1', { citizenid })
    local current = now()

    if not row then
        MySQL.insert.await([[
            INSERT INTO shift_moneywash_profiles (citizenid, heat, reputation, cooldown_until, updated_at)
            VALUES (?, ?, ?, 0, ?)
        ]], { citizenid, 0, Config.Reputation.start, current })

        return {
            citizenid = citizenid,
            heat = 0,
            reputation = Config.Reputation.start,
            cooldown_until = 0,
            updated_at = current,
        }
    end

    local heat = tonumber(row.heat) or 0
    local updatedAt = tonumber(row.updated_at) or current
    local decayWindow = toDuration(Config.Heat.decayEveryMinutes)
    local intervals = math.floor(math.max(0, current - updatedAt) / decayWindow)

    if intervals > 0 and heat > 0 then
        heat = clamp(heat - (intervals * Config.Heat.decayAmount), 0, Config.Heat.max)
        MySQL.update.await('UPDATE shift_moneywash_profiles SET heat = ?, updated_at = ? WHERE citizenid = ?', {
            heat,
            current,
            citizenid,
        })
    end

    return {
        citizenid = citizenid,
        heat = heat,
        reputation = tonumber(row.reputation) or Config.Reputation.start,
        cooldown_until = tonumber(row.cooldown_until) or 0,
        updated_at = current,
    }
end

local function updateProfile(citizenid, heatDelta, repDelta, cooldownUntil)
    local profile = getProfile(citizenid)
    local heat = clamp(profile.heat + (heatDelta or 0), 0, Config.Heat.max)
    local reputation = clamp(profile.reputation + (repDelta or 0), 0, Config.Reputation.max)

    MySQL.update.await([[
        UPDATE shift_moneywash_profiles
        SET heat = ?, reputation = ?, cooldown_until = GREATEST(cooldown_until, ?), updated_at = ?
        WHERE citizenid = ?
    ]], {
        heat,
        reputation,
        cooldownUntil or 0,
        now(),
        citizenid,
    })

    return heat, reputation
end

local function createContactPlug(reason)
    local current = now()
    local contactNumber = generateNorwegianNumber()
    local contactName = generateContactName()
    local displayNumber = formatContactNumber(contactNumber)

    local id = MySQL.insert.await([[
        INSERT INTO shift_moneywash_contacts
            (phone_number, display_number, contact_name, status, traceable, reason, burned_at, created_at, updated_at)
        VALUES (?, ?, ?, 'active', 1, ?, 0, ?, ?)
    ]], {
        contactNumber,
        displayNumber,
        contactName,
        reason or 'auto',
        current,
        current,
    })

    activeContactPlug = normalizeContactRow({
        id = id,
        phone_number = contactNumber,
        display_number = displayNumber,
        contact_name = contactName,
        status = 'active',
        traceable = 1,
        reason = reason or 'auto',
        created_at = current,
        updated_at = current,
    })

    return activeContactPlug
end

local function getActiveContactPlug()
    if activeContactPlug and activeContactPlug.phone_number ~= '' and activeContactPlug.status == 'active' then
        return activeContactPlug
    end

    local row = MySQL.single.await([[
        SELECT *
        FROM shift_moneywash_contacts
        WHERE status = 'active'
        ORDER BY updated_at DESC, id DESC
        LIMIT 1
    ]])

    if row then
        activeContactPlug = normalizeContactRow(row)
        return activeContactPlug
    end

    return createContactPlug('seed')
end

local function rotateContactPlug(reason)
    local current = now()
    local row = getActiveContactPlug()
    if row and row.id then
        MySQL.update.await([[
            UPDATE shift_moneywash_contacts
            SET status = 'burned', burned_at = ?, updated_at = ?
            WHERE id = ? AND status = 'active'
        ]], { current, current, row.id })
    end

    activeContactPlug = nil
    return createContactPlug(reason or 'rotation')
end

local function traceContactPlug(phoneNumber, burn)
    phoneNumber = tostring(phoneNumber or ''):gsub('%D', '')
    if phoneNumber == '' then
        return nil
    end

    local row = MySQL.single.await([[
        SELECT *
        FROM shift_moneywash_contacts
        WHERE phone_number = ?
        LIMIT 1
    ]], { phoneNumber })

    if not row then
        return nil
    end

    row = normalizeContactRow(row)

    if burn and row.status == 'active' then
        rotateContactPlug('trace')
    end

    return row
end

exports('TraceContactNumber', traceContactPlug)

local function loadBurnedNpcs()
    burnedNpcNumbers = {}
    local numbers = {}
    for i = 1, #Config.StarterNPCs do
        local npc = Config.StarterNPCs[i]
        if npc.number then
            numbers[#numbers + 1] = tostring(npc.number):gsub('%D', '')
        end
    end
    if #numbers == 0 then return end

    local placeholders = string.rep('?,', #numbers):sub(1, -2)
    local rows = MySQL.query.await(
        'SELECT phone_number FROM shift_moneywash_contacts WHERE phone_number IN (' .. placeholders .. ') AND status = \'burned\'',
        numbers
    ) or {}

    for i = 1, #rows do
        burnedNpcNumbers[tostring(rows[i].phone_number):gsub('%D', '')] = true
    end
end

local function burnNpcNumber(number, reason)
    number = tostring(number or ''):gsub('%D', '')
    if number == '' then return 0 end

    burnedNpcNumbers[number] = true

    local current = now()
    MySQL.query.await([[
        INSERT INTO shift_moneywash_contacts
            (phone_number, display_number, contact_name, status, reason, burned_at, created_at, updated_at)
        VALUES (?, ?, 'NPC', 'burned', ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE status = 'burned', burned_at = ?, reason = ?, updated_at = ?
    ]], {
        number, formatContactNumber(number), reason or 'trace', current, current, current,
        current, reason or 'trace', current,
    })

    local affected = 0
    for citizenid, session in pairs(contactSessions) do
        if session.contactNumber == number then
            local src = session.source
            if src and offers[src] then
                offers[src] = nil
                TriggerClientEvent('shift_moneywash:client:removeContact', src)
            end
            local contactName = session.contactName or pickText(Config.Phone.senders)
            Phone.SendFromNumberToCitizen(number, citizenid, contactName, pickText(Config.Phone.contactReplies.burned), 'Messages')
            logAction(citizenid, 'contact_burned', 0, { reason = reason or 'trace', number = number })
            contactSessions[citizenid] = nil
            affected = affected + 1
        end
    end

    local burned = {}
    for num in pairs(burnedNpcNumbers) do burned[#burned + 1] = num end
    TriggerClientEvent('shift_moneywash:client:rebuildStarters', -1, burned)
    return affected
end

exports('BurnNpcNumber', burnNpcNumber)

local function hasItem(source, item, count)
    if not item then return true end
    return (exports.ox_inventory:Search(source, 'count', item) or 0) >= (count or 1)
end

local function countDirty(source)
    return exports.ox_inventory:Search(source, 'count', Config.Items.dirty) or 0
end

local function addDirtyMoney(source, amount, reason)
    amount = round(amount)
    if amount <= 0 then return false end
    local ok = exports.ox_inventory:AddItem(source, Config.Items.dirty, amount)
    if ok then
        local citizenid = getCitizenid(source)
        logAction(citizenid, 'dirty_money_added', amount, { reason = reason or 'unknown' })
    end
    return ok == true
end

local function removeDirtyMoney(source, amount)
    amount = round(amount)
    if amount <= 0 then return false end
    return exports.ox_inventory:RemoveItem(source, Config.Items.dirty, amount) == true
end

exports('GiveDirtyMoney', addDirtyMoney)
exports('RemoveDirtyMoney', removeDirtyMoney)
exports('GetDirtyMoney', countDirty)

local function addCleanReward(source, amount)
    amount = round(amount)
    if amount <= 0 then return false end

    if Config.CleanReward.type == 'item' then
        return exports.ox_inventory:AddItem(source, Config.CleanReward.item, amount) == true
    end

    local player = getPlayer(source)
    if not player then return false end

    if Config.CleanReward.type == 'bank' then
        return player.Functions.AddMoney('bank', amount, 'moneywash-payout') == true
    end

    return player.Functions.AddMoney('cash', amount, 'moneywash-payout') == true
end

local function weightedPick(entries)
    local total = 0
    for _, entry in ipairs(entries) do
        total = total + (entry.weight or 1)
    end

    local roll = math.random(1, math.max(total, 1))
    local running = 0

    for _, entry in ipairs(entries) do
        running = running + (entry.weight or 1)
        if roll <= running then return entry end
    end

    return entries[1]
end

local function chooseWasher(source, profile)
    local available = {}

    for key, washer in pairs(Config.Washers) do
        if profile.reputation >= (washer.repRequired or 0) then
            available[#available + 1] = {
                key = key,
                weight = washer.weight or 1,
            }
        end
    end

    if #available == 0 then return nil end
    local selected = weightedPick(available)
    return selected.key, Config.Washers[selected.key]
end

local function chooseCoords(list)
    return list[math.random(1, #list)]
end

local function calculateOffer(washer, profile, amount)
    local tax = randomRange(washer.tax)
    tax = clamp(tax + math.floor(profile.heat / 20) - math.floor(profile.reputation / 35), washer.tax.min, washer.tax.max + 8)

    local waitMinutes = randomRange(washer.waitMinutes)
    waitMinutes = waitMinutes + math.floor(profile.heat / 15) - math.floor(profile.reputation / 30)
    waitMinutes = math.max(5, waitMinutes)

    local amountFactor = math.floor((amount or 0) / Config.Risk.amountDivisor)
    local risk = washer.baseRisk + amountFactor + math.floor(profile.heat * Config.Risk.heatMultiplier) - math.floor(profile.reputation * Config.Risk.reputationReduction)
    risk = clamp(risk, 1, Config.Risk.max)

    local radius = washer.radius + (profile.heat * 2.0) - (profile.reputation * 1.25)
    radius = clamp(radius, 40.0, 400.0)

    return tax, waitMinutes, risk, radius
end

local function getEventState(row)
    return row.event_state and json.decode(row.event_state) or {}
end

local function serializeStash(row)
    local eventState = getEventState(row)
    return {
        id = row.id,
        locationIdx = eventState.stashLocationIdx or 1,
    }
end

local function syncReadyStashes()
    local rows = MySQL.query.await([[
        SELECT id, event_state
        FROM shift_moneywash_washes
        WHERE status = 'ready' AND expires_at > ?
    ]], { now() }) or {}

    readyStashes = {}

    for i = 1, #rows do
        readyStashes[#readyStashes + 1] = serializeStash(rows[i])
    end

    TriggerClientEvent('shift_moneywash:client:syncStashes', -1, readyStashes)
end

local requestContact
local startMeetingSession

local function markReady(row)
    local current = now()
    local eventState = getEventState(row)
    local locationIdx = eventState.stashLocationIdx or 1
    local stashId = 'mw_stash_' .. row.id
    local stashCoords = Config.StashLocations[locationIdx]

    exports.ox_inventory:RegisterStash(stashId, 'Vask Stash', Config.Stash.slots, Config.Stash.maxWeight)
    exports.ox_inventory:AddItem(stashId, Config.CleanReward.item, row.amount_clean)

    MySQL.update.await([[
        UPDATE shift_moneywash_washes
        SET status = 'ready', stash_coords = ?, updated_at = ?
        WHERE id = ? AND status = 'pending'
    ]], { encodeCoords(stashCoords), current, row.id })

    local contactNumber = tostring(row.contact_number or ''):gsub('%D', '')
    local contactName = row.contact_name ~= '' and row.contact_name or pickText(Config.Phone.senders)
    if contactNumber == '' then
        local fallbackContact = getActiveContactPlug()
        contactNumber = fallbackContact and fallbackContact.phone_number or getSystemNumber()
    end

    local locationHint = Config.StashLocationHints and Config.StashLocationHints[locationIdx] or 'området'
    local readyMsg = pickText(Config.Phone.contactReplies.ready):gsub('{hint}', locationHint)
    Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, readyMsg, 'Messages')

    local areaCoords = decodeCoords(row.area_coords)
    local areaData = { coords = areaCoords, radius = tonumber(row.radius) or 250.0 }

    local owner = exports.qbx_core:GetPlayerByCitizenId(row.owner_citizenid)
    if owner then
        TriggerClientEvent('shift_moneywash:client:stashArea', owner.PlayerData.source, areaData)
    end

    local sharedWith = eventState.sharedWith
    if sharedWith then
        local sharedPlayer = exports.qbx_core:GetPlayerByCitizenId(sharedWith)
        if sharedPlayer then
            TriggerClientEvent('shift_moneywash:client:stashArea', sharedPlayer.PlayerData.source, areaData)
        end
        Phone.SendFromNumberToCitizen(contactNumber, sharedWith, contactName,
            'En venn delte en dead drop med deg. Sjekk ' .. locationHint .. '.', 'Messages')
    end

    logAction(row.owner_citizenid, 'stash_ready', row.amount_clean, { washId = row.id })
    syncReadyStashes()
end

local function removeReadyStash()
    syncReadyStashes()
end

local function getBurnedList()
    local burned = {}
    for num in pairs(burnedNpcNumbers) do
        burned[#burned + 1] = num
    end
    return burned
end

local function rotateStarterNPCs()
    TriggerClientEvent('shift_moneywash:client:rebuildStarters', -1, getBurnedList())
end

local function burnContact(citizenid, reason)
    local session = citizenid and contactSessions[citizenid] or nil
    contactSessions[citizenid] = nil
    local contactNumber = session and session.contactNumber or nil
    local contactName = session and session.contactName or pickText(Config.Phone.senders)

    for source, offer in pairs(offers) do
        if offer and offer.ownerCitizenid == citizenid then
            offers[source] = nil
            TriggerClientEvent('shift_moneywash:client:removeContact', source)
        end
    end

    if citizenid then
        if contactNumber and contactNumber ~= '' then
            Phone.SendFromNumberToCitizen(contactNumber, citizenid, contactName, pickText(Config.Phone.contactReplies.burned), 'Messages')
        else
            local burnplayer = exports.qbx_core:GetPlayerByCitizenId(citizenid)
            local burnsrc = burnplayer and burnplayer.PlayerData and burnplayer.PlayerData.source
            if burnsrc and burnsrc > 0 then
                TriggerClientEvent('ox_lib:notify', burnsrc, { type = 'error', description = pickText(Config.Phone.contactReplies.burned) })
            end
        end

        logAction(citizenid, 'contact_burned', 0, { reason = reason or 'unknown' })
    end

    if Config.PoliceTracking.enabled and Config.PoliceTracking.burnContactOnTrace and Config.PoliceTracking.rotateStarters then
        rotateStarterNPCs()
    end

    rotateContactPlug(reason or 'burned')
end

local function chooseRandomEvent()
    local events = {}

    for key, event in pairs(Config.RandomEvents) do
        if event.enabled then
            events[#events + 1] = {
                key = key,
                weight = event.weight or 1,
            }
        end
    end

    local selected = weightedPick(events)
    return selected and selected.key or nil
end

local function applyRandomEvent(row)
    local eventState = getEventState(row)
    if eventState.randomDone then return end

    local washer = Config.Washers[row.washer_type]
    if not washer then return end

    local profile = getProfile(row.owner_citizenid)
    local _, _, risk = calculateOffer(washer, profile, row.amount_dirty)
    local chance = clamp(washer.eventChance + math.floor(risk / 5), 0, 80)

    eventState.randomDone = true

    if math.random(1, 100) > chance then
        MySQL.update.await('UPDATE shift_moneywash_washes SET event_state = ?, updated_at = ? WHERE id = ?', {
            json.encode(eventState),
            now(),
            row.id,
        })
        return
    end

    local eventKey = chooseRandomEvent()
    local contactNumber = tostring(row.contact_number or ''):gsub('%D', '')
    if contactNumber == '' then
        local fallbackContact = getActiveContactPlug()
        contactNumber = fallbackContact and fallbackContact.phone_number or getSystemNumber()
    end
    local contactName = row.contact_name ~= '' and row.contact_name or pickText(Config.Phone.senders)

    if eventKey == 'delayed' then
        local extra = toDuration(randomRange(Config.RandomEvents.delayed.extraMinutes))
        MySQL.update.await('UPDATE shift_moneywash_washes SET ready_at = ready_at + ?, expires_at = expires_at + ?, event_state = ?, updated_at = ? WHERE id = ?', {
            extra,
            extra,
            json.encode(eventState),
            now(),
            row.id,
        })
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.delayed), 'Messages')
        logAction(row.owner_citizenid, 'event_delayed', row.amount_dirty, { washId = row.id })
    elseif eventKey == 'move_stash' then
        local newIdx = math.random(1, #Config.StashLocations)
        local stashCoords = Config.StashLocations[newIdx]
        eventState.stashLocationIdx = newIdx
        MySQL.update.await('UPDATE shift_moneywash_washes SET stash_coords = ?, area_coords = ?, event_state = ?, updated_at = ? WHERE id = ?', {
            encodeCoords(stashCoords),
            encodeCoords(stashCoords),
            json.encode(eventState),
            now(),
            row.id,
        })
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.moved), 'Messages')
        logAction(row.owner_citizenid, 'event_moved', row.amount_dirty, { washId = row.id })
    elseif eventKey == 'police_tip' then
        local coords = decodeCoords(row.area_coords)
        Dispatch.Send(coords, tonumber(row.radius) or 250.0, row.washer_type)
        updateProfile(row.owner_citizenid, Config.Heat.policePenalty, -Config.Reputation.policeLoss)
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.police_tip), 'Messages')
        logAction(row.owner_citizenid, 'event_police_tip', row.amount_dirty, { washId = row.id })
    elseif eventKey == 'shorten_timer' then
        local reduction = toDuration(randomRange(Config.RandomEvents.shorten_timer.minutes))
        MySQL.update.await('UPDATE shift_moneywash_washes SET expires_at = GREATEST(ready_at + 300, expires_at - ?), event_state = ?, updated_at = ? WHERE id = ?', {
            reduction,
            json.encode(eventState),
            now(),
            row.id,
        })
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.moved), 'Messages')
        logAction(row.owner_citizenid, 'event_shortened', row.amount_dirty, { washId = row.id })
    elseif eventKey == 'scam' then
        MySQL.update.await("UPDATE shift_moneywash_washes SET status = 'scammed', event_state = ?, updated_at = ? WHERE id = ? AND status = 'pending'", {
            json.encode(eventState),
            now(),
            row.id,
        })
        updateProfile(row.owner_citizenid, Config.Heat.scamPenalty, -Config.Reputation.scamLoss)
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.scam), 'Messages')
        logAction(row.owner_citizenid, 'scam', row.amount_dirty, { washId = row.id })
    end
end

local function processWashes()
    local current = now()
    local rows = MySQL.query.await([[
        SELECT *
        FROM shift_moneywash_washes
        WHERE status IN ('pending', 'ready')
    ]]) or {}

    for i = 1, #rows do
        local row = rows[i]

        if row.status == 'pending' then
            local midpoint = tonumber(row.created_at) + math.floor((tonumber(row.ready_at) - tonumber(row.created_at)) / 2)
            if current >= midpoint then
                applyRandomEvent(row)
            end

            if current >= tonumber(row.ready_at) then
                markReady(row)
            end
        elseif row.status == 'ready' and current >= tonumber(row.expires_at) then
            MySQL.update.await("UPDATE shift_moneywash_washes SET status = 'expired', updated_at = ? WHERE id = ? AND status = 'ready'", {
                current,
                row.id,
            })
            exports.ox_inventory:RemoveInventory('mw_stash_' .. row.id)
            local expiredOwner = exports.qbx_core:GetPlayerByCitizenId(row.owner_citizenid)
            if expiredOwner then
                TriggerClientEvent('shift_moneywash:client:removeStashBlip', expiredOwner.PlayerData.source)
            end
            local expiredEs = getEventState(row)
            if expiredEs.sharedWith then
                local sharedPlayer = exports.qbx_core:GetPlayerByCitizenId(expiredEs.sharedWith)
                if sharedPlayer then
                    TriggerClientEvent('shift_moneywash:client:removeStashBlip', sharedPlayer.PlayerData.source)
                end
            end
            contactSessions[row.owner_citizenid] = nil
            logAction(row.owner_citizenid, 'expired', row.amount_clean, { washId = row.id })
            removeReadyStash()
        end
    end
end

local function watchForPlayerReply(source, citizenid)
    CreateThread(function()
        local session = contactSessions[citizenid]
        if not session then return end

        local playerPhone = session.playerPhone
        local contactNumber = session.contactNumber
        local sessionToken = session.replyToken

        Wait(2000)

        local channelId
        for _ = 1, 4 do
            channelId = MySQL.scalar.await([[
                SELECT mc.id FROM phone_message_channels mc
                JOIN phone_message_members m1 ON m1.channel_id = mc.id AND m1.phone_number = ?
                JOIN phone_message_members m2 ON m2.channel_id = mc.id AND m2.phone_number = ?
                WHERE mc.is_group = 0
                LIMIT 1
            ]], { playerPhone, contactNumber })

            if channelId then break end
            Wait(3000)
        end

        if not channelId then return end

        local lastMsgId = MySQL.scalar.await('SELECT COALESCE(MAX(id), 0) FROM phone_message_messages WHERE channel_id = ?', { channelId }) or 0
        local deadline = now() + 600

        while now() < deadline do
            Wait(5000)

            local currentSession = contactSessions[citizenid]
            if not currentSession or currentSession.stage ~= 'awaiting_message' or currentSession.replyToken ~= sessionToken then
                return
            end

            local row = MySQL.single.await('SELECT content, id FROM phone_message_messages WHERE channel_id = ? AND sender = ? AND id > ? ORDER BY id ASC LIMIT 1', {
                channelId, playerPhone, lastMsgId
            })

            if row and row.content and row.content ~= '' then
                lastMsgId = row.id
                local message = row.content
                local accepted = containsAny(message, Config.Phone.contactReplies.request.match)

                if accepted then
                    local response = pickText(Config.Phone.contactReplies.request.responses)
                    startMeetingSession(source, citizenid, currentSession, response)
                    return
                end

                Phone.SendFromNumberToCitizen(contactNumber, citizenid, currentSession.contactName,
                    pickText(Config.Phone.messages.wrong_reply), 'Messages')
            end
        end

        if contactSessions[citizenid] and contactSessions[citizenid].stage == 'awaiting_message' then
            contactSessions[citizenid] = nil
        end
    end)
end

requestContact = function(source, npcIndex)
    if isMachineMode() then
        notify(source, 'Ikke tilgjengelig i denne modusen.', 'error')
        return
    end

    local citizenid = getCitizenid(source)
    if not citizenid then return end

    local profile = getProfile(citizenid)
    if profile.cooldown_until > now() then
        notify(source, ('Du må vente %s minutter før ny vask.'):format(math.ceil((profile.cooldown_until - now()) / 60)), 'error')
        return
    end

    local npcData = Config.StarterNPCs[npcIndex]
    if not npcData then
        notify(source, 'Kontakten er ikke tilgjengelig.', 'error')
        return
    end

    local contactNumber = tostring(npcData.number or ''):gsub('%D', '')
    if contactNumber == '' or burnedNpcNumbers[contactNumber] then
        notify(source, 'Dette nummeret er ikke lenger i bruk.', 'error')
        return
    end

    local contactName = npcData.name or pickText(Config.Phone.senders)
    local contactDisplayNumber = formatContactNumber(contactNumber)
    local escapePoint = chooseEscapePoint()
    local playerPhone = tostring(getCitizenPhoneNumber(citizenid) or ''):gsub('%D', '')

    local sessionToken = tostring(math.random(100000, 999999)) .. tostring(now())

    contactSessions[citizenid] = {
        source = source,
        citizenid = citizenid,
        npcIndex = npcIndex,
        contactNumber = contactNumber,
        contactDisplayNumber = contactDisplayNumber,
        contactName = contactName,
        playerPhone = playerPhone,
        escapePoint = escapePoint,
        createdAt = now(),
        stage = 'awaiting_message',
        rotation = contactRotation,
        replyToken = sessionToken,
        active = true,
    }

    if playerPhone ~= '' then
        pcall(function()
            MySQL.insert.await([[
                INSERT IGNORE INTO phone_phone_contacts
                (phone_number, contact_phone_number, firstname, lastname)
                VALUES (?, ?, ?, '')
            ]], { playerPhone, contactNumber, contactName })
        end)
    end

    Phone.SendFromNumberToCitizen(contactNumber, citizenid, contactName, pickText(Config.Phone.messages.npc_greeting), 'Messages')
    notify(source, 'Sjekk telefonen din.', 'info')

    if playerPhone ~= '' then
        watchForPlayerReply(source, citizenid)
    end
end

RegisterNetEvent('shift_moneywash:server:requestContact', function(npcIndex)
    requestContact(source, npcIndex)
end)

-- Ny callback: brukes av NUI-dialogen etter spilleren velger "vaske penger"
lib.callback.register('shift_moneywash:confirmContact', function(source, npcIndex)
    if isMachineMode() then
        return { ok = false, message = 'Ikke tilgjengelig i denne modusen.' }
    end

    local citizenid = getCitizenid(source)
    if not citizenid then
        return { ok = false, message = 'Fant ikke karakteren din.' }
    end

    local profile = getProfile(citizenid)
    if profile.cooldown_until > now() then
        return {
            ok = false,
            message = ('Du må vente %s minutter.'):format(math.ceil((profile.cooldown_until - now()) / 60)),
        }
    end

    if contactSessions[citizenid] and contactSessions[citizenid].stage ~= 'awaiting_message' then
        return { ok = false, message = 'Du har allerede en aktiv kontakt.' }
    end

    local npcData = Config.StarterNPCs[npcIndex]
    if not npcData then
        return { ok = false, message = 'Kontakten er ikke tilgjengelig.' }
    end

    local contactNumber = tostring(npcData.number or ''):gsub('%D', '')
    if contactNumber == '' or burnedNpcNumbers[contactNumber] then
        return { ok = false, message = 'Dette nummeret er ikke lenger i bruk.' }
    end

    local contactName         = npcData.name or pickText(Config.Phone.senders)
    local contactDisplayNumber = formatContactNumber(contactNumber)
    local escapePoint         = chooseEscapePoint()
    local playerPhone         = tostring(getCitizenPhoneNumber(citizenid) or ''):gsub('%D', '')
    local sessionToken        = tostring(math.random(100000, 999999)) .. tostring(now())

    contactSessions[citizenid] = {
        source               = source,
        citizenid            = citizenid,
        npcIndex             = npcIndex,
        contactNumber        = contactNumber,
        contactDisplayNumber = contactDisplayNumber,
        contactName          = contactName,
        playerPhone          = playerPhone,
        escapePoint          = escapePoint,
        createdAt            = now(),
        stage                = 'awaiting_message',
        replyToken           = sessionToken,
        active               = true,
    }

    -- Legg til kontakten i spillerens telefonbok
    if playerPhone ~= '' then
        pcall(function()
            MySQL.insert.await([[
                INSERT IGNORE INTO phone_phone_contacts
                (phone_number, contact_phone_number, firstname, lastname)
                VALUES (?, ?, ?, '')
            ]], { playerPhone, contactNumber, contactName })
        end)
    end

    -- Send åpnings-SMS som starter tråden i lb-phone
    Phone.SendFromNumberToCitizen(contactNumber, citizenid, contactName,
        pickText(Config.Phone.messages.npc_greeting), 'Messages')

    -- Start reply-watcher hvis spilleren har en telefon
    if playerPhone ~= '' then
        watchForPlayerReply(source, citizenid)
    end

    -- Returner NPC-responstekst som vises i dialogen
    local npcResponse = pickText(Config.Phone.messages.npc_dialog_response)
    return { ok = true, npcResponse = npcResponse }
end)

RegisterNetEvent('shift_moneywash:server:phoneFeedback', function(payload)
    local source = source
    local message = ''

    if type(payload) == 'table' then
        message = tostring(payload.message or payload.text or '')
    else
        message = tostring(payload or '')
    end

    if message ~= '' and source and source > 0 then
        TriggerClientEvent('ox_lib:notify', source, {
            type = 'info',
            description = message,
        })
    end
end)

startMeetingSession = function(source, citizenid, session, message)
    local profile = getProfile(citizenid)
    local washerKey, washer = chooseWasher(source, profile)
    if not washerKey then
        return { ok = false, message = 'Du mangler rykte eller nøkkel for tilgjengelige kontakter.' }
    end

    local coords = chooseCoords(Config.WasherLocations)
    local token = tostring(math.random(100000, 999999)) .. tostring(now())
    local tax, waitMinutes, risk, radius = calculateOffer(washer, profile, 0)

    offers[source] = {
        token = token,
        washerKey = washerKey,
        coords = coords,
        tax = tax,
        waitMinutes = waitMinutes,
        risk = risk,
        radius = radius,
        createdAt = now(),
        ownerCitizenid = citizenid,
        contactNumber = session.contactNumber,
        contactDisplayNumber = session.contactDisplayNumber,
        contactName = session.contactName,
        escapePoint = session.escapePoint,
    }

    session.stage = 'meeting_ready'
    session.washerKey = washerKey
    session.contactModel = washer.model
    session.contactCoords = coords
    session.offerToken = token
    session.responseMessage = message
    session.updatedAt = now()
    session.active = true

    contactSessions[citizenid] = session

    Phone.SendFromNumberToCitizen(session.contactNumber, citizenid, session.contactName, message, 'Messages')
    TriggerClientEvent('shift_moneywash:client:setContact', source, {
        token = token,
        coords = coords,
        model = washer.model,
        label = washer.label,
        radius = radius,
        escapePoint = session.escapePoint,
        contactName = session.contactName,
        contactNumber = session.contactNumber,
        displayNumber = session.contactDisplayNumber,
    })

    return {
        ok = true,
        response = message,
        contactName = session.contactName,
    }
end


lib.callback.register('shift_moneywash:getWasherOffer', function(source)
    local citizenid = getCitizenid(source)
    if not citizenid then return { ok = false, message = 'Fant ikke karakteren din.' } end

    local offer = offers[source]
    local session = contactSessions[citizenid]
    if not offer or not session or session.stage ~= 'meeting_ready' or (now() - offer.createdAt) > 900 then
        offers[source] = nil
        return { ok = false, message = 'Kontakten er borte.' }
    end

    local washer = Config.Washers[offer.washerKey]
    local profile = getProfile(citizenid)
    local dirty = countDirty(source)
    local tax, waitMinutes, risk, radius = calculateOffer(washer, profile, math.min(dirty, washer.maxAmount))

    offer.tax = tax
    offer.waitMinutes = waitMinutes
    offer.risk = risk
    offer.radius = radius

    return {
        ok = true,
        token = offer.token,
        label = washer.label,
        tax = tax,
        waitMinutes = waitMinutes,
        risk = risk,
        heat = profile.heat,
        reputation = profile.reputation,
        maxAmount = washer.maxAmount,
        dirty = dirty,
    }
end)

lib.callback.register('shift_moneywash:startWash', function(source, data)
    local citizenid, player = getCitizenid(source)
    if not citizenid or not player then return { ok = false, message = 'Fant ikke karakteren din.' } end

    local offer = offers[source]
    local session = contactSessions[citizenid]
    if not offer or offer.token ~= tostring(data and data.token or '') or not session or session.stage ~= 'meeting_ready' then
        return { ok = false, message = 'Kontakten godtar ikke denne avtalen.' }
    end

    local washer = Config.Washers[offer.washerKey]
    if not washer then return { ok = false, message = 'Ugyldig washer.' } end

    local profile = getProfile(citizenid)
    if profile.cooldown_until > now() then
        return { ok = false, message = ('Du må vente %s minutter.'):format(math.ceil((profile.cooldown_until - now()) / 60)) }
    end

    local dirty = countDirty(source)
    local amount = data.mode == 'all' and math.min(dirty, washer.maxAmount) or round(data.amount)
    amount = clamp(amount, 1, washer.maxAmount)

    if dirty < amount then
        return { ok = false, message = 'Du har ikke nok markerte sedler.' }
    end

    local tax, waitMinutes, risk, radius = calculateOffer(washer, profile, amount)
    local payout = math.floor(amount * ((100 - tax) / 100))
    if payout <= 0 then return { ok = false, message = 'Beløpet er for lavt.' } end

    if not removeDirtyMoney(source, amount) then
        return { ok = false, message = 'Kunne ikke fjerne markerte sedler.' }
    end

    local current = now()
    local stashLocationIdx = math.random(1, #Config.StashLocations)
    local stashCoords = Config.StashLocations[stashLocationIdx]
    local readyDelay = toDuration(waitMinutes)
    local stashLife = toDuration(Config.Stash.despawnMinutes)
    local expiresAt = current + readyDelay + stashLife
    local heatGain = 4 + math.floor(amount / Config.Heat.amountDivisor)
    local cooldownUntil = current + math.floor((profile.heat / 10) * (isDebugSeconds() and 1 or 60))
    local eventState = {
        stashLocationIdx = stashLocationIdx,
        randomDone = false,
    }

    local washId = MySQL.insert.await([[
        INSERT INTO shift_moneywash_washes
            (owner_citizenid, owner_name, contact_number, contact_name, washer_type, amount_dirty, amount_clean, tax_rate, status,
             stash_coords, area_coords, radius, ready_at, expires_at, event_state, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        citizenid,
        getFullName(player),
        offer.contactNumber or session.contactNumber or '',
        offer.contactName or session.contactName or '',
        offer.washerKey,
        amount,
        payout,
        tax,
        encodeCoords(stashCoords),
        encodeCoords(stashCoords),
        radius,
        current + readyDelay,
        expiresAt,
        json.encode(eventState),
        current,
        current,
    })

    updateProfile(citizenid, heatGain + Config.Heat.repeatPenalty, 0, cooldownUntil)

    local policeChance = clamp(washer.policeChance + math.floor(risk / 8), 0, 90)
    if math.random(1, 100) <= policeChance then
        Dispatch.Send(offer.coords, radius, offer.washerKey)
        updateProfile(citizenid, Config.Heat.policePenalty, -Config.Reputation.policeLoss)
        Phone.SendFromNumberToCitizen(offer.contactNumber or session.contactNumber, citizenid, offer.contactName or session.contactName, pickText(Config.Phone.messages.police_tip), 'Messages')
        logAction(citizenid, 'police_alert', amount, { washId = washId, chance = policeChance })

        if Config.PoliceTracking.enabled and Config.PoliceTracking.canTraceNumber and math.random(1, 100) <= Config.PoliceTracking.traceChance then
            burnContact(citizenid, 'police_trace')
        end
    end

    offers[source] = nil
    session.stage = 'money_received'
    session.washId = washId
    session.updatedAt = now()
    contactSessions[citizenid] = session

    Phone.SendFromNumberToCitizen(session.contactNumber, citizenid, session.contactName, pickText(Config.Phone.contactReplies.money_received), 'Messages')
    logAction(citizenid, 'wash_started', amount, {
        washId = washId,
        washer = offer.washerKey,
        payout = payout,
        tax = tax,
        risk = risk,
    })

    return {
        ok = true,
        message = ('Du leverte %s markerte sedler. Forventet payout: %s etter %s%% tax.'):format(amount, payout, tax),
    }
end)

lib.callback.register('shift_moneywash:getReadyStashes', function()
    return readyStashes
end)

lib.callback.register('shift_moneywash:getShareablePlayers', function(source)
    local result = {}
    for _, playerId in ipairs(GetPlayers()) do
        local pid = tonumber(playerId)
        if pid ~= source then
            local p = getPlayer(pid)
            if p then
                result[#result + 1] = {
                    id   = pid,
                    name = getFullName(p),
                    citizenid = getCitizenid(pid),
                }
            end
        end
    end
    return result
end)

RegisterNetEvent('shift_moneywash:setShareWith', function(targetServerId)
    local source = source
    local citizenid = getCitizenid(source)
    if not citizenid then return end

    local targetId = tonumber(targetServerId)
    if not targetId or targetId == source then return end

    local targetCitizenid = getCitizenid(targetId)
    if not targetCitizenid then return end

    local row = MySQL.single.await([[
        SELECT id, event_state FROM shift_moneywash_washes
        WHERE owner_citizenid = ? AND status IN ('pending', 'ready')
        ORDER BY created_at DESC LIMIT 1
    ]], { citizenid })

    if not row then
        notify(source, 'Ingen aktiv vask å dele.', 'error')
        return
    end

    local es = getEventState(row)
    es.sharedWith = targetCitizenid
    MySQL.update.await('UPDATE shift_moneywash_washes SET event_state = ? WHERE id = ?', {
        json.encode(es),
        row.id,
    })

    local targetPlayer = getPlayer(targetId)
    local targetName = targetPlayer and getFullName(targetPlayer) or 'Spilleren'
    notify(source, targetName .. ' kan nå hente pakken din.', 'success')

    if row.status == 'ready' then
        local fullRow = MySQL.single.await('SELECT * FROM shift_moneywash_washes WHERE id = ?', { row.id })
        if fullRow then
            local areaCoords = decodeCoords(fullRow.area_coords)
            TriggerClientEvent('shift_moneywash:client:stashArea', targetId, {
                coords = areaCoords,
                radius = tonumber(fullRow.radius) or 250.0,
            })
            local contactNumber = tostring(fullRow.contact_number or ''):gsub('%D', '')
            if contactNumber == '' then
                local fallbackContact = getActiveContactPlug()
                contactNumber = fallbackContact and fallbackContact.phone_number or getSystemNumber()
            end
            local contactName = fullRow.contact_name ~= '' and fullRow.contact_name or pickText(Config.Phone.senders)
            local locationIdx = es.stashLocationIdx or 1
            local locationHint = Config.StashLocationHints and Config.StashLocationHints[locationIdx] or 'området'
            Phone.SendFromNumberToCitizen(contactNumber, targetCitizenid, contactName,
                'En venn delte en dead drop med deg. Sjekk ' .. locationHint .. '.', 'Messages')
        end
    end
end)

lib.callback.register('shift_moneywash:openStash', function(source, locationIdx)
    locationIdx = tonumber(locationIdx)
    if not locationIdx then return end

    local rows = MySQL.query.await([[
        SELECT id, event_state, expires_at
        FROM shift_moneywash_washes
        WHERE status = 'ready' AND expires_at > ?
    ]], { now() }) or {}

    local targetRow
    for i = 1, #rows do
        local es = getEventState(rows[i])
        if es.stashLocationIdx == locationIdx then
            targetRow = rows[i]
            break
        end
    end

    if not targetRow then
        notify(source, 'Stashet er tomt.', 'error')
        return
    end

    local stashId = 'mw_stash_' .. targetRow.id
    exports.ox_inventory:RegisterStash(stashId, 'Vask Stash', Config.Stash.slots, Config.Stash.maxWeight)
    exports.ox_inventory:forceOpenInventory(source, 'stash', { id = stashId })
end)

AddEventHandler('ox_inventory:closedInventory', function(playerInvId, secondaryInvId)
    if type(secondaryInvId) ~= 'string' then return end
    if secondaryInvId:sub(1, 9) ~= 'mw_stash_' then return end

    local washId = tonumber(secondaryInvId:sub(10))
    if not washId then return end

    local row = MySQL.single.await('SELECT * FROM shift_moneywash_washes WHERE id = ? AND status = ? LIMIT 1', { washId, 'ready' })
    if not row then return end

    local count = exports.ox_inventory:Search(secondaryInvId, 'count', Config.CleanReward.item)
    if not count or count > 0 then return end

    local source = tonumber(playerInvId)
    local citizenid = source and getCitizenid(source)
    if not citizenid then return end

    local es = getEventState(row)
    local isOwner = row.owner_citizenid == citizenid
    local isShared = es.sharedWith and es.sharedWith == citizenid

    if not Config.Stash.robberyEnabled and not isOwner and not isShared then return end

    local isAuthorized = isOwner or isShared
    local newStatus = isAuthorized and 'claimed' or 'robbed'

    local updated = MySQL.update.await([[
        UPDATE shift_moneywash_washes
        SET status = ?, claimed_by = ?, robbed_by = ?, updated_at = ?
        WHERE id = ? AND status = 'ready'
    ]], {
        newStatus,
        citizenid,
        not isAuthorized and citizenid or nil,
        now(),
        washId,
    })

    if not updated or updated < 1 then return end

    -- Remove stash blip from owner and any shared player
    local ownerPlayer = exports.qbx_core:GetPlayerByCitizenId(row.owner_citizenid)
    if ownerPlayer then
        TriggerClientEvent('shift_moneywash:client:removeStashBlip', ownerPlayer.PlayerData.source)
    end
    if es.sharedWith then
        local sharedPlayer = exports.qbx_core:GetPlayerByCitizenId(es.sharedWith)
        if sharedPlayer then
            TriggerClientEvent('shift_moneywash:client:removeStashBlip', sharedPlayer.PlayerData.source)
        end
    end

    local contactNumber = tostring(row.contact_number or ''):gsub('%D', '')
    if contactNumber == '' then
        local fallbackContact = getActiveContactPlug()
        contactNumber = fallbackContact and fallbackContact.phone_number or getSystemNumber()
    end
    local contactName = row.contact_name ~= '' and row.contact_name or pickText(Config.Phone.senders)

    if isAuthorized then
        contactSessions[row.owner_citizenid] = nil
        local repGain = clamp(math.floor(row.amount_dirty / Config.Reputation.gainDivisor), Config.Reputation.minGain, Config.Reputation.maxGain)
        updateProfile(row.owner_citizenid, 0, repGain)
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.completed), 'Messages')
        logAction(citizenid, 'completed', row.amount_clean, { washId = washId })
    else
        contactSessions[row.owner_citizenid] = nil
        updateProfile(row.owner_citizenid, 0, -Config.Reputation.robbedLoss)
        Phone.SendFromNumberToCitizen(contactNumber, row.owner_citizenid, contactName, pickText(Config.Phone.messages.stash_robbed), 'Messages')
        logAction(citizenid, 'robbed_stash', row.amount_clean, {
            washId = washId,
            owner = row.owner_citizenid,
        })
    end

    exports.ox_inventory:RemoveInventory(secondaryInvId)
    removeReadyStash()
end)

lib.addCommand('moneywashcontact', {
    help = 'Starter money wash kontakt for testing',
    restricted = false,
}, function(source)
    if not isAdmin(source) then
        notify(source, 'Du har ikke tilgang til denne kommandoen.', 'error')
        return
    end

    requestContact(source, 1)
end)

lib.addCommand('tracenumber', {
    help = 'Trace et kontaktnummer (kun leo-jobb)',
    params = {
        { name = 'number', type = 'string', help = 'Telefonnummer uten mellomrom' },
    },
    restricted = false,
}, function(source, args)
    local player = getPlayer(source)
    if not player then return end

    local job = player.PlayerData and player.PlayerData.job and player.PlayerData.job.name
    if job ~= 'leo' and not isAdmin(source) then
        notify(source, 'Du har ikke tilgang til denne kommandoen.', 'error')
        return
    end

    if not Config.PoliceTracking.enabled or not Config.PoliceTracking.canTraceNumber then
        notify(source, 'Sporingsystem er ikke aktivert.', 'error')
        return
    end

    local number = tostring(args.number or ''):gsub('%D', '')
    if number == '' then
        notify(source, 'Skriv inn et gyldig nummer.', 'error')
        return
    end

    local matchedNpc = nil
    for i = 1, #Config.StarterNPCs do
        local npc = Config.StarterNPCs[i]
        local npcNum = tostring(npc.number or ''):gsub('%D', '')
        if npcNum == number then
            matchedNpc = { index = i, npc = npc }
            break
        end
    end

    if not matchedNpc then
        notify(source, 'Nummeret er ikke registrert i systemet.', 'error')
        return
    end

    if burnedNpcNumbers[number] then
        notify(source, 'Nummeret er allerede inaktivt.', 'info')
        return
    end

    if math.random(1, 100) > (Config.PoliceTracking.traceChance or 45) then
        notify(source, 'Sporing mislyktes. Signal ikke sterkt nok.', 'error')
        return
    end

    local affected = burnNpcNumber(number, 'police_trace')
    local npcCoords = matchedNpc.npc.coords

    TriggerClientEvent('shift_moneywash:client:traceResult', source, {
        coords = { x = npcCoords.x, y = npcCoords.y, z = npcCoords.z },
        number = number,
    })

    notify(source, 'Sporing vellykket. Siste kjente posisjon er markert.', 'success')
    logAction(getCitizenid(source), 'police_trace', 0, {
        number = number,
        affected = affected,
    })
end)

lib.addCommand('givedirty', {
    help = 'Gir markerte sedler for testing',
    params = {
        { name = 'amount', type = 'number', help = 'Beløp' },
    },
    restricted = false,
}, function(source, args)
    if not isAdmin(source) then
        notify(source, 'Du har ikke tilgang til denne kommandoen.', 'error')
        return
    end

    local amount = round(args.amount)
    if addDirtyMoney(source, amount, 'admin-test') then
        notify(source, ('Ga %s markerte sedler.'):format(amount), 'success')
    else
        notify(source, 'Kunne ikke gi markerte sedler.', 'error')
    end
end)

lib.callback.register('shift_moneywash:getBurnedNpcs', function()
    return getBurnedList()
end)

-- ========== Portable Washer ==========

local function broadcastMachines()
    local out = {}
    for id, m in pairs(activeMachines) do
        out[#out + 1] = {
            id = id,
            isFixed = m.isFixed or false,
            coords = m.coords,
            state = m.state,
            washEndTime = m.washEndTime,
            amountClean = m.amountClean,
            ownerCitizenid = m.ownerCitizenid,
        }
    end
    TriggerClientEvent('shift_moneywash:client:syncMachines', -1, out)
end

local function spawnFixedWashers()
    if not isMachineMode() then return end

    for i, coords in ipairs(Config.FixedWashers.locations) do
        local id = 'fixed_' .. i
        activeMachines[id] = {
            id = id,
            isFixed = true,
            ownerCitizenid = nil,
            coords = { x = coords.x, y = coords.y, z = coords.z, w = coords.w or 0.0 },
            state = 'idle',
            amountDirty = 0,
            amountClean = 0,
            washEndTime = 0,
            placedAt = now(),
        }
    end
end

local function processMachines()
    local current = now()
    local changed = false

    for id, m in pairs(activeMachines) do
        if m.state == 'washing' and current >= m.washEndTime then
            m.state = 'done'
            changed = true
            logAction(m.ownerCitizenid, 'portable_wash_done', m.amountClean, { machineId = id })
        end

    end

    if changed then broadcastMachines() end
end

RegisterNetEvent('shift_moneywash:server:placeMachine', function(coords)
    local source = source
    if not (isNpcMode() and Config.PortableWasher.enabled) then return end
    local citizenid = getCitizenid(source)
    if not citizenid then return end

    if not hasItem(source, Config.PortableWasher.item, 1) then
        notify(source, 'Du har ikke vaskemaskin.', 'error')
        return
    end

    for _, m in pairs(activeMachines) do
        if m.ownerCitizenid == citizenid then
            notify(source, 'Du har allerede en maskin ute.', 'error')
            return
        end
    end

    if not exports.ox_inventory:RemoveItem(source, Config.PortableWasher.item, 1) then
        notify(source, 'Kunne ikke ta ut maskinen.', 'error')
        return
    end

    local id = tostring(citizenid) .. '_' .. tostring(now())
    activeMachines[id] = {
        id = id,
        ownerCitizenid = citizenid,
        ownerSource = source,
        coords = { x = coords.x, y = coords.y, z = coords.z, w = coords.w or 0.0 },
        state = 'idle',
        amountDirty = 0,
        amountClean = 0,
        washEndTime = 0,
        placedAt = now(),
    }

    broadcastMachines()
    notify(source, 'Vaskemaskin plassert.', 'success')
end)

RegisterNetEvent('shift_moneywash:server:pickupMachine', function(machineId)
    local source = source
    if not (isNpcMode() and Config.PortableWasher.enabled) then return end
    local citizenid = getCitizenid(source)
    if not citizenid then return end

    local m = activeMachines[machineId]
    if not m then
        notify(source, 'Finner ikke maskinen.', 'error')
        return
    end

    if m.isFixed then
        notify(source, 'Denne maskinen kan ikke plukkes opp.', 'error')
        return
    end

    if m.state == 'washing' then
        notify(source, 'Maskinen er i bruk og kan ikke plukkes opp nå.', 'error')
        return
    end

    exports.ox_inventory:AddItem(source, Config.PortableWasher.item, 1)
    if m.state == 'done' and m.amountClean > 0 then
        logAction(citizenid, 'portable_machine_pickup_money_lost', m.amountClean, {
            machineId = machineId,
            owner = m.ownerCitizenid,
        })
    end
    activeMachines[machineId] = nil
    broadcastMachines()
    notify(source, 'Du plukket opp vaskemaskin.', 'success')
end)

-- Spilleren må stå ved maskinen for å starte eller hente en vask.
local function nearMachine(source, m)
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end
    local c = m.coords
    return #(GetEntityCoords(ped) - vector3(c.x, c.y, c.z)) <= 6.0
end

lib.callback.register('shift_moneywash:getPortableWashInfo', function(source, machineId)
    local m = activeMachines[machineId]
    if not m then return { ok = false, message = 'Maskinen er ikke tilgjengelig.' } end
    if not machineSystemEnabled(m.isFixed) then return { ok = false, message = 'Ikke aktivert.' } end
    if m.state ~= 'idle' then
        return { ok = false, message = 'Maskinen er ikke tilgjengelig.' }
    end

    local cfg = washerConfigFor(m.isFixed)
    return {
        ok = true,
        dirty = countDirty(source),
        maxAmount = cfg.maxAmount,
    }
end)

lib.callback.register('shift_moneywash:startPortableWash', function(source, data)
    local citizenid = getCitizenid(source)
    if not citizenid then return { ok = false, message = 'Fant ikke spilleren.' } end

    if type(data) ~= 'table' then return { ok = false, message = 'Feil.' } end
    local m = activeMachines[data.machineId]
    if not m then return { ok = false, message = 'Maskinen er opptatt eller ikke tilgjengelig.' } end
    if not nearMachine(source, m) then return { ok = false, message = 'Du står for langt unna maskinen.' } end
    if not machineSystemEnabled(m.isFixed) then return { ok = false, message = 'Ikke aktivert.' } end
    if m.state ~= 'idle' then
        return { ok = false, message = 'Maskinen er opptatt eller ikke tilgjengelig.' }
    end

    local cfg = washerConfigFor(m.isFixed)
    local amount = clamp(round(data.amount), 1, cfg.maxAmount)
    if countDirty(source) < amount then
        return { ok = false, message = 'Du har ikke nok markerte sedler.' }
    end

    local payout = amount

    local lossChance = cfg.lossChance or 0
    if math.random(1, 100) <= lossChance then
        local lossPercent = randomRange(cfg.lossPercent)
        payout = math.floor(payout * ((100 - lossPercent) / 100))
    end

    if payout <= 0 then return { ok = false, message = 'Beløpet er for lavt.' } end

    if not removeDirtyMoney(source, amount) then
        return { ok = false, message = 'Kunne ikke fjerne markerte sedler.' }
    end

    local washSecs = toDuration(randomRange(cfg.washMinutes))
    m.state = 'washing'
    m.amountDirty = amount
    m.amountClean = payout
    m.washEndTime = now() + washSecs
    if m.isFixed then
        m.ownerCitizenid = citizenid
    end

    logAction(citizenid, 'portable_wash_started', amount, { payout = payout, machineId = data.machineId })
    broadcastMachines()

    local mins = math.ceil(washSecs / 60)
    return {
        ok = true,
        message = ('Vasking startet. Ferdig om ca. %s min.'):format(mins),
    }
end)

lib.callback.register('shift_moneywash:claimPortableWash', function(source, machineId)
    local citizenid = getCitizenid(source)
    if not citizenid then return { ok = false, message = 'Fant ikke spilleren.' } end

    local m = activeMachines[machineId]
    if not m then return { ok = false, message = 'Maskinen har ingen penger klare.' } end
    if not nearMachine(source, m) then return { ok = false, message = 'Du står for langt unna maskinen.' } end
    if not machineSystemEnabled(m.isFixed) then return { ok = false, message = 'Ikke aktivert.' } end
    if m.state ~= 'done' then
        return { ok = false, message = 'Maskinen har ingen penger klare.' }
    end

    local amount = m.amountClean
    if not addCleanReward(source, amount) then
        return { ok = false, message = 'Du har ikke plass.' }
    end

    logAction(citizenid, 'portable_wash_claimed', amount, {
        machineId = machineId,
        owner = m.ownerCitizenid,
        isRobber = m.ownerCitizenid ~= citizenid,
    })

    m.state = 'idle'
    m.amountDirty = 0
    m.amountClean = 0
    m.washEndTime = 0
    broadcastMachines()

    return { ok = true, message = ('Du hentet %s rene penger.'):format(amount) }
end)

lib.callback.register('shift_moneywash:getMachineStatus', function(source, machineId)
    local m = activeMachines[machineId]
    if not m then return nil end
    return {
        state = m.state,
        remainingSeconds = math.max(0, m.washEndTime - now()),
        amountClean = m.amountClean,
    }
end)

lib.callback.register('shift_moneywash:getMachines', function()
    local out = {}
    for id, m in pairs(activeMachines) do
        out[#out + 1] = {
            id = id,
            isFixed = m.isFixed or false,
            coords = m.coords,
            state = m.state,
            washEndTime = m.washEndTime,
            amountClean = m.amountClean,
            ownerCitizenid = m.ownerCitizenid,
        }
    end
    return out
end)

-- ========== End Portable Washer ==========

-- ========== SMS-triggered session (bypass NPC visit for returning players) ==========

local lastPhoneCheckId = 0

local function processPhoneMessages()
    local npcNumbers = {}
    local npcByNumber = {}
    for i, npc in ipairs(Config.StarterNPCs) do
        local num = tostring(npc.number or ''):gsub('%D', '')
        if num ~= '' and not burnedNpcNumbers[num] then
            npcNumbers[#npcNumbers + 1] = num
            npcByNumber[num] = i
        end
    end
    if #npcNumbers == 0 then return end

    local placeholders = ('?,'):rep(#npcNumbers):sub(1, -2)
    local queryArgs = {}
    for _, num in ipairs(npcNumbers) do queryArgs[#queryArgs + 1] = num end
    queryArgs[#queryArgs + 1] = lastPhoneCheckId

    local rows = MySQL.query.await(([[
        SELECT pmm.id, pmm.content, pmm.sender AS player_phone, pmc_npc.phone_number AS npc_number
        FROM phone_message_messages pmm
        JOIN phone_message_members pmc_npc
            ON pmc_npc.channel_id = pmm.channel_id
            AND pmc_npc.phone_number IN (%s)
            AND pmc_npc.phone_number != pmm.sender
        WHERE pmm.id > ?
        ORDER BY pmm.id ASC
        LIMIT 50
    ]]):format(placeholders), queryArgs) or {}

    for _, row in ipairs(rows) do
        if tonumber(row.id) > lastPhoneCheckId then
            lastPhoneCheckId = tonumber(row.id)
        end

        local content = tostring(row.content or '')
        if not containsAny(content, Config.Phone.contactReplies.request.match) then goto continue end

        local npcNumber = tostring(row.npc_number or ''):gsub('%D', '')
        local npcIndex = npcByNumber[npcNumber]
        if not npcIndex then goto continue end

        local playerPhone = tostring(row.player_phone or ''):gsub('%D', '')
        if playerPhone == '' then goto continue end

        local citizenid = MySQL.scalar.await('SELECT id FROM phone_last_phone WHERE phone_number = ? LIMIT 1', { playerPhone })
        if not citizenid then goto continue end

        local session = contactSessions[citizenid]
        if session then goto continue end  -- already in active flow

        local playerObj = exports.qbx_core:GetPlayerByCitizenId(citizenid)
        if not playerObj then goto continue end  -- not online
        local playerSource = playerObj.PlayerData and playerObj.PlayerData.source
        if not playerSource then goto continue end

        local profile = getProfile(citizenid)
        if profile.cooldown_until > now() then goto continue end

        local npcData = Config.StarterNPCs[npcIndex]
        local contactNumber = npcNumber
        local contactName = npcData.name or pickText(Config.Phone.senders)
        local contactDisplayNumber = formatContactNumber(contactNumber)
        local escapePoint = chooseEscapePoint()
        local sessionToken = tostring(math.random(100000, 999999)) .. tostring(now())

        local newSession = {
            source               = playerSource,
            citizenid            = citizenid,
            npcIndex             = npcIndex,
            contactNumber        = contactNumber,
            contactDisplayNumber = contactDisplayNumber,
            contactName          = contactName,
            playerPhone          = playerPhone,
            escapePoint          = escapePoint,
            createdAt            = now(),
            stage                = 'awaiting_message',
            replyToken           = sessionToken,
            active               = true,
        }
        contactSessions[citizenid] = newSession

        local response = pickText(Config.Phone.contactReplies.request.responses)
        startMeetingSession(playerSource, citizenid, newSession, response)

        ::continue::
    end
end

-- ========== End SMS-triggered session ==========

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    math.randomseed(os.time())
    ensureTables()

    if isNpcMode() then
        getActiveContactPlug()
        loadBurnedNpcs()

        local existingReady = MySQL.query.await([[
            SELECT id, owner_citizenid, area_coords, radius, event_state
            FROM shift_moneywash_washes
            WHERE status = 'ready' AND expires_at > ?
        ]], { now() }) or {}

        for i = 1, #existingReady do
            local row = existingReady[i]
            exports.ox_inventory:RegisterStash('mw_stash_' .. row.id, 'Vask Stash', Config.Stash.slots, Config.Stash.maxWeight)

            -- Restore area blip for owner and shared player if they are online
            local areaCoords = decodeCoords(row.area_coords)
            local areaData = { coords = areaCoords, radius = tonumber(row.radius) or 250.0 }

            local ownerPlayer = exports.qbx_core:GetPlayerByCitizenId(row.owner_citizenid)
            if ownerPlayer then
                TriggerClientEvent('shift_moneywash:client:stashArea', ownerPlayer.PlayerData.source, areaData)
            end

            local es = getEventState(row)
            if es.sharedWith then
                local sharedPlayer = exports.qbx_core:GetPlayerByCitizenId(es.sharedWith)
                if sharedPlayer then
                    TriggerClientEvent('shift_moneywash:client:stashArea', sharedPlayer.PlayerData.source, areaData)
                end
            end
        end

        lastPhoneCheckId = MySQL.scalar.await('SELECT COALESCE(MAX(id), 0) FROM phone_message_messages') or 0

        syncReadyStashes()

        CreateThread(function()
            while true do
                Wait(isDebugSeconds() and 5000 or 60000)
                processWashes()
            end
        end)

        CreateThread(function()
            while true do
                Wait(30000)
                processPhoneMessages()
            end
        end)
    else
        spawnFixedWashers()
        broadcastMachines()
    end

    if (isNpcMode() and Config.PortableWasher.enabled) or isMachineMode() then
        CreateThread(function()
            while true do
                Wait(15000)
                processMachines()
            end
        end)
    end
end)

local function restoreStashBlip(source, citizenid)
    local rows = MySQL.query.await([[
        SELECT area_coords, radius, event_state
        FROM shift_moneywash_washes
        WHERE status = 'ready' AND expires_at > ?
        AND (
            owner_citizenid = ?
            OR JSON_UNQUOTE(JSON_EXTRACT(event_state, '$.sharedWith')) = ?
        )
        LIMIT 1
    ]], { now(), citizenid, citizenid }) or {}

    if rows[1] then
        local row = rows[1]
        local areaCoords = decodeCoords(row.area_coords)
        TriggerClientEvent('shift_moneywash:client:stashArea', source, {
            coords = areaCoords,
            radius = tonumber(row.radius) or 250.0,
        })
    end
end

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    if not player or not player.PlayerData then return end
    local source = player.PlayerData.source
    local citizenid = player.PlayerData.citizenid
    TriggerClientEvent('shift_moneywash:client:syncStashes', source, readyStashes)
    if citizenid then
        restoreStashBlip(source, citizenid)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    for id, m in pairs(activeMachines) do
        local ownerPlayer = m.ownerCitizenid and exports.qbx_core:GetPlayerByCitizenId(m.ownerCitizenid)
        local src = ownerPlayer and ownerPlayer.PlayerData.source

        if src then
            if not m.isFixed then
                exports.ox_inventory:AddItem(src, Config.PortableWasher.item, 1)
            end
            if m.state == 'done' and m.amountClean > 0 then
                addCleanReward(src, m.amountClean)
            end
        end
    end
end)
