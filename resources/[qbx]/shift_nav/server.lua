local QBCore = exports['qb-core']:GetCoreObject()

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

-- Sykehuskvitteringer utbetales sammen med bokføringen i én transaksjon.
-- Ingen nettverkshendelse: bare andre serverressurser kan bruke eksporten.
local hospitalReceiptLocks = {}
exports('DistributeHospitalReceipt', function(receiptId)
    receiptId = tonumber(receiptId)
    if not receiptId or receiptId % 1 ~= 0 or hospitalReceiptLocks[receiptId] then return false end
    hospitalReceiptLocks[receiptId] = true
    local ok, result = pcall(function()
        local receipt = MySQL.single.await('SELECT id, paid, distributed FROM shift_hospital_receipts WHERE id = ?', { receiptId })
        if not receipt or receipt.distributed > 0 or receipt.paid <= 0 then return false end
        local distribution = Config.Tax and Config.Tax.distribution
        if not distribution or distribution.enabled ~= true or #(distribution.accounts or {}) == 0 then return false end
        local percentSum = 0
        for _, account in ipairs(distribution.accounts) do
            local percent = tonumber(account.percent)
            if not percent or percent < 0 then return false end
            percentSum = percentSum + percent
        end
        if math.abs(percentSum - 100) > 0.001 then return false end
        local queries, used = {
            { query = 'UPDATE shift_hospital_receipts SET distributed = -paid WHERE id = ? AND distributed = 0', values = { receiptId } }
        }, 0
        for index, account in ipairs(distribution.accounts) do
            local amount = index == #distribution.accounts and receipt.paid - used
                or math.floor(receipt.paid * account.percent / 100)
            if amount > 0 then
                local destination = createSocietyAccount(account.job, account.label)
                if not destination or not destination.iban then return false end
                queries[#queries + 1] = { query = [[UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?
                    AND EXISTS (SELECT 1 FROM shift_hospital_receipts WHERE id = ? AND distributed = -paid)]],
                    values = { amount, destination.iban, receiptId } }
                queries[#queries + 1] = { query = [[INSERT INTO tgg_banking_transactions
                    (toIban, fromIban, cardId, playerId, transactionType, amount, description)
                    SELECT ?, NULL, NULL, ?, 'custom', ?, ? FROM shift_hospital_receipts
                    WHERE id = ? AND distributed = -paid]],
                    values = { destination.iban, 'shift_nav', amount, ('Sykehusinnsjekking – kvittering #%s'):format(receiptId), receiptId } }
                used = used + amount
            end
        end
        queries[#queries + 1] = { query = 'UPDATE shift_hospital_receipts SET distributed = paid WHERE id = ? AND distributed = -paid', values = { receiptId } }
        if not MySQL.transaction.await(queries) then return false end
        TriggerClientEvent('shift_banking:client:refresh', -1)
        return true
    end)
    hospitalReceiptLocks[receiptId] = nil
    return ok and result == true
end)

exports('SendPaycheckLog', function(message)
    sendWebhookLog(message)
end)

-- ============================================================
-- Jobbsøknader (flyttet inn fra sander-nav)
-- ============================================================

local jobAppCooldowns = {}
local JOB_APP_VALID_STATUSES = { pending = true, under_review = true, approved = true, rejected = true }

MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS job_applications (
            id INT AUTO_INCREMENT PRIMARY KEY,
            citizenid VARCHAR(50),
            job VARCHAR(50),
            name VARCHAR(100),
            info TEXT,
            submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])

    -- Status/notat-kolonner for behandling i shift_management
    MySQL.query([[
        ALTER TABLE job_applications
            ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'pending',
            ADD COLUMN IF NOT EXISTS notes TEXT NULL,
            ADD COLUMN IF NOT EXISTS reviewed_by VARCHAR(100) NULL,
            ADD COLUMN IF NOT EXISTS reviewed_at INT NULL
    ]])

    -- Tabellen ble opprinnelig importert fra en SQL-dump uten AUTO_INCREMENT/PRIMARY KEY
    -- på `id` ("Field 'id' doesn't have a default value" ved INSERT). CREATE TABLE IF NOT
    -- EXISTS er en no-op når tabellen alt fantes, så dette må rettes med en egen migrering.
    -- Sjekker faktisk skjema først, slik at vi ikke kjører ALTER (og logger feil) unødvendig
    -- ved hver ressursstart.
    local col = MySQL.single.await([[
        SELECT COLUMN_KEY, EXTRA FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_applications' AND COLUMN_NAME = 'id'
    ]])

    if col then
        if col.COLUMN_KEY ~= 'PRI' then
            MySQL.query.await('ALTER TABLE job_applications ADD PRIMARY KEY (id)')
        end

        if not (col.EXTRA or ''):find('auto_increment', 1, true) then
            MySQL.query('ALTER TABLE job_applications MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT')
        end
    end

    -- Boss-UI-et og getPendingApplicationCount filtrerer alltid på job (og ofte status med),
    -- men tabellen hadde ingen indeks for det utover PRIMARY KEY (id) — fullt table scan for
    -- hvert oppslag. Idempotent migrering siden tabellen kan ha eksistert fra før.
    local jobIndex = MySQL.single.await([[
        SELECT 1 FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_applications' AND INDEX_NAME = 'idx_job_applications_job_status'
    ]])

    if not jobIndex then
        MySQL.query('CREATE INDEX idx_job_applications_job_status ON job_applications (job, status)')
    end
end)

--- Sjekker at spilleren er boss for jobben søknaden gjelder
--- @param source number
--- @param job string
--- @return boolean
local function isJobBoss(source, job)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    if Player.PlayerData.job.name ~= job then return false end
    if GetResourceState('shift_management') == 'started' then
        return exports.shift_management:HasBossPermission(source, 'applications')
    end
    return Player.PlayerData.job.isboss == true
end

--- Henter spillerens faktiske LB-Phone-nummer (telefonen er item-basert her, IKKE det samme
--- som qbx_core sitt eget charinfo.phone-felt). Prøver den offisielle exporten først (håndterer
--- riktig telefon-item/metadata), faller tilbake til et direkte oppslag i phone_phones.
--- @param source number
--- @param citizenid string
--- @return string|nil
local function resolvePhoneNumber(source, citizenid)
    local ok, number = pcall(function()
        return exports[GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or 'lb-phone']:GetEquippedPhoneNumber(source)
    end)
    if ok and number then return number end

    local row = MySQL.single.await('SELECT phone_number FROM phone_phones WHERE owner_id = ? ORDER BY last_seen DESC LIMIT 1', { citizenid })
    return row and row.phone_number or nil
end

QBCore.Functions.CreateCallback('jobApp:server:getPhoneNumber', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    cb(Player and resolvePhoneNumber(source, Player.PlayerData.citizenid) or nil)
end)

--- Sender en varsling til spillerens LB-Phone. Ingen effekt hvis spilleren er offline eller
--- lb-phone ikke kjører.
--- @param playerId number server-id (source)
--- @param title string
--- @param content string
local function sendPhoneNotification(playerId, title, content)
    local phone = GetResourceState('shift_telefon') == 'started' and 'shift_telefon' or GetResourceState('lb-phone') == 'started' and 'lb-phone'
    if not playerId or not phone then return end

    pcall(function()
        exports[phone]:SendNotification(playerId, {
            app = 'Messages', -- gir varselet Meldinger-appens eget ikon i stedet for et generisk ikon
            title = title,
            content = content,
            sound = true,
        })
    end)
end

--- Validerer og renser svarene klienten sendte inn mot Config.ApplicationSettings.Questions,
--- slik at en manipulert klient ikke kan sende vilkårlige/uendelig lange felter til DB-en.
--- @param rawAnswers table
--- @return table|nil
local function sanitizeAnswers(rawAnswers)
    if type(rawAnswers) ~= 'table' then return nil end

    local byLabel = {}
    for _, qa in ipairs(rawAnswers) do
        if type(qa) == 'table' and type(qa.question) == 'string' then
            byLabel[qa.question] = qa.answer
        end
    end

    local sanitized = {}
    for _, question in ipairs(Config.ApplicationSettings.Questions) do
        local answer = byLabel[question.label]
        sanitized[#sanitized + 1] = {
            question = question.label,
            answer = tostring(answer or ''):sub(1, 1000)
        }
    end

    return sanitized
end

-- 📤 Spilleren sender søknad
RegisterServerEvent('jobApp:apply', function(job, info)
    local src = source
    local data = type(job) == 'string' and Config.Workplaces[job] or nil
    if not data then return end -- ukjent/forfalsket job-key, ikke en jobb som faktisk finnes

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local cid = Player.PlayerData.citizenid
    local char = Player.PlayerData.charinfo
    local name = ("%s %s"):format(char.firstname, char.lastname)

    -- ⏳ Cooldown-sjekk
    if Config.ApplicationSettings.Cooldown.enabled then
        if jobAppCooldowns[cid] and GetGameTimer() < jobAppCooldowns[cid] then
            TriggerClientEvent('ox_lib:notify', src, {
                description = 'Vent litt før du søker igjen.',
                type = 'error'
            })
            return
        end
        jobAppCooldowns[cid] = GetGameTimer() + Config.ApplicationSettings.Cooldown.time
    end

    local okDecode, rawAnswers = pcall(json.decode, info or '[]')
    local answers = okDecode and sanitizeAnswers(rawAnswers) or nil
    if not answers then return end

    -- Telefonnummeret skal alltid være spillerens eget LB-Phone-nummer, uansett hva klienten
    -- sendte inn (feltet er låst i UI-et, men serveren stoler aldri på klientverdier for dette).
    local phoneNumber = resolvePhoneNumber(src, cid)
    for _, qa in ipairs(answers) do
        if qa.question == 'Telefonnummer' then
            qa.answer = phoneNumber or ''
        end
    end

    local encodedInfo = json.encode(answers)

    -- 💾 Lagre til DB
    MySQL.insert('INSERT INTO job_applications (citizenid, job, name, info) VALUES (?, ?, ?, ?)', {
        cid, job, name, encodedInfo
    })

    sendPhoneNotification(src, data.label, 'Søknaden din er mottatt og venter på behandling.')

    -- 📣 Webhook
    if data.webhook then
        local fields = {}
        for _, qa in ipairs(answers) do
            fields[#fields + 1] = {
                name = qa.question,
                value = qa.answer ~= '' and qa.answer or 'Ingen svar'
            }
        end

        PerformHttpRequest(data.webhook, function() end, 'POST', json.encode({
            embeds = {{
                title = 'Ny søknad - ' .. data.label,
                color = 65280,
                fields = fields,
                footer = { text = 'Sendt via søknadssystemet' },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
            }}
        }), { ['Content-Type'] = 'application/json' })
    end
end)

-- 📥 Hent søknader for én jobb (brukes av shift_management sitt boss-UI)
QBCore.Functions.CreateCallback('jobApp:server:getApplicationsForJob', function(source, cb, job)
    if not isJobBoss(source, job) then
        cb(nil)
        return
    end

    MySQL.query('SELECT * FROM job_applications WHERE job = ? ORDER BY id DESC', { job }, function(result)
        for i = 1, #result do
            local success, decoded = pcall(json.decode, result[i].info or '[]')
            result[i].info = success and decoded or {}
        end
        cb(result)
    end)
end)

-- ✅ Sett status på en søknad (pending/under_review/approved/rejected)
--- @param applicationId number
--- @param status string
--- @param reason string|nil Påkrevd begrunnelse ved avslag, lagres i notes-feltet
RegisterServerEvent('jobApp:server:setStatus', function(applicationId, status, reason)
    local src = source
    if not JOB_APP_VALID_STATUSES[status] then return end

    if status == 'rejected' then
        reason = tostring(reason or ''):gsub('^%s+', ''):gsub('%s+$', '')
        if reason == '' then return end
    end

    MySQL.single('SELECT job, citizenid, status FROM job_applications WHERE id = ?', { applicationId }, function(row)
        if not row or not isJobBoss(src, row.job) then return end

        if row.status == 'approved' or row.status == 'rejected' then
            TriggerClientEvent('QBCore:Notify', src, 'Denne søknaden er allerede ferdigbehandlet og kan ikke endres.', 'error')
            return
        end

        local Player = QBCore.Functions.GetPlayer(src)
        local reviewer = Player and (Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname) or 'Ukjent'

        if status == 'rejected' then
            MySQL.update('UPDATE job_applications SET status = ?, notes = ?, reviewed_by = ?, reviewed_at = ? WHERE id = ?', {
                status, reason, reviewer, os.time(), applicationId
            })
        else
            MySQL.update('UPDATE job_applications SET status = ?, reviewed_by = ?, reviewed_at = ? WHERE id = ?', {
                status, reviewer, os.time(), applicationId
            })
        end

        if status ~= 'approved' and status ~= 'rejected' then return end

        local Applicant = QBCore.Functions.GetPlayerByCitizenId(row.citizenid)
        if not Applicant then return end

        local jobLabel = (Config.Workplaces[row.job] and Config.Workplaces[row.job].label) or row.job
        local message = status == 'approved'
            and 'Søknaden din er godkjent! Møt opp hos bedriften for intervju.'
            or ('Søknaden din ble avslått. Begrunnelse: %s'):format(reason)

        sendPhoneNotification(Applicant.PlayerData.source, jobLabel, message)
    end)
end)

-- 📝 Sett/oppdater notat på en søknad
RegisterServerEvent('jobApp:server:setNotes', function(applicationId, notes)
    local src = source

    MySQL.single('SELECT job FROM job_applications WHERE id = ?', { applicationId }, function(row)
        if not row or not isJobBoss(src, row.job) then return end

        MySQL.update('UPDATE job_applications SET notes = ? WHERE id = ?', {
            tostring(notes or ''):sub(1, 1000), applicationId
        })
    end)
end)
