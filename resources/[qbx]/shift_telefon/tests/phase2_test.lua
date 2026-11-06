-- Atferdstester for fase 2 (kontakter, meldinger, anrop) med database, inventar og pma-voice i minnet.
-- Kjores fra ressursmappen:  lua tests/phase2_test.lua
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
local localEvents = {}
function TriggerEvent(name, data) localEvents[#localEvents + 1] = { name = name, data = data } end
function LoadResourceFile() local f = io.open('sql/install.sql'); local s = f:read('a'); f:close(); return s end
function CreateThread() end
function Wait() end
function StopResource() end
local timeouts = {}
function SetTimeout(ms, fn) timeouts[#timeouts + 1] = fn end
local function runTimeouts() local list = timeouts; timeouts = {}; for _, fn in ipairs(list) do fn() end end

local vmt = {}
vmt.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, vmt) end
vmt.__len = function(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
local function vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, vmt) end
function vec3(x, y, z) return vec(x, y, z) end

local players = {}       -- [src] = { pos, name, job, onduty, state }
function GetPlayerName(src) return players[src] and 'spiller' .. src or nil end
function GetPlayers() local out = {} for src in pairs(players) do out[#out + 1] = tostring(src) end return out end
function GetPlayerPed(src) return players[src] and src or 0 end
function GetEntityCoords(ped) return players[ped].pos end
function Player(src) return { state = players[src] and players[src].state or {} } end

local events = {}
function TriggerClientEvent(name, src, a, b) events[#events + 1] = { name = name, src = src, a = a, b = b } end
local function eventsFor(src, name)
    local out = {}
    for _, e in ipairs(events) do if e.src == src and e.name == name then out[#out + 1] = e end end
    return out
end
local handlers, callbacks, exported = {}, {}, {}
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

local inventory = {}     -- [src] = { slots }
local voiceCalls = {}    -- [src] = kanal
local JOBS = { mechanic = { label = 'Oslo Bilpleie' }, unemployed = { label = 'Arbeidsledig' } }
exports = setmetatable({
    ox_inventory = {
        Search = function(_, src, _, item)
            local out = {}
            for _, slot in ipairs(inventory[src] or {}) do if slot.name == item then out[#out + 1] = slot end end
            return out
        end,
        SetMetadata = function(_, src, slot, meta) for _, s in ipairs(inventory[src]) do if s.slot == slot then s.metadata = meta end end end,
    },
    qbx_core = {
        GetPlayer = function(_, src) local p = players[src]; return p and { PlayerData = { citizenid = 'CID' .. src, charinfo = { firstname = p.name, lastname = 'Test' } } } end,
        GetJobs = function() return JOBS end,
        GetJob = function(_, name) return JOBS[name] end,
        GetDutyCountJob = function(_, job)
            local out = {}
            for src, p in pairs(players) do if p.job == job and p.onduty then out[#out + 1] = src end end
            return #out, out
        end,
    },
    ['pma-voice'] = { setPlayerCall = function(_, src, ch) voiceCalls[src] = ch ~= 0 and ch or nil end },
}, { __call = function(_, name, fn) exported[name] = fn end })

---------------------------------------------------------------------------------------------------
-- database i minnet (bare sporringene ressursen faktisk bruker)
---------------------------------------------------------------------------------------------------
local db = { phones = {}, notifs = {}, contacts = {}, blocked = {}, calls = {}, voicemail = {}, threads = {}, members = {}, messages = {} }
local ids = { notif = 0, contact = 0, call = 0, thread = 0, msg = 0 }
local clock = 0
local function tick() clock = clock + 1; return clock end
local function memberRow(tid, number) for _, m in ipairs(db.members) do if m.thread_id == tid and m.number == number then return m end end end
local readyFn

local function q(sql, a)
    a = a or {}
    if sql:find('CREATE TABLE') or sql:find('ALTER TABLE') then return {} end
    if sql:find('NULLIF') then for i = 1, 12 do if a[i] == '' then a[i] = nil end end end  -- som databasen
    -- telefoner
    if sql:find('SELECT 1 FROM telefon_phones WHERE number') then return db.phones[a[1]] and 1 or nil end
    if sql:find('SELECT 1 FROM telefon_phones WHERE serial') then return nil end
    if sql:find('FROM phone_phones') then return nil end
    if sql:find('SELECT number, serial, pin_hash') then return db.phones[a[1]] end
    if sql:find('INSERT INTO telefon_phones') then db.phones[a[1]] = { number = a[1], serial = a[2], setup_done = 1 }; return 1 end
    if sql:find('last_used') then return 1 end
    if sql:find('SELECT settings FROM telefon_phones') then return db.phones[a[1]] and db.phones[a[1]].settings end
    -- varsler
    if sql:find('INSERT INTO telefon_notifications') then ids.notif = ids.notif + 1; db.notifs[#db.notifs + 1] = { id = ids.notif, number = a[1], app = a[2], title = a[4], body = a[5] }; return ids.notif end
    if sql:find('FROM telefon_notifications') then return {} end
    -- kontakter
    if sql:find('SELECT name FROM telefon_contacts WHERE owner') then for _, c in ipairs(db.contacts) do if c.owner == a[1] and c.number == a[2] then return c.name end end return nil end
    if sql:find('SELECT 1 FROM telefon_contacts WHERE owner') then for _, c in ipairs(db.contacts) do if c.owner == a[1] and c.number == a[2] then return 1 end end return nil end
    if sql:find('SELECT id, name, number, photo, fav FROM telefon_contacts') then local out = {} for _, c in ipairs(db.contacts) do if c.owner == a[1] then out[#out + 1] = { id = c.id, name = c.name, number = c.number, photo = c.photo, fav = c.fav } end end return out end
    if sql:find('SELECT COUNT%(%*%) FROM telefon_contacts') then local n = 0 for _, c in ipairs(db.contacts) do if c.owner == a[1] then n = n + 1 end end return n end
    if sql:find('INSERT INTO telefon_contacts') then ids.contact = ids.contact + 1; db.contacts[#db.contacts + 1] = { id = ids.contact, owner = a[1], name = a[2], number = a[3], photo = a[4], fav = 0 }; return ids.contact end
    if sql:find('UPDATE telefon_contacts SET name') then for _, c in ipairs(db.contacts) do if c.id == a[4] and c.owner == a[5] then c.name, c.number, c.photo = a[1], a[2], a[3]; return 1 end end return 0 end
    if sql:find('UPDATE telefon_contacts SET fav') then for _, c in ipairs(db.contacts) do if c.id == a[2] and c.owner == a[3] then c.fav = a[1] end end return 1 end
    if sql:find('DELETE FROM telefon_contacts') then for i = #db.contacts, 1, -1 do local c = db.contacts[i]; if c.id == a[1] and c.owner == a[2] then table.remove(db.contacts, i) end end return 1 end
    -- blokkert
    if sql:find('SELECT 1 FROM telefon_blocked') then return db.blocked[a[1] .. '>' .. a[2]] and 1 or nil end
    if sql:find('SELECT number FROM telefon_blocked') then local out = {} for k in pairs(db.blocked) do local o, n = k:match('(.+)>(.+)'); if o == a[1] then out[#out + 1] = { number = n } end end return out end
    if sql:find('INSERT IGNORE INTO telefon_blocked') then db.blocked[a[1] .. '>' .. a[2]] = true; return 1 end
    if sql:find('DELETE FROM telefon_blocked') then db.blocked[a[1] .. '>' .. a[2]] = nil; return 1 end
    -- anropslogg
    if sql:find('INSERT INTO telefon_calls') then ids.call = ids.call + 1; db.calls[#db.calls + 1] = { id = ids.call, owner = a[1], other = a[2], kind = a[3], duration = a[4] or 0, hidden = a[5] or a[4] or 0, is_group = a[6] or 0 }; return ids.call end
    if sql:find('FROM telefon_calls WHERE owner') then local out = {} for i = #db.calls, 1, -1 do local c = db.calls[i]; if c.owner == a[1] then out[#out + 1] = { id = c.id, other = c.other, kind = c.kind, duration = c.duration, hidden = c.hidden == true and 1 or (tonumber(c.hidden) or 0), is_group = c.is_group, ts = 0 } end end return out end
    if sql:find('INSERT INTO telefon_voicemail') then db.voicemail[#db.voicemail + 1] = { owner = a[1], from_number = a[2], duration = a[3], audio = a[4], hidden = a[6] }; return #db.voicemail end
    if sql:find('telefon_voicemail') then return {} end
    -- samtaler
    if sql:find('SELECT t.id FROM telefon_threads t') then
        for _, t in ipairs(db.threads) do
            if not t.is_group and not t.company and memberRow(t.id, a[1]) and memberRow(t.id, a[2]) then return t.id end
        end
        return nil
    end
    if sql:find('INSERT INTO telefon_threads') then ids.thread = ids.thread + 1; db.threads[#db.threads + 1] = { id = ids.thread, title = a[1], is_group = a[2] == 1, company = a[3], updated = tick() }; return ids.thread end
    if sql:find('INSERT IGNORE INTO telefon_thread_members') then if not memberRow(a[1], a[2]) then db.members[#db.members + 1] = { thread_id = a[1], number = a[2], last_read = 0 } end return 1 end
    if sql:find('SELECT number FROM telefon_thread_members WHERE thread_id = %?') then local out = {} for _, m in ipairs(db.members) do if m.thread_id == a[1] then out[#out + 1] = { number = m.number } end end return out end
    if sql:find('SELECT 1 FROM telefon_thread_members') then return memberRow(a[1], a[2]) and 1 or nil end
    if sql:find('INSERT INTO telefon_messages') then ids.msg = ids.msg + 1; db.messages[#db.messages + 1] = { id = ids.msg, thread_id = a[1], sender = a[2], kind = a[3], body = a[4], extra = a[5] }; return ids.msg end
    if sql:find('SET updated_at') then for _, t in ipairs(db.threads) do if t.id == a[1] then t.updated = tick() end end return 1 end
    if sql:find('UPDATE telefon_thread_members SET last_read = %?') then local m = memberRow(a[2], a[3]); if m then m.last_read = a[1] end return 1 end
    if sql:find('SET last_read = %(SELECT') then local max = 0 for _, msg in ipairs(db.messages) do if msg.thread_id == a[1] and msg.id > max then max = msg.id end end local m = memberRow(a[2], a[3]); if m then m.last_read = max end return 1 end
    if sql:find('SELECT title FROM telefon_threads') then for _, t in ipairs(db.threads) do if t.id == a[1] then return t.title end end end
    if sql:find('SET is_group = 1') then for _, t in ipairs(db.threads) do if t.id == a[1] then t.is_group = true end end return 1 end
    if sql:find('SELECT id FROM telefon_threads WHERE company') then for _, t in ipairs(db.threads) do if t.company == a[1] then return t.id end end return nil end
    if sql:find('FROM telefon_thread_members m JOIN telefon_threads t') then
        local out = {}
        for _, t in ipairs(db.threads) do local m = memberRow(t.id, a[1]); if m then out[#out + 1] = { id = t.id, title = t.title, is_group = t.is_group and 1 or 0, company = t.company, ts = t.updated, last_read = m.last_read, _u = t.updated } end end
        table.sort(out, function(x, y) return x._u > y._u end)
        return out
    end
    if sql:find('SELECT MAX%(id%) FROM telefon_messages WHERE thread_id IN') then
        local last = {}
        for _, msg in ipairs(db.messages) do for _, tid in ipairs(a) do if msg.thread_id == tid and (not last[tid] or msg.id > last[tid].id) then last[tid] = msg end end end
        local out = {} for _, m in pairs(last) do out[#out + 1] = { id = m.id, thread_id = m.thread_id, sender = m.sender, kind = m.kind, body = m.body, extra = m.extra, ts = 0 } end return out
    end
    if sql:find('SELECT msg.thread_id, COUNT') then
        local counts = {}
        for _, msg in ipairs(db.messages) do local m = memberRow(msg.thread_id, a[1]); if m and msg.id > m.last_read and msg.sender ~= a[2] then counts[msg.thread_id] = (counts[msg.thread_id] or 0) + 1 end end
        local out = {} for tid, c in pairs(counts) do out[#out + 1] = { thread_id = tid, c = c } end return out
    end
    if sql:find('SELECT thread_id, number FROM telefon_thread_members WHERE thread_id IN') then
        local out = {} for _, m in ipairs(db.members) do for _, tid in ipairs(a) do if m.thread_id == tid then out[#out + 1] = { thread_id = tid, number = m.number } end end end return out
    end
    if sql:find('FROM telefon_messages\n%s*WHERE thread_id = %? ORDER BY id DESC') then
        local out = {} for _, m in ipairs(db.messages) do if m.thread_id == a[1] then out[#out + 1] = { id = m.id, sender = m.sender, kind = m.kind, body = m.body, extra = m.extra, ts = 0 } end end return out
    end
    if sql:find('SELECT MIN%(last_read%)') then local min for _, m in ipairs(db.members) do if m.thread_id == a[1] and m.number ~= a[2] then min = math.min(min or m.last_read, m.last_read) end end return min end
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
for _, file in ipairs({ 'server/sha256.lua', 'server/main.lua', 'server/notifications.lua', 'server/contacts.lua', 'server/messages.lua', 'server/calls.lua', 'server/photos.lua', 'server/compat.lua' }) do
    dofile(file)
end
readyFn()
Config.CallsPerMinute = 1000   -- testene ringer mye; grensen testes for seg

-- fire spillere med hver sin telefon. 3 og 4 er mekanikere pa vakt.
local function addPlayer(src, number, name, pos, job)
    players[src] = { pos = pos, name = name, job = job, onduty = job ~= nil, state = { telefonNaa = true } }
    inventory[src] = { { name = 'phone', slot = 1, metadata = { number = number } } }
    db.phones[number] = { number = number, serial = 'S' .. src, setup_done = 1 }
    callbacks['shift_telefon:open'](src)
end
addPlayer(1, '41111111', 'Anna', vec(0, 0, 0))
addPlayer(2, '42222222', 'Bjorn', vec(2, 0, 0))
addPlayer(3, '43333333', 'Cato', vec(100, 0, 0), 'mechanic')
addPlayer(4, '44444444', 'Dina', vec(200, 0, 0), 'mechanic')

---------------------------------------------------------------------------------------------------
-- kontakter
---------------------------------------------------------------------------------------------------
local id = callbacks['shift_telefon:saveContact'](1, { name = 'Bjørn <b>', number = '422 22 222' })
check(type(id) == 'number', 'kontakt lagret')
eq(db.contacts[1].number, '42222222', 'nummer lagres som sifre')
check(not db.contacts[1].name:find('<'), 'navn vasket')
eq(callbacks['shift_telefon:saveContact'](1, { name = 'X', number = '12' }), false, 'for kort nummer avvises')
local list = callbacks['shift_telefon:getContacts'](1)
eq(#list.contacts, 1, 'en kontakt')
eq(#list.businesses, 1, 'arbeidsledig vises ikke som bedrift')
eq(list.businesses[1].open, true, 'mekaniker er apen nar noen er pa vakt')
callbacks['shift_telefon:favContact'](1, id, true)
eq(db.contacts[1].fav, 1, 'favoritt')
callbacks['shift_telefon:deleteContact'](2, id)
eq(#db.contacts, 1, 'andre kan ikke slette kontakten min')
callbacks['shift_telefon:saveContact'](2, { name = 'Anna', number = '41111111' })

---------------------------------------------------------------------------------------------------
-- naerhet og del kontakt
---------------------------------------------------------------------------------------------------
local near = callbacks['shift_telefon:nearby'](1)
eq(#near, 1, 'bare Bjorn er i naerheten')
eq(near[1].id, 2, 'riktig person')
eq(callbacks['shift_telefon:shareContact'](1, 3), false, 'kan ikke dele med noen langt unna')
check(callbacks['shift_telefon:shareContact'](1, 2), 'deler med Bjorn')

---------------------------------------------------------------------------------------------------
-- meldinger
---------------------------------------------------------------------------------------------------
events = {}
local sent = callbacks['shift_telefon:sendMessage'](1, { to = { '42222222' }, kind = 'text', text = 'Hei Bjørn' })
check(sent and sent.threadId, 'ny samtale opprettet')
eq(#eventsFor(2, 'shift_telefon:message'), 1, 'Bjorn far meldingen')
eq(eventsFor(2, 'shift_telefon:message')[1].a.message.fromName, 'Anna', 'Bjorn ser navnet han har lagret')
eq(db.notifs[#db.notifs].number, '42222222', 'og et varsel')
local again = callbacks['shift_telefon:sendMessage'](1, { to = { '42222222' }, kind = 'text', text = 'Er du der?' })
eq(again.threadId, sent.threadId, 'samme samtale brukes igjen')

local threadsB = callbacks['shift_telefon:getThreads'](2)
eq(#threadsB, 1, 'Bjorn har en samtale')
eq(threadsB[1].unread, 2, 'to uleste')
eq(threadsB[1].title, 'Anna', 'tittel er kontaktnavnet')
local full = callbacks['shift_telefon:getThread'](2, sent.threadId)
eq(#full.messages, 2, 'begge meldingene')
eq(callbacks['shift_telefon:getThreads'](2)[1].unread, 0, 'lest etter apning')
eq(callbacks['shift_telefon:getThread'](3, sent.threadId), false, 'andre kan ikke lese samtalen')
eq(callbacks['shift_telefon:sendMessage'](3, { threadId = sent.threadId, kind = 'text', text = 'inn' }), false, 'andre kan ikke skrive i samtalen')

-- posisjon: hentes pa serveren
local loc = callbacks['shift_telefon:sendMessage'](2, { threadId = sent.threadId, kind = 'location', street = 'Karl Johans gate', x = 999, y = 999 })
eq(loc.message.location.x, 2, 'posisjon fra serveren, ikke klienten')
eq(callbacks['shift_telefon:sendMessage'](2, { threadId = sent.threadId, kind = 'photo', photo = 'javascript:alert(1)' }), false, 'farlig bilde avvises')
eq(callbacks['shift_telefon:sendMessage'](2, { threadId = sent.threadId, kind = 'photo', photo = 'https://min-server.no/ip.png' }), false, 'bilde fra fremmed server avvises (IP-lekkasje)')
check(callbacks['shift_telefon:sendMessage'](2, { threadId = sent.threadId, kind = 'photo', photo = 'https://r2.fivemanage.com/a/b.jpg' }), 'Fivemanage-bilde godtas')
local card = callbacks['shift_telefon:sendMessage'](2, { threadId = sent.threadId, kind = 'contact', contact = { name = 'Mia <i>', number = '912 34 567' } })
eq(card.message.contact.number, '91234567', 'kontaktkort sendes med rent nummer')

-- blokkert: Bjorn blokkerer Anna, meldingen lagres men leveres ikke
callbacks['shift_telefon:block'](2, '41111111', true)
events = {}
callbacks['shift_telefon:sendMessage'](1, { threadId = sent.threadId, kind = 'text', text = 'Hallo?' })
eq(#eventsFor(2, 'shift_telefon:message'), 0, 'blokkert: ikke levert')
eq(#callbacks['shift_telefon:getThreads'](2), 0, 'samtalen med den blokkerte vises ikke i innboksen')
-- en gruppe med den som har blokkert deg er ingen vei rundt blokkeringen
events = {}
local sneaky = callbacks['shift_telefon:sendMessage'](1, { to = { '42222222', '44444444' }, kind = 'text', text = 'Hei likevel' })
eq(#eventsFor(2, 'shift_telefon:message'), 0, 'blokkert: ikke levert i gruppe heller')
eq(#eventsFor(4, 'shift_telefon:message'), 1, 'de andre i gruppen far den')
eq(#callbacks['shift_telefon:getThread'](2, sneaky.threadId).messages, 0, 'og den vises ikke i gruppen hos den som blokkerte')
callbacks['shift_telefon:block'](2, '41111111', false)

-- gruppe
events = {}
local g = callbacks['shift_telefon:sendMessage'](1, { to = { '42222222', '43333333' }, kind = 'text', text = 'Gjengen' })
check(g.threadId ~= sent.threadId, 'ny gruppesamtale')
eq(#eventsFor(2, 'shift_telefon:message') + #eventsFor(3, 'shift_telefon:message'), 2, 'begge i gruppen far den')
eq(callbacks['shift_telefon:addToThread'](1, g.threadId, { '44444444' }).threadId, g.threadId, 'gruppe: samme samtale')
-- 1:1: en ny gruppe, sa den nye ikke far se den private historikken
local split = callbacks['shift_telefon:addToThread'](1, sent.threadId, { '43333333' })
check(split.new and split.threadId ~= sent.threadId, '1:1 + ny person = ny gruppe')
eq(callbacks['shift_telefon:getThread'](3, sent.threadId), false, 'den nye ser ikke 1:1-historikken')
events = {}
callbacks['shift_telefon:sendMessage'](3, { threadId = g.threadId, kind = 'text', text = 'Velkommen Dina' })
eq(#eventsFor(4, 'shift_telefon:message'), 1, 'nytt medlem far meldinger')

-- lb-kompatibel SendMessage fra et NPC-nummer
local res = exported.SendMessage('47912345', '42222222', 'Pengene er klare')
check(res and res.channelId and res.messageId, 'SendMessage gir channelId og messageId')
local res2 = exported.SendMessage('47912345', '42222222', 'Kom na')
eq(res2.channelId, res.channelId, 'samme NPC-samtale')

-- grense per minutt
local blockedAt
for i = 1, Config.MessagesPerMinute + 2 do
    if not callbacks['shift_telefon:sendMessage'](4, { threadId = g.threadId, kind = 'text', text = 'spam ' .. i }) then blockedAt = i break end
end
check(blockedAt and blockedAt <= Config.MessagesPerMinute + 1, 'spam stoppes')

---------------------------------------------------------------------------------------------------
-- anrop
---------------------------------------------------------------------------------------------------
events = {}
local call = callbacks['shift_telefon:startCall'](1, { '42222222' })
check(call.callId, 'det ringer')
eq(#eventsFor(2, 'shift_telefon:incoming'), 1, 'Bjorn far innkommende anrop')
eq(eventsFor(2, 'shift_telefon:incoming')[1].a.name, 'Anna', 'med navnet han har lagret')
eq(callbacks['shift_telefon:startCall'](1, { '43333333' }).error, 'opptatt', 'kan ikke ringe to samtidig')
check(callbacks['shift_telefon:answer'](2, call.callId), 'Bjorn svarer')
eq(voiceCalls[1], Config.CallChannelOffset + call.callId, 'Anna i pma-kanalen')
eq(voiceCalls[2], Config.CallChannelOffset + call.callId, 'Bjorn i pma-kanalen')
eq(#eventsFor(1, 'shift_telefon:callUpdate'), 1, 'Anna far beskjed om at samtalen er i gang')
-- demp: de andre far beskjed
callbacks['shift_telefon:callControl'](1, call.callId, 'mute', true)
eq(eventsFor(2, 'shift_telefon:muteMember')[1].a, 1, 'Bjorn demper Anna lokalt')
callbacks['shift_telefon:endCall'](2, call.callId)
eq(voiceCalls[1], nil, 'Anna ute av kanalen')
eq(voiceCalls[2], nil, 'Bjorn ute av kanalen')
eq(#eventsFor(1, 'shift_telefon:callEnded'), 1, 'Anna far beskjed')
local logA = callbacks['shift_telefon:getCalls'](1)
eq(logA[1].kind, 'ut', 'utgaende i Annas logg')

-- avvist
events = {}
local c2 = callbacks['shift_telefon:startCall'](1, { '42222222' })
callbacks['shift_telefon:endCall'](2, c2.callId)
eq(eventsFor(1, 'shift_telefon:callEnded')[1].a.reason, 'avvist', 'avvist gir opptatt hos Anna')

-- ingen svar: tiden gar ut
events = {}
local c3 = callbacks['shift_telefon:startCall'](1, { '42222222' })
check(c3.callId, 'ringer igjen')
runTimeouts()
eq(eventsFor(1, 'shift_telefon:callEnded')[1].a.reason, 'ingen_svar', 'ingen svar etter tiden')
eq(db.notifs[#db.notifs].title, 'Tapt anrop', 'tapt anrop-varsel til Bjorn')

-- utilgjengelig: telefonen i vann / uten dekning
players[2].state.telefonNaa = false
local c4 = callbacks['shift_telefon:startCall'](1, { '42222222' })
eq(c4.error, 'ikke_naas', 'utilgjengelig: kan ikke nas')
eq(c4.ring, 0, 'ringer ikke forst')
eq(c4.beep, 4, 'opptattsignal i 4 sekunder')
players[2].state.telefonNaa = true

-- blokkert: det ringer ikke
callbacks['shift_telefon:block'](2, '41111111', true)
eq(callbacks['shift_telefon:startCall'](1, { '42222222' }).error, 'ikke_naas', 'blokkert nummer ringer ikke')
callbacks['shift_telefon:block'](2, '41111111', false)

-- bedriftsanrop: det ringer hos alle pa vakt, forste som svarer tar det
events = {}
local biz = callbacks['shift_telefon:startCall'](1, { 'job:mechanic' })
check(biz.callId, 'bedriftsanrop')
eq(#eventsFor(3, 'shift_telefon:incoming') + #eventsFor(4, 'shift_telefon:incoming'), 2, 'begge mekanikerne far anropet')
check(eventsFor(3, 'shift_telefon:incoming')[1].a.name:find('Oslo Bilpleie'), 'bedriftsnavnet vises')
callbacks['shift_telefon:answer'](4, biz.callId)
eq(eventsFor(3, 'shift_telefon:callEnded')[1].a.reason, 'besvart', 'den andre slutter a ringe')
eq(callbacks['shift_telefon:answer'](3, biz.callId), false, 'kan ikke svare etterpa')
callbacks['shift_telefon:endCall'](1, biz.callId)

-- bare deg pa jobb i bedriften: det ringer litt, sa kan ikke nas
players[3].onduty, players[4].onduty = false, false
local mineJob, mineDuty = players[1].job, players[1].onduty
players[1].job, players[1].onduty = 'mechanic', true
eq(callbacks['shift_telefon:startCall'](1, { 'job:mechanic' }).error, 'ikke_naas', 'bare meg pa vakt: kan ikke nas')
check(not next(eventsFor(1, 'shift_telefon:incoming')), 'ringer ikke meg selv')
players[1].job, players[1].onduty = mineJob, mineDuty

-- stengt bedrift
eq(callbacks['shift_telefon:startCall'](1, { 'job:mechanic' }).error, 'ikke_naas', 'ingen pa vakt: kan ikke nas')

-- skjult nummer: skjult ogsa i loggen til den som ble ringt
local hid = callbacks['shift_telefon:startCall'](1, { '42222222' }, true)
check(hid.callId, 'skjult anrop ringer')
callbacks['shift_telefon:endCall'](2, hid.callId)
local logB = callbacks['shift_telefon:getCalls'](2)
eq(logB[1].name, 'Skjult nummer', 'skjult nummer vises ikke i loggen til mottakeren')
eq(#logB[1].numbers, 0, 'og kan ikke ringes tilbake')

-- blokkert er blokkert, ogsa med skjult nummer
callbacks['shift_telefon:block'](2, '41111111', true)
events = {}
eq(callbacks['shift_telefon:startCall'](1, { '42222222' }, true).error, 'ikke_naas', 'blokkert med skjult nummer kommer ikke gjennom')
check(not next(eventsFor(2, 'shift_telefon:incoming')), 'det ringer ikke hos den som blokkerte')
callbacks['shift_telefon:block'](2, '41111111', false)

-- talepost: avvist anrop -> den som ringte kan legge igjen en beskjed (en gang)
events = {}
local vmCall = callbacks['shift_telefon:startCall'](1, { '42222222' })
callbacks['shift_telefon:endCall'](2, vmCall.callId)
local ended = eventsFor(1, 'shift_telefon:callEnded')[1].a
eq(ended.voicemail and ended.voicemail.number, '42222222', 'tilbud om talepost etter avvist anrop')
eq(callbacks['shift_telefon:saveVoicemail'](1, { url = 'https://min-server.no/a.webm', duration = 5 }), false, 'lydfil fra fremmed server avvises')
check(callbacks['shift_telefon:saveVoicemail'](1, { url = 'https://r2.fivemanage.com/a/b.webm', duration = 999, levels = { 0.2, 5 } }), 'beskjed lagret')
eq(db.voicemail[#db.voicemail].owner, '42222222', 'hos mottakeren')
eq(db.voicemail[#db.voicemail].duration, 60, 'hoyst 60 sekunder')
eq(callbacks['shift_telefon:saveVoicemail'](1, { url = 'https://r2.fivemanage.com/a/c.webm', duration = 5 }), false, 'bare en beskjed per anrop')
eq(callbacks['shift_telefon:saveVoicemail'](2, { url = 'https://r2.fivemanage.com/a/d.webm', duration = 5 }), false, 'uten ubesvart anrop: ingen talepost')

-- nodnummer: virker uten PIN, nummeret vises alltid, og ingen pa vakt gir varsel i dispatch
Config.EmergencyNumbers['112'] = { job = 'mechanic', label = 'Nødsamtale 112', dispatch = { 'leo' } }
players[3].onduty, players[4].onduty = true, true
Telefon.Active[1].unlocked = false
events = {}
eq(callbacks['shift_telefon:startCall'](1, { '41234567' }).error, 'feil', 'last telefon kan ikke ringe vanlige nummer')
local em = callbacks['shift_telefon:startCall'](1, { '112' }, true)
check(em.callId, 'nodsamtale fra last telefon')
local emName = eventsFor(3, 'shift_telefon:incoming')[1].a.name
check(emName:find('Nødsamtale 112') and emName:find('Skjult nummer'), 'skjult nummer gjelder ogsa 112: ' .. emName)
events = {}
callbacks['shift_telefon:endCall'](3, em.callId)
callbacks['shift_telefon:endCall'](4, em.callId)
eq(eventsFor(1, 'shift_telefon:callEnded')[1].a.reason, 'nod_varslet', 'alle avviste: den som ringte far vite at etaten er varslet')
eq(localEvents[#localEvents].name, 'ps-dispatch:server:notify', 'varsel i dispatch')
eq(localEvents[#localEvents].data.code, '112', 'med nodnummeret')
players[3].onduty, players[4].onduty = false, false
local before = #localEvents
eq(callbacks['shift_telefon:startCall'](1, { '112' }).error, 'nod_varslet', 'ingen pa vakt: etaten varslet')
eq(#localEvents, before + 1, 'varsel sendt selv om ingen er pa vakt')
Telefon.Active[1].unlocked = true
eq(callbacks['shift_telefon:getCalls'](1)[1].name, 'Nødsamtale 112', 'anropsloggen viser nodsamtale')
players[3].onduty, players[4].onduty = true, true

-- grense pa antall anrop per minutt
Config.CallsPerMinute = 2
local r1 = callbacks['shift_telefon:startCall'](4, { '49999999' })
local r2 = callbacks['shift_telefon:startCall'](4, { '49999999' })
eq(callbacks['shift_telefon:startCall'](4, { '49999999' }).error, 'for_mange', 'for mange anrop pa kort tid')
check(r1.error == 'ikke_naas' and r2.error == 'ikke_naas', 'de forste gikk gjennom til ikke_naas')
Config.CallsPerMinute = 1000

-- spiller logger ut midt i samtalen
local c5 = callbacks['shift_telefon:startCall'](1, { '42222222' })
callbacks['shift_telefon:answer'](2, c5.callId)
events = {}
_G.source = 2
handlers['playerDropped']()
eq(#eventsFor(1, 'shift_telefon:callEnded'), 1, 'Anna far beskjed nar Bjorn forsvinner')

print(('Alle %d sjekker bestod.'):format(checks))
