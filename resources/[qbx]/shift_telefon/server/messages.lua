-- shift_telefon - meldinger: samtaler, grupper, bilder, posisjon, annonsekort, lest-status og «skriver …».
if not Telefon then return end

local recent = {}       -- [src] = { tidspunkt, ... } for grense per minutt
local lastTyping = {}   -- [src] = os.time()

local function allowed(src)
    local now = os.time()
    local list = recent[src] or {}
    for i = #list, 1, -1 do if now - list[i] > 60 then table.remove(list, i) end end
    if #list >= Config.MessagesPerMinute then return false end
    list[#list + 1] = now
    recent[src] = list
    return true
end

local function clip(v, max)
    if type(v) ~= 'string' then return nil end
    v = v:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    return v ~= '' and v:sub(1, max) or nil
end

local function members(threadId)
    local out = {}
    for _, row in ipairs(MySQL.query.await('SELECT number FROM telefon_thread_members WHERE thread_id = ?', { threadId }) or {}) do
        out[#out + 1] = row.number
    end
    return out
end

local function isMember(threadId, number)
    return MySQL.scalar.await('SELECT 1 FROM telefon_thread_members WHERE thread_id = ? AND number = ?', { threadId, number }) ~= nil
end

--- Nummerne en eier har blokkert, som oppslagstabell.
local function blockedBy(owner)
    local out = {}
    for _, row in ipairs(MySQL.query.await('SELECT number FROM telefon_blocked WHERE owner = ?', { owner }) or {}) do
        out[row.number] = true
    end
    return out
end

--- Navnet en mottaker ser for et nummer: lagret kontakt, ellers selve nummeret.
--- cache (valgfri) gjor at samme nummer bare slas opp en gang per svar, ikke en gang per melding.
local function label(viewer, number, cache)
    if cache and cache[number] then return cache[number] end
    local name = Telefon.ContactName(viewer, number) or number
    if cache then cache[number] = name end
    return name
end

--- Melding slik UI-en vil ha den, sett fra en bestemt mottaker.
local function view(row, viewer, cache)
    local ok, extra = pcall(json.decode, row.extra or '')
    extra = ok and type(extra) == 'table' and extra or {}
    return {
        id = row.id, sender = row.sender, mine = row.sender == viewer,
        fromName = row.sender ~= viewer and label(viewer, row.sender, cache) or nil,
        kind = row.kind, text = row.body, photo = extra.photo, location = extra.location, ad = extra.ad, contact = extra.contact,
        ts = row.ts or os.time(),
    }
end

---------------------------------------------------------------------------------------------------
-- Opprette og finne samtaler
---------------------------------------------------------------------------------------------------

function Telefon.ThreadBetween(a, b)
    return MySQL.scalar.await([[
        SELECT t.id FROM telefon_threads t
        JOIN telefon_thread_members m1 ON m1.thread_id = t.id AND m1.number = ?
        JOIN telefon_thread_members m2 ON m2.thread_id = t.id AND m2.number = ?
        WHERE t.is_group = 0 AND t.company IS NULL LIMIT 1
    ]], { a, b })
end

function Telefon.CreateThread(numbers, isGroup, title, company)
    local id = MySQL.insert.await('INSERT INTO telefon_threads (title, is_group, company) VALUES (NULLIF(?, \'\'), ?, NULLIF(?, \'\'))', { title or '', isGroup and 1 or 0, company or '' })
    for _, number in ipairs(numbers) do
        MySQL.insert.await('INSERT IGNORE INTO telefon_thread_members (thread_id, number) VALUES (?, ?)', { id, number })
    end
    return id
end

--- Lagrer en melding og leverer den til alle i samtalen som har telefonen pa seg.
function Telefon.PostMessage(threadId, sender, kind, body, extra)
    local id = MySQL.insert.await('INSERT INTO telefon_messages (thread_id, sender, kind, body, extra) VALUES (?, ?, ?, NULLIF(?, \'\'), NULLIF(?, \'\'))',
        { threadId, sender, kind, body or '', extra and json.encode(extra) or '' })
    MySQL.update.await('UPDATE telefon_threads SET updated_at = CURRENT_TIMESTAMP WHERE id = ?', { threadId })
    MySQL.update.await('UPDATE telefon_thread_members SET last_read = ? WHERE thread_id = ? AND number = ?', { id, threadId, sender })

    local row = { id = id, sender = sender, kind = kind, body = body, extra = extra and json.encode(extra) or nil, ts = os.time() }
    local all = members(threadId)
    local isGroup = #all > 2
    local title = isGroup and MySQL.scalar.await('SELECT title FROM telefon_threads WHERE id = ?', { threadId }) or nil
    for _, number in ipairs(all) do
        -- Den som har blokkert avsenderen far ingenting, heller ikke i grupper.
        if number ~= sender and not Telefon.IsBlocked(number, sender) then
            local src = Telefon.CarrierOf(number)
            local msg = view(row, number)
            if src then TriggerClientEvent('shift_telefon:message', src, { threadId = threadId, message = msg }) end
            local preview = kind == 'photo' and 'Bilde' or kind == 'location' and 'Delte en posisjon' or kind == 'ad' and 'Annonse' or kind == 'contact' and 'Delte en kontakt' or (body or '')
            local from = msg.fromName or sender
            Telefon.Notify(number, { app = 'meldinger', title = isGroup and (title or 'Gruppe') or from, body = isGroup and (from .. ': ' .. preview) or preview })
        end
    end
    return id, row
end

---------------------------------------------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:getThreads', function(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return false end
    local me = active.number
    local threads = MySQL.query.await([[
        SELECT t.id, t.title, t.is_group, t.company, UNIX_TIMESTAMP(t.updated_at) AS ts, m.last_read
        FROM telefon_thread_members m JOIN telefon_threads t ON t.id = m.thread_id
        WHERE m.number = ? ORDER BY t.updated_at DESC LIMIT 60
    ]], { me }) or {}
    if #threads == 0 then return {} end

    local ids = {}
    for i, t in ipairs(threads) do ids[i] = t.id end
    local placeholders = ('?,'):rep(#ids):sub(1, -2)
    local blocked = blockedBy(me)

    local last = {}
    for _, row in ipairs(MySQL.query.await(([[
        SELECT id, thread_id, sender, kind, body, extra, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_messages
        WHERE id IN (SELECT MAX(id) FROM telefon_messages WHERE thread_id IN (%s) GROUP BY thread_id)
    ]]):format(placeholders), ids) or {}) do
        if blocked[row.sender] then
            -- Siste melding er fra en du har blokkert: vis den siste fra noen andre i stedet.
            for _, older in ipairs(MySQL.query.await([[SELECT id, sender, kind, body, extra, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_messages
                WHERE thread_id = ? ORDER BY id DESC LIMIT 80]], { row.thread_id }) or {}) do
                if not blocked[older.sender] then last[row.thread_id] = view(older, me) break end
            end
        else
            last[row.thread_id] = view(row, me)
        end
    end

    local unread = {}
    for _, row in ipairs(MySQL.query.await([[
        SELECT msg.thread_id, COUNT(*) AS c FROM telefon_messages msg
        JOIN telefon_thread_members m ON m.thread_id = msg.thread_id AND m.number = ?
        WHERE msg.id > m.last_read AND msg.sender <> ?
            AND msg.sender NOT IN (SELECT b.number FROM telefon_blocked b WHERE b.owner = ?)
        GROUP BY msg.thread_id
    ]], { me, me, me }) or {}) do
        unread[row.thread_id] = row.c
    end

    local memberRows = MySQL.query.await(('SELECT thread_id, number FROM telefon_thread_members WHERE thread_id IN (%s)'):format(placeholders), ids) or {}
    local byThread = {}
    for _, row in ipairs(memberRows) do
        byThread[row.thread_id] = byThread[row.thread_id] or {}
        if row.number ~= me then
            local list = byThread[row.thread_id]
            list[#list + 1] = { number = row.number, name = label(me, row.number) }
        end
    end

    local out = {}
    for _, t in ipairs(threads) do
        local others = byThread[t.id] or {}
        local isGroup = t.is_group == 1 or t.is_group == true or #others > 1
        -- En samtale med bare en du har blokkert vises ikke (den kommer tilbake hvis du opphever blokkeringen).
        if isGroup or not (others[1] and blocked[others[1].number]) then
            local names = {}
            for i, o in ipairs(others) do names[i] = o.name end
            out[#out + 1] = {
                id = t.id, group = isGroup, ts = t.ts, unread = unread[t.id] or 0, members = others,
                title = t.title or (isGroup and table.concat(names, ', ') or (others[1] and others[1].name or 'Ukjent')),
                last = last[t.id],
            }
        end
    end
    return out
end)

lib.callback.register('shift_telefon:getThread', function(src, threadId)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(threadId) ~= 'number' or not isMember(threadId, active.number) then return false end
    local rows = MySQL.query.await([[
        SELECT * FROM (
            SELECT id, sender, kind, body, extra, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_messages
            WHERE thread_id = ? ORDER BY id DESC LIMIT 80
        ) x ORDER BY id ASC
    ]], { threadId }) or {}
    local out, names = {}, {}
    local blocked = blockedBy(active.number)
    for _, row in ipairs(rows) do
        if not blocked[row.sender] then out[#out + 1] = view(row, active.number, names) end
    end
    if #rows > 0 then
        MySQL.update('UPDATE telefon_thread_members SET last_read = ? WHERE thread_id = ? AND number = ?', { rows[#rows].id, threadId, active.number })
    end
    -- Lest-status: hoyeste meldingen alle de andre har lest.
    local readBy = MySQL.scalar.await('SELECT MIN(last_read) FROM telefon_thread_members WHERE thread_id = ? AND number <> ?', { threadId, active.number }) or 0
    return { messages = out, readUpTo = readBy }
end)

lib.callback.register('shift_telefon:markRead', function(src, threadId)
    local active = Telefon.Require(src)
    if not active or type(threadId) ~= 'number' then return false end
    MySQL.update('UPDATE telefon_thread_members SET last_read = (SELECT IFNULL(MAX(id), 0) FROM telefon_messages WHERE thread_id = ?) WHERE thread_id = ? AND number = ?',
        { threadId, threadId, active.number })
    return true
end)

--- data = { threadId? , to = { nummer, ... }?, kind = 'text'|'photo'|'location'|'ad', text?, photo?, ad?, street? }
lib.callback.register('shift_telefon:sendMessage', function(src, data)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(data) ~= 'table' or not allowed(src) then return false end
    local me = active.number

    local kind, body, extra = data.kind, nil, nil
    if kind == 'text' then
        body = clip(data.text, 1000)
        if not body then return false end
    elseif kind == 'photo' then
        -- Bare bildelenker fra Fivemanage (som i Bilder). En vilkarlig https-lenke ville latt avsenderen se
        -- IP-adressen til alle som far bildet.
        local photo = Telefon.IsPhotoUrl(data.photo) or (type(data.photo) == 'string' and #data.photo <= 120
            and (data.photo:match('^linear%-gradient%([%w%s#%%,%.%-]+%)$') or data.photo:match('^#%x%x%x%x%x%x$')))
        if not photo then return false end
        extra = { photo = data.photo }
    elseif kind == 'contact' and type(data.contact) == 'table' then
        -- Delt kontaktkort: mottakeren kan lagre det med ett trykk.
        local number = Telefon.CleanNumber(data.contact.number)
        if not number then return false end
        extra = { contact = { name = clip(data.contact.name, 40) or number, number = number } }
    elseif kind == 'location' then
        -- Posisjonen hentes her, ikke fra klienten. Gatenavnet er bare pynt.
        local c = GetEntityCoords(GetPlayerPed(src))
        extra = { location = { label = clip(data.street, 60) or 'Min posisjon', x = math.floor(c.x * 10) / 10, y = math.floor(c.y * 10) / 10 } }
    elseif kind == 'ad' and type(data.ad) == 'table' then
        extra = { ad = { title = clip(data.ad.title, 60) or 'Annonse', price = clip(data.ad.price, 30) or '', place = clip(data.ad.place, 40) or '' } }
    else
        return false
    end

    local threadId = type(data.threadId) == 'number' and data.threadId or nil
    if threadId then
        if not isMember(threadId, me) then return false end
    else
        if type(data.to) ~= 'table' then return false end
        local to, seen = {}, { [me] = true }
        for _, n in ipairs(data.to) do
            n = Telefon.CleanNumber(n)
            if n and not seen[n] and #to < 30 then to[#to + 1] = n; seen[n] = true end
        end
        if #to == 0 then return false end
        if #to == 1 then
            threadId = Telefon.ThreadBetween(me, to[1]) or Telefon.CreateThread({ me, to[1] }, false)
        else
            to[#to + 1] = me
            threadId = Telefon.CreateThread(to, true)
        end
    end

    local id, row = Telefon.PostMessage(threadId, me, kind, body, extra)
    return { threadId = threadId, message = view(row, me), id = id }
end)

-- Legg til personer. I en 1:1-samtale lages en ny gruppe (som i ekte meldingsapper), sa de nye ikke
-- far se den private historikken. Svarer med samtalen de havnet i: { threadId }.
local MAX_GROUP = 30
lib.callback.register('shift_telefon:addToThread', function(src, threadId, numbers)
    local active = Telefon.Require(src)
    if not active or not active.unlocked or type(threadId) ~= 'number' or type(numbers) ~= 'table' or not isMember(threadId, active.number) then return false end
    local current = members(threadId)
    local seen = {}
    for _, n in ipairs(current) do seen[n] = true end
    local fresh = {}
    for _, n in ipairs(numbers) do
        n = Telefon.CleanNumber(n)
        if n and not seen[n] and #current + #fresh < MAX_GROUP then fresh[#fresh + 1] = n; seen[n] = true end
    end
    if #fresh == 0 then return { threadId = threadId } end

    if #current <= 2 then
        local all = {}
        for _, n in ipairs(current) do all[#all + 1] = n end
        for _, n in ipairs(fresh) do all[#all + 1] = n end
        return { threadId = Telefon.CreateThread(all, true), new = true }
    end
    for _, n in ipairs(fresh) do
        MySQL.insert.await('INSERT IGNORE INTO telefon_thread_members (thread_id, number) VALUES (?, ?)', { threadId, n })
    end
    MySQL.update.await('UPDATE telefon_threads SET is_group = 1 WHERE id = ?', { threadId })
    return { threadId = threadId }
end)

-- «Skriver …»: sendes videre til de andre i samtalen, hoyst hvert tredje sekund per spiller.
RegisterNetEvent('shift_telefon:typing', function(threadId)
    local src = source
    local active = Telefon.Active[src]
    local now = os.time()
    if not active or type(threadId) ~= 'number' or (lastTyping[src] and now - lastTyping[src] < 3) then return end
    lastTyping[src] = now
    if not isMember(threadId, active.number) then return end
    for _, number in ipairs(members(threadId)) do
        if number ~= active.number then
            local target = Telefon.CarrierOf(number)
            if target then TriggerClientEvent('shift_telefon:typing', target, { threadId = threadId, name = label(number, active.number) }) end
        end
    end
end)

---------------------------------------------------------------------------------------------------
-- Bedriftsmeldinger (wasabi_ambulance m.fl.): en samtale per bedrift og avsender, med de som er pa vakt
---------------------------------------------------------------------------------------------------

function Telefon.CompanyMessage(src, job, text, withCoords)
    local sender = Telefon.NumberOf(src)
    if not sender or type(job) ~= 'string' then return false end
    local jobData = exports.qbx_core:GetJob(job)
    if not jobData then return false end
    local _, sources = exports.qbx_core:GetDutyCountJob(job)
    local numbers = { sender }
    for _, s in ipairs(sources or {}) do
        local n = Telefon.NumberOf(s)
        if n and n ~= sender then numbers[#numbers + 1] = n end
    end
    local key = job .. ':' .. sender
    local threadId = MySQL.scalar.await('SELECT id FROM telefon_threads WHERE company = ? LIMIT 1', { key })
    if not threadId then
        threadId = Telefon.CreateThread(numbers, true, jobData.label or job, key)
    else
        for _, n in ipairs(numbers) do
            MySQL.insert.await('INSERT IGNORE INTO telefon_thread_members (thread_id, number) VALUES (?, ?)', { threadId, n })
        end
    end
    if withCoords then
        local c = GetEntityCoords(GetPlayerPed(src))
        Telefon.PostMessage(threadId, sender, 'location', nil, { location = { label = 'Min posisjon', x = math.floor(c.x * 10) / 10, y = math.floor(c.y * 10) / 10 } })
    else
        local body = clip(text, 500)
        if body then Telefon.PostMessage(threadId, sender, 'text', body) end
    end
    return true
end

RegisterNetEvent('shift_telefon:companyMessage', function(job, text, withCoords)
    local src = source
    if not allowed(src) then return end
    Telefon.CompanyMessage(src, job, text, withCoords == true)
end)

AddEventHandler('playerDropped', function()
    recent[source] = nil
    lastTyping[source] = nil
end)
