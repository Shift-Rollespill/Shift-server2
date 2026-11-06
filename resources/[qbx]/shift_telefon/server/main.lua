-- shift_telefon - server, fase 1: telefoner, nummer, PIN og innstillinger.
--
-- Av-bryter: ressursen ligger i [qbx] og startes med resten av mappen. Til lb-phone er erstattet
-- (fase 6) skal den bare kjore pa instanser som har "setr shift_telefon_aktiv true" i instans.cfg.
if GetConvar('shift_telefon_aktiv', 'false') ~= 'true' then
    print('^3[shift_telefon]^7 Av. Sett "setr shift_telefon_aktiv true" i instans.cfg for a sla pa telefonen.')
    CreateThread(function()
        Wait(0)
        StopResource(GetCurrentResourceName())
    end)
    return
end

Telefon = {
    Ready = false,
    -- [source] = { number, serial, slot, unlocked, setupDone, pinEnabled }
    Active = {},
    -- [number] = source - hvem som sist hadde en telefon med dette nummeret pa seg
    Carriers = {},
}

local PIN_PATTERN = '^%d%d%d%d$'

-- Feil PIN per telefonnummer (ikke per spiller), sa grensen ikke nullstilles av at man bytter telefon
-- eller logger av og pa. Etter hver Config.PinAttemptsPerMinute feil sperres telefonen, og sperren
-- dobles hver gang (1, 2, 4 ... minutter, hoyst en time) til riktig kode tastes.
local PinFails = {}   -- [number] = { streak = antall feil pa rad, untilTs = sperret til }

---------------------------------------------------------------------------------------------------
-- Database
---------------------------------------------------------------------------------------------------

-- Kjores statement for statement: oxmysql har multipleStatements av, sa en samlet blob ville bare
-- kjort den forste CREATE TABLE-en.
MySQL.ready(function()
    local sql = LoadResourceFile(GetCurrentResourceName(), 'sql/install.sql')
    if not sql then
        print('^1[shift_telefon]^7 Fant ikke sql/install.sql - databasen ble ikke satt opp.')
        return
    end
    for statement in sql:gmatch('[^;]+') do
        statement = statement:gsub('^%s*(.-)%s*$', '%1')
        if statement ~= '' and statement:find('%a') then
            MySQL.query.await(statement)
        end
    end
    Telefon.Ready = true
    print('^2[shift_telefon]^7 Database klar.')
end)

---------------------------------------------------------------------------------------------------
-- Nummer og serienummer
---------------------------------------------------------------------------------------------------

local function numberTaken(number)
    if MySQL.scalar.await('SELECT 1 FROM telefon_phones WHERE number = ?', { number }) then
        return true
    end
    -- lb-phone sine nummer er fortsatt i bruk til overgangen er ferdig. Tabellen finnes kanskje ikke.
    local ok, lb = pcall(MySQL.scalar.await, 'SELECT 1 FROM phone_phones WHERE phone_number = ?', { number })
    return ok and lb ~= nil
end

local function newNumber()
    for _ = 1, 50 do
        local prefix = Config.NumberPrefixes[math.random(#Config.NumberPrefixes)]
        local number = prefix .. ('%07d'):format(math.random(0, 9999999))
        if not numberTaken(number) then
            return number
        end
    end
    error('fant ikke et ledig telefonnummer etter 50 forsok')
end

local SERIAL_CHARS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
local function newSerial()
    for _ = 1, 20 do
        local out = { 'IF' }
        for i = 2, 11 do
            local n = math.random(#SERIAL_CHARS)
            out[i] = SERIAL_CHARS:sub(n, n)
        end
        local serial = table.concat(out)
        if not MySQL.scalar.await('SELECT 1 FROM telefon_phones WHERE serial = ?', { serial }) then
            return serial
        end
    end
    error('fant ikke et ledig serienummer')
end

---------------------------------------------------------------------------------------------------
-- Telefonen i inventaret
---------------------------------------------------------------------------------------------------

--- Alle telefoner spilleren har pa seg, som en liste med slots.
function Telefon.PhonesOf(src)
    return exports.ox_inventory:Search(src, 'slots', Config.Item) or {}
end

--- Nummeret til en telefon-gjenstand (gammel lb-phone-telefon beholder nummeret sitt).
local function itemNumber(item)
    local meta = item and item.metadata
    return meta and (meta.number or meta.lbPhoneNumber)
end

--- Sorger for at telefonen i en slot har nummer, serienummer og en rad i databasen.
local function ensurePhone(src, item, citizenid)
    local meta = item.metadata or {}
    local number = itemNumber(item)
    local row = number and MySQL.single.await('SELECT number, serial, pin_hash, setup_done, settings FROM telefon_phones WHERE number = ?', { number })

    if not row then
        number = number or newNumber()
        local serial = newSerial()
        MySQL.insert.await('INSERT INTO telefon_phones (number, serial, first_owner) VALUES (?, ?, NULLIF(?, \'\'))', { number, serial, citizenid or '' })
        row = { number = number, serial = serial, setup_done = 0 }
    end

    if meta.number ~= row.number or meta.serial ~= row.serial then
        meta.number, meta.serial, meta.lbPhoneNumber = row.number, row.serial, nil
        meta.description = ('Nummer %s %s %s'):format(row.number:sub(1, 3), row.number:sub(4, 5), row.number:sub(6))
        exports.ox_inventory:SetMetadata(src, item.slot, meta)
    end

    return row
end

--- Telefonen spilleren bruker na: samme som sist hvis den fortsatt er i inventaret, ellers den forste.
--- Hvilken telefon som apnes: den du trykket Bruk pa i inventaret (slot), ellers den du brukte sist.
local function pickPhone(src, wantSlot)
    local phones = Telefon.PhonesOf(src)
    if #phones == 0 then return nil end
    if wantSlot then
        for _, item in ipairs(phones) do
            if item.slot == wantSlot then return item end
        end
    end
    local active = Telefon.Active[src]
    if active then
        for _, item in ipairs(phones) do
            if itemNumber(item) == active.number then return item end
        end
    end
    return phones[1]
end

--- Sjekker at spilleren fortsatt har telefonen med nummeret som er apent. Brukes for hver handling.
function Telefon.Require(src)
    local active = Telefon.Active[src]
    if not active then return nil end
    for _, item in ipairs(Telefon.PhonesOf(src)) do
        if itemNumber(item) == active.number then return active end
    end
    Telefon.Active[src] = nil
    return nil
end

function Telefon.RegisterCarrier(src)
    for _, item in ipairs(Telefon.PhonesOf(src)) do
        local number = itemNumber(item)
        if number then Telefon.Carriers[number] = src end
    end
end

---------------------------------------------------------------------------------------------------
-- Innstillinger: vaskes her, aldri stol pa det klienten sender
---------------------------------------------------------------------------------------------------

local WALLPAPERS = { Grafitt = true, Skifer = true, Natt = true, Linjer = true, Prikker = true, ['Bølger'] = true, Ensfarget = true, Egen = true }

local function cleanImage(v)
    if type(v) ~= 'string' or #v > 512 then return nil end
    if v:match('^https://[%w%-%._~:/%?#%[%]@!%$&%*%+,;=%%]+$') and not v:find('[\'"()\\]') then return v end
    if v:match('^#%x%x%x%x%x%x$') then return v end
    if v:match('^linear%-gradient%([%w%s#%%,%.%-]+%)$') then return v end
    return nil
end

local function clamp(n, lo, hi)
    n = tonumber(n)
    if not n or n ~= n then return lo end
    return math.max(lo, math.min(hi, n))
end

local function cleanSettings(input, old)
    local out = old or {}
    if type(input) ~= 'table' then return out end

    if input.theme == 'dark' or input.theme == 'light' then out.theme = input.theme end
    if WALLPAPERS[input.wallpaper] then out.wallpaper = input.wallpaper end
    if input.customWallpaper == false then
        out.customWallpaper = nil
    elseif type(input.customWallpaper) == 'table' then
        local cw = input.customWallpaper
        local src = cleanImage(cw.src)
        if src then
            out.customWallpaper = {
                src = src, zoom = clamp(cw.zoom, 1, 3), x = clamp(cw.x, -400, 400), y = clamp(cw.y, -800, 800),
                text = (cw.text == 'light' or cw.text == 'dark') and cw.text or 'auto', autoDark = cw.autoDark == true,
            }
        end
    end
    if type(input.myName) == 'string' then
        local name = input.myName:gsub('[%c<>]', ''):sub(1, 30)
        if name:find('%S') then out.myName = name end
    end
    if input.myPhoto == false then out.myPhoto = nil else out.myPhoto = cleanImage(input.myPhoto) or out.myPhoto end
    for _, key in ipairs({ 'silent', 'dnd', 'hiddenNumber' }) do
        if type(input[key]) == 'boolean' then out[key] = input[key] end
    end
    if input.ringtone == 'vibrer' or Config.Sounds.Ringtones[input.ringtone] then out.ringtone = input.ringtone end
    if input.notifSound == 'ingen' or Config.Sounds.Notifications[input.notifSound] then out.notifSound = input.notifSound end
    if type(input.volume) == 'table' then
        out.volume = { ring = clamp(input.volume.ring, 0, 1), notif = clamp(input.volume.notif, 0, 1), media = clamp(input.volume.media, 0, 1) }
    end
    if type(input.installed) == 'table' then
        local apps, seen = {}, {}
        for _, id in ipairs(input.installed) do
            if Config.KnownApps[id] and not seen[id] and #apps < 32 then apps[#apps + 1] = id; seen[id] = true end
        end
        out.installed = apps
    end
    return out
end

local function loadSettings(raw)
    local ok, data = pcall(json.decode, raw or '')
    return ok and type(data) == 'table' and data or {}
end

---------------------------------------------------------------------------------------------------
-- Callbacks fra telefonen
---------------------------------------------------------------------------------------------------

-- Lydvalgene til telefonen spilleren har pa seg (ringetone og meldingslyd ma virke for telefonen er apnet).
lib.callback.register('shift_telefon:soundSettings', function(src)
    local number = Telefon.NumberOf(src)
    if not number then return {} end
    local s = loadSettings(MySQL.scalar.await('SELECT settings FROM telefon_phones WHERE number = ?', { number }))
    return { ringtone = s.ringtone, notifSound = s.notifSound, silent = s.silent == true, dnd = s.dnd == true }
end)

lib.callback.register('shift_telefon:open', function(src, wantSlot)
    if not Telefon.Ready then return { error = 'ikke_klar' } end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return { error = 'ikke_klar' } end

    local item = pickPhone(src, tonumber(wantSlot))
    if not item then return { error = 'ingen_telefon' } end

    local row = ensurePhone(src, item, player.PlayerData.citizenid)
    local settings = loadSettings(row.settings)
    local charinfo = player.PlayerData.charinfo or {}
    local pinEnabled = row.pin_hash ~= nil
    -- En kode settes bare i eller etter oppsettet. Finnes den, er oppsettet ferdig (ellers kunne den som
    -- finner telefonen starte oppsettet pa nytt og bytte koden uten a kunne den).
    if pinEnabled and not (row.setup_done == 1 or row.setup_done == true) then
        row.setup_done = 1
        MySQL.update('UPDATE telefon_phones SET setup_done = 1 WHERE number = ?', { row.number })
    end

    local previous = Telefon.Active[src]
    Telefon.Active[src] = {
        number = row.number, serial = row.serial, slot = item.slot,
        setupDone = row.setup_done == 1 or row.setup_done == true,
        pinEnabled = pinEnabled,
        -- Samme telefon som sist og fortsatt last opp: ingen ny PIN. Ellers last hvis den har PIN.
        unlocked = (previous and previous.number == row.number and previous.unlocked) or not pinEnabled,
    }
    Telefon.Carriers[row.number] = src
    MySQL.update('UPDATE telefon_phones SET last_used = CURRENT_TIMESTAMP WHERE number = ?', { row.number })

    settings.installed = settings.installed or Config.DefaultApps
    settings.myName = settings.myName or ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''):gsub('^%s+', ''):gsub('%s+$', '')

    return {
        number = row.number,
        serial = row.serial,
        slot = item.slot,
        setupDone = Telefon.Active[src].setupDone,
        pinEnabled = pinEnabled,
        unlocked = Telefon.Active[src].unlocked,
        settings = settings,
        notifications = Telefon.LoadNotifications(row.number),
        now = os.time(),
    }
end)

lib.callback.register('shift_telefon:verifyPin', function(src, pin)
    local active = Telefon.Require(src)
    if not active or type(pin) ~= 'string' or not pin:match(PIN_PATTERN) then return false end

    local now = os.time()
    local fails = PinFails[active.number] or { streak = 0, untilTs = 0 }
    PinFails[active.number] = fails
    if now < fails.untilTs then return ('sperret:%d'):format(fails.untilTs - now) end

    local row = MySQL.single.await('SELECT pin_hash, pin_salt FROM telefon_phones WHERE number = ?', { active.number })
    if not row or not row.pin_hash then
        active.unlocked = true
        return true
    end
    if Sha256((row.pin_salt or '') .. pin) == row.pin_hash then
        active.unlocked = true
        PinFails[active.number] = nil
        return true
    end
    fails.streak = fails.streak + 1
    local per = Config.PinAttemptsPerMinute
    if fails.streak % per == 0 then
        local wait = math.min(3600, 60 * 2 ^ (fails.streak // per - 1))
        fails.untilTs = now + wait
        return ('sperret:%d'):format(wait)
    end
    return false
end)

--- Telefonen er last opp, eller den er helt ny (oppsettet er ikke ferdig og ingen kode er satt).
local function mayChange(active)
    return active.unlocked or (not active.setupDone and not active.pinEnabled)
end

-- Ny PIN (eller false for a skru av). Lov under oppsett, eller nar telefonen er last opp.
lib.callback.register('shift_telefon:setPin', function(src, pin)
    local active = Telefon.Require(src)
    if not active or not mayChange(active) then return false end

    if pin == false then
        MySQL.update.await('UPDATE telefon_phones SET pin_hash = NULL, pin_salt = NULL WHERE number = ?', { active.number })
        active.pinEnabled = false
        return true
    end
    if type(pin) ~= 'string' or not pin:match(PIN_PATTERN) then return false end

    local salt = ('%08x'):format(math.random(0, 0x7fffffff))
    MySQL.update.await('UPDATE telefon_phones SET pin_hash = ?, pin_salt = ? WHERE number = ?', { Sha256(salt .. pin), salt, active.number })
    active.pinEnabled = true
    active.unlocked = true
    return true
end)

-- Oppsettet er ferdig. Laser aldri opp en telefon som har kode: det gjor bare riktig PIN (verifyPin)
-- eller at koden nettopp ble valgt (setPin).
lib.callback.register('shift_telefon:finishSetup', function(src)
    local active = Telefon.Require(src)
    if not active then return false end
    if active.setupDone then return true end
    MySQL.update.await('UPDATE telefon_phones SET setup_done = 1 WHERE number = ?', { active.number })
    active.setupDone = true
    if not active.pinEnabled then active.unlocked = true end
    return true
end)

lib.callback.register('shift_telefon:saveSettings', function(src, input)
    local active = Telefon.Require(src)
    if not active or not mayChange(active) then return false end
    local raw = MySQL.scalar.await('SELECT settings FROM telefon_phones WHERE number = ?', { active.number })
    local settings = cleanSettings(input, loadSettings(raw))
    MySQL.update.await('UPDATE telefon_phones SET settings = ? WHERE number = ?', { json.encode(settings), active.number })
    return true
end)

-- Telefonen lukkes eller lases: neste gang ma PIN tastes inn igjen.
RegisterNetEvent('shift_telefon:locked', function()
    local active = Telefon.Active[source]
    if active and active.pinEnabled then active.unlocked = false end
end)

-- Klienten sier fra nar karakteren er logget inn og nar antallet telefoner i inventaret endres (kjopt,
-- fatt, stjalet), sa vi vet hvem som har hvilket nummer pa seg uten at telefonen ma apnes forst.
local lastHello = {}
RegisterNetEvent('shift_telefon:hello', function()
    local src = source
    local now = os.time()
    if lastHello[src] and now - lastHello[src] < 2 then return end
    lastHello[src] = now
    Telefon.RegisterCarrier(src)
end)

AddEventHandler('playerDropped', function()
    local src = source
    Telefon.Active[src] = nil
    lastHello[src] = nil
    for number, carrier in pairs(Telefon.Carriers) do
        if carrier == src then Telefon.Carriers[number] = nil end
    end
end)
