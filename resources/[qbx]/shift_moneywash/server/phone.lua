Phone = {}

local function clean(value)
    value = tostring(value or '')
    value = value:gsub('[%z\1-\31]', '')
    return value:sub(1, 160)
end

local function pick(list)
    if type(list) ~= 'table' or #list == 0 then
        return ''
    end

    return list[math.random(1, #list)]
end

local function formatMessage(template, data)
    local message = clean(template)

    for key, value in pairs(data or {}) do
        message = message:gsub('{' .. key .. '}', tostring(value))
    end

    return message
end

local function normalizeNumber(value)
    value = tostring(value or '')
    return value:gsub('%D', '')
end

local function getSourceByCitizenid(citizenid)
    local player = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    return player and player.PlayerData and player.PlayerData.source or nil
end

local function getPhoneNumber(citizenid)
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

local function getSystemNumber()
    return normalizeNumber(Config.Phone.systemNumber or '47912345')
end

-- Insert a message directly into lb-phone's database tables.
-- Used as fallback when the lb-phone export does not create the thread.
local function insertMessageDirectly(fromNumber, toNumber, message)
    local snippet = message:sub(1, 50)

    local channelId = MySQL.scalar.await([[
        SELECT m1.channel_id
        FROM phone_message_members m1
        JOIN phone_message_members m2
          ON m1.channel_id = m2.channel_id AND m2.phone_number = ?
        JOIN phone_message_channels c ON c.id = m1.channel_id AND c.is_group = 0
        WHERE m1.phone_number = ?
        LIMIT 1
    ]], { toNumber, fromNumber })

    if not channelId then
        channelId = MySQL.insert.await([[
            INSERT INTO phone_message_channels (is_group, last_message, last_message_timestamp)
            VALUES (0, ?, NOW())
        ]], { snippet })

        MySQL.insert.await([[
            INSERT IGNORE INTO phone_message_members
                (channel_id, phone_number, is_owner, unread, deleted)
            VALUES (?, ?, 1, 0, 0)
        ]], { channelId, fromNumber })

        MySQL.insert.await([[
            INSERT IGNORE INTO phone_message_members
                (channel_id, phone_number, is_owner, unread, deleted)
            VALUES (?, ?, 0, 1, 0)
        ]], { channelId, toNumber })
    else
        MySQL.update.await([[
            UPDATE phone_message_channels
            SET last_message = ?, last_message_timestamp = NOW()
            WHERE id = ?
        ]], { snippet, channelId })

        MySQL.update.await([[
            UPDATE phone_message_members
            SET unread = unread + 1
            WHERE channel_id = ? AND phone_number = ?
        ]], { channelId, toNumber })
    end

    MySQL.insert.await([[
        INSERT INTO phone_message_messages (channel_id, sender, content)
        VALUES (?, ?, ?)
    ]], { channelId, fromNumber, message })

    return channelId
end

local function tryNotify(source, senderName, message, appTitle)
    if not Config.Phone.enabled or not source or source <= 0 or GetResourceState(Config.Phone.resource) ~= 'started' then
        return false
    end

    local ok = pcall(function()
        exports[Config.Phone.resource]:SendNotification(source, {
            app   = appTitle or 'Messages',
            title = senderName,
            content = clean(message),
            sound = true,
        })
    end)

    return ok == true
end

-- Sends an SMS and ensures the thread appears in the lb-phone messages list.
-- Strategy:
--   1. Try lb-phone's SendMessage export — if it returns {channelId, messageId} we trust it.
--   2. Otherwise insert directly into the DB (NPC numbers are not in phone_phones,
--      so the export often fires the notification but skips the DB write).
--   3. Always send a push notification for real-time alert.
local function trySendMessage(fromNumber, toNumber, senderName, message, source)
    if not Config.Phone.enabled or GetResourceState(Config.Phone.resource) ~= 'started' then
        return false
    end

    fromNumber = normalizeNumber(fromNumber)
    toNumber   = normalizeNumber(toNumber)
    message    = clean(message)

    if fromNumber == '' or toNumber == '' or message == '' then
        return false
    end

    -- Step 1: try lb-phone export and check its return value
    local result = nil
    pcall(function()
        result = exports[Config.Phone.resource]:SendMessage(fromNumber, toNumber, message)
    end)

    local exportWorked = type(result) == 'table' and (result.channelId ~= nil)

    -- Step 2: if the export did not create the thread, insert directly into DB
    if not exportWorked then
        pcall(function()
            insertMessageDirectly(fromNumber, toNumber, message)
        end)
    end

    -- Step 3: only notify if export didn't handle it (export sends its own notification)
    if not exportWorked and source and source > 0 then
        tryNotify(source, senderName, message, 'Messages')
    end

    return true
end

function Phone.SendFromNumberToNumber(fromNumber, phoneNumber, senderName, message)
    return trySendMessage(fromNumber, phoneNumber, senderName, message, nil)
end

function Phone.SendFromNumberToCitizen(fromNumber, citizenid, senderName, message, appTitle)
    if not citizenid then
        return false
    end

    local phoneNumber = getPhoneNumber(citizenid)
    if not phoneNumber or phoneNumber == '' then
        return false
    end

    local source = getSourceByCitizenid(citizenid)
    return trySendMessage(
        fromNumber or getSystemNumber(),
        phoneNumber,
        senderName,
        message,
        source
    )
end

function Phone.NotifySource(source, senderName, message, appTitle)
    return tryNotify(source, senderName, message, appTitle or 'Messages')
end

function Phone.NotifyCitizen(citizenid, senderName, message, appTitle)
    local source = getSourceByCitizenid(citizenid)
    return tryNotify(source, senderName, message, appTitle or 'Messages')
end

function Phone.Send(citizenid, messageKey, data)
    if not citizenid then
        return false
    end

    local templates = Config.Phone.messages[messageKey]
    local template = pick(templates)
    if template == '' then
        return false
    end

    local senderName = pick(Config.Phone.senders)
    local message = formatMessage(template, data)
    local fromNumber = (data and data.fromNumber and normalizeNumber(data.fromNumber)) or getSystemNumber()

    return Phone.SendFromNumberToCitizen(fromNumber, citizenid, senderName, message)
end

function Phone.GetNumber(citizenid)
    return getPhoneNumber(citizenid)
end
