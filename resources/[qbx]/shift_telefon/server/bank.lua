-- shift_telefon - Mobilbank: telefonens egen bank. Erstatter shift-faktura.
-- Pengene er spillerens bankpenger i qbx_core; bedriftspenger ligger i tgg_banking_accounts og skrives
-- rett med SQL (bufferen i banken ser ikke det andre ressurser skriver, se Renewed-Banking).
-- Alt om hvem som gjør hva hentes på serveren: klienten sender aldri citizenid, bare hva den vil.
if not Telefon then return end

local B = Config.Bank
local DAY = 86400
local busy, recent = {}, {}

local function clip(v, max)
    if type(v) ~= 'string' then return '' end
    return (v:gsub('[%z\1-\31<>]', '')):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, max)
end

local function kr(n)
    return ('%s kr'):format(tostring(math.floor(n)):reverse():gsub('(%d%d%d)', '%1 '):reverse():gsub('^%s+', ''))
end

local function nameOf(player)
    local c = player and player.PlayerData.charinfo or {}
    return (('%s %s'):format(c.firstname or '', c.lastname or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function me(src)
    local active = Telefon.Require(src)
    if not active or not active.unlocked then return nil end
    local p = exports.qbx_core:GetPlayer(src)
    return p, p and p.PlayerData.citizenid
end

local function bankOf(player)
    return math.floor(tonumber(player.PlayerData.money and player.PlayerData.money.bank) or 0)
end

local function numberOfCid(cid)
    local p = exports.qbx_core:GetPlayerByCitizenId(cid)
    local n = p and p.PlayerData.source and Telefon.NumberOf(p.PlayerData.source)
    return n or MySQL.scalar.await('SELECT number FROM telefon_phones WHERE first_owner = ? ORDER BY last_used DESC LIMIT 1', { cid })
end

local function notifyCid(cid, title, body)
    local number = cid and numberOfCid(cid)
    if number then Telefon.Notify(number, { app = 'mobilbank', kind = 'bank', title = title, body = body }) end
end

--- Låser personen mens en handling pågår, og maks 20 handlinger i minuttet.
local function guarded(cid, fn)
    if busy[cid] then return { ok = false, msg = 'Vent litt' } end
    local now, list = os.time(), recent[cid] or {}
    for i = #list, 1, -1 do if now - list[i] > 60 then table.remove(list, i) end end
    recent[cid] = list
    if #list >= 20 then return { ok = false, msg = 'For mange forsøk, vent litt' } end
    list[#list + 1] = now
    busy[cid] = true
    local ok, res = pcall(fn)
    busy[cid] = nil
    if not ok then print(('^1[shift_telefon]^7 Mobilbank: %s'):format(res)) return { ok = false, msg = 'Banken svarer ikke' } end
    return res
end

---------------------------------------------------------------------------------------------------
-- Kontoutskrift
---------------------------------------------------------------------------------------------------

--- Skriver en linje i kontoutskriften. amount er positivt inn og negativt ut.
function Telefon.BankLog(cid, kind, amount, other, desc, ref)
    amount = math.floor(tonumber(amount) or 0)
    if not cid or amount == 0 then return end
    MySQL.insert('INSERT INTO telefon_bank_tx (citizenid, kind, amount, other, description, ref) VALUES (?, ?, ?, ?, ?, NULLIF(?, \'\'))',
        { cid, kind, amount, clip(other, 60), clip(desc, 120), ref or '' })
end

--- Hva en bankendring fra en annen ressurs heter i kontoutskriften.
local function describe(reason, add, player)
    local r = type(reason) == 'string' and reason or ''
    if r == 'shift-nav-paycheck' or r == 'paycheck' then
        local job = player.PlayerData.job
        return job and job.label and ('Lønn fra %s'):format(job.label) or 'Lønn', '', 'in'
    end
    if B.Reasons[r] then return B.Reasons[r], '', add and 'in' or 'out' end
    local shop = r:match('^shop:(.+)$')
    if shop then return shop, 'Kortbetaling', 'card' end
    if r == '' or r == 'unknown' then return add and 'Innskudd' or 'Uttak', '', add and 'in' or 'out' end
    local text = r:gsub('[%-_:]+', ' '):gsub('^%s+', ''):gsub('%s+$', '')
    return text:sub(1, 1):upper() .. text:sub(2), '', add and 'in' or 'out'
end

-- Alle endringer på bankkontoen kommer hit fra qbx_core. Det telefonen gjør selv (reason "telefon:...")
-- skrives med navn og melding der det skjer, så det ikke står to ganger.
AddEventHandler('QBCore:Server:OnMoneyChange', function(src, moneyType, amount, action, reason)
    if moneyType ~= 'bank' or (action ~= 'add' and action ~= 'remove') then return end
    if type(reason) == 'string' and reason:sub(1, 8) == 'telefon:' then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return end
    local p = exports.qbx_core:GetPlayer(src)
    if not p then return end
    local add = action == 'add'
    local other, desc, kind = describe(reason, add, p)
    Telefon.BankLog(p.PlayerData.citizenid, kind, add and amount or -amount, other, desc)
end)

---------------------------------------------------------------------------------------------------
-- Penger inn og ut
---------------------------------------------------------------------------------------------------

--- Bankpenger til en person, også når den er logget av.
local function addBank(cid, amount, reason)
    local p = exports.qbx_core:GetPlayerByCitizenId(cid)
    if p then return p.Functions.AddMoney('bank', amount, reason) end
    local n = MySQL.update.await([[UPDATE players SET money = JSON_SET(money, '$.bank', CAST(JSON_EXTRACT(money, '$.bank') AS SIGNED) + ?)
        WHERE citizenid = ?]], { amount, cid })
    return (n or 0) > 0
end

local function companyAccount(job)
    return MySQL.single.await([[SELECT iban, balance FROM tgg_banking_accounts WHERE type = 'business' AND closed = 0
        AND (ownerId IN (?, ?, ?) OR name = ?) ORDER BY balance DESC, createdAt DESC LIMIT 1]], { job, 'society_' .. job, 'society:' .. job, job })
end

local function ensureAccount(job, label)
    local acc = companyAccount(job)
    if acc then return acc end
    for _ = 1, 10 do
        local n = MySQL.insert.await([[INSERT IGNORE INTO tgg_banking_accounts (iban, ownerId, name, type, balance, color, settings)
            VALUES (?, ?, ?, 'business', 0, '#00A8FF', ?)]], { tostring(math.random(100000, 999999)), job, label or job, json.encode({ hideBalance = false }) })
        if n and n > 0 then break end
    end
    return companyAccount(job)
end

local function payCompany(job, label, amount, desc)
    local acc = ensureAccount(job, label)
    if not acc then return false end
    MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', { amount, acc.iban })
    MySQL.insert.await([[INSERT INTO tgg_banking_transactions (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, NULL, NULL, 'shift_telefon', 'custom', ?, ?)]], { acc.iban, amount, clip(desc, 255) })
    return true
end

local function playerRow(cid)
    return MySQL.single.await([[SELECT citizenid, JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.firstname')) AS firstname,
        JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.lastname')) AS lastname FROM players WHERE citizenid = ?]], { cid })
end

local function rowName(r)
    return (('%s %s'):format(r.firstname or '', r.lastname or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function amountOf(v)
    local n = math.floor(tonumber(v) or 0)
    return n >= 1 and n <= B.MaxAmount and n or nil
end

---------------------------------------------------------------------------------------------------
-- Fakturaer
---------------------------------------------------------------------------------------------------

local function canCompanyInvoice(player)
    local job = player.PlayerData.job
    if not job or not job.name or job.name == 'unemployed' or job.name == '' then return false end
    local min = B.CompanyInvoiceMinGrade[job.name]
    return not min or (job.grade and job.grade.level or 0) >= min
end

--- Forsinkelsesgebyret på en faktura nå (høyst like mye som fakturaen).
local function lateFee(amount, due)
    if not due or due == 0 then return 0 end
    local overdue = math.floor((os.time() - due) / DAY)
    if overdue < B.LateFee.GraceDays then return 0 end
    local steps = 1 + math.floor((overdue - B.LateFee.GraceDays) / B.LateFee.EscalateDays)
    return math.min(amount, math.floor(amount * steps * B.LateFee.Percent / 100))
end

--- Lager en faktura. d = { senderCid, senderName, senderJob, senderLabel, receiverCid, amount, description, dueDays }
local function createInvoice(d)
    local amount = amountOf(d.amount)
    if not amount then return { ok = false, msg = 'Ugyldig beløp' } end
    if type(d.receiverCid) ~= 'string' or d.receiverCid == '' then return { ok = false, msg = 'Ingen mottaker valgt' } end
    if d.receiverCid == d.senderCid then return { ok = false, msg = 'Du kan ikke sende faktura til deg selv' } end
    local row = playerRow(d.receiverCid)
    if not row then return { ok = false, msg = 'Fant ikke mottakeren' } end
    local days = tonumber(d.dueDays)
    local due = days and days > 0 and os.time() + math.floor(days) * DAY or 0
    local receiverName = rowName(row)
    local id = MySQL.insert.await([[INSERT INTO telefon_invoices (sender_cid, sender_name, sender_job, sender_label, receiver_cid, receiver_name,
        amount, description, due_at) VALUES (NULLIF(?, ''), ?, NULLIF(?, ''), NULLIF(?, ''), ?, ?, ?, ?, FROM_UNIXTIME(NULLIF(?, 0)))]],
        { d.senderCid or '', clip(d.senderName, 60), d.senderJob or '', clip(d.senderLabel, 60), d.receiverCid, receiverName, amount,
          clip(d.description, 120), due })
    if not id then return { ok = false, msg = 'Kunne ikke lage fakturaen' } end
    local from = d.senderJob and d.senderLabel or d.senderName
    notifyCid(d.receiverCid, d.senderJob and 'Ny faktura' or 'Betalingsforespørsel', ('%s · %s'):format(clip(from, 60), kr(amount)))
    return { ok = true, id = id }
end

--- Samme navn og data som shift-faktura sin export, så lb-tablet og andre kan sende bøter og fakturaer.
--- data = { senderType = 'company' | 'personal', senderCitizenId, senderName, senderJob, senderJobLabel,
---          receiverCitizenId, amount, description, dueDays }
exports('CreateInvoice', function(data)
    if type(data) ~= 'table' then return { ok = false, msg = 'Ugyldig fakturadata' } end
    local company = data.senderType == 'company' and type(data.senderJob) == 'string' and data.senderJob ~= ''
    return createInvoice({
        senderCid = data.senderCitizenId, senderName = data.senderName or data.senderJobLabel or 'Ukjent',
        senderJob = company and data.senderJob or nil, senderLabel = company and (data.senderJobLabel or data.senderJob) or nil,
        receiverCid = data.receiverCitizenId, amount = data.amount, description = data.description, dueDays = data.dueDays,
    })
end)

local function invoiceView(r, fee)
    return { id = r.id, from = r.sender_label or r.sender_name, to = r.receiver_name, company = r.sender_job ~= nil,
        amount = r.amount, fee = fee or 0, note = r.description or '', due = tonumber(r.due) or 0, status = r.status, ts = tonumber(r.ts) or 0 }
end

---------------------------------------------------------------------------------------------------
-- Appen
---------------------------------------------------------------------------------------------------

lib.callback.register('shift_telefon:bankInit', function(src)
    local p = me(src)
    if not p then return false end
    local job = p.PlayerData.job
    local out = { name = nameOf(p), balance = bankOf(p), canCompany = canCompanyInvoice(p), jobLabel = job and job.label or nil }
    if job and job.isboss and job.name ~= 'unemployed' then
        local acc = companyAccount(job.name)
        out.company = { label = job.label or job.name, balance = acc and math.floor(tonumber(acc.balance) or 0) or 0 }
    end
    return out
end)

lib.callback.register('shift_telefon:bankTx', function(src)
    local p, cid = me(src)
    if not p then return false end
    local out = {}
    for _, r in ipairs(MySQL.query.await([[SELECT id, kind, amount, other, description, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_bank_tx
        WHERE citizenid = ? ORDER BY id DESC LIMIT 150]], { cid }) or {}) do
        out[#out + 1] = { id = r.id, kind = r.kind, amount = tonumber(r.amount) or 0, other = r.other, desc = r.description, ts = tonumber(r.ts) or 0 }
    end
    return out
end)

lib.callback.register('shift_telefon:bankInvoices', function(src)
    local p, cid = me(src)
    if not p then return false end
    local received, sent = {}, {}
    for _, r in ipairs(MySQL.query.await([[SELECT id, sender_name, sender_job, sender_label, receiver_name, amount, description, status,
        UNIX_TIMESTAMP(due_at) AS due, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_invoices WHERE receiver_cid = ? AND status = 'pending'
        ORDER BY id DESC LIMIT 50]], { cid }) or {}) do
        received[#received + 1] = invoiceView(r, lateFee(r.amount, tonumber(r.due)))
    end
    for _, r in ipairs(MySQL.query.await([[SELECT id, sender_name, sender_job, sender_label, receiver_name, amount, description, status,
        UNIX_TIMESTAMP(due_at) AS due, UNIX_TIMESTAMP(created_at) AS ts FROM telefon_invoices WHERE sender_cid = ?
        ORDER BY id DESC LIMIT 20]], { cid }) or {}) do
        sent[#sent + 1] = invoiceView(r)
    end
    return { received = received, sent = sent }
end)

lib.callback.register('shift_telefon:bankSearch', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' then return false end
    local q = clip(data.query, 40):gsub('[%%_\\]', '')
    if #q < 2 then return {} end
    -- Telefonnummeret vises bare for folk du har lagret som kontakt. Ellers ble banksøket en
    -- telefonkatalog over alle på serveren (og et omvendt oppslag fra nummer til navn).
    local mine = Telefon.Require(src)
    local myNumber = mine and mine.number
    local function knownNumber(otherCid)
        local n = numberOfCid(otherCid)
        if not n or not myNumber then return '' end
        return MySQL.scalar.await('SELECT 1 FROM telefon_contacts WHERE owner = ? AND number = ? LIMIT 1', { myNumber, n }) and n or ''
    end
    local out, seen = {}, { [cid] = true }
    local function add(r)
        if seen[r.citizenid] or #out >= 10 then return end
        seen[r.citizenid] = true
        out[#out + 1] = { id = r.citizenid, name = rowName(r), phone = knownNumber(r.citizenid) }
    end
    for _, r in ipairs(MySQL.query.await([[SELECT citizenid, JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.firstname')) AS firstname,
        JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.lastname')) AS lastname FROM players
        WHERE CONCAT(JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.firstname')), ' ', JSON_UNQUOTE(JSON_EXTRACT(charinfo, '$.lastname'))) LIKE ? LIMIT 12]],
        { '%' .. q .. '%' }) or {}) do add(r) end
    -- Søk på nummer: bare blant dine egne kontakter.
    local digits = q:gsub('%D', '')
    if #digits >= 3 and myNumber then
        for _, r in ipairs(MySQL.query.await([[SELECT p.citizenid, JSON_UNQUOTE(JSON_EXTRACT(p.charinfo, '$.firstname')) AS firstname,
            JSON_UNQUOTE(JSON_EXTRACT(p.charinfo, '$.lastname')) AS lastname FROM telefon_contacts c
            JOIN telefon_phones t ON t.number = c.number JOIN players p ON p.citizenid = t.first_owner
            WHERE c.owner = ? AND c.number LIKE ? LIMIT 12]], { myNumber, '%' .. digits .. '%' }) or {}) do add(r) end
    end
    return out
end)

--- Gebyret for en overføring, eller nil og en feilmelding hvis den er over grensen for året.
local function transferFee(cid, to, amount)
    local sent24 = tonumber(MySQL.scalar.await([[SELECT COALESCE(SUM(-amount), 0) FROM telefon_bank_tx WHERE citizenid = ? AND kind = 'send'
        AND ref = ? AND created_at >= NOW() - INTERVAL 1 DAY]], { cid, to })) or 0
    local sentYear = tonumber(MySQL.scalar.await([[SELECT COALESCE(SUM(-amount), 0) FROM telefon_bank_tx WHERE citizenid = ? AND kind = 'send'
        AND created_at >= NOW() - INTERVAL 365 DAY]], { cid })) or 0
    if sentYear + amount > B.YearlyLimit then
        return nil, ('Du kan ikke sende mer enn %s på et år'):format(kr(B.YearlyLimit))
    end
    if sent24 + amount > B.FreeLimit24h then return math.ceil(amount * B.FeePercent / 100) end
    return 0
end

lib.callback.register('shift_telefon:bankSend', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' then return false end
    local amount, to = amountOf(data.amount), data.to
    if not amount then return { ok = false, msg = 'Ugyldig beløp' } end
    if type(to) ~= 'string' or to == cid then return { ok = false, msg = 'Velg en mottaker' } end
    return guarded(cid, function()
        local row = playerRow(to)
        if not row then return { ok = false, msg = 'Fant ikke mottakeren' } end
        local fee, err = transferFee(cid, to, amount)
        if not fee then return { ok = false, msg = err } end
        if not p.Functions.RemoveMoney('bank', amount + fee, 'telefon:overforing') then return { ok = false, msg = 'Ikke nok penger på kontoen' } end
        if not addBank(to, amount, 'telefon:overforing') then
            p.Functions.AddMoney('bank', amount + fee, 'telefon:overforing')
            return { ok = false, msg = 'Overføringen feilet' }
        end
        local msg, from, toName = clip(data.msg, 120), nameOf(p), rowName(row)
        Telefon.BankLog(cid, 'send', -amount, toName, msg, to)
        if fee > 0 then Telefon.BankLog(cid, 'out', -fee, 'Mobilbank', 'Gebyr for overføring') end
        Telefon.BankLog(to, 'recv', amount, from, msg, cid)
        notifyCid(to, 'Mobilbank', ('%s sendte deg %s'):format(from, kr(amount)))
        return { ok = true, fee = fee, balance = bankOf(p) }
    end)
end)

lib.callback.register('shift_telefon:bankPay', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' then return false end
    local id = tonumber(data.id)
    if not id then return { ok = false, msg = 'Fant ikke fakturaen' } end
    return guarded(cid, function()
        local inv = MySQL.single.await([[SELECT id, sender_cid, sender_name, sender_job, sender_label, amount, description, UNIX_TIMESTAMP(due_at) AS due
            FROM telefon_invoices WHERE id = ? AND receiver_cid = ? AND status = 'pending']], { id, cid })
        if not inv then return { ok = false, msg = 'Fakturaen er allerede betalt eller finnes ikke' } end
        local fee = lateFee(inv.amount, tonumber(inv.due))
        local total = inv.amount + fee
        if not p.Functions.RemoveMoney('bank', total, 'telefon:faktura') then return { ok = false, msg = 'Ikke nok penger på kontoen', fee = fee } end
        MySQL.update.await("UPDATE telefon_invoices SET status = 'paid', paid_amount = ?, paid_at = NOW() WHERE id = ?", { total, id })

        local payer = nameOf(p)
        local from = inv.sender_label or inv.sender_name
        local text = ('Faktura #%d%s'):format(id, inv.description ~= '' and (' · ' .. inv.description) or '')
        if inv.sender_job then
            payCompany(inv.sender_job, inv.sender_label, total, ('%s fra %s'):format(text, payer))
        elseif inv.sender_cid then
            addBank(inv.sender_cid, total, 'telefon:faktura')
            Telefon.BankLog(inv.sender_cid, 'in', total, payer, text, cid)
        end
        Telefon.BankLog(cid, 'invoice', -total, from, fee > 0 and (text .. (' · gebyr %s'):format(kr(fee))) or text)
        if inv.sender_cid then notifyCid(inv.sender_cid, 'Faktura betalt', ('%s betalte %s'):format(payer, kr(total))) end
        return { ok = true, fee = fee, balance = bankOf(p) }
    end)
end)

-- Mottakeren kan avvise en betalingsforespørsel fra en person, men ikke en faktura fra en bedrift.
lib.callback.register('shift_telefon:bankDecline', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' or not tonumber(data.id) then return false end
    local inv = MySQL.single.await("SELECT id, sender_cid, amount FROM telefon_invoices WHERE id = ? AND receiver_cid = ? AND status = 'pending' AND sender_job IS NULL",
        { tonumber(data.id), cid })
    if not inv then return { ok = false, msg = 'Denne kan ikke avvises' } end
    MySQL.update.await("UPDATE telefon_invoices SET status = 'declined' WHERE id = ?", { inv.id })
    if inv.sender_cid then notifyCid(inv.sender_cid, 'Mobilbank', ('%s avviste forespørselen på %s'):format(nameOf(p), kr(inv.amount))) end
    return { ok = true }
end)

-- Den som sendte fakturaen kan trekke den tilbake så lenge den ikke er betalt.
lib.callback.register('shift_telefon:bankCancel', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' or not tonumber(data.id) then return false end
    local n = MySQL.update.await("UPDATE telefon_invoices SET status = 'cancelled' WHERE id = ? AND sender_cid = ? AND status = 'pending'", { tonumber(data.id), cid })
    return { ok = (n or 0) > 0, msg = (n or 0) > 0 and nil or 'Fakturaen er allerede betalt' }
end)

lib.callback.register('shift_telefon:bankInvoice', function(src, data)
    local p, cid = me(src)
    if not p or type(data) ~= 'table' then return false end
    local job = p.PlayerData.job
    local company = data.company == true
    if company and not canCompanyInvoice(p) then return { ok = false, msg = 'Du kan ikke sende faktura fra bedriften' } end
    local days = tonumber(data.days) or 0
    if days ~= 0 and days ~= 7 and days ~= 14 then days = 0 end
    return guarded(cid, function()
        return createInvoice({
            senderCid = cid, senderName = nameOf(p), senderJob = company and job.name or nil, senderLabel = company and (job.label or job.name) or nil,
            receiverCid = data.to, amount = data.amount, description = data.desc, dueDays = days,
        })
    end)
end)

-- Rydder gammel kontoutskrift én gang i døgnet. Overføringer beholdes et år (grensen for året).
CreateThread(function()
    while not Telefon.Ready do Wait(1000) end
    while true do
        MySQL.update.await("DELETE FROM telefon_bank_tx WHERE created_at < NOW() - INTERVAL ? DAY AND kind NOT IN ('send', 'recv')", { B.KeepDays })
        MySQL.update.await("DELETE FROM telefon_bank_tx WHERE created_at < NOW() - INTERVAL 370 DAY")
        Wait(DAY * 1000)
    end
end)
