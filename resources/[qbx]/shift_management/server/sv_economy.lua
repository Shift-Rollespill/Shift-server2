-- Bedriftsøkonomi: lønn fra bedriftskontoen, statlig påfyll for offentlige etater, hard konkurs
-- og startkapital (Config.Economy). qbx_core sin lønnsløkke (server/loops.lua) kaller PayWage
-- for hver lønning. Saldoen leses og skrives rett i tgg_banking_accounts med atomiske UPDATE-er,
-- som shift-faktura og shift_bilforhandler gjør: getAccountMoney i shift_banking har gammel cache
-- når andre ressurser skriver i tabellen.

local cfg = Config.Economy or {}
local publicJobs = cfg.publicJobs or {}
local bankruptcy = cfg.bankruptcy or {}
local states = {} -- [job] = { status = 'ok' | 'insolvent' | 'bankrupt', since = unix|nil, seeded = boolean }
local ready = promise.new()

Society = {}

local function accountRow(job)
    return MySQL.single.await([[
        SELECT iban, balance FROM tgg_banking_accounts
        WHERE type = 'business' AND closed = 0 AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt ASC LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })
end

local function jobLabel(job)
    local def = exports.qbx_core:GetJob(job)
    return def and def.label or job
end

-- Samme insert-med-nytt-forsøk som shift-faktura og ox_inventory bruker når kontoen mangler.
local function ensureAccount(job)
    local row = accountRow(job)
    if row then return row end
    for _ = 1, 10 do
        local inserted = MySQL.insert.await([[
            INSERT IGNORE INTO tgg_banking_accounts (iban, ownerId, name, type, balance, color, settings)
            VALUES (?, ?, ?, 'business', 0, '#00A8FF', ?)
        ]], { tostring(math.random(100000, 999999)), job, jobLabel(job), json.encode({ hideBalance = false }) })
        if inserted and inserted > 0 then break end
    end
    return accountRow(job)
end

local function logTransaction(iban, incoming, amount, text)
    MySQL.insert([[
        INSERT INTO tgg_banking_transactions (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, ?, NULL, 'shift_management', 'custom', ?, ?)
    ]], { incoming and iban or nil, not incoming and iban or nil, amount, tostring(text or ''):sub(1, 255) })
end

function Society.iban(job)
    local row = accountRow(job)
    return row and row.iban or nil
end

---@return integer
function Society.balance(job)
    local row = accountRow(job)
    return row and math.floor(tonumber(row.balance) or 0) or 0
end

--- Trekker beløpet bare hvis det finnes nok penger. Saldoen kan aldri gå i minus.
---@return boolean
function Society.remove(job, amount, text)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local row = accountRow(job)
    if not row then return false end
    local changed = MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance - ? WHERE iban = ? AND balance >= ?', { amount, row.iban, amount })
    if (changed or 0) < 1 then return false end
    logTransaction(row.iban, false, amount, text)
    return true
end

---@return boolean
function Society.add(job, amount, text)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return false end
    local row = ensureAccount(job)
    if not row then return false end
    MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', { amount, row.iban })
    logTransaction(row.iban, true, amount, text)
    return true
end

--- Setter saldoen til et fast beløp (admin). Differansen bokføres som en transaksjon.
local function setBalance(job, amount, text)
    local row = ensureAccount(job)
    if not row then return false end
    local diff = amount - math.floor(tonumber(row.balance) or 0)
    MySQL.update.await('UPDATE tgg_banking_accounts SET balance = ? WHERE iban = ?', { amount, row.iban })
    if diff ~= 0 then logTransaction(row.iban, diff > 0, math.abs(diff), text) end
    return true
end

-- ØKONOMISTATUS --------------------------------------------------------------

local function startCapital(job)
    local capital = cfg.startCapital or {}
    return math.floor(tonumber(capital[job] or capital.default) or 0)
end

local function saveState(job)
    local s = states[job]
    MySQL.update.await([[
        INSERT INTO shift_management_economy (job, status, since, seeded) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE status = VALUES(status), since = VALUES(since), seeded = VALUES(seeded)
    ]], { job, s.status, s.since, s.seeded and 1 or 0 })
end

local function setStatus(job, status, since)
    states[job].status, states[job].since = status, since
    saveState(job)
end

--- Gir startkapital én gang, første gang en privat bedrift dukker opp uten å være registrert.
local function seed(job)
    -- Settes før første await, så to samtidige kall ikke gir startkapital to ganger.
    states[job] = { status = 'ok', seeded = false }
    local amount, row = startCapital(job), ensureAccount(job)
    if row and amount > 0 then
        MySQL.update.await('UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', { amount, row.iban })
        logTransaction(row.iban, true, amount, 'Startkapital')
    end
    states[job].seeded = row ~= nil
    saveState(job)
end

local function getState(job)
    Citizen.Await(ready)
    if not states[job] then
        if publicJobs[job] then
            states[job] = { status = 'ok', seeded = true }
            saveState(job)
        else
            seed(job)
        end
    end
    return states[job]
end

--- Lønn for én lønning hvis alle ansatte er på jobb. En bedrift i betalingsproblemer er først
--- frisk igjen når den har råd til dette; ellers kunne en liten innbetaling nullstille fristen.
local function payroll(job)
    local def = exports.qbx_core:GetJob(job)
    if not def then return 0 end
    local total = 0
    for _, member in ipairs(exports.qbx_core:GetGroupMembers(job, 'job') or {}) do
        local grade = def.grades[tonumber(member.grade)]
        total = total + (grade and tonumber(grade.payment) or 0)
    end
    return total
end

local function graceSeconds()
    return math.floor((tonumber(bankruptcy.graceHours) or 48) * 3600)
end

local function hoursLeft(job)
    local s = states[job]
    if not s or s.status ~= 'insolvent' or not s.since then return nil end
    return math.max(0, math.ceil((s.since + graceSeconds() - os.time()) / 3600))
end

local function notify(src, text, kind)
    if src and src > 0 then exports.qbx_core:Notify(src, text, kind or 'inform', 12000) end
end

local function notifyJob(job, text, kind)
    for _, member in ipairs(exports.qbx_core:GetGroupMembers(job, 'job') or {}) do
        local player = exports.qbx_core:GetPlayerByCitizenId(member.citizenid)
        if player then notify(player.PlayerData.source, text, kind) end
    end
end

local function log(text)
    print(('^3[shift_management:økonomi]^0 %s'):format(text))
    TriggerEvent('qb-log:server:CreateLog', 'shift_management', 'Bedriftsøkonomi', 'orange', text)
end

local function declareBankrupt(job)
    setStatus(job, 'bankrupt', os.time())
    local label, removed = jobLabel(job), 0
    for _, member in ipairs(exports.qbx_core:GetGroupMembers(job, 'job') or {}) do
        local cid = member.citizenid
        local player = exports.qbx_core:GetPlayerByCitizenId(cid)
        if exports.qbx_core:RemovePlayerFromJob(cid, job) then
            removed = removed + 1
            SetAllowedBossSections(cid, job, {})
            TriggerEvent('shift_management:server:employmentEnded', cid, job)
            if player then
                notify(player.PlayerData.source, ('%s er slått konkurs. Du er ikke lenger ansatt der.'):format(label), 'error')
            end
        end
    end
    log(('%s (%s) er slått konkurs. %d ansatte sagt opp.'):format(label, job, removed))
end

-- LØNN -----------------------------------------------------------------------

--- Kalles av qbx_core for hver lønning. Trekker lønna fra bedriftskontoen.
--- Offentlige etater betales av staten når kontoen er tom. Private bedrifter som ikke klarer
--- lønna går i betalingsproblemer, og konkurs etter Config.Economy.bankruptcy.graceHours.
---@param job string
---@param amount number brutto lønn
---@param src? number spilleren som skal ha lønna (for varsel)
---@param name? string navnet i kontoutskriften
---@return boolean paid om lønna skal utbetales
local function payWage(job, amount, src, name)
    amount = math.floor(tonumber(amount) or 0)
    if type(job) ~= 'string' or amount <= 0 then return false end
    local text = ('Lønn: %s'):format(name or 'ansatt')
    local s = getState(job)

    if publicJobs[job] then
        if not Society.remove(job, amount, text) then
            MySQL.update('UPDATE shift_management_economy SET state_paid = state_paid + ? WHERE job = ?', { amount, job })
        end
        return true
    end

    if s.status == 'bankrupt' then
        notify(src, ('%s er konkurs og kan ikke betale lønn.'):format(jobLabel(job)), 'error')
        return false
    end

    if Society.remove(job, amount, text) then return true end

    if s.status ~= 'insolvent' then
        setStatus(job, 'insolvent', os.time())
        log(('%s (%s) klarte ikke lønna. Konkurs om %d timer uten innbetaling.'):format(jobLabel(job), job, hoursLeft(job)))
        if bankruptcy.enabled ~= false then
            notifyJob(job, ('%s har ikke penger til lønn. Settes det ikke inn penger innen %d timer, blir bedriften slått konkurs.'):format(jobLabel(job), hoursLeft(job)), 'error')
        else
            notifyJob(job, ('%s har ikke penger til lønn.'):format(jobLabel(job)), 'error')
        end
    elseif bankruptcy.enabled ~= false then
        notify(src, ('%s hadde ikke penger til lønna di. Konkurs om %d timer.'):format(jobLabel(job), hoursLeft(job)), 'error')
    else
        notify(src, ('%s hadde ikke penger til lønna di.'):format(jobLabel(job)), 'error')
    end
    return false
end

local function isBankrupt(job)
    return type(job) == 'string' and states[job] ~= nil and states[job].status == 'bankrupt'
end

local paycheckMinutes
local function payInterval()
    if paycheckMinutes == nil then
        local core = LoadResourceFile('qbx_core', 'config/server.lua') or ''
        paycheckMinutes = tonumber(core:match('paycheckTimeout%s*=%s*(%d+)')) or false
    end
    return paycheckMinutes or nil
end

--- Til sjefsmenyen og Firma-appen.
local function economyInfo(job)
    local s = getState(job)
    return {
        public = publicJobs[job] == true,
        status = publicJobs[job] and 'ok' or s.status,
        hoursLeft = hoursLeft(job),
        payroll = payroll(job),
        payEvery = payInterval(),
    }
end

IsBusinessBankrupt = isBankrupt
GetEconomyInfo = economyInfo
exports('PayWage', payWage)
exports('IsBankrupt', isBankrupt)
exports('GetBusinessStatus', function(job)
    if publicJobs[job] then return 'public' end
    return states[job] and states[job].status or 'ok'
end)
exports('GetEconomyInfo', economyInfo)

-- OPPSTART OG FRIST ----------------------------------------------------------

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_management_economy (
            job VARCHAR(50) PRIMARY KEY,
            status VARCHAR(16) NOT NULL DEFAULT 'ok',
            since INT NULL,
            seeded TINYINT(1) NOT NULL DEFAULT 0,
            state_paid BIGINT NOT NULL DEFAULT 0
        )
    ]])

    local rows = MySQL.query.await('SELECT job, status, since, seeded FROM shift_management_economy') or {}
    for _, row in ipairs(rows) do
        states[row.job] = { status = row.status, since = tonumber(row.since), seeded = tonumber(row.seeded) == 1 }
    end

    -- Første oppstart: bedrifter som alt har konto beholder saldoen sin og får ikke startkapital.
    -- Etter det får hver ny privat jobb (lagt til i jobs.lua) startkapital automatisk.
    local firstRun = #rows == 0
    for job in pairs(exports.qbx_core:GetJobs() or {}) do
        if not states[job] then
            if publicJobs[job] or (firstRun and accountRow(job)) then
                states[job] = { status = 'ok', seeded = true }
                saveState(job)
            else
                seed(job)
                log(('%s (%s) fikk %d kr i startkapital.'):format(jobLabel(job), job, startCapital(job)))
            end
        end
    end
    ready:resolve(true)
end)

CreateThread(function()
    Citizen.Await(ready)
    while true do
        Wait(math.max(1, tonumber(bankruptcy.checkMinutes) or 5) * 60000)
        for job, s in pairs(states) do
            if s.status == 'insolvent' then
                if Society.balance(job) >= payroll(job) then
                    setStatus(job, 'ok')
                    log(('%s (%s) har igjen råd til lønn.'):format(jobLabel(job), job))
                    notifyJob(job, ('%s har igjen penger til lønn. Konkursfristen er stoppet.'):format(jobLabel(job)), 'success')
                elseif bankruptcy.enabled ~= false and os.time() - (s.since or os.time()) >= graceSeconds() then
                    declareBankrupt(job)
                end
            end
        end
    end
end)

-- ADMINKOMMANDOER (ACE command.<navn>, group.admin har alle) ---------------

local function reply(src, text)
    if src == 0 then print(text) return end
    TriggerClientEvent('chat:addMessage', src, { color = { 0, 168, 255 }, args = { 'Økonomi', text } })
end

local function privateJob(job)
    return type(job) == 'string' and exports.qbx_core:GetJob(job) ~= nil and not publicJobs[job]
end

local statusText = { ok = 'OK', insolvent = 'BETALINGSPROBLEMER', bankrupt = 'KONKURS' }

RegisterCommand('bedrifter', function(src)
    Citizen.Await(ready)
    local jobs = {}
    for job in pairs(exports.qbx_core:GetJobs() or {}) do
        if not publicJobs[job] then jobs[#jobs + 1] = job end
    end
    table.sort(jobs)
    for _, job in ipairs(jobs) do
        local s = getState(job)
        local left = hoursLeft(job)
        reply(src, ('%s (%s): %s | saldo %d kr | lønn per runde %d kr%s'):format(
            jobLabel(job), job, statusText[s.status] or s.status, Society.balance(job), payroll(job),
            left and (' | konkurs om %d t'):format(left) or ''))
    end
end, true)

-- /startkapital <jobb> [beløp]  eller  /startkapital alle bekreft
RegisterCommand('startkapital', function(src, args)
    Citizen.Await(ready)
    local target, second = args[1], args[2]
    local jobs = {}
    if target == 'alle' then
        if second ~= 'bekreft' then
            reply(src, 'Dette setter saldoen til ALLE private bedrifter til startkapitalen i config. Skriv /startkapital alle bekreft')
            return
        end
        for job in pairs(exports.qbx_core:GetJobs() or {}) do
            if not publicJobs[job] then jobs[#jobs + 1] = job end
        end
    elseif privateJob(target) then
        jobs[1] = target
    else
        reply(src, 'Bruk: /startkapital <jobb> [beløp]  eller  /startkapital alle bekreft')
        return
    end

    local custom = target ~= 'alle' and tonumber(second) or nil
    if custom and (custom < 0 or custom > 1000000000) then reply(src, 'Ugyldig beløp.') return end
    for _, job in ipairs(jobs) do
        local amount = math.floor(custom or startCapital(job))
        getState(job)
        if setBalance(job, amount, 'Startkapital (admin)') then
            setStatus(job, 'ok')
            reply(src, ('%s: saldo satt til %d kr.'):format(jobLabel(job), amount))
            log(('%s satte saldoen til %s (%s) til %d kr.'):format(src == 0 and 'Konsollen' or GetPlayerName(src), jobLabel(job), job, amount))
        end
    end
end, true)

-- /gjenapne <jobb> [beløp] - gjenåpner en konkursrammet bedrift med startkapital.
RegisterCommand('gjenapne', function(src, args)
    Citizen.Await(ready)
    local job = args[1]
    if not privateJob(job) then reply(src, 'Bruk: /gjenapne <jobb> [beløp]') return end
    if getState(job).status ~= 'bankrupt' then reply(src, ('%s er ikke konkurs.'):format(jobLabel(job))) return end
    local amount = math.floor(tonumber(args[2]) or startCapital(job))
    if amount < 0 or amount > 1000000000 then reply(src, 'Ugyldig beløp.') return end
    if not setBalance(job, amount, 'Gjenåpnet med startkapital') then reply(src, 'Fant ikke bedriftskontoen.') return end
    setStatus(job, 'ok')
    reply(src, ('%s er gjenåpnet med %d kr. Ansett en sjef med /setjob.'):format(jobLabel(job), amount))
    log(('%s gjenåpnet %s (%s) med %d kr.'):format(src == 0 and 'Konsollen' or GetPlayerName(src), jobLabel(job), job, amount))
end, true)
