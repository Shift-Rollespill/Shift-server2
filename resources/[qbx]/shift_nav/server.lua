local function normalizeCid(cid)
    return type(cid) == 'string' and cid:upper() or nil
end

local function currentTaxYear()
    return tonumber(os.date('%Y'))
end

local function copySalaryConfig(jobName)
    local salary = {}
    local base = Config.Tax and Config.Tax.salary or {}

    for key, value in pairs(base) do
        salary[key] = value
    end

    local company = Config.Tax and Config.Tax.companies and Config.Tax.companies[jobName] or nil
    if type(company) == 'table' and type(company.salary) == 'table' then
        for key, value in pairs(company.salary) do
            salary[key] = value
        end
    end

    return salary
end

local function salaryTaxEnabled(jobName)
    if not Config.Tax or not Config.Tax.enabled then return false end

    local company = Config.Tax.companies and Config.Tax.companies[jobName] or nil
    if type(company) == 'table' and type(company.salary) == 'table' and company.salary.enabled ~= nil then
        return company.salary.enabled == true
    end

    return true
end

local function calculateMarginalTax(amount, previousGross, rules)
    amount = math.floor(tonumber(amount) or 0)
    previousGross = math.floor(tonumber(previousGross) or 0)
    if amount <= 0 then return 0 end

    local newGross = previousGross + amount
    local freeCardLimit = tonumber(rules.freeCardLimit) or 0
    local taxableStart = math.max(previousGross, freeCardLimit)
    local ordinaryTaxable = math.max(0, newGross - taxableStart)
    local tax = ordinaryTaxable * ((tonumber(rules.ordinaryIncomeTax) or 0) / 100)

    for _, bracket in ipairs(rules.brackets or {}) do
        local from = tonumber(bracket.from) or 0
        local to = tonumber(bracket.to) or math.huge
        local rate = tonumber(bracket.rate) or 0
        local lower = math.max(previousGross, from)
        local upper = math.min(newGross, to)

        if upper > lower then
            tax = tax + ((upper - lower) * (rate / 100))
        end
    end

    if tonumber(rules.halfTaxMonth) == tonumber(os.date('%m')) then
        tax = tax * (tonumber(rules.halfTaxMultiplier) or 0.5)
    end

    return math.floor(tax + 0.5)
end

local function revenueTax(jobName)
    if not Config.Tax or not Config.Tax.enabled then return 0.0 end

    local company = Config.Tax.companies and Config.Tax.companies[jobName] or nil
    if type(company) == 'table' and type(company.revenue) == 'table' then
        if company.revenue.enabled ~= true then return 0.0 end
        return tonumber(company.revenue.rate) or 0.0
    end

    if Config.Tax.revenue and Config.Tax.revenue.enabled then
        return tonumber(Config.Tax.revenue.defaultRate) or 0.0
    end

    return 0.0
end

local function validSociety(job)
    return type(job) == 'string' and job ~= ''
end

local societyAccountLocks = {}

local function societyOwnerId(job)
    if not validSociety(job) then return nil end
    if job:sub(1, 8) == 'society_' then return job:sub(9) end
    if job:sub(1, 8) == 'society:' then return job:sub(9) end
    return job
end

local function getDistributionAccountConfig(job)
    local distribution = Config.Tax and Config.Tax.distribution or nil
    if not distribution then return nil end

    for _, account in ipairs(distribution.accounts or {}) do
        if account.job == societyOwnerId(job) then
            return account
        end
    end

    return nil
end

local function acquireSocietyAccountLock(ownerId)
    while societyAccountLocks[ownerId] do
        Wait(0)
    end

    societyAccountLocks[ownerId] = true
end

local function releaseSocietyAccountLock(ownerId)
    societyAccountLocks[ownerId] = nil
end

local function getSocietyAccount(job)
    if not validSociety(job) then return nil end
    local ownerId = societyOwnerId(job)
    local accountConfig = getDistributionAccountConfig(job)
    local preferredIban = accountConfig and accountConfig.iban or nil

    local rows = MySQL.query.await([[
        SELECT iban, ownerId, balance
        FROM tgg_banking_accounts
        WHERE type = 'business'
          AND closed = 0
          AND (iban = ? OR ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY (iban = ?) DESC, (ownerId = ?) DESC, balance DESC, createdAt ASC
    ]], { preferredIban or '', ownerId, 'society_' .. ownerId, 'society:' .. ownerId, ownerId, preferredIban or '', ownerId })

    local account = rows and rows[1] or nil
    if account and account.iban and account.ownerId ~= ownerId then
        MySQL.update.await('UPDATE tgg_banking_accounts SET ownerId = ? WHERE iban = ?', {
            ownerId,
            account.iban
        })
        account.ownerId = ownerId
    end

    if account and rows and #rows > 1 then
        for index = 2, #rows do
            local duplicate = rows[index]
            local duplicateBalance = math.floor(tonumber(duplicate.balance) or 0)

            if duplicateBalance > 0 then
                MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', {
                    duplicateBalance,
                    account.iban
                })
            end

            MySQL.update.await('UPDATE tgg_banking_transactions SET toIban = ? WHERE toIban = ?', {
                account.iban,
                duplicate.iban
            })
            MySQL.update.await('UPDATE tgg_banking_transactions SET fromIban = ? WHERE fromIban = ?', {
                account.iban,
                duplicate.iban
            })
            MySQL.update.await('UPDATE tgg_banking_accounts SET balance = 0, closed = 1 WHERE iban = ?', {
                duplicate.iban
            })
        end
    end

    return account
end

local function createSocietyAccount(job, label)
    if not validSociety(job) then return nil end
    local ownerId = societyOwnerId(job)
    local accountConfig = getDistributionAccountConfig(job)
    local iban = accountConfig and accountConfig.iban or nil
    if type(iban) ~= 'string' or iban == '' then return getSocietyAccount(job) end

    acquireSocietyAccountLock(ownerId)

    local existing = getSocietyAccount(job)
    if existing then
        releaseSocietyAccountLock(ownerId)
        return existing
    end

    releaseSocietyAccountLock(ownerId)
    return nil
end

local function addSocietyMoney(job, label, amount, description)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end

    local account = createSocietyAccount(job, label)
    if not account or not account.iban then return false end

    MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', {
        amount,
        account.iban
    })

    MySQL.insert.await([[
        INSERT INTO tgg_banking_transactions
            (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, NULL, NULL, ?, 'custom', ?, ?)
    ]], {
        account.iban,
        'shift_nav',
        amount,
        tostring(description or 'Skattefordeling'):sub(1, 255)
    })

    return true
end

local function distributeTax(totalTax, sourceJob)
    totalTax = math.floor(tonumber(totalTax) or 0)
    local distribution = Config.Tax and Config.Tax.distribution or nil
    if totalTax <= 0 or not distribution or distribution.enabled ~= true then return {} end

    local accounts = distribution.accounts or {}
    local distributed = {}
    local used = 0

    for index, account in ipairs(accounts) do
        local percent = tonumber(account.percent) or 0
        local amount = index == #accounts
            and (totalTax - used)
            or math.floor(totalTax * (percent / 100))

        if amount > 0 and addSocietyMoney(account.job, account.label, amount, ('Skatt fra %s'):format(sourceJob or 'lønn')) then
            distributed[#distributed + 1] = {
                job = account.job,
                amount = amount
            }
            used = used + amount
        end
    end

    return distributed
end

local function cleanupTaxSocietyAccounts()
    local distribution = Config.Tax and Config.Tax.distribution or nil
    if not distribution or distribution.enabled ~= true then return end

    for _, account in ipairs(distribution.accounts or {}) do
        getSocietyAccount(account.job)
    end
end

local function sendWebhookLog(message)
    if not Config.Webhook.enabled or not Config.Webhook.url then return end

    PerformHttpRequest(Config.Webhook.url, function() end, 'POST', json.encode({
        username = Config.Webhook.name or 'NAV',
        embeds = {{
            title = 'Paycheck',
            description = message,
            color = Config.Webhook.color or 16777215,
            footer = { text = os.date('%Y-%m-%d %H:%M:%S') }
        }}
    }), { ['Content-Type'] = 'application/json' })
end

CreateThread(function()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS shift_lonn (
            citizenid VARCHAR(50) PRIMARY KEY,
            amount INT DEFAULT 0
        );
    ]])

    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS shift_nav (
            citizenid VARCHAR(50) PRIMARY KEY,
            amount INT DEFAULT 0
        );
    ]])

    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS shift_nav_tax (
            citizenid VARCHAR(50) NOT NULL,
            tax_year INT NOT NULL,
            gross_income INT DEFAULT 0,
            tax_paid INT DEFAULT 0,
            PRIMARY KEY (citizenid, tax_year)
        );
    ]])

    exports.oxmysql:execute([[
        INSERT INTO shift_nav (citizenid, amount)
        SELECT citizenid, amount FROM shift_lonn
        ON DUPLICATE KEY UPDATE shift_nav.amount = shift_nav.amount + VALUES(amount);
    ]])

    cleanupTaxSocietyAccounts()
end)

exports('AddToPaycheck', function(citizenid, amount)
    citizenid = normalizeCid(citizenid)
    amount = math.floor(tonumber(amount) or 0)
    if not citizenid or amount <= 0 then return false end

    exports.oxmysql:update(
        'INSERT INTO shift_nav (citizenid, amount) VALUES (?, ?) ON DUPLICATE KEY UPDATE amount = amount + ?',
        { citizenid, amount, amount }
    )

    return true
end)

exports('GetPaycheck', function(citizenid)
    citizenid = normalizeCid(citizenid)
    if not citizenid then return 0 end

    local result = exports.oxmysql:singleSync('SELECT amount FROM shift_nav WHERE citizenid = ?', { citizenid })
    return result and result.amount or 0
end)

exports('WithdrawPaycheck', function(citizenid)
    if not Config.PaycheckWithdraw.enabled then return 0 end

    citizenid = normalizeCid(citizenid)
    if not citizenid then return 0 end

    local result = exports.oxmysql:singleSync('SELECT amount FROM shift_nav WHERE citizenid = ?', { citizenid })
    local amount = result and result.amount or 0

    exports.oxmysql:update('UPDATE shift_nav SET amount = 0 WHERE citizenid = ?', { citizenid })
    return amount
end)

exports('CalculatePaycheck', function(citizenid, jobName, grossAmount)
    citizenid = normalizeCid(citizenid)
    local gross = math.floor(tonumber(grossAmount) or 0)
    if not citizenid or gross <= 0 then
        return { gross = 0, tax = 0, net = 0, taxRate = 0, yearGross = 0, yearTax = 0 }
    end

    local year = currentTaxYear()
    local row = exports.oxmysql:singleSync(
        'SELECT gross_income, tax_paid FROM shift_nav_tax WHERE citizenid = ? AND tax_year = ?',
        { citizenid, year }
    ) or {}

    local previousGross = math.floor(tonumber(row.gross_income) or 0)
    local previousTax = math.floor(tonumber(row.tax_paid) or 0)
    local tax = 0

    if salaryTaxEnabled(jobName) then
        tax = calculateMarginalTax(gross, previousGross, copySalaryConfig(jobName))
    end

    tax = math.min(tax, gross)
    local net = gross - tax

    exports.oxmysql:update(
        [[
            INSERT INTO shift_nav_tax (citizenid, tax_year, gross_income, tax_paid)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                gross_income = gross_income + VALUES(gross_income),
                tax_paid = tax_paid + VALUES(tax_paid)
        ]],
        { citizenid, year, gross, tax }
    )

    local distributedTax = distributeTax(tax, jobName)
    if #distributedTax > 0 then
        TriggerClientEvent('shift_banking:client:refresh', -1)
    end

    return {
        gross = gross,
        tax = tax,
        net = net,
        taxRate = gross > 0 and ((tax / gross) * 100) or 0,
        yearGross = previousGross + gross,
        yearTax = previousTax + tax,
        distributedTax = distributedTax
    }
end)

exports('GetPlayerSkatt', function(citizenid, jobName)
    citizenid = normalizeCid(citizenid)
    if not citizenid or not salaryTaxEnabled(jobName) then return 0.0 end

    local year = currentTaxYear()
    local row = exports.oxmysql:singleSync(
        'SELECT gross_income FROM shift_nav_tax WHERE citizenid = ? AND tax_year = ?',
        { citizenid, year }
    ) or {}

    return copySalaryConfig(jobName).ordinaryIncomeTax or 0.0, row.gross_income or 0
end)

exports('GetJobTax', function(jobName, taxType)
    if taxType == 'revenue' then
        return revenueTax(jobName)
    end

    if not salaryTaxEnabled(jobName) then return 0.0 end
    return tonumber(copySalaryConfig(jobName).ordinaryIncomeTax) or 0.0
end)

exports('GetRevenueTax', function(jobName)
    return revenueTax(jobName)
end)

exports('DistributeExternalTax', function(amount, sourceJob)
    local distributedTax = distributeTax(amount, sourceJob)

    if #distributedTax > 0 then
        TriggerClientEvent('shift_banking:client:refresh', -1)
    end

    return distributedTax
end)

exports('SendPaycheckLog', function(message)
    sendWebhookLog(message)
end)
