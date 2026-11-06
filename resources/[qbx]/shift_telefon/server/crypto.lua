-- shift_telefon - Crypto: aksjer på BAWSAQ. Hver bedrift på serveren er en aksje, pluss Fruitcoin.
-- Kursen følger snittet av firmaets saldo i banken (tgg_banking_accounts, lest rett fra databasen fordi
-- bufferen i banken ikke ser det andre ressurser skriver). Kjøp tar penger fra banken og selg gir penger
-- tilbake etter dagens kurs. Sjefer kan ikke kjøpe i eget firma, og man kan ikke sende aksjer til dem.
if not Telefon then return end

local C = Config.Crypto
local FRC = C.Fruitcoin
local INDEX = 'BAW'
local DAY = 86400
local DUST = 0.000001
local RANGES = { ['1T'] = 3600, ['1D'] = DAY, ['1U'] = 7 * DAY, ['1M'] = 30 * DAY, ['1Å'] = 365 * DAY, Alt = 0 }
local POINTS = 40

local stocks = {}       -- [sym] = { sym, job, name, color, price, status, balance, listed, lastIncome, negSince, change, spark }
local order = {}        -- symbolene i visningsrekkefølge
local index = { value = 1000.0, change = 0, spark = {} }
local busy, recent = {}, {}

local function round2(x) return math.floor(x * 100 + 0.5) / 100 end

local function companies()
    local out = {}
    for name, job in pairs(exports.qbx_core:GetJobs() or {}) do
        if job.type ~= 'leo' and job.type ~= 'ems' and not Config.HiddenBusinesses[name] and not C.Exclude[name] then
            local boss = false
            for _, g in pairs(job.grades or {}) do if g.isboss then boss = true break end end
            if boss then out[#out + 1] = { job = name, label = job.label or name } end
        end
    end
    table.sort(out, function(a, b) return a.job < b.job end)
    return out
end

local function balanceOf(job)
    local ok, res = pcall(MySQL.scalar.await,
        "SELECT COALESCE(SUM(balance), 0) FROM tgg_banking_accounts WHERE type = 'business' AND ownerId = ? AND closed = 0", { job })
    return ok and math.floor(tonumber(res) or 0) or 0
end

--- Kursen firmaet "fortjener" ut fra snittsaldoen. Kvadratroten gjør at store og små firma kan stå på samme børs.
local function target(avg, danger)
    if avg <= 0 then return 1 end
    local p = 10 + 2 * math.sqrt(avg)
    return danger and p * 0.6 or p
end

local function symbolFor(job, label)
    local fixed = C.Symbols[job]
    if fixed then return fixed[1], fixed[2] end
    local base = (label:upper():gsub('[^A-Z0-9]', '') .. 'XXX'):sub(1, 3)
    local sym, n = base, 1
    while stocks[sym] or sym == FRC.sym or sym == INDEX do sym = base:sub(1, 2) .. n n = n + 1 end
    return sym, '#9aa1a9'
end

local function cidOf(src)
    local p = exports.qbx_core:GetPlayer(src)
    return p and p.PlayerData.citizenid, p
end

local function nameOf(player)
    local c = player and player.PlayerData.charinfo or {}
    return (('%s %s'):format(c.firstname or '', c.lastname or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

--- Sjef i firmaet, enten i jobben man har på seg nå eller i en av de andre jobbene sine.
local function bossOf(player, job)
    if not job or not player then return false end
    local pd = player.PlayerData
    if pd.job and pd.job.name == job and pd.job.isboss then return true end
    local grade = pd.jobs and pd.jobs[job]
    if grade == nil then return false end
    local def = exports.qbx_core:GetJob(job)
    local g = def and def.grades and def.grades[grade]
    return g and g.isboss == true or false
end

local function numberOfCid(cid)
    return MySQL.scalar.await('SELECT number FROM telefon_phones WHERE first_owner = ? ORDER BY last_used DESC LIMIT 1', { cid })
end

local function notifyHolders(sym, title, body)
    for _, h in ipairs(MySQL.query.await('SELECT citizenid FROM telefon_holdings WHERE sym = ? AND qty > ?', { sym, DUST }) or {}) do
        local number = numberOfCid(h.citizenid)
        if number then Telefon.Notify(number, { app = 'crypto', title = title, body = body }) end
    end
end

---------------------------------------------------------------------------------------------------
-- Børsen
---------------------------------------------------------------------------------------------------

local function save(s)
    MySQL.update.await([[UPDATE telefon_stocks SET name = ?, price = ?, status = ?, balance = ?, listed_at = FROM_UNIXTIME(?),
        last_income = FROM_UNIXTIME(?), neg_since = FROM_UNIXTIME(NULLIF(?, 0)) WHERE sym = ?]],
        { s.name, s.price, s.status, s.balance, s.listed, s.lastIncome, s.negSince or 0, s.sym })
end

local function sortOrder()
    order = {}
    for sym in pairs(stocks) do order[#order + 1] = sym end
    table.sort(order, function(a, b)
        if a == FRC.sym or b == FRC.sym then return a == FRC.sym end
        return stocks[a].name:lower() < stocks[b].name:lower()
    end)
end

--- Leser aksjene fra databasen og legger til nye firma (og Fruitcoin) første gang.
local function sync()
    stocks = {}
    for _, r in ipairs(MySQL.query.await([[SELECT sym, job, name, color, price, status, balance, UNIX_TIMESTAMP(listed_at) AS listed,
        UNIX_TIMESTAMP(last_income) AS income, UNIX_TIMESTAMP(neg_since) AS neg FROM telefon_stocks]]) or {}) do
        stocks[r.sym] = {
            sym = r.sym, job = r.job, name = r.name, color = r.color, price = tonumber(r.price) or 10, status = r.status,
            balance = tonumber(r.balance) or 0, listed = tonumber(r.listed) or os.time(), lastIncome = tonumber(r.income) or os.time(),
            negSince = tonumber(r.neg), change = 0, spark = {},
        }
    end
    local now = os.time()
    local function add(sym, job, name, color, price, balance)
        MySQL.insert.await('INSERT INTO telefon_stocks (sym, job, name, color, price, balance) VALUES (?, ?, ?, ?, ?, ?)',
            { sym, job or '', name, color, price, balance })
        MySQL.insert.await('INSERT INTO telefon_stock_prices (sym, price, balance) VALUES (?, ?, ?)', { sym, price, balance })
        stocks[sym] = { sym = sym, job = job, name = name, color = color, price = price, status = 'ok', balance = balance,
            listed = now, lastIncome = now, change = 0, spark = {} }
    end
    if not stocks[FRC.sym] then add(FRC.sym, nil, FRC.name, FRC.color, FRC.start, 0) end
    for _, s in pairs(stocks) do if s.job == '' then s.job = nil end end

    local known = {}
    for _, s in pairs(stocks) do if s.job then known[s.job] = s end end
    for _, c in ipairs(companies()) do
        local s = known[c.job]
        if not s then
            local sym, color = symbolFor(c.job, c.label)
            local bal = balanceOf(c.job)
            add(sym, c.job, c.label, color, round2(target(bal, false)), bal)
        elseif s.name ~= c.label then
            s.name = c.label
            save(s)
        end
    end
    sortOrder()
end

local function gauss()
    return math.sqrt(-2 * math.log(math.max(math.random(), 1e-9))) * math.cos(2 * math.pi * math.random())
end

local function bankrupt(s)
    notifyHolders(s.sym, 'Konkurs', ('%s er konkurs. Aksjene dine er borte.'):format(s.name))
    MySQL.query.await([[INSERT INTO telefon_trades (citizenid, sym, kind, qty, amount)
        SELECT citizenid, sym, 'konkurs', qty, FLOOR(qty * ?) FROM telefon_holdings WHERE sym = ? AND qty > ?]], { s.price, s.sym, DUST })
    MySQL.update.await('DELETE FROM telefon_holdings WHERE sym = ?', { s.sym })
    s.status = 'konkurs'
end

--- Ny kurs for én aksje. Gir prosentendringen (for indeksen) eller nil hvis aksjen ikke er på børsen.
local function step(s, now)
    if not s.job then
        -- Fruitcoin: tilfeldig (ingen forventet gevinst, -sigma^2/2 i log), med et svakt drag mot startkursen
        -- sa den ikke driver bort over maneder. Draget var for sterkt for: under startkursen var det nesten
        -- sikker gevinst a kjope.
        local old = s.price
        local sigma = 0.02
        s.price = round2(math.max(1, old * math.exp(sigma * gauss() - sigma * sigma / 2 - 0.00002 * math.log(old / FRC.start))))
        return nil
    end

    local bal = balanceOf(s.job)
    local income = bal > s.balance
    s.balance = bal
    if income then s.lastIncome = now end
    if bal < 0 then s.negSince = s.negSince or now else s.negSince = nil end

    if s.status == 'konkurs' then
        if income and bal >= 0 then
            s.status, s.listed, s.price = 'ok', now, round2(target(bal, false))
        end
        return nil
    end

    local noIncome = (now - s.lastIncome) / DAY
    if (s.negSince and (now - s.negSince) / DAY >= C.BankruptNegative) or noIncome >= C.BankruptNoIncome then
        bankrupt(s)
        return nil
    end

    local danger = bal < 0 or noIncome >= C.DangerNoIncome
    local status = danger and 'fare' or 'ok'
    if status == 'fare' and s.status ~= 'fare' then
        notifyHolders(s.sym, 'Konkursfare', ('%s er i konkursfare.'):format(s.name))
    end
    s.status = status

    -- Kursen bygger på den laveste saldoen siste døgn, ikke snittet: penger som bare settes inn en kort
    -- stund (for å pumpe kursen og ta dem ut igjen) teller ikke før de har stått et helt døgn, og tas
    -- de ut, faller grunnlaget med en gang.
    local low = tonumber(MySQL.scalar.await('SELECT MIN(balance) FROM telefon_stock_prices WHERE sym = ? AND at >= NOW() - INTERVAL 1 DAY',
        { s.sym }))
    local base = low and math.min(low, bal) or bal
    local old = s.price
    local want = old + (target(base, danger) - old) * 0.15
    want = want * (1 + (math.random() - 0.5) * 0.008)
    local step = C.MaxMove or 0.02
    s.price = round2(math.max(1, math.min(old * (1 + step), math.max(old * (1 - step), want))))
    return (s.price - old) / old
end

--- Endring siste døgn og en liten kurve til listene.
local function refreshStats()
    local first = {}
    for _, r in ipairs(MySQL.query.await([[SELECT p.sym, p.price FROM telefon_stock_prices p JOIN (
        SELECT sym, MIN(id) AS id FROM telefon_stock_prices WHERE at >= NOW() - INTERVAL 1 DAY GROUP BY sym) f ON f.id = p.id]]) or {}) do
        first[r.sym] = tonumber(r.price)
    end
    local spark = {}
    for _, r in ipairs(MySQL.query.await([[SELECT sym, FLOOR(UNIX_TIMESTAMP(at) / 7200) AS b, AVG(price) AS p FROM telefon_stock_prices
        WHERE at >= NOW() - INTERVAL 1 DAY GROUP BY sym, b ORDER BY sym, b]]) or {}) do
        spark[r.sym] = spark[r.sym] or {}
        local list = spark[r.sym]
        list[#list + 1] = round2(tonumber(r.p) or 0)
    end
    for sym, s in pairs(stocks) do
        local f = first[sym]
        s.change = f and f > 0 and round2((s.price - f) / f * 100) or 0
        s.spark = spark[sym] or {}
        s.spark[#s.spark + 1] = s.price
    end
    local f = first[INDEX]
    index.change = f and f > 0 and round2((index.value - f) / f * 100) or 0
    index.spark = spark[INDEX] or {}
    index.spark[#index.spark + 1] = index.value
end

local lastPrune = 0
local function tick()
    local now = os.time()
    local moves = {}
    for _, sym in ipairs(order) do
        local s = stocks[sym]
        local move = step(s, now)
        if move then moves[#moves + 1] = move end
        save(s)
        if s.status ~= 'konkurs' then
            MySQL.insert.await('INSERT INTO telefon_stock_prices (sym, price, balance) VALUES (?, ?, ?)', { sym, s.price, s.balance })
        end
    end
    if #moves > 0 then
        local sum = 0
        for _, m in ipairs(moves) do sum = sum + m end
        index.value = round2(index.value * (1 + sum / #moves))
    end
    MySQL.insert.await('INSERT INTO telefon_stock_prices (sym, price, balance) VALUES (?, ?, 0)', { INDEX, index.value })
    if now - lastPrune > DAY then
        lastPrune = now
        MySQL.update.await('DELETE FROM telefon_stock_prices WHERE at < NOW() - INTERVAL ? DAY', { C.KeepDays })
    end
    refreshStats()
end

Telefon.CryptoTick = tick   -- testene og konsollkommandoen

CreateThread(function()
    while not Telefon.Ready do Wait(500) end
    sync()
    local last = MySQL.single.await('SELECT price, UNIX_TIMESTAMP(at) AS t FROM telefon_stock_prices WHERE sym = ? ORDER BY id DESC LIMIT 1', { INDEX })
    if last then index.value = tonumber(last.price) or 1000 end
    refreshStats()
    -- Fortsetter takten fra forrige gang, så en omstart ikke gir en ekstra kursendring.
    local since = last and os.time() - (tonumber(last.t) or 0) or C.Tick
    Wait(math.max(5, C.Tick - since) * 1000)
    while true do
        local ok, err = pcall(tick)
        if not ok then print(('^1[shift_telefon]^7 Crypto: %s'):format(err)) end
        Wait(C.Tick * 1000)
    end
end)

---------------------------------------------------------------------------------------------------
-- Appen
---------------------------------------------------------------------------------------------------

local function phone(src)
    local active = Telefon.Require(src)
    return active and active.unlocked and active or nil
end

local function view(s, player)
    return {
        sym = s.sym, name = s.name, color = s.color, price = s.price, change = s.change, spark = s.spark,
        status = s.status, own = bossOf(player, s.job),
    }
end

local function holdings(cid)
    local hold, avg = {}, {}
    for _, r in ipairs(MySQL.query.await('SELECT sym, qty, cost FROM telefon_holdings WHERE citizenid = ? AND qty > ?', { cid, DUST }) or {}) do
        local q = tonumber(r.qty) or 0
        hold[r.sym] = q
        avg[r.sym] = q > 0 and round2((tonumber(r.cost) or 0) / q) or 0
    end
    return hold, avg
end

local function history(cid)
    local out = {}
    for _, r in ipairs(MySQL.query.await([[SELECT id, sym, kind, qty, amount, other, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_trades
        WHERE citizenid = ? ORDER BY id DESC LIMIT 60]], { cid }) or {}) do
        out[#out + 1] = { id = r.id, kind = r.kind, sym = r.sym, name = stocks[r.sym] and stocks[r.sym].name or r.sym,
            qty = tonumber(r.qty) or 0, amount = tonumber(r.amount) or 0, other = r.other, ts = tonumber(r.ts) or 0 }
    end
    return out
end

local function state(src, player)
    local cid = player.PlayerData.citizenid
    local hold, avg = holdings(cid)
    local list = {}
    for _, sym in ipairs(order) do
        local s = stocks[sym]
        if s.status ~= 'konkurs' or hold[sym] then list[#list + 1] = view(s, player) end
    end
    return {
        stocks = list, index = index, hold = hold, avg = avg, txs = history(cid),
        bank = math.floor(tonumber(player.PlayerData.money and player.PlayerData.money.bank) or 0),
        -- Grensene appen må vite om, så «Maks» og gebyret stemmer med det serveren godtar.
        maxTrade = C.MaxTrade, fee = C.Fee or 0, maxPosition = C.MaxPosition,
    }
end

--- Kurtasjen på en handel (kroner, rundet opp). Pengene forsvinner fra økonomien.
local function feeOf(amount)
    return math.ceil(amount * (C.Fee or 0) / 100)
end

lib.callback.register('shift_telefon:cryptoMarket', function(src)
    if not phone(src) then return false end
    local _, player = cidOf(src)
    if not player then return false end
    return state(src, player)
end)

lib.callback.register('shift_telefon:cryptoSeries', function(src, data)
    if not phone(src) or type(data) ~= 'table' then return false end
    local s = stocks[data.sym] or (data.sym == INDEX and { sym = INDEX, price = index.value, listed = 0 }) or nil
    local span = RANGES[data.range]
    if not s or not span then return false end
    local now = os.time()
    local first = tonumber(MySQL.scalar.await('SELECT UNIX_TIMESTAMP(MIN(at)) FROM telefon_stock_prices WHERE sym = ?', { s.sym })) or now
    local from = math.max(span == 0 and 0 or now - span, s.listed or 0, first)
    local bucket = math.max(600, math.floor((now - from) / POINTS))
    local pts = {}
    for _, r in ipairs(MySQL.query.await([[SELECT FLOOR(UNIX_TIMESTAMP(at) / ?) AS b, AVG(price) AS p FROM telefon_stock_prices
        WHERE sym = ? AND at >= FROM_UNIXTIME(?) GROUP BY b ORDER BY b]], { bucket, s.sym, from }) or {}) do
        pts[#pts + 1] = round2(tonumber(r.p) or 0)
    end
    pts[#pts + 1] = s.price
    if #pts < 2 then pts[2] = pts[1] end
    return pts
end)

--- Låser spilleren mens en handel pågår, og maks 20 handler i minuttet.
local function guarded(cid, fn)
    if busy[cid] then return { error = 'Vent litt' } end
    local now, list = os.time(), recent[cid] or {}
    for i = #list, 1, -1 do if now - list[i] > 60 then table.remove(list, i) end end
    recent[cid] = list
    if #list >= 20 then return { error = 'For mange handler, vent litt' } end
    list[#list + 1] = now
    busy[cid] = true
    local ok, res = pcall(fn)
    busy[cid] = nil
    if not ok then print(('^1[shift_telefon]^7 Crypto: %s'):format(res)) return { error = 'Noe gikk galt' } end
    return res
end

local function amountOf(v)
    local n = math.floor(tonumber(v) or 0)
    return n >= 1 and n <= C.MaxTrade and n or nil
end

local function heldOf(cid, sym)
    local r = MySQL.single.await('SELECT qty, cost FROM telefon_holdings WHERE citizenid = ? AND sym = ?', { cid, sym })
    return r and tonumber(r.qty) or 0, r and tonumber(r.cost) or 0
end

local function addHolding(cid, sym, qty, cost)
    MySQL.query.await([[INSERT INTO telefon_holdings (citizenid, sym, qty, cost) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE qty = qty + VALUES(qty), cost = cost + VALUES(cost)]], { cid, sym, qty, cost })
end

--- Trekker fra (eller sletter når det er så godt som ingenting igjen).
local function takeHolding(cid, sym, qty, held, cost)
    if held - qty <= DUST then
        MySQL.update.await('DELETE FROM telefon_holdings WHERE citizenid = ? AND sym = ?', { cid, sym })
        return cost
    end
    local part = round2(cost * qty / held)
    MySQL.update.await('UPDATE telefon_holdings SET qty = qty - ?, cost = GREATEST(0, cost - ?) WHERE citizenid = ? AND sym = ?', { qty, part, cid, sym })
    return part
end

local function logTrade(cid, sym, kind, qty, amount, other)
    MySQL.insert.await('INSERT INTO telefon_trades (citizenid, sym, kind, qty, amount, other) VALUES (?, ?, ?, ?, ?, NULLIF(?, \'\'))',
        { cid, sym, kind, qty, amount, other or '' })
end

lib.callback.register('shift_telefon:cryptoTrade', function(src, data)
    if not phone(src) or type(data) ~= 'table' then return false end
    local cid, player = cidOf(src)
    local s = stocks[data.sym]
    local amount = amountOf(data.amount)
    if not cid or not s or not amount or (data.side ~= 'buy' and data.side ~= 'sell') then return { error = 'Ugyldig handel' } end
    if s.status == 'konkurs' then return { error = ('%s er konkurs'):format(s.name) } end

    local res = guarded(cid, function()
        if data.side == 'buy' then
            if bossOf(player, s.job) then return { error = 'Du kan ikke kjøpe aksjer i ditt eget firma' } end
            local owned = heldOf(cid, s.sym) * s.price
            if C.MaxPosition and owned + amount > C.MaxPosition then
                return { error = ('Du kan eie for høyst %d kr i én aksje'):format(C.MaxPosition) }
            end
            if not player.Functions.RemoveMoney('bank', amount, 'telefon:crypto') then return { error = 'Ikke nok penger' } end
            -- Kurtasjen trekkes fra beløpet: du betaler amount og får aksjer for amount - gebyr.
            local qty = (amount - feeOf(amount)) / s.price
            addHolding(cid, s.sym, qty, amount)
            logTrade(cid, s.sym, 'buy', qty, amount)
            if Telefon.BankLog then Telefon.BankLog(cid, 'out', -amount, 'Crypto', ('Kjøp av %s'):format(s.name)) end
            return { ok = true, qty = qty }
        end
        local held, cost = heldOf(cid, s.sym)
        local value = math.floor(held * s.price)
        if amount > value then return { error = 'Du eier ikke så mye' } end
        -- Selger man (nesten) alt, går alt, så det ikke blir småbiter igjen.
        local qty = (value - amount) < 1 and held or math.min(held, amount / s.price)
        takeHolding(cid, s.sym, qty, held, cost)
        -- Du selger aksjer verdt amount og får amount - kurtasje.
        local payout = amount - feeOf(amount)
        if payout > 0 then player.Functions.AddMoney('bank', payout, 'telefon:crypto') end
        logTrade(cid, s.sym, 'sell', qty, payout)
        if Telefon.BankLog then Telefon.BankLog(cid, 'in', payout, 'Crypto', ('Salg av %s'):format(s.name)) end
        return { ok = true, qty = qty, payout = payout }
    end)
    if res.ok then
        local p = exports.qbx_core:GetPlayer(src)
        if p then res.state = state(src, p) end
    end
    return res
end)

lib.callback.register('shift_telefon:cryptoSend', function(src, data)
    if not phone(src) or type(data) ~= 'table' then return false end
    local cid, player = cidOf(src)
    local s = stocks[data.sym]
    local amount = amountOf(data.amount)
    local target = tonumber(data.target)
    if not cid or not s or not amount or not target or target == src then return { error = 'Ugyldig sending' } end
    if s.status == 'konkurs' then return { error = ('%s er konkurs'):format(s.name) } end
    if not Telefon.IsNear(src, target) then return { error = 'Personen er ikke i nærheten lenger' } end
    local tcid, tplayer = cidOf(target)
    if not tcid then return { error = 'Ugyldig sending' } end
    if bossOf(tplayer, s.job) then return { error = 'Du kan ikke sende aksjer til sjefen i firmaet' } end

    local res = guarded(cid, function()
        local held, cost = heldOf(cid, s.sym)
        local value = math.floor(held * s.price)
        if amount > value then return { error = 'Du eier ikke så mye' } end
        local qty = (value - amount) < 1 and held or math.min(held, amount / s.price)
        local part = takeHolding(cid, s.sym, qty, held, cost)
        addHolding(tcid, s.sym, qty, part)
        local from, to = nameOf(player), nameOf(tplayer)
        logTrade(cid, s.sym, 'send', qty, amount, to)
        logTrade(tcid, s.sym, 'recv', qty, amount, from)
        local number = Telefon.NumberOf(target)
        if number then
            Telefon.Notify(number, { app = 'crypto', title = 'Crypto', body = ('%s sendte deg %s-aksjer'):format(from, s.name) })
        end
        return { ok = true, qty = qty, to = to }
    end)
    if res.ok then res.state = state(src, player) end
    return res
end)

-- Konsollen: "telefonkurs" kjører en kursoppdatering nå (for testing).
RegisterCommand('telefonkurs', function(src)
    if src ~= 0 then return end
    tick()
    for _, sym in ipairs(order) do
        local s = stocks[sym]
        print(('%-5s %-28s %12.2f  %-7s saldo %d'):format(sym, s.name, s.price, s.status, s.balance))
    end
end, true)
