-- Atferdstester for shift_telefon sin server (fase 1) med database og inventar i minnet.
-- Kjores fra ressursmappen:  lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

-- ---------------------------------------------------------------- miljo
local convars = { shift_telefon_aktiv = 'true' }
function GetConvar(name, default) return convars[name] or default end
function GetCurrentResourceName() return 'shift_telefon' end
function LoadResourceFile() local f = io.open('sql/install.sql'); local s = f:read('a'); f:close(); return s end
function CreateThread() end
function Wait() end
function StopResource() end
function GetPlayerName(src) return src and ('spiller' .. src) or nil end
local sent = {}
function TriggerClientEvent(name, src, data) sent[#sent + 1] = { name = name, src = src, data = data } end
local events, callbacks, exported = {}, {}, {}
function RegisterNetEvent(name, fn) events[name] = fn end
function AddEventHandler(name, fn) events[name] = fn end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
json = { encode = function(v) return v end, decode = function(v) if type(v) == 'table' then return v end error('ikke json') end }
function exports(name, fn) exported[name] = fn end
math.randomseed(42)

-- inventar: [src] = liste med slots
local inventory = {}
local metaWrites = 0
exports = setmetatable({
    ox_inventory = {
        Search = function(_, src, kind, item)
            local out = {}
            for _, slot in ipairs(inventory[src] or {}) do if slot.name == item then out[#out + 1] = slot end end
            return out
        end,
        SetMetadata = function(_, src, slot, meta)
            metaWrites = metaWrites + 1
            for _, s in ipairs(inventory[src]) do if s.slot == slot then s.metadata = meta end end
        end,
    },
    qbx_core = {
        GetPlayer = function(_, src) return { PlayerData = { citizenid = 'CID' .. src, charinfo = { firstname = 'Ola', lastname = 'Nordmann' } } } end,
    },
}, { __call = function(_, name, fn) exported[name] = fn end })

-- database i minnet
local phones, notifs, lastId = {}, {}, 0
local readyFn
local function q(sql, a)
    if sql:find('CREATE TABLE') or sql:find('ALTER TABLE') then return {} end
    if sql:find('NULLIF') then for i = 1, 12 do if a[i] == '' then a[i] = nil end end end  -- som databasen
    if sql:find('SELECT 1 FROM telefon_phones WHERE number') then return phones[a[1]] and 1 or nil end
    if sql:find('SELECT 1 FROM telefon_phones WHERE serial') then for _, p in pairs(phones) do if p.serial == a[1] then return 1 end end return nil end
    if sql:find('FROM phone_phones') then return a[1] == '41111111' and 1 or nil end
    if sql:find('SELECT number, serial, pin_hash') then return phones[a[1]] end
    if sql:find('INSERT INTO telefon_phones') then phones[a[1]] = { number = a[1], serial = a[2], setup_done = 0 }; return 1 end
    if sql:find('last_used') then return 1 end
    if sql:find('SELECT pin_hash, pin_salt') then return phones[a[1]] end
    if sql:find('pin_hash = NULL') then phones[a[1]].pin_hash = nil; phones[a[1]].pin_salt = nil; return 1 end
    if sql:find('SET pin_hash = %?') then phones[a[3]].pin_hash = a[1]; phones[a[3]].pin_salt = a[2]; return 1 end
    if sql:find('setup_done = 1') then phones[a[1]].setup_done = 1; return 1 end
    if sql:find('SELECT settings') then return phones[a[1]].settings end
    if sql:find('SET settings') then phones[a[2]].settings = a[1]; return 1 end
    if sql:find('INSERT INTO telefon_notifications') then lastId = lastId + 1; notifs[#notifs + 1] = { id = lastId, number = a[1], app = a[2], kind = a[3], title = a[4], body = a[5] }; return lastId end
    if sql:find('FROM telefon_notifications') then local out = {} for _, n in ipairs(notifs) do if n.number == a[1] then out[#out + 1] = n end end return out end
    error('ukjent sporring: ' .. sql)
end
local function api() return setmetatable({ await = q }, { __call = function(_, sql, a) return q(sql, a) end }) end
MySQL = { ready = function(fn) readyFn = fn end, query = api(), scalar = api(), single = api(), insert = api(), update = api() }

-- ---------------------------------------------------------------- last ressursen
-- config.lua bruker CfxLua (backtick-hash og vec3); bytt dem ut for vanlig Lua.
function vec3(x, y, z) return { x = x, y = y, z = z } end
do
    local f = io.open('config.lua'); local src = f:read('a'); f:close()
    assert(load(src:gsub('`[^`]*`', '0'), '@config.lua'))()
end
dofile('server/sha256.lua')
dofile('server/main.lua')
dofile('server/notifications.lua')
dofile('server/compat.lua')
readyFn()
check(Telefon.Ready, 'databasen skal vaere klar')

-- ---------------------------------------------------------------- ny telefon far nummer og serienummer
inventory[1] = { { name = 'phone', slot = 3, metadata = {} } }
local data = callbacks['shift_telefon:open'](1)
check(data.number and data.number:match('^[49]%d%d%d%d%d%d%d$'), 'norsk 8-sifret nummer: ' .. tostring(data.number))
check(data.serial:match('^IF[%u%d]+$'), 'serienummer')
eq(inventory[1][1].metadata.number, data.number, 'nummer i metadata')
eq(data.setupDone, false, 'ny telefon er ikke satt opp')
eq(data.settings.myName, 'Ola Nordmann', 'navn fra karakteren')
eq(#data.settings.installed, #Config.DefaultApps, 'standardapper')

-- ---------------------------------------------------------------- lb-phone-nummeret beholdes
inventory[2] = { { name = 'phone', slot = 1, metadata = { lbPhoneNumber = '98765432' } } }
local lb = callbacks['shift_telefon:open'](2)
eq(lb.number, '98765432', 'gammelt lb-nummer beholdes')
eq(inventory[2][1].metadata.lbPhoneNumber, nil, 'lb-feltet ryddes')
local writes = metaWrites
callbacks['shift_telefon:open'](2)
eq(metaWrites, writes, 'metadata skrives ikke pa nytt hver gang')

-- ---------------------------------------------------------------- uten telefon
inventory[3] = {}
eq(callbacks['shift_telefon:open'](3).error, 'ingen_telefon', 'uten telefon')

-- to telefoner: Bruk pa en bestemt slot apner den, uten slot apnes den du brukte sist
inventory[4] = { { name = 'phone', slot = 2, metadata = { number = '91111111' } }, { name = 'phone', slot = 5, metadata = { number = '92222222' } } }
eq(callbacks['shift_telefon:open'](4, 5).number, '92222222', 'slot 5 apnes')
eq(callbacks['shift_telefon:open'](4, 5).slot, 5, 'slot i svaret')
eq(callbacks['shift_telefon:open'](4).number, '92222222', 'uten slot: den du brukte sist')
eq(callbacks['shift_telefon:open'](4, 2).number, '91111111', 'bytter til slot 2')
eq(callbacks['shift_telefon:open'](4, 9).number, '91111111', 'ukjent slot: den du brukte sist')
inventory[4] = {}

-- ---------------------------------------------------------------- PIN under oppsett, last og las opp
check(callbacks['shift_telefon:setPin'](1, '12a4') == false, 'ugyldig PIN avvises')
check(callbacks['shift_telefon:setPin'](1, '2468') == true, 'PIN under oppsett')
check(phones[data.number].pin_hash ~= nil and phones[data.number].pin_hash ~= '2468', 'PIN lagres som hash')
check(callbacks['shift_telefon:finishSetup'](1), 'oppsett ferdig')
events['shift_telefon:locked'](); -- source er nil her, skal ikke krasje
Telefon.Active[1].unlocked = false
check(callbacks['shift_telefon:saveSettings'](1, { theme = 'light' }) == false, 'last telefon kan ikke endre innstillinger')
eq(callbacks['shift_telefon:verifyPin'](1, '0000'), false, 'feil PIN')
eq(callbacks['shift_telefon:verifyPin'](1, '2468'), true, 'riktig PIN')
check(callbacks['shift_telefon:saveSettings'](1, { theme = 'light' }), 'last opp: kan lagre')
eq(phones[data.number].settings.theme, 'light', 'tema lagret')

-- finishSetup laser aldri opp en telefon med kode (det var en vei rundt PIN-en)
Telefon.Active[1].unlocked = false
check(callbacks['shift_telefon:finishSetup'](1), 'finishSetup svarer')
eq(Telefon.Active[1].unlocked, false, 'finishSetup laser ikke opp en telefon med kode')
eq(callbacks['shift_telefon:setPin'](1, false), false, 'last telefon kan ikke skru av koden')

-- for mange forsok sperrer, og sperren dobles
local realTime = os.time
local clock = realTime()
os.time = function() return clock end
for i = 1, Config.PinAttemptsPerMinute - 1 do eq(callbacks['shift_telefon:verifyPin'](1, '1111'), false, 'feil ' .. i) end
eq(callbacks['shift_telefon:verifyPin'](1, '1111'), 'sperret:60', 'sperret ett minutt')
check(tostring(callbacks['shift_telefon:verifyPin'](1, '2468')):find('^sperret:'), 'riktig kode hjelper ikke mens den er sperret')
-- a bytte til en annen telefon og tilbake nullstiller ikke sperren
inventory[1][2] = { name = 'phone', slot = 7, metadata = {} }
callbacks['shift_telefon:open'](1, 7)
callbacks['shift_telefon:open'](1, inventory[1][1].slot)
check(tostring(callbacks['shift_telefon:verifyPin'](1, '2468')):find('^sperret:'), 'bytte telefon nullstiller ikke sperren')
clock = clock + 61
for _ = 1, Config.PinAttemptsPerMinute - 1 do callbacks['shift_telefon:verifyPin'](1, '1111') end
eq(callbacks['shift_telefon:verifyPin'](1, '1111'), 'sperret:120', 'andre sperre er dobbelt sa lang')
clock = clock + 121
eq(callbacks['shift_telefon:verifyPin'](1, '2468'), true, 'riktig kode etter sperren')
os.time = realTime
table.remove(inventory[1], 2)

-- ---------------------------------------------------------------- innstillinger vaskes
Telefon.Active[1].unlocked = true
callbacks['shift_telefon:saveSettings'](1, {
    theme = 'rosa', myName = '<script>' .. string.rep('x', 50), myPhoto = 'javascript:alert(1)',
    customWallpaper = { src = 'https://r2.fivemanage.com/a/b.png', zoom = 9, x = 9999, y = -9999, text = 'neon' },
    installed = { 'crypto', 'crypto', 'hacker' }, volume = { ring = 5, notif = -1, media = 0.4 },
})
local st = phones[data.number].settings
eq(st.theme, 'light', 'ukjent tema ignoreres')
check(#st.myName <= 30 and not st.myName:find('<'), 'navn vasket: ' .. st.myName)
eq(st.myPhoto, nil, 'farlig bilde-lenke avvist')
eq(st.customWallpaper.zoom, 3, 'zoom klemt')
eq(st.customWallpaper.x, 400, 'x klemt')
eq(st.customWallpaper.text, 'auto', 'ukjent tekstfarge blir auto')
eq(#st.installed, 1, 'ukjente og doble apper fjernes')
eq(st.volume.ring, 1, 'volum klemt')
callbacks['shift_telefon:saveSettings'](1, { customWallpaper = { src = 'https://x.com/a.png") ; background: red' } })
eq(phones[data.number].settings.customWallpaper.src, 'https://r2.fivemanage.com/a/b.png', 'lenke med parentes/anforsel avvist')

-- ---------------------------------------------------------------- varsler og lb-kompatible exports
sent = {}
check(exported.SendNotification(1, { title = 'Bank', content = 'Betalt 86 kr Rema 1000', icon = 'https://cfx-nui-shift-faktura/ui/bank.jpg' }), 'varsel til source')
eq(notifs[#notifs].app, 'mobilbank', 'bankvarsel gar til Mobilbank')
eq(notifs[#notifs].kind, 'bank', 'bank-kort')
eq(sent[#sent].name, 'shift_telefon:notify', 'levert til spilleren')
eq(sent[#sent].src, 1, 'riktig spiller')

exported.SendNotification(data.number, { app = 'Messages', title = 'Mia', content = 'Hei' })
eq(notifs[#notifs].app, 'meldinger', 'Messages -> meldinger')
eq(exported.GetEquippedPhoneNumber(2), '98765432', 'GetEquippedPhoneNumber')
check(not exported.SendNotification(99, { title = 'x', content = 'y' }), 'spiller uten telefon far ikke varsel')

-- telefonen gitt bort: varselet lagres, men leveres ikke til feil person
inventory[1] = {}
local before = #sent
exported.SendNotification(data.number, { app = 'Messages', title = 'Mia', content = 'Er du der?' })
eq(#sent, before, 'ikke levert nar telefonen er borte')
eq(notifs[#notifs].body, 'Er du der?', 'men lagret pa nummeret')

-- PIN kan ikke settes av noen som har mistet telefonen
eq(callbacks['shift_telefon:setPin'](1, '1234'), false, 'uten telefon: ingen PIN-endring')

-- ---------------------------------------------------------------- av-bryteren
convars.shift_telefon_aktiv = nil
Telefon = nil
dofile('server/main.lua')
eq(Telefon, nil, 'uten convar starter ingenting')

print(('Alle %d sjekker bestod.'):format(checks))
