local function clean(value)
    value = tostring(value or '')
    value = value:gsub('[%z\1-\31]', '')
    if value == 'null' then return '' end
    return value:sub(1, 64)
end

local function fullName(charinfo)
    charinfo = charinfo or {}
    local first = clean(charinfo.firstname)
    local last = clean(charinfo.lastname)

    if first == '' and last == '' then
        return 'Ukjent person'
    end

    return (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')
end

local function normalize(value)
    return clean(value):lower():gsub('%s+', '')
end

local function splitName(name)
    name = clean(name)
    local first, rest = name:match('^(%S+)%s*(.*)$')

    return clean(first), clean(rest)
end

local function getCurrentPhoneNumber(source)
    local player = exports.qbx_core:GetPlayer(source)
    local citizenid = player and player.PlayerData and player.PlayerData.citizenid

    if not citizenid then return nil end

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
    ]], { citizenid })
end

lib.callback.register('shift-bykatalogen:getDirectory', function(source, query)
    query = normalize(query)

    local rows = MySQL.query.await([[
        SELECT
            p.citizenid,
            JSON_UNQUOTE(JSON_EXTRACT(p.charinfo, '$.firstname')) AS firstname,
            JSON_UNQUOTE(JSON_EXTRACT(p.charinfo, '$.lastname')) AS lastname,
            COALESCE(
                (SELECT lp.phone_number FROM phone_last_phone lp WHERE lp.id = p.citizenid LIMIT 1),
                (SELECT pp.phone_number FROM phone_phones pp WHERE pp.owner_id = p.citizenid ORDER BY pp.last_seen DESC LIMIT 1),
                JSON_UNQUOTE(JSON_EXTRACT(p.charinfo, '$.phone'))
            ) AS phone
        FROM players p
    ]]) or {}

    local people = {}

    for i = 1, #rows do
        local row = rows[i]
        local name = fullName({
            firstname = row.firstname,
            lastname = row.lastname,
        })
        local number = clean(row.phone)
        local nameMatch = normalize(name):find(query, 1, true) ~= nil
        local numberMatch = normalize(number):find(query, 1, true) ~= nil

        if query == '' or nameMatch or numberMatch then
            people[#people + 1] = {
                id = row.citizenid,
                name = name,
                number = number,
                hasNumber = number ~= '',
            }
        end
    end

    table.sort(people, function(a, b)
        return a.name:lower() < b.name:lower()
    end)

    if #people > Config.MaxResults then
        local limited = {}

        for i = 1, Config.MaxResults do
            limited[i] = people[i]
        end

        people = limited
    end

    return {
        ok = true,
        people = people,
        count = #people,
        canCall = Config.AllowCallButton == true,
    }
end)

lib.callback.register('shift-bykatalogen:addContact', function(source, data)
    local ownerNumber = getCurrentPhoneNumber(source)
    local contactNumber = clean(data and data.number)
    local contactName = clean(data and data.name)

    if not ownerNumber or ownerNumber == '' then
        return { ok = false, msg = 'Fant ikke telefonnummeret ditt' }
    end

    if contactNumber == '' then
        return { ok = false, msg = 'Kontakten mangler telefonnummer' }
    end

    if ownerNumber == contactNumber then
        return { ok = false, msg = 'Du kan ikke legge til ditt eget nummer' }
    end

    local firstname, lastname = splitName(contactName)

    if firstname == '' then
        firstname = contactNumber
    end

    MySQL.insert.await([[
        INSERT INTO phone_phone_contacts
            (contact_phone_number, firstname, lastname, phone_number)
        VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            firstname = VALUES(firstname),
            lastname = VALUES(lastname)
    ]], {
        contactNumber,
        firstname,
        lastname,
        ownerNumber,
    })

    return { ok = true, msg = 'Kontakt lagt til' }
end)
