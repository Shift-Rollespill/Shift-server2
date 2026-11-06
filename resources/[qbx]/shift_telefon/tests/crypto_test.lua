-- Atferdstester for Crypto (aksjer, konkurs) med database, jobber og spillere i minnet.
-- Kjores fra ressursmappen:  lua tests/crypto_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end
local function near(a, b, msg) check(math.abs(a - b) < 0.01, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

---------------------------------------------------------------------------------------------------
-- miljo
---------------------------------------------------------------------------------------------------
local clock = 1800000000
local realTime = os.time
os.time = function(t) if t then return realTime(t) end return clock end

local threads = {}
function CreateThread(fn) threads[#threads + 1] = fn end
function Wait(ms) if ms >= 5000 then error('stopp') end end
function RegisterCommand() end
function vec3(x, y, z) return { x = x, y = y, z = z } end
local callbacks = {}
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
local function call(name, src, data) return callbacks['shift_telefon:' .. name](src, data) end

local f = io.open('config.lua'); local src = f:read('a'); f:close()
assert(load(src:gsub('`[^`]*`', '0'), '@config.lua'))()
-- De gamle sjekkene regner uten kurtasje og med 5 % kursendring; gebyr og grenser testes for seg til slutt.
Config.Crypto.Fee, Config.Crypto.MaxMove, Config.Crypto.MaxPosition = 0, 0.05, nil

local JOBS = {
    unemployed = { label = 'NAV', grades = { [0] = { name = 'Ledig' } } },
    police = { label = 'Politiet', type = 'leo', grades = { [0] = { name = 'Sjef', isboss = true } } },
    ambulance = { label = 'Helse', type = 'ems', grades = { [0] = { name = 'Sjef', isboss = true } } },
    pizzathis = { label = 'Pizzathis', grades = { [0] = { name = 'Ansatt' }, [4] = { name = 'Sjef', isboss = true } } },
    kebab = { label = 'Amir Kebab', grades = { [0] = { name = 'Ansatt' }, [2] = { name = 'Sjef', isboss = true } } },
    taxi = { label = 'Oslo Taxi', grades = { [0] = { name = 'Sjafor' }, [1] = { name = 'Sjef', isboss = true } } },
    lager = { label = 'Lageret', grades = { [0] = { name = 'Ansatt' } } },
}

local players = {}
local function addPlayer(id, first, job, grade, bank, jobs)
    local p = { PlayerData = {
        citizenid = 'CID' .. id, charinfo = { firstname = first, lastname = 'Test' }, money = { bank = bank },
        job = { name = job, isboss = JOBS[job].grades[grade].isboss == true }, jobs = jobs or { [job] = grade },
    } }
    p.Functions = {
        RemoveMoney = function(_, amount) if p.PlayerData.money.bank < amount then return false end p.PlayerData.money.bank = p.PlayerData.money.bank - amount return true end,
        AddMoney = function(_, amount) p.PlayerData.money.bank = p.PlayerData.money.bank + amount return true end,
    }
    players[id] = p
    return p
end
local ola = addPlayer(1, 'Ola', 'pizzathis', 4, 100000)
local kari = addPlayer(2, 'Kari', 'unemployed', 0, 5000)
local per = addPlayer(3, 'Per', 'unemployed', 0, 1000, { unemployed = 0, kebab = 2 })

exports = {
    qbx_core = {
        GetJobs = function() return JOBS end,
        GetJob = function(_, name) return JOBS[name] end,
        GetPlayer = function(_, id) return players[id] end,
    },
}

local nearPairs = {}
local notified = {}
Telefon = {
    Ready = true,
    Require = function(id) return players[id] and { unlocked = true, number = '9000000' .. id } or nil end,
    NumberOf = function(id) return '9000000' .. id end,
    IsNear = function(a, b) return nearPairs[a .. '-' .. b] and { id = b } or nil end,
    Notify = function(number, data) notified[#notified + 1] = { number = number, title = data.title, body = data.body, app = data.app } return true end,
}

---------------------------------------------------------------------------------------------------
-- database i minnet
---------------------------------------------------------------------------------------------------
local db = { accounts = {}, stocks = {}, prices = {}, holdings = {}, trades = {}, phones = { CID1 = '90000001', CID2 = '90000002', CID3 = '90000003' } }
local nextId = 0
local function newId() nextId = nextId + 1 return nextId end
local function setBalance(job, bal) db.accounts[job] = bal end
setBalance('pizzathis', 2829)
setBalance('kebab', 398)
setBalance('police', 45886)

local function hkey(cid, sym) return cid .. '|' .. sym end
local function holdingsOf(pred)
    local out = {}
    for _, h in pairs(db.holdings) do if pred(h) then out[#out + 1] = h end end
    table.sort(out, function(a, b) return a.citizenid < b.citizenid end)
    return out
end

local function q(sql, a)
    a = a or {}
    -- scalar
    if sql:find('FROM tgg_banking_accounts') then return db.accounts[a[1]] or 0 end
    if sql:find('SELECT number FROM telefon_phones') then return db.phones[a[1]] end
    if sql:find('SELECT MIN%(balance%) FROM telefon_stock_prices') then
        local low
        for _, p in ipairs(db.prices) do if p.sym == a[1] and p.at >= clock - 86400 then low = math.min(low or p.balance, p.balance) end end
        return low
    end
    if sql:find('SELECT AVG%(balance%) FROM telefon_stock_prices') then
        local sum, n = 0, 0
        for _, p in ipairs(db.prices) do if p.sym == a[1] and p.at >= clock - 86400 then sum, n = sum + p.balance, n + 1 end end
        return n > 0 and sum / n or nil
    end
    if sql:find('UNIX_TIMESTAMP%(MIN%(at%)%)') then
        local m
        for _, p in ipairs(db.prices) do if p.sym == a[1] and (not m or p.at < m) then m = p.at end end
        return m
    end
    -- aksjene
    if sql:find('FROM telefon_stocks') then
        local out = {}
        for _, s in pairs(db.stocks) do out[#out + 1] = { sym = s.sym, job = s.job, name = s.name, color = s.color, price = s.price, status = s.status,
            balance = s.balance, listed = s.listed, income = s.income, neg = s.neg } end
        return out
    end
    if sql:find('INSERT INTO telefon_stocks') then
        db.stocks[a[1]] = { sym = a[1], job = a[2], name = a[3], color = a[4], price = a[5], balance = a[6], status = 'ok', listed = clock, income = clock }
        return 1
    end
    if sql:find('UPDATE telefon_stocks SET') then
        local s = db.stocks[a[8]]
        s.name, s.price, s.status, s.balance, s.listed, s.income = a[1], a[2], a[3], a[4], a[5], a[6]
        s.neg = a[7] ~= 0 and a[7] or nil
        return 1
    end
    -- kurser
    if sql:find('INSERT INTO telefon_stock_prices') then
        db.prices[#db.prices + 1] = { id = newId(), sym = a[1], price = a[2], balance = sql:find('%?, %?, 0%)') and 0 or a[3], at = clock }
        return nextId
    end
    if sql:find('SELECT price, UNIX_TIMESTAMP%(at%) AS t FROM telefon_stock_prices') then
        for i = #db.prices, 1, -1 do local p = db.prices[i] if p.sym == a[1] then return { price = p.price, t = p.at } end end
        return nil
    end
    if sql:find('DELETE FROM telefon_stock_prices') then
        for i = #db.prices, 1, -1 do if db.prices[i].at < clock - a[1] * 86400 then table.remove(db.prices, i) end end
        return 1
    end
    if sql:find('JOIN %(') then
        local first = {}
        for _, p in ipairs(db.prices) do if p.at >= clock - 86400 and not first[p.sym] then first[p.sym] = p end end
        local out = {}
        for sym, p in pairs(first) do out[#out + 1] = { sym = sym, price = p.price } end
        return out
    end
    if sql:find('/ 7200%)') then
        local groups, out = {}, {}
        for _, p in ipairs(db.prices) do
            if p.at >= clock - 86400 then
                local k = p.sym .. '|' .. math.floor(p.at / 7200)
                if not groups[k] then groups[k] = { sym = p.sym, b = math.floor(p.at / 7200), sum = 0, n = 0 } out[#out + 1] = groups[k] end
                groups[k].sum, groups[k].n = groups[k].sum + p.price, groups[k].n + 1
            end
        end
        for _, g in ipairs(out) do g.p = g.sum / g.n end
        return out
    end
    if sql:find('FLOOR%(UNIX_TIMESTAMP%(at%) / %?%) AS b') then
        local groups, out = {}, {}
        for _, p in ipairs(db.prices) do
            if p.sym == a[2] and p.at >= a[3] then
                local b = math.floor(p.at / a[1])
                if not groups[b] then groups[b] = { b = b, sum = 0, n = 0 } out[#out + 1] = groups[b] end
                groups[b].sum, groups[b].n = groups[b].sum + p.price, groups[b].n + 1
            end
        end
        for _, g in ipairs(out) do g.p = g.sum / g.n end
        return out
    end
    -- beholdning
    if sql:find('SELECT citizenid FROM telefon_holdings WHERE sym') then
        return holdingsOf(function(h) return h.sym == a[1] and h.qty > a[2] end)
    end
    if sql:find('SELECT sym, qty, cost FROM telefon_holdings') then
        return holdingsOf(function(h) return h.citizenid == a[1] and h.qty > a[2] end)
    end
    if sql:find('SELECT qty, cost FROM telefon_holdings') then
        return db.holdings[hkey(a[1], a[2])]
    end
    if sql:find('INSERT INTO telefon_holdings') then
        local h = db.holdings[hkey(a[1], a[2])]
        if h then h.qty, h.cost = h.qty + a[3], h.cost + a[4]
        else db.holdings[hkey(a[1], a[2])] = { citizenid = a[1], sym = a[2], qty = a[3], cost = a[4] } end
        return {}
    end
    if sql:find('DELETE FROM telefon_holdings WHERE citizenid') then db.holdings[hkey(a[1], a[2])] = nil return 1 end
    if sql:find('DELETE FROM telefon_holdings WHERE sym') then
        for k, h in pairs(db.holdings) do if h.sym == a[1] then db.holdings[k] = nil end end
        return 1
    end
    if sql:find('UPDATE telefon_holdings SET qty = qty %- %?') then
        local h = db.holdings[hkey(a[3], a[4])]
        h.qty, h.cost = h.qty - a[1], math.max(0, h.cost - a[2])
        return 1
    end
    -- handler
    if sql:find("SELECT citizenid, sym, 'konkurs'") then
        for _, h in ipairs(holdingsOf(function(h) return h.sym == a[2] and h.qty > a[3] end)) do
            db.trades[#db.trades + 1] = { id = newId(), citizenid = h.citizenid, sym = h.sym, kind = 'konkurs', qty = h.qty, amount = math.floor(h.qty * a[1]), ts = clock }
        end
        return {}
    end
    if sql:find('INSERT INTO telefon_trades') then
        if sql:find('NULLIF') and a[6] == '' then a[6] = nil end
        db.trades[#db.trades + 1] = { id = newId(), citizenid = a[1], sym = a[2], kind = a[3], qty = a[4], amount = a[5], other = a[6], ts = clock }
        return nextId
    end
    if sql:find('FROM telefon_trades') then
        local out = {}
        for i = #db.trades, 1, -1 do if db.trades[i].citizenid == a[1] then out[#out + 1] = db.trades[i] end end
        return out
    end
    error('ukjent sporring: ' .. sql)
end

MySQL = {}
for _, k in ipairs({ 'scalar', 'query', 'insert', 'update', 'single' }) do MySQL[k] = { await = q } end

---------------------------------------------------------------------------------------------------
-- last inn og start
---------------------------------------------------------------------------------------------------
dofile('server/crypto.lua')
for _, fn in ipairs(threads) do pcall(fn) end   -- oppstarten: sync, og stopper ved forste lange Wait

local function market(id) return call('cryptoMarket', id) end
local function stock(m, sym) for _, s in ipairs(m.stocks) do if s.sym == sym then return s end end end

-- Børsen: bedrifter med sjefsrang, ikke politi/helse/NAV, Fruitcoin først.
local m = market(2)
eq(m.stocks[1].sym, 'FRC', 'Fruitcoin forst')
check(stock(m, 'PIZ') and stock(m, 'KEB'), 'Pizzathis og Kebab pa bors')
check(stock(m, 'OSL'), 'Oslo Taxi far kortnavn fra navnet')
for _, s in ipairs(m.stocks) do check(s.name ~= 'Politiet' and s.name ~= 'Helse' and s.name ~= 'NAV' and s.name ~= 'Lageret', 'ikke pa bors: ' .. s.name) end
eq(#m.stocks, 4, 'antall aksjer')
near(stock(m, 'PIZ').price, 10 + 2 * math.sqrt(2829), 'startkurs fra saldoen')
eq(stock(m, 'OSL').price, 1, 'tomt firma starter pa 1 kr')
eq(m.bank, 5000, 'saldo vises')
check(stock(market(1), 'PIZ').own, 'Ola er sjef i Pizzathis')
check(not stock(market(1), 'KEB').own, 'Ola er ikke sjef i Kebab')
check(stock(market(3), 'KEB').own, 'Per er sjef i Kebab via en annen jobb')

-- Kjøp
local r = call('cryptoTrade', 1, { sym = 'PIZ', side = 'buy', amount = 1000 })
check(r.error and r.error:find('eget firma'), 'sjef kan ikke kjope eget firma')
eq(ola.PlayerData.money.bank, 100000, 'ingen penger trukket')
r = call('cryptoTrade', 1, { sym = 'KEB', side = 'buy', amount = 1000 })
check(r.ok, 'Ola kjoper Kebab')
eq(ola.PlayerData.money.bank, 99000, 'penger trukket')
local kebPrice = stock(market(1), 'KEB').price
near(r.state.hold.KEB, 1000 / kebPrice, 'beholdning')
near(r.state.avg.KEB, kebPrice, 'snittpris')
eq(r.state.txs[1].kind, 'buy', 'historikk')
r = call('cryptoTrade', 2, { sym = 'KEB', side = 'buy', amount = 6000 })
eq(r.error, 'Ikke nok penger', 'for lite penger')
r = call('cryptoTrade', 2, { sym = 'KEB', side = 'buy', amount = 0 })
eq(r.error, 'Ugyldig handel', 'null kroner')
r = call('cryptoTrade', 2, { sym = 'KEB', side = 'buy', amount = Config.Crypto.MaxTrade + 1 })
eq(r.error, 'Ugyldig handel', 'over maks')
r = call('cryptoTrade', 2, { sym = 'NOPE', side = 'buy', amount = 10 })
eq(r.error, 'Ugyldig handel', 'ukjent aksje')
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'buy', amount = 2000 })
check(r.ok, 'Kari kjoper Pizzathis')
eq(kari.PlayerData.money.bank, 3000, 'Kari betalte')

-- Salg
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'sell', amount = 5000 })
eq(r.error, 'Du eier ikke så mye', 'kan ikke selge mer enn man eier')
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'sell', amount = 500 })
check(r.ok, 'Kari selger litt')
eq(kari.PlayerData.money.bank, 3500, 'Kari fikk penger')
near(db.holdings['CID2|PIZ'].cost, 1500, 'kostpris trukket forholdsmessig')
local value = math.floor(db.holdings['CID2|PIZ'].qty * stock(market(2), 'PIZ').price)
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'sell', amount = value })
check(r.ok and not db.holdings['CID2|PIZ'], 'selger alt, beholdningen er borte')
eq(r.state.hold.PIZ, nil, 'ingen PIZ igjen')

-- Sending
r = call('cryptoSend', 1, { sym = 'KEB', amount = 300, target = 3 })
check(r.error and r.error:find('i nærheten'), 'mottaker ma vaere i naerheten')
nearPairs['1-3'], nearPairs['1-2'] = true, true
r = call('cryptoSend', 1, { sym = 'KEB', amount = 300, target = 3 })
check(r.error and r.error:find('sjefen'), 'kan ikke sende til sjefen i firmaet')
r = call('cryptoSend', 1, { sym = 'KEB', amount = 300, target = 1 })
eq(r.error, 'Ugyldig sending', 'ikke til seg selv')
r = call('cryptoSend', 1, { sym = 'KEB', amount = 5000, target = 2 })
eq(r.error, 'Du eier ikke så mye', 'kan ikke sende mer enn man eier')
local before = db.holdings['CID1|KEB'].qty
r = call('cryptoSend', 1, { sym = 'KEB', amount = 300, target = 2 })
check(r.ok, 'Ola sender til Kari')
near(db.holdings['CID2|KEB'].qty, 300 / kebPrice, 'Kari fikk aksjene')
near(db.holdings['CID1|KEB'].qty, before - 300 / kebPrice, 'Ola har mindre')
near(db.holdings['CID2|KEB'].cost + db.holdings['CID1|KEB'].cost, 1000, 'kostprisen flyttes med')
eq(notified[#notified].number, '90000002', 'Kari fikk varsel')
eq(market(2).txs[1].kind, 'recv', 'Kari ser mottatt')
eq(market(2).txs[1].other, 'Ola Test', 'fra hvem')
eq(market(1).txs[1].other, 'Kari Test', 'til hvem')

-- Kursen: følger saldoen når pengene har stått et døgn, maks 5 % per oppdatering (MaxMove i denne delen)
local piz0 = db.stocks.PIZ.price
clock = clock + 600
setBalance('pizzathis', 500000)
Telefon.CryptoTick()
eq(db.stocks.PIZ.income, clock, 'inntekt registrert')
check(db.stocks.PIZ.price <= piz0 * 1.0041, 'nytt innskudd loefter ikke kursen med en gang')
piz0 = db.stocks.PIZ.price
clock = clock + 86400 + 600
Telefon.CryptoTick()
local piz1 = db.stocks.PIZ.price
check(piz1 > piz0 and piz1 <= piz0 * 1.05 + 0.01, 'etter et dogn stiger kursen, maks 5 %')
check(db.stocks.FRC.price >= 1 and db.stocks.FRC.price ~= Config.Crypto.Fruitcoin.start, 'Fruitcoin beveger seg')
local baw = 0
for _, p in ipairs(db.prices) do if p.sym == 'BAW' then baw = baw + 1 end end
eq(baw, 2, 'indeksen lagres hver oppdatering')
check(market(2).index.value ~= 1000, 'indeksen har flyttet seg')

-- Konkursfare og konkurs: 3 dager under null
setBalance('kebab', -100)
clock = clock + 600
local n0 = #notified
Telefon.CryptoTick()
eq(db.stocks.KEB.status, 'fare', 'konkursfare ved negativ saldo')
eq(stock(market(2), 'KEB').status, 'fare', 'appen viser konkursfare')
check(#notified == n0 + 2, 'begge eierne fikk varsel om konkursfare')
eq(notified[#notified].title, 'Konkursfare', 'varseltittel')
clock = clock + 600
Telefon.CryptoTick()
eq(#notified, n0 + 2, 'ikke nytt varsel mens den allerede er i fare')

for _ = 1, 3 do
    clock = clock + 86400
    setBalance('pizzathis', db.accounts.pizzathis + 1000)   -- Pizzathis tjener penger hver dag
    Telefon.CryptoTick()
end
eq(db.stocks.KEB.status, 'konkurs', 'konkurs etter 3 dager under null')
check(not db.holdings['CID1|KEB'] and not db.holdings['CID2|KEB'], 'eierne mistet aksjene')
eq(market(2).txs[1].kind, 'konkurs', 'konkurs i historikken')
eq(notified[#notified].title, 'Konkurs', 'varsel om konkurs')
check(not stock(market(2), 'KEB'), 'konkursaksjen er borte fra markedet')
r = call('cryptoTrade', 2, { sym = 'KEB', side = 'buy', amount = 100 })
check(r.error and r.error:find('konkurs'), 'kan ikke kjope konkursaksje')
eq(db.stocks.PIZ.status, 'ok', 'Pizzathis er fortsatt ok')

-- Tilbake på børsen når firmaet tjener penger igjen
clock = clock + 600
setBalance('kebab', 400)
Telefon.CryptoTick()
eq(db.stocks.KEB.status, 'ok', 'Kebab er tilbake pa bors')
check(stock(market(2), 'KEB'), 'og vises i markedet')

-- 14 dager uten inntekt
eq(db.stocks.OSL.status, 'ok', 'Oslo Taxi har bare vaert uten inntekt i 3 dager')
local wasDanger = false
for _ = 1, 11 do
    clock = clock + 86400
    setBalance('pizzathis', db.accounts.pizzathis + 1000)
    setBalance('kebab', db.accounts.kebab + 10)
    Telefon.CryptoTick()
    if db.stocks.OSL.status == 'fare' then wasDanger = true end
end
check(wasDanger, 'Oslo Taxi var i konkursfare etter 7 dager')
eq(db.stocks.OSL.status, 'konkurs', 'konkurs etter 14 dager uten inntekt')
eq(db.stocks.PIZ.status, 'ok', 'Pizzathis tjener og er ok')

-- Kurver
local pts = call('cryptoSeries', 2, { sym = 'PIZ', range = '1U' })
check(type(pts) == 'table' and #pts >= 2, 'kurve med punkter')
eq(pts[#pts], db.stocks.PIZ.price, 'kurven ender i dagens kurs')
eq(call('cryptoSeries', 2, { sym = 'PIZ', range = '7X' }), false, 'ugyldig periode')
check(#call('cryptoSeries', 2, { sym = 'BAW', range = 'Alt' }) >= 2, 'indekskurve')

-- Kurtasje og grense per aksje
Config.Crypto.Fee, Config.Crypto.MaxPosition = 1, 3000
kari.PlayerData.money.bank = 10000
local pizPrice = stock(market(2), 'PIZ').price
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'buy', amount = 1000 })
check(r.ok, 'kjop med kurtasje')
near(r.qty, 990 / pizPrice, 'aksjer for belopet minus 1 %')
eq(kari.PlayerData.money.bank, 9000, 'hele belopet trekkes')
check(market(2).maxTrade == Config.Crypto.MaxTrade and market(2).fee == 1, 'appen far grensene')
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'buy', amount = 2500 })
check(r.error and r.error:find('høyst'), 'grense per aksje')
r = call('cryptoTrade', 2, { sym = 'PIZ', side = 'sell', amount = 500 })
eq(r.payout, 495, 'salg gir belopet minus 1 %')
eq(kari.PlayerData.money.bank, 9495, 'utbetalt')

-- Pumping: penger som settes inn en kort stund loefter ikke kursen (grunnlaget er laveste saldo siste dogn)
Config.Crypto.Fee, Config.Crypto.MaxMove = 0, 0.02
local base0 = db.stocks.PIZ.price
for _ = 1, 200 do clock = clock + 600; Telefon.CryptoTick() end   -- lik saldo et helt dogn: kursen har funnet roen
local steady = db.stocks.PIZ.price
clock = clock + 600
setBalance('pizzathis', db.accounts.pizzathis + 50000000)
Telefon.CryptoTick()
check(db.stocks.PIZ.price <= steady * 1.005, 'innskudd i ett tick pumper ikke kursen')
check(math.abs(db.stocks.PIZ.price - steady) <= steady * 0.02 + 0.01, 'maks 2 % per oppdatering')
local _ = base0

print(('crypto_test: %d sjekker OK'):format(checks))
