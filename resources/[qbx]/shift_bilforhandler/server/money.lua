-- Firmakontoen. Skrives direkte i tgg_banking_accounts (atomisk: saldoen kan ikke
-- gå i minus), som shift-faktura. Bank-eksportene brukes bare som reserve:
-- getAccountMoney i banken kan ha gammel cache når andre ressurser skriver i tabellen.
Money = {}

local function accountRow(job)
    local rows = MySQL.query.await([[
        SELECT iban, balance FROM tgg_banking_accounts
        WHERE type = 'business' AND closed = 0 AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt DESC LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })
    return rows and rows[1]
end

local function export(name, ...)
    if GetResourceState('shift_banking') ~= 'started' then return nil end
    local args = { ... }
    local ok, result = pcall(function() return exports.shift_banking[name](table.unpack(args)) end)
    return ok and result or nil
end

local function logTransaction(iban, incoming, amount, text)
    if not iban then return end
    MySQL.insert([[
        INSERT INTO tgg_banking_transactions (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, ?, NULL, '', 'custom', ?, ?)
    ]], { incoming and iban or nil, incoming and nil or iban, amount, tostring(text or ''):sub(1, 255) })
end

---@return integer
function Money.balance(job)
    local row = accountRow(job)
    if row then return math.floor(tonumber(row.balance) or 0) end
    return math.floor(tonumber(export('GetSocietyAccountMoney', job)) or 0)
end

--- Trekker beløpet bare hvis det finnes nok penger.
---@return boolean
function Money.remove(job, amount, text)
    amount = math.floor(amount)
    if amount <= 0 then return true end
    local row = accountRow(job)
    if row then
        local changed = MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance - ? WHERE iban = ? AND balance >= ?', { amount, row.iban, amount })
        if (changed or 0) > 0 then logTransaction(row.iban, false, amount, text) return true end
        return false
    end
    if (tonumber(export('GetSocietyAccountMoney', job)) or 0) < amount then return false end
    return export('RemoveSocietyMoney', job, amount) ~= nil
end

function Money.add(job, amount, text)
    amount = math.floor(amount)
    if amount <= 0 then return true end
    local row = accountRow(job)
    if row then
        MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', { amount, row.iban })
        logTransaction(row.iban, true, amount, text)
        return true
    end
    return export('AddSocietyMoney', job, amount) ~= nil
end
