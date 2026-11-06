-- Atferdstester for Mobilbank (overføring, fakturaer, gebyr, kontoutskrift) med database og spillere i minnet.
-- Kjores fra ressursmappen:  lua tests/bank_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

---------------------------------------------------------------------------------------------------
-- miljo
---------------------------------------------------------------------------------------------------
local clock = 1800000000
local realTime = os.time
os.time = function(t) if t then return realTime(t) end return clock end

function CreateThread() end
function Wait() end
function vec3(x, y, z) return { x = x, y = y, z = z } end
local callbacks, handlers, exported = {}, {}, {}
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
function AddEventHandler(name, fn) handlers[name] = fn end
function exports(name, fn) exported[name] = fn end
local function call(name, src, data) return callbacks['shift_telefon:' .. name](src, data) end

local f = io.open('config.lua'); local src = f:read('a'); f:close()
assert(load(src:gsub('`[^`]*`', '0'), '@config.lua'))()
json = { encode = function() return '{}' end }

local JOBS = {
    unemployed = { label = 'NAV' }, mechanic = { label = 'Auto bodyshop' }, police = { label = 'Politiet' },
}
local players, online = {}, {}
local function addPlayer(id, first, job, grade, bank, boss, isOnline)
    local p = { PlayerData = {
        source = id, citizenid = 'CID' .. id, charinfo = { firstname = first, lastname = 'Test' }, money = { bank = bank },
        job = { name = job, label = JOBS[job].label, grade = { level = grade }, isboss = boss == true },
    } }
    p.Functions = {
        RemoveMoney = function(_, amount, reason)
            if p.PlayerData.money.bank < amount then return false end
            p.PlayerData.money.bank = p.PlayerData.money.bank - amount
            p.lastReason = reason
            return true
        end,
        AddMoney = function(_, amount, reason) p.PlayerData.money.bank = p.PlayerData.money.bank + amount p.lastReason = reason return true end,
    }
    players[id] = p
    online[id] = isOnline ~= false
    return p
end
local ola = addPlayer(1, 'Ola', 'mechanic', 0, 100000)
local kari = addPlayer(2, 'Kari', 'unemployed', 0, 500)
local per = addPlayer(3, 'Per', 'police', 5, 0)
addPlayer(4, 'Lise', 'unemployed', 0, 200, false, false)   -- logget av
local sjef = addPlayer(5, 'Siv', 'mechanic', 4, 0, true)

local function getPlayer(id) return online[id] and players[id] or nil end
exports = setmetatable({
    qbx_core = {
        GetPlayer = function(_, id) return getPlayer(id) end,
        GetPlayerByCitizenId = function(_, cid) local id = tonumber(cid:match('%d+')) return getPlayer(id) end,
    },
}, { __call = function(_, name, fn) exported[name] = fn end })

local locked = {}
local notified = {}
Telefon = {
    Ready = true,
    Require = function(id) return players[id] and { unlocked = not locked[id], number = '9000000' .. id } or nil end,
    NumberOf = function(id) return '9000000' .. id end,
    Notify = function(number, data) notified[#notified + 1] = { number = number, title = data.title, body = data.body } return true end,
}

---------------------------------------------------------------------------------------------------
-- database i minnet
---------------------------------------------------------------------------------------------------
local db = { tx = {}, invoices = {}, accounts = { { iban = '336307', ownerId = 'mechanic', balance = 432 } }, banktx = {}, phones = { CID4 = '90000004' }, contacts = {} }
local nextId = 0
local function newId() nextId = nextId + 1 return nextId end
local function cidNum(cid) return tonumber(cid:match('%d+')) end

local function q(sql, a)
    a = a or {}
    if sql:find('NULLIF') then for i = 1, 12 do if a[i] == '' or (sql:find('NULLIF%(%?, 0%)') and a[i] == 0) then a[i] = nil end end end
    -- kontoutskrift
    if sql:find('INSERT INTO telefon_bank_tx') then
        db.tx[#db.tx + 1] = { id = newId(), citizenid = a[1], kind = a[2], amount = a[3], other = a[4], description = a[5], ref = a[6], at = clock }
        return nextId
    end
    if sql:find("kind = 'send'") then
        local sum = 0
        for _, t in ipairs(db.tx) do
            if t.citizenid == a[1] and t.kind == 'send' and (sql:find('ref = %?') and t.ref == a[2] and t.at >= clock - 86400 or not sql:find('ref = %?') and t.at >= clock - 365 * 86400) then
                sum = sum - t.amount
            end
        end
        return sum
    end
    if sql:find('FROM telefon_bank_tx') then
        local out = {}
        for i = #db.tx, 1, -1 do local t = db.tx[i] if t.citizenid == a[1] then out[#out + 1] = { id = t.id, kind = t.kind, amount = t.amount, other = t.other, description = t.description, ts = t.at } end end
        return out
    end
    -- personer
    if sql:find('SELECT number FROM telefon_phones') then return db.phones[a[1]] end
    if sql:find('FROM players WHERE citizenid = %?') then
        local p = players[cidNum(a[1]) or 0]
        return p and { citizenid = a[1], firstname = p.PlayerData.charinfo.firstname, lastname = 'Test' } or nil
    end
    if sql:find('FROM players') and sql:find('LIKE') then
        local out = {}
        for id = 1, 5 do
            local p = players[id]
            if (p.PlayerData.charinfo.firstname .. ' Test'):lower():find(a[1]:gsub('%%', ''):lower(), 1, true) then
                out[#out + 1] = { citizenid = 'CID' .. id, firstname = p.PlayerData.charinfo.firstname, lastname = 'Test' }
            end
        end
        return out
    end
    if sql:find('FROM telefon_phones t JOIN players') then return {} end
    if sql:find('SELECT 1 FROM telefon_contacts WHERE owner') then return db.contacts[a[1] .. '>' .. a[2]] and 1 or nil end
    if sql:find('FROM telefon_contacts c') then return {} end
    if sql:find("UPDATE players SET money") then
        local p = players[cidNum(a[2]) or 0]
        if not p then return 0 end
        p.PlayerData.money.bank = p.PlayerData.money.bank + a[1]
        return 1
    end
    -- bedriftskonto
    if sql:find('FROM tgg_banking_accounts') then
        for _, acc in ipairs(db.accounts) do if acc.ownerId == a[1] then return { iban = acc.iban, balance = acc.balance } end end
        return nil
    end
    if sql:find('INSERT IGNORE INTO tgg_banking_accounts') then db.accounts[#db.accounts + 1] = { iban = a[1], ownerId = a[2], balance = 0 } return 1 end
    if sql:find('UPDATE tgg_banking_accounts SET balance') then
        for _, acc in ipairs(db.accounts) do if acc.iban == a[2] then acc.balance = acc.balance + a[1] end end
        return 1
    end
    if sql:find('INSERT INTO tgg_banking_transactions') then db.banktx[#db.banktx + 1] = { iban = a[1], amount = a[2], desc = a[3] } return 1 end
    -- fakturaer
    if sql:find('INSERT INTO telefon_invoices') then
        local id = newId()
        db.invoices[id] = { id = id, sender_cid = a[1], sender_name = a[2], sender_job = a[3], sender_label = a[4], receiver_cid = a[5],
            receiver_name = a[6], amount = a[7], description = a[8], due = a[9], status = 'pending', ts = clock }
        return id
    end
    if sql:find('FROM telefon_invoices WHERE id = %? AND receiver_cid = %?') then
        local inv = db.invoices[a[1]]
        if not inv or inv.receiver_cid ~= a[2] or inv.status ~= 'pending' then return nil end
        if sql:find('sender_job IS NULL') and inv.sender_job then return nil end
        return inv
    end
    if sql:find('FROM telefon_invoices WHERE receiver_cid') then
        local out = {}
        for _, inv in pairs(db.invoices) do if inv.receiver_cid == a[1] and inv.status == 'pending' then out[#out + 1] = inv end end
        table.sort(out, function(x, y) return x.id > y.id end)
        return out
    end
    if sql:find('FROM telefon_invoices WHERE sender_cid') then
        local out = {}
        for _, inv in pairs(db.invoices) do if inv.sender_cid == a[1] then out[#out + 1] = inv end end
        table.sort(out, function(x, y) return x.id > y.id end)
        return out
    end
    if sql:find("SET status = 'paid'") then db.invoices[a[2]].status, db.invoices[a[2]].paid = 'paid', a[1] return 1 end
    if sql:find("SET status = 'declined'") then db.invoices[a[1]].status = 'declined' return 1 end
    if sql:find("SET status = 'cancelled'") then
        local inv = db.invoices[a[1]]
        if inv and inv.sender_cid == a[2] and inv.status == 'pending' then inv.status = 'cancelled' return 1 end
        return 0
    end
    error('ukjent sporring: ' .. sql)
end

local insert = setmetatable({ await = q }, { __call = function(_, sql, a) q(sql, a) end })
MySQL = { scalar = { await = q }, query = { await = q }, single = { await = q }, update = { await = q }, insert = insert }

dofile('server/bank.lua')

local function txOf(cid) local out = {} for _, t in ipairs(db.tx) do if t.citizenid == cid then out[#out + 1] = t end end return out end
local function last(cid) local l = txOf(cid) return l[#l] end

---------------------------------------------------------------------------------------------------
-- oversikt
---------------------------------------------------------------------------------------------------
local init = call('bankInit', 1)
eq(init.name, 'Ola Test', 'navn')
eq(init.balance, 100000, 'saldo')
check(init.canCompany, 'ansatt kan sende faktura fra bedriften')
eq(init.company, nil, 'bare sjefen ser bedriftskontoen')
init = call('bankInit', 5)
eq(init.company.balance, 432, 'sjefen ser bedriftskontoen')
check(not call('bankInit', 3).canCompany, 'politi under rang 12 kan ikke sende bedriftsfaktura')
check(not call('bankInit', 2).canCompany, 'NAV er ikke en bedrift')
locked[1] = true
eq(call('bankInit', 1), false, 'last telefon svarer ikke')
locked[1] = nil

---------------------------------------------------------------------------------------------------
-- overføring
---------------------------------------------------------------------------------------------------
local r = call('bankSend', 1, { to = 'CID2', amount = 1000, msg = 'Middag' })
check(r.ok, 'overforing ok')
eq(r.fee, 0, 'ingen gebyr under grensen')
eq(ola.PlayerData.money.bank, 99000, 'trukket')
eq(kari.PlayerData.money.bank, 1500, 'mottatt')
eq(r.balance, 99000, 'ny saldo i svaret')
eq(ola.lastReason, 'telefon:overforing', 'egen grunn sa lytteren hopper over')
eq(last('CID1').kind, 'send', 'avsender logget')
eq(last('CID1').amount, -1000, 'negativt belop')
eq(last('CID1').other, 'Kari Test', 'til hvem')
eq(last('CID1').description, 'Middag', 'melding')
eq(last('CID2').kind, 'recv', 'mottaker logget')
eq(last('CID2').other, 'Ola Test', 'fra hvem')
eq(notified[#notified].number, '90000002', 'mottaker varslet')
eq(call('bankSend', 1, { to = 'CID1', amount = 10 }).ok, false, 'ikke til seg selv')
eq(call('bankSend', 1, { to = 'CID2', amount = 0 }).ok, false, 'null kroner')
eq(call('bankSend', 1, { to = 'CID9', amount = 10 }).msg, 'Fant ikke mottakeren', 'ukjent mottaker')
r = call('bankSend', 2, { to = 'CID1', amount = 5000 })
eq(r.msg, 'Ikke nok penger på kontoen', 'for lite penger')
eq(kari.PlayerData.money.bank, 1500, 'ingenting trukket')

-- gebyr over grensen per døgn til samme mottaker
r = call('bankSend', 1, { to = 'CID2', amount = 19500 })
eq(r.fee, 195, '1 % gebyr nar det blir over 20 000 pa et dogn')
eq(ola.PlayerData.money.bank, 99000 - 19500 - 195, 'belop og gebyr trukket')
eq(last('CID1').other, 'Mobilbank', 'gebyret star som egen linje')
clock = clock + 86400 + 1
eq(call('bankSend', 1, { to = 'CID2', amount = 500 }).fee, 0, 'nytt dogn, ingen gebyr')

-- mottaker logget av: pengene havner i databasen
r = call('bankSend', 1, { to = 'CID4', amount = 300 })
check(r.ok, 'til en som er logget av')
eq(players[4].PlayerData.money.bank, 500, 'lagt til i databasen')
eq(last('CID4').kind, 'recv', 'logget for mottakeren')

-- grensen for året
local before = Config.Bank.YearlyLimit
Config.Bank.YearlyLimit = 21000
r = call('bankSend', 1, { to = 'CID2', amount = 1000 })
check(not r.ok and r.msg:find('på et år'), 'over grensen for aret')
Config.Bank.YearlyLimit = before

---------------------------------------------------------------------------------------------------
-- fakturaer
---------------------------------------------------------------------------------------------------
-- betalingsforespørsel fra en person, kan avvises
r = call('bankInvoice', 2, { to = 'CID1', amount = 300, desc = 'Pizza' })
check(r.ok, 'Kari sender foresporsel')
eq(notified[#notified].number, '90000001', 'Ola varslet')
eq(notified[#notified].title, 'Betalingsforespørsel', 'tittel for person')
local inv = call('bankInvoices', 1).received[1]
eq(inv.from, 'Kari Test', 'fra')
eq(inv.company, false, 'ikke bedrift')
eq(call('bankInvoice', 2, { to = 'CID2', amount = 300 }).ok, false, 'ikke til seg selv')
eq(call('bankDecline', 3, { id = inv.id }).ok, false, 'andre kan ikke avvise')
check(call('bankDecline', 1, { id = inv.id }).ok, 'Ola avviser')
eq(db.invoices[inv.id].status, 'declined', 'avvist')
eq(#call('bankInvoices', 1).received, 0, 'borte fra listen')

-- faktura fra bedriften
eq(call('bankInvoice', 3, { to = 'CID2', amount = 800, company = true }).ok, false, 'politi under rang 12 kan ikke')
r = call('bankInvoice', 1, { to = 'CID2', amount = 800, desc = 'Reparasjon', company = true, days = 7 })
check(r.ok, 'Ola sender faktura fra Auto bodyshop')
local id = r.id
inv = call('bankInvoices', 2).received[1]
eq(inv.from, 'Auto bodyshop', 'avsender er bedriften')
check(inv.company, 'bedrift')
check(inv.due > clock, 'forfall satt')
eq(call('bankDecline', 2, { id = id }).ok, false, 'bedriftsfaktura kan ikke avvises')
eq(call('bankInvoices', 1).sent[1].status, 'pending', 'Ola ser den som sendt')
eq(call('bankPay', 3, { id = id }).ok, false, 'andre kan ikke betale')
local karBank = kari.PlayerData.money.bank
r = call('bankPay', 2, { id = id })
check(r.ok, 'Kari betaler')
eq(kari.PlayerData.money.bank, karBank - 800, 'trukket fra Kari')
eq(db.accounts[1].balance, 432 + 800, 'til bedriftskontoen')
eq(db.banktx[#db.banktx].amount, 800, 'linje i bedriftens bank')
eq(last('CID2').kind, 'invoice', 'faktura i kontoutskriften')
eq(last('CID2').amount, -800, 'belop')
eq(call('bankPay', 2, { id = id }).ok, false, 'kan ikke betale to ganger')
eq(call('bankInvoices', 1).sent[1].status, 'paid', 'Ola ser at den er betalt')

-- trekke tilbake
r = call('bankInvoice', 1, { to = 'CID2', amount = 50 })
check(call('bankCancel', 1, { id = r.id }).ok, 'avsender trekker tilbake')
eq(call('bankCancel', 1, { id = id }).ok, false, 'betalt kan ikke trekkes')
eq(call('bankCancel', 2, { id = r.id }).ok, false, 'andre kan ikke trekke')

-- lb-tablet: bot gjennom exporten, med forsinkelsesgebyr
r = exported.CreateInvoice({ senderType = 'company', senderCitizenId = 'CID3', senderName = 'Per Test', senderJob = 'police',
    senderJobLabel = 'Politiet', receiverCitizenId = 'CID1', amount = 2000, description = 'Fartsbot', dueDays = 1 })
check(r.ok and r.id, 'exporten lager fakturaen')
eq(exported.CreateInvoice({ senderType = 'company', senderJob = 'police', receiverCitizenId = 'CID9', amount = 10 }).ok, false, 'ukjent mottaker')
eq(exported.CreateInvoice({ receiverCitizenId = 'CID1', amount = -5 }).ok, false, 'ugyldig belop')
clock = clock + 10 * 86400   -- 9 dager over forfall: 2 steg a 5 %
inv = call('bankInvoices', 1).received[1]
eq(inv.from, 'Politiet', 'fra politiet')
eq(inv.fee, 200, 'forsinkelsesgebyr 10 %')
local olaBank = ola.PlayerData.money.bank
r = call('bankPay', 1, { id = inv.id })
eq(r.fee, 200, 'gebyret i svaret')
eq(ola.PlayerData.money.bank, olaBank - 2200, 'belop og gebyr trukket')
check(db.accounts[#db.accounts].ownerId == 'police' and db.accounts[#db.accounts].balance == 2200, 'politiet fikk konto og pengene')
r = exported.CreateInvoice({ senderType = 'company', senderJob = 'police', senderJobLabel = 'Politiet', receiverCitizenId = 'CID1', amount = 100, dueDays = 1 })
clock = clock + 400 * 86400
eq(call('bankInvoices', 1).received[1].fee, 100, 'gebyret er hoyst like stort som fakturaen')

---------------------------------------------------------------------------------------------------
-- kontoutskrift fra andre ressurser
---------------------------------------------------------------------------------------------------
local onMoney = handlers['QBCore:Server:OnMoneyChange']
local n = #txOf('CID1')
onMoney(1, 'bank', 4200, 'add', 'shift-nav-paycheck')
eq(last('CID1').other, 'Lønn fra Auto bodyshop', 'lonn med jobbnavn')
eq(last('CID1').amount, 4200, 'inn')
onMoney(1, 'bank', 89, 'remove', 'shop:24/7 Grünerløkka')
eq(last('CID1').kind, 'card', 'kjop i butikk')
eq(last('CID1').other, '24/7 Grünerløkka', 'butikknavn')
eq(last('CID1').amount, -89, 'ut')
onMoney(1, 'bank', 50, 'add', nil)
eq(last('CID1').other, 'Innskudd', 'uten grunn')
onMoney(1, 'bank', 70, 'remove', 'bilforhandler:provisjon')
eq(last('CID1').other, 'Provisjon', 'kjent grunn fra config')
onMoney(1, 'bank', 70, 'remove', 'noe_annet-greie')
eq(last('CID1').other, 'Noe annet greie', 'ukjent grunn ryddes')
local count = #txOf('CID1')
onMoney(1, 'cash', 70, 'remove', 'x')
onMoney(1, 'bank', 70, 'remove', 'telefon:faktura')
onMoney(1, 'bank', 70, 'set', 'x')
eq(#txOf('CID1'), count, 'kontanter, egne og set logges ikke')
check(count == n + 5, 'fem nye linjer')
local rows = call('bankTx', 1)
eq(rows[1].other, 'Noe annet greie', 'nyeste forst')

---------------------------------------------------------------------------------------------------
-- søk
---------------------------------------------------------------------------------------------------
local found = call('bankSearch', 1, { query = 'kar' })
eq(#found, 1, 'en treff')
eq(found[1].id, 'CID2', 'Kari')
eq(#call('bankSearch', 1, { query = 'ola' }), 0, 'finner ikke seg selv')
eq(#call('bankSearch', 1, { query = 'k' }), 0, 'minst to tegn')
eq(call('bankSearch', 2, { query = 'lise' })[1].phone, '', 'ingen nummer for en du ikke har som kontakt')
db.contacts['90000002>90000004'] = true
eq(call('bankSearch', 2, { query = 'lise' })[1].phone, '90000004', 'nummer for en kontakt (ogsa logget av)')

print(('bank_test: %d sjekker OK'):format(checks))
