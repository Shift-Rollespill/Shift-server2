-- shift_telefon - Notater og Kalender. Ligger pa telefonen (nummeret), ikke pa karakteren.
-- Pamminnelser: UI-en regner ut tidspunktet (unix-sekunder) sa tidssonen alltid blir spillerens.
if not Telefon then return end

local FOLDERS = { Jobb = true, Handleliste = true, Privat = true }
local REMIND = { [-1] = true, [5] = true, [15] = true, [30] = true, [60] = true, [1440] = true }
local saves = {}   -- [src] = { tidspunkter }, mot spam

local function phone(src)
    local active = Telefon.Require(src)
    return active and active.unlocked and active or nil
end

local function limited(src)
    local now, recent = os.time(), {}
    for _, t in ipairs(saves[src] or {}) do
        if now - t < 60 then recent[#recent + 1] = t end
    end
    if #recent >= 40 then saves[src] = recent return true end
    recent[#recent + 1] = now
    saves[src] = recent
    return false
end

local function text(v, max)
    if type(v) ~= 'string' then return '' end
    return (v:gsub('[%z\1-\8\11\12\14-\31<>]', '')):sub(1, max)
end

local function decode(v)
    if type(v) ~= 'string' or v == '' then return nil end
    local ok, res = pcall(json.decode, v)
    return ok and type(res) == 'table' and res or nil
end

-- Bilder i notater: egne bildelenker, eller fargene/gradientene testdataene bruker.
local function cleanImage(v)
    if Telefon.IsPhotoUrl(v) then return v end
    if type(v) == 'string' and #v <= 120 and (v:match('^#%x%x%x%x%x%x$') or v:match('^linear%-gradient%([%w%s#%%,%.%-]+%)$')) then return v end
    return nil
end

---------------------------------------------------------------------------------------------------
-- Notater
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:getNotes', function(src)
    local active = phone(src)
    if not active then return false end
    local rows = MySQL.query.await([[
        SELECT id, title, body, checklist, images, folder, pinned, UNIX_TIMESTAMP(updated_at) AS ts
        FROM telefon_notes WHERE number = ? ORDER BY pinned DESC, updated_at DESC LIMIT ?
    ]], { active.number, Config.MaxNotes }) or {}
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = {
            id = row.id, title = row.title, body = row.body or '', folder = row.folder,
            pinned = row.pinned == 1 or row.pinned == true, ts = tonumber(row.ts) or os.time(),
            checklist = decode(row.checklist), images = decode(row.images),
        }
    end
    return out
end)

--- data = { id?, title, body, checklist = { {tekst, ferdig}, ... }?, images = { lenke, ... }?, folder, pinned? }
lib.callback.register('shift_telefon:saveNote', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or limited(src) then return false end

    local checklist
    if type(data.checklist) == 'table' and #data.checklist > 0 then
        checklist = {}
        for i = 1, math.min(#data.checklist, 50) do
            local item = data.checklist[i]
            if type(item) == 'table' then checklist[#checklist + 1] = { text(item[1], 120), item[2] == true } end
        end
    end
    local images
    if type(data.images) == 'table' and #data.images > 0 then
        images = {}
        for i = 1, math.min(#data.images, 6) do images[#images + 1] = cleanImage(data.images[i]) end
        if #images == 0 then images = nil end
    end

    local title, body = text(data.title, 80), text(data.body, 4000)
    if title == '' and body == '' and not checklist and not images then return false end
    local folder = FOLDERS[data.folder] and data.folder or 'Privat'
    local cl, im = checklist and json.encode(checklist), images and json.encode(images)

    if type(data.id) == 'number' and data.id > 0 then
        local n = MySQL.update.await([[
            UPDATE telefon_notes SET title = ?, body = ?, checklist = ?, images = ?, folder = ?, pinned = ?
            WHERE id = ? AND number = ?
        ]], { title, body, cl, im, folder, data.pinned and 1 or 0, data.id, active.number })
        if n and n > 0 then return data.id end
    end
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_notes WHERE number = ?', { active.number }) or 0
    if count >= Config.MaxNotes then return false end
    return MySQL.insert.await('INSERT INTO telefon_notes (number, title, body, checklist, images, folder, pinned) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { active.number, title, body, cl, im, folder, data.pinned and 1 or 0 }) or false
end)

lib.callback.register('shift_telefon:deleteNote', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or type(data.id) ~= 'number' then return false end
    MySQL.update.await('DELETE FROM telefon_notes WHERE id = ? AND number = ?', { data.id, active.number })
    return true
end)

---------------------------------------------------------------------------------------------------
-- Kalender
---------------------------------------------------------------------------------------------------

local function time(v)
    if type(v) ~= 'string' then return nil end
    local h, m = v:match('^(%d%d):(%d%d)$')
    if not h or tonumber(h) > 23 or tonumber(m) > 59 then return nil end
    return v
end

lib.callback.register('shift_telefon:getEvents', function(src)
    local active = phone(src)
    if not active then return false end
    local rows = MySQL.query.await([[
        SELECT id, DATE_FORMAT(day, '%Y-%m-%d') AS day, starts, ends, title, place, remind, color FROM telefon_events
        WHERE number = ? AND day >= CURDATE() - INTERVAL 30 DAY ORDER BY day, starts LIMIT ?
    ]], { active.number, Config.MaxEvents }) or {}
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { id = row.id, date = row.day, from = row.starts, to = row.ends or '', title = row.title, place = row.place or '', remind = row.remind, color = row.color }
    end
    return out
end)

--- data = { id?, date = 'AAAA-MM-DD', from = 'TT:MM', to = 'TT:MM' | '', title, place, remind = minutter (-1 = ingen), remindAt = unix-sekunder?, color }
lib.callback.register('shift_telefon:saveEvent', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or limited(src) then return false end
    local title = text(data.title, 60):gsub('^%s+', ''):gsub('%s+$', '')
    local day = type(data.date) == 'string' and data.date:match('^%d%d%d%d%-%d%d%-%d%d$')
    local from, to = time(data.from), time(data.to)
    if title == '' or not day or not from then return false end
    if to and to <= from then to = nil end
    local remind = REMIND[tonumber(data.remind) or -1] and math.floor(tonumber(data.remind) or -1) or -1
    local color = type(data.color) == 'string' and (data.color:match('^#%x%x%x%x%x%x$') or data.color:match('^var%(%-%-[%w%-]+%)$')) or 'var(--acc)'

    -- Pamminnelsen ma ligge mellom na og et drøyt ar fram. Har tiden alt gatt, sendes ingen.
    local remindAt = nil
    local at = tonumber(data.remindAt)
    if remind >= 0 and at and at > os.time() and at < os.time() + 400 * 86400 then remindAt = math.floor(at) end

    local place = text(data.place, 60)
    if place == '' then place = nil end
    if type(data.id) == 'number' and data.id > 0 then
        local n = MySQL.update.await([[
            UPDATE telefon_events SET day = ?, starts = ?, ends = ?, title = ?, place = ?, remind = ?, remind_at = ?, color = ?
            WHERE id = ? AND number = ?
        ]], { day, from, to, title, place, remind, remindAt, color, data.id, active.number })
        return n and n > 0 and data.id or false
    end
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM telefon_events WHERE number = ?', { active.number }) or 0
    if count >= Config.MaxEvents then return false end
    return MySQL.insert.await('INSERT INTO telefon_events (number, day, starts, ends, title, place, remind, remind_at, color) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { active.number, day, from, to, title, place, remind, remindAt, color }) or false
end)

lib.callback.register('shift_telefon:deleteEvent', function(src, data)
    local active = phone(src)
    if not active or type(data) ~= 'table' or type(data.id) ~= 'number' then return false end
    MySQL.update.await('DELETE FROM telefon_events WHERE id = ? AND number = ?', { data.id, active.number })
    return true
end)

--- Sender pamminnelser som har forfalt. En indeksert sporring hvert halve minutt.
function Telefon.RunReminders()
    local due = MySQL.query.await('SELECT id, number, title, place, starts FROM telefon_events WHERE remind_at IS NOT NULL AND remind_at <= ? LIMIT 100', { os.time() })
    if not due or #due == 0 then return 0 end
    local ids = {}
    for i, ev in ipairs(due) do
        ids[i] = ev.id
        Telefon.Notify(ev.number, { app = 'kalender', title = ev.title, body = ev.place and ('%s · %s'):format(ev.starts, ev.place) or ev.starts })
    end
    MySQL.update.await(('UPDATE telefon_events SET remind_at = NULL WHERE id IN (%s)'):format(('?,'):rep(#ids):sub(1, -2)), ids)
    return #due
end

CreateThread(function()
    while not Telefon.Ready do Wait(1000) end
    while true do
        Wait(Config.ReminderInterval * 1000)
        Telefon.RunReminders()
    end
end)

AddEventHandler('playerDropped', function()
    saves[source] = nil
end)
