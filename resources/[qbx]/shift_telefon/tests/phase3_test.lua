-- Atferdstester for fase 3 (bilder, notater, kalender) med database, inventar og Fivemanage i minnet.
-- Kjores fra ressursmappen:  lua tests/phase3_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

---------------------------------------------------------------------------------------------------
-- miljo
---------------------------------------------------------------------------------------------------
local convars = { shift_telefon_aktiv = 'true' }
function GetConvar(name, default) return convars[name] or default end
function GetCurrentResourceName() return 'shift_telefon' end
function GetResourceState() return 'started' end
function LoadResourceFile() local f = io.open('sql/install.sql'); local s = f:read('a'); f:close(); return s end
function CreateThread() end
function Wait() end
function StopResource() end
function SetTimeout() end
function RegisterCommand() end
function GetPlayerName(src) return 'spiller' .. src end
function vec3(x, y, z) return { x = x, y = y, z = z } end

promise = { new = function() local p = {} function p:resolve(v) if not self.done then self.done, self.value = true, v end end return p end }
Citizen = { Await = function(p) assert(p.done, 'promise ble aldri lost') return p.value end }

local http = { status = 200, body = nil, calls = {} }
function PerformHttpRequest(url, cb, method, body, headers)
    http.calls[#http.calls + 1] = { url = url, method = method, headers = headers }
    cb(http.status, http.body, {})
end

local events = {}
function TriggerClientEvent(name, src, a) events[#events + 1] = { name = name, src = src, a = a } end
local handlers, callbacks = {}, {}
function RegisterNetEvent(name, fn) handlers[name] = fn end
function AddEventHandler(name, fn)
    local prev = handlers[name]
    handlers[name] = prev and function(...) prev(...); fn(...) end or fn
end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
local jsonStore = {}
json = {
    encode = function(v) jsonStore[#jsonStore + 1] = v; return 'json#' .. #jsonStore end,
    decode = function(v) local i = type(v) == 'string' and tonumber(v:match('^json#(%d+)$')); if i then return jsonStore[i] end error('ikke json') end,
}

local inventory, names = {}, {}
exports = setmetatable({
    ox_inventory = {
        Search = function(_, src, _, item)
            local out = {}
            for _, slot in ipairs(inventory[src] or {}) do if slot.name == item then out[#out + 1] = slot end end
            return out
        end,
        SetMetadata = function() end,
    },
    qbx_core = {
        GetPlayer = function(_, src) return names[src] and { PlayerData = { citizenid = 'CID' .. src, charinfo = { firstname = names[src], lastname = 'Test' } } } end,
    },
}, { __call = function() end })

---------------------------------------------------------------------------------------------------
-- database i minnet
---------------------------------------------------------------------------------------------------
local db = { phones = {}, notifs = {}, photos = {}, notes = {}, events = {}, contacts = {}, blocked = {}, threads = {}, members = {}, messages = {}, calls = {}, meta = {} }
local lb = {}   -- lb-phone-tabellene (fylles i testen)
local nextId = 0
local function newId() nextId = nextId + 1 return nextId end
local readyFn
local function find(list, id, number) for i, r in ipairs(list) do if r.id == id and r.number == number then return r, i end end end
local function countOf(list, number) local n = 0 for _, r in ipairs(list) do if r.number == number then n = n + 1 end end return n end

local function q(sql, a)
    a = a or {}
    if sql:find('CREATE TABLE') or sql:find('ALTER TABLE') then return {} end
    if sql:find('NULLIF') then for i = 1, 12 do if a[i] == '' then a[i] = nil end end end  -- som databasen

    -- lb-phone og flyttingen
    if sql:find('information_schema.tables WHERE table_schema = DATABASE%(%)') then return lb[a[1]] and 1 or 0 end
    if sql:find('SELECT v FROM telefon_meta') then return db.meta[a[1]] end
    if sql:find('INSERT INTO telefon_meta') then db.meta[a[1]] = a[2]; return 1 end
    if sql:find('SELECT owner, number FROM telefon_contacts') then return db.contacts end
    if sql:find('FROM phone_phone_contacts') then return lb.phone_phone_contacts end
    if sql:find('FROM phone_phone_blocked_numbers') then return lb.phone_phone_blocked_numbers end
    if sql:find('FROM phone_message_members') then return lb.phone_message_members end
    if sql:find('FROM phone_message_messages') then return lb.phone_message_messages end
    if sql:find('FROM phone_message_channels') then return lb.phone_message_channels end
    if sql:find('FROM phone_phone_calls') then return lb.phone_phone_calls end
    if sql:find('FROM phone_photos') then return lb.phone_photos end
    if sql:find('FROM phone_notes') then return lb.phone_notes end
    if sql:find('INSERT INTO telefon_contacts') then local id = newId(); db.contacts[#db.contacts + 1] = { id = id, owner = a[1], name = a[2], number = a[3], photo = a[4], fav = a[5] }; return id end
    if sql:find('INSERT IGNORE INTO telefon_blocked') then db.blocked[#db.blocked + 1] = { owner = a[1], number = a[2] }; return 1 end
    if sql:find('INSERT INTO telefon_threads') then local id = newId(); db.threads[#db.threads + 1] = { id = id, title = a[1], is_group = a[2], ts = a[3] }; return id end
    if sql:find('INSERT INTO telefon_messages %(thread_id, sender, kind, body, extra, created_at%)') then local id = newId(); db.messages[#db.messages + 1] = { id = id, thread = a[1], sender = a[2], kind = a[3], body = a[4], extra = a[5], ts = a[6] }; return id end
    if sql:find('INSERT INTO telefon_messages %(thread_id, sender, kind, body, created_at%)') then local id = newId(); db.messages[#db.messages + 1] = { id = id, thread = a[1], sender = a[2], kind = a[3], body = a[4], ts = a[5] }; return id end
    if sql:find('INSERT IGNORE INTO telefon_thread_members') then db.members[#db.members + 1] = { thread = a[1], number = a[2], last_read = a[3] }; return 1 end
    if sql:find('INSERT INTO telefon_calls') then db.calls[#db.calls + 1] = { owner = a[1], other = a[2], kind = a[3], duration = a[4], hidden = a[5], ts = a[6] }; return newId() end
    if sql:find('INSERT INTO telefon_photos %(number, url, fav, created_at%)') then local id = newId(); db.photos[#db.photos + 1] = { id = id, number = a[1], url = a[2], fav = a[3], ts = a[4] }; return id end
    if sql:find('INSERT INTO telefon_notes %(number, title, body, folder, updated_at%)') then local id = newId(); db.notes[#db.notes + 1] = { id = id, number = a[1], title = a[2], body = a[3], folder = a[4], ts = a[5] }; return id end
    -- telefoner og varsler
    if sql:find('SELECT 1 FROM telefon_phones WHERE number') then return db.phones[a[1]] and 1 or nil end
    if sql:find('SELECT 1 FROM telefon_phones WHERE serial') then return nil end
    if sql:find('FROM phone_phones') then return nil end
    if sql:find('SELECT number, serial, pin_hash') then return db.phones[a[1]] end
    if sql:find('last_used') then return 1 end
    if sql:find('UPDATE telefon_phones SET pin_hash = %?') then local ph = db.phones[a[3]]; ph.pin_hash, ph.pin_salt = a[1], a[2]; return 1 end
    if sql:find('SELECT pin_hash, pin_salt') then return db.phones[a[1]] end
    if sql:find('INSERT INTO telefon_notifications') then local id = newId(); db.notifs[#db.notifs + 1] = { id = id, number = a[1], app = a[2], title = a[4], body = a[5] }; return id end
    if sql:find('FROM telefon_notifications') then return {} end
    -- bilder
    if sql:find('SELECT COUNT%(%*%) FROM telefon_photos') then return countOf(db.photos, a[1]) end
    if sql:find('INSERT INTO telefon_photos') then local id = newId(); db.photos[#db.photos + 1] = { id = id, number = a[1], url = a[2], place = a[3], fav = 0, ts = 1000 + id }; return id end
    if sql:find('SELECT id, url') then
        local out = {} for i = #db.photos, 1, -1 do local p = db.photos[i]; if p.number == a[1] then out[#out + 1] = p end end return out
    end
    if sql:find('UPDATE telefon_photos SET fav') then local p = find(db.photos, a[2], a[3]); if p then p.fav = a[1] return 1 end return 0 end
    if sql:find('DELETE FROM telefon_photos') then local _, i = find(db.photos, a[1], a[2]); if i then table.remove(db.photos, i) return 1 end return 0 end
    -- notater
    if sql:find('FROM telefon_notes WHERE number') and sql:find('SELECT id') then
        local out = {} for _, n in ipairs(db.notes) do if n.number == a[1] then out[#out + 1] = n end end return out
    end
    if sql:find('UPDATE telefon_notes') then
        local n = find(db.notes, a[7], a[8]); if not n then return 0 end
        n.title, n.body, n.checklist, n.images, n.folder, n.pinned = a[1], a[2], a[3], a[4], a[5], a[6]; return 1
    end
    if sql:find('SELECT COUNT%(%*%) FROM telefon_notes') then return countOf(db.notes, a[1]) end
    if sql:find('INSERT INTO telefon_notes') then
        local id = newId()
        db.notes[#db.notes + 1] = { id = id, number = a[1], title = a[2], body = a[3], checklist = a[4], images = a[5], folder = a[6], pinned = a[7], ts = 1000 }
        return id
    end
    if sql:find('DELETE FROM telefon_notes') then local _, i = find(db.notes, a[1], a[2]); if i then table.remove(db.notes, i) end return 1 end
    -- kalender
    if sql:find('FROM telefon_events\n%s*WHERE number') then
        local out = {} for _, e in ipairs(db.events) do if e.number == a[1] then out[#out + 1] = e end end return out
    end
    if sql:find('UPDATE telefon_events SET day') then
        local e = find(db.events, a[9], a[10]); if not e then return 0 end
        e.day, e.starts, e.ends, e.title, e.place, e.remind, e.remind_at, e.color = a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8]; return 1
    end
    if sql:find('SELECT COUNT%(%*%) FROM telefon_events') then return countOf(db.events, a[1]) end
    if sql:find('INSERT INTO telefon_events') then
        local id = newId()
        db.events[#db.events + 1] = { id = id, number = a[1], day = a[2], starts = a[3], ends = a[4], title = a[5], place = a[6], remind = a[7], remind_at = a[8], color = a[9] }
        return id
    end
    if sql:find('DELETE FROM telefon_events') then local _, i = find(db.events, a[1], a[2]); if i then table.remove(db.events, i) end return 1 end
    if sql:find('remind_at <= %?') then
        local out = {} for _, e in ipairs(db.events) do if e.remind_at and e.remind_at <= a[1] then out[#out + 1] = e end end return out
    end
    if sql:find('SET remind_at = NULL WHERE id IN') then
        for _, id in ipairs(a) do for _, e in ipairs(db.events) do if e.id == id then e.remind_at = nil end end end return #a
    end
    error('ukjent sporring: ' .. sql)
end
local function api() return setmetatable({ await = q }, { __call = function(_, sql, a) return q(sql, a) end }) end
MySQL = { ready = function(fn) readyFn = fn end, query = api(), scalar = api(), single = api(), insert = api(), update = api() }

---------------------------------------------------------------------------------------------------
-- last ressursen
---------------------------------------------------------------------------------------------------
do
    local f = io.open('config.lua'); local src = f:read('a'); f:close()
    assert(load(src:gsub('`[^`]*`', '0'), '@config.lua'))()
end
for _, file in ipairs({ 'server/sha256.lua', 'server/main.lua', 'server/notifications.lua', 'server/contacts.lua', 'server/photos.lua', 'server/notes.lua' }) do
    dofile(file)
end
readyFn()

local function addPlayer(src, number, name)
    names[src] = name
    inventory[src] = { { name = 'phone', slot = 1, metadata = { number = number } } }
    db.phones[number] = { number = number, serial = 'S' .. src, setup_done = 1 }
    callbacks['shift_telefon:open'](src)
end
addPlayer(1, '41111111', 'Anna')
addPlayer(2, '42222222', 'Bjorn')

---------------------------------------------------------------------------------------------------
-- opplastingsadresse fra Fivemanage
---------------------------------------------------------------------------------------------------
eq(callbacks['shift_telefon:photoUploadUrl'](1), false, 'uten nokkel: ingen opplasting')
eq(#http.calls, 0, 'og ingen kall til Fivemanage')
convars.shift_telefon_fivemanage = 'HEMMELIG'
http.body = 'BODY'
jsonStore[#jsonStore + 1] = { data = { presignedUrl = 'https://api.fivemanage.com/api/v3/file/presigned-url/abc' }, status = 'ok' }
http.body = 'json#' .. #jsonStore
eq(callbacks['shift_telefon:photoUploadUrl'](1), 'https://api.fivemanage.com/api/v3/file/presigned-url/abc', 'engangsadresse')
eq(http.calls[1].method, 'GET', 'GET mot Fivemanage')
eq(http.calls[1].headers.Authorization, 'HEMMELIG', 'nokkelen sendes bare til Fivemanage')
check(http.calls[1].url:find('^https://api%.fivemanage%.com/'), 'riktig adresse')
http.status = 500
eq(callbacks['shift_telefon:photoUploadUrl'](2), false, 'feil fra Fivemanage gir false')
http.status = 200
for _ = 1, Config.Photos.UploadsPerMinute - 1 do callbacks['shift_telefon:photoUploadUrl'](1) end
eq(callbacks['shift_telefon:photoUploadUrl'](1), false, 'grense per minutt')

---------------------------------------------------------------------------------------------------
-- bilder
---------------------------------------------------------------------------------------------------
local good = 'https://r2.fivemanage.com/AbC/xyz.jpg'
for _, bad in ipairs({ 'http://r2.fivemanage.com/a.jpg', 'https://fivemanage.com.evil.net/a.jpg', 'https://evilfivemanage.com/a.jpg',
    'javascript:alert(1)', 'https://r2.fivemanage.com/a.jpg")', 'https://imgur.com/a.jpg', ('https://r2.fivemanage.com/' .. ('a'):rep(600)) }) do
    eq(callbacks['shift_telefon:savePhoto'](1, { url = bad }), false, 'avvist: ' .. bad:sub(1, 50))
end
check(Telefon.IsPhotoUrl('https://cdn.fmfile.com/x/y.png'), 'fmfile godtas')
local saved = callbacks['shift_telefon:savePhoto'](1, { url = good, place = 'Karl <b>Johans</b> gate' })
check(saved and saved.id, 'bildet lagret')
eq(saved.src, good, 'lenken')
check(not saved.place:find('<'), 'stedsnavnet er vasket')
callbacks['shift_telefon:savePhoto'](1, { url = 'https://r2.fivemanage.com/AbC/nr2.jpg' })
local mine = callbacks['shift_telefon:getPhotos'](1)
eq(#mine, 2, 'to bilder')
eq(mine[1].src, 'https://r2.fivemanage.com/AbC/nr2.jpg', 'nyeste forst')
eq(#callbacks['shift_telefon:getPhotos'](2), 0, 'andre ser ikke bildene mine')
callbacks['shift_telefon:photoFav'](2, { id = saved.id, fav = true })
eq(db.photos[1].fav, 0, 'andre kan ikke gjore det til favoritt')
callbacks['shift_telefon:photoFav'](1, { id = saved.id, fav = true })
eq(callbacks['shift_telefon:getPhotos'](1)[2].fav, true, 'favoritt')
callbacks['shift_telefon:photoDelete'](2, { id = saved.id })
eq(#db.photos, 2, 'andre kan ikke slette')
callbacks['shift_telefon:photoDelete'](1, { id = saved.id })
eq(#db.photos, 1, 'slettet')
local max = Config.Photos.Max
Config.Photos.Max = 1
eq(callbacks['shift_telefon:savePhoto'](1, { url = good }).error, 'fullt', 'full telefon')
Config.Photos.Max = max

-- last telefon med PIN: ingenting for koden er tastet
check(callbacks['shift_telefon:setPin'](1, '1234'), 'PIN satt')
_G.source = 1
handlers['shift_telefon:locked']()
eq(callbacks['shift_telefon:getPhotos'](1), false, 'last telefon viser ingen bilder')
check(callbacks['shift_telefon:verifyPin'](1, '1234'), 'riktig kode')
check(callbacks['shift_telefon:getPhotos'](1), 'apnet igjen')

---------------------------------------------------------------------------------------------------
-- notater
---------------------------------------------------------------------------------------------------
eq(callbacks['shift_telefon:saveNote'](1, { title = '', body = '' }), false, 'tomt notat lagres ikke')
local noteId = callbacks['shift_telefon:saveNote'](1, {
    title = 'Handle <script>', body = ('x'):rep(5000), folder = 'Hemmelig',
    checklist = { { 'Melk', true }, { 'Brod', 'ja' }, 'tull' },
    images = { good, 'javascript:alert(1)', 'https://imgur.com/a.jpg', '#3a3e44' },
})
check(type(noteId) == 'number', 'notat lagret')
local n = db.notes[1]
check(not n.title:find('<'), 'tittel vasket')
eq(#n.body, 4000, 'teksten kuttes')
eq(n.folder, 'Privat', 'ukjent mappe blir Privat')
local cl, im = json.decode(n.checklist), json.decode(n.images)
eq(#cl, 2, 'sjekklisten vaskes')
eq(cl[2][2], false, 'bare true er ferdig')
eq(#im, 2, 'bare egne bilder og farger')
eq(callbacks['shift_telefon:saveNote'](1, { id = noteId, title = 'Handleliste', folder = 'Handleliste' }), noteId, 'endret')
eq(db.notes[1].title, 'Handleliste', 'ny tittel')
local copy = callbacks['shift_telefon:saveNote'](2, { id = noteId, title = 'Overtatt' })
check(copy ~= noteId, 'andre kan ikke endre notatet mitt')
eq(db.notes[1].title, 'Handleliste', 'mitt notat er uendret')
eq(#callbacks['shift_telefon:getNotes'](1), 1, 'ett notat')
callbacks['shift_telefon:deleteNote'](2, { id = noteId })
eq(#callbacks['shift_telefon:getNotes'](1), 1, 'andre kan ikke slette')
callbacks['shift_telefon:deleteNote'](1, { id = noteId })
eq(#callbacks['shift_telefon:getNotes'](1), 0, 'slettet')

---------------------------------------------------------------------------------------------------
-- kalender og pamminnelser
---------------------------------------------------------------------------------------------------
local soon = os.time() + 600
eq(callbacks['shift_telefon:saveEvent'](1, { title = 'Mote', date = '2026-13-45x', from = '10:00' }), false, 'ugyldig dato')
eq(callbacks['shift_telefon:saveEvent'](1, { title = 'Mote', date = '2026-10-20', from = '25:00' }), false, 'ugyldig tid')
eq(callbacks['shift_telefon:saveEvent'](1, { title = '  ', date = '2026-10-20', from = '10:00' }), false, 'tittel ma til')
local ev = callbacks['shift_telefon:saveEvent'](1, { title = 'Mote pa Ullevaal', date = '2026-10-20', from = '10:00', to = '09:00', place = 'Ullevaal', remind = 15, remindAt = soon, color = 'url(x)' })
check(type(ev) == 'number', 'avtale lagret')
local e = db.events[1]
eq(e.ends, nil, 'slutt for start fjernes')
eq(e.color, 'var(--acc)', 'ukjent farge byttes')
eq(e.remind_at, soon, 'pamminnelsen lagres')
local ev2 = callbacks['shift_telefon:saveEvent'](1, { title = 'Gammel', date = '2026-10-01', from = '10:00', remind = 15, remindAt = os.time() - 100 })
eq(db.events[2].remind_at, nil, 'pamminnelse i fortiden sendes ikke')
local ev3 = callbacks['shift_telefon:saveEvent'](1, { title = 'Rar', date = '2026-10-21', from = '10:00', remind = 7, remindAt = soon })
eq(db.events[3].remind, -1, 'ukjent pamminnelse blir ingen')
eq(db.events[3].remind_at, nil, 'og ingen tid')
eq(callbacks['shift_telefon:saveEvent'](2, { id = ev, title = 'Overtatt', date = '2026-10-20', from = '10:00' }), false, 'andre kan ikke endre avtalen')
eq(callbacks['shift_telefon:saveEvent'](1, { id = ev, title = 'Mote pa Ullevaal', date = '2026-10-20', from = '11:00', place = 'Ullevaal', remind = 15, remindAt = soon }), ev, 'endret')
eq(db.events[1].starts, '11:00', 'ny tid')
eq(#callbacks['shift_telefon:getEvents'](1), 3, 'tre avtaler')
eq(callbacks['shift_telefon:getEvents'](1)[1].remind, 15, 'pamminnelse i minutter')

eq(Telefon.RunReminders(), 0, 'ingen forfalt enda')
db.events[1].remind_at = os.time() - 1
eq(Telefon.RunReminders(), 1, 'en pamminnelse sendt')
local last = db.notifs[#db.notifs]
eq(last.number, '41111111', 'til riktig telefon')
eq(last.app, 'kalender', 'som kalendervarsel')
eq(last.title, 'Mote pa Ullevaal', 'med tittelen')
eq(last.body, '11:00 · Ullevaal', 'tid og sted')
eq(Telefon.RunReminders(), 0, 'sendes bare en gang')
callbacks['shift_telefon:deleteEvent'](1, { id = ev2 })
callbacks['shift_telefon:deleteEvent'](1, { id = ev3 })
eq(#callbacks['shift_telefon:getEvents'](1), 1, 'slettet')


print(('Alle %d sjekker bestod.'):format(checks))
