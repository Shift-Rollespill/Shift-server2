local QBCore = exports['qb-core']:GetCoreObject()

function ExploitBan(id, reason)
    MySQL.insert('INSERT INTO bans (name, license, discord, ip, reason, expire, bannedby) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        GetPlayerName(id),
        QBCore.Functions.GetIdentifier(id, 'license'),
        QBCore.Functions.GetIdentifier(id, 'discord'),
        QBCore.Functions.GetIdentifier(id, 'ip'),
        reason,
        2147483647,
        'qb-management'
    })
    TriggerEvent('qb-log:server:CreateLog', 'bans', 'Player Banned', 'red', string.format('%s was banned by %s for %s', GetPlayerName(id), 'qb-management', reason), true)
    DropPlayer(id, 'You were permanently banned by the server for: Exploiting')
end

--- Henter alle ansatte (online og offline) for en gitt jobb
--- @param jobname string
--- @param cb fun(employees: table[])
local function getEmployeesForJob(jobname, cb)
    local employees = {}
    local players = MySQL.query.await("SELECT citizenid FROM `players` WHERE `job` LIKE ?", { '%' .. jobname .. '%' })

    if players and players[1] then
        for _, value in pairs(players) do
            local Target = QBCore.Functions.GetPlayerByCitizenId(value.citizenid) or QBCore.Functions.GetOfflinePlayerByCitizenId(value.citizenid)

            if Target and Target.PlayerData.job.name == jobname then
                local isOnline = Target.PlayerData.source ~= nil
                employees[#employees + 1] = {
                    citizenid = Target.PlayerData.citizenid,
                    empSource = Target.PlayerData.citizenid,
                    name = Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname,
                    gender = Target.PlayerData.charinfo.gender,
                    grade = Target.PlayerData.job.grade,
                    payment = Target.PlayerData.job.payment or 0,
                    isboss = Target.PlayerData.job.isboss,
                    online = isOnline,
                    onduty = isOnline and Target.PlayerData.job.onduty == true,
                }
            end
        end
        table.sort(employees, function(a, b)
            return a.grade.level > b.grade.level
        end)
    end

    cb(employees)
end

-- Autoritativ tilgangssjekk før NUI-en i det hele tatt åpnes på klienten (se cl_boss.lua)
QBCore.Functions.CreateCallback('shift_management:server:canOpenBossMenu', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    cb(HasBossPermission(Player))
end)

-- Get Employees
QBCore.Functions.CreateCallback('qb-bossmenu:server:GetEmployees', function(source, cb, jobname)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not HasBossPermission(Player, 'employees') then
        cb({})
        return
    end

    -- Bossen kan kun hente ansatte i egen jobb; hindrer også SQL-injeksjon via jobname
    getEmployeesForJob(Player.PlayerData.job.name, cb)
end)

RegisterNetEvent('qb-bossmenu:server:RegisterStash', function(stashId)
    local src = source
    if not stashId then return end

    -- Kun boss kan registrere bedriftslager, og kun for egen jobb
    local Player = QBCore.Functions.GetPlayer(src)
    if not HasBossPermission(Player, 'settings') then return end

    if stashId ~= 'boss_' .. Player.PlayerData.job.name then return end
    exports.ox_inventory:RegisterStash(stashId, 'Bedriftslager', 50, 200000, false, {[Player.PlayerData.job.name] = 0})
end)

-- Alle personalhandlinger returnerer serverens faktiske resultat til menyen.
local function employee(cid)
    if type(cid) ~= 'string' or #cid > 50 then return end
    return QBCore.Functions.GetPlayerByCitizenId(cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(cid)
end
local function gradeAllowed(actor, grade)
    local job = exports.qbx_core:GetJob(actor.PlayerData.job.name)
    return grade and grade >= 0 and grade % 1 == 0 and grade < actor.PlayerData.job.grade.level
        and job and job.grades[grade]
end
local function gradeUpdate(src, data)
    local actor = QBCore.Functions.GetPlayer(src)
    if type(data) ~= 'table' or not HasBossPermission(actor, 'employees') then return {ok=false, message='Ingen tilgang.'} end
    local target = employee(data.cid)
    local grade = tonumber(data.grade)
    if not CanManageEmployee(actor, target) or not gradeAllowed(actor, grade) then
        return {ok=false, message='Du kan bare endre lavere rangerte ansatte i egen jobb og tildele grader under din egen.'}
    end
    local previousSections = GetAllowedBossSections(data.cid, actor.PlayerData.job.name)
    local wasOnDuty = target.PlayerData.job.onduty
    if not exports.qbx_core:SetJob(data.cid, actor.PlayerData.job.name, grade) then
        return {ok=false, message='Graden kunne ikke oppdateres.'}
    end
    SetAllowedBossSections(data.cid, actor.PlayerData.job.name, previousSections)
    if target.PlayerData.source then TriggerClientEvent('shift_management:client:accessChanged', target.PlayerData.source) end
    if target.PlayerData.source then exports.qbx_core:SetJobDuty(target.PlayerData.source, wasOnDuty) end
    return {ok=true, message='Grad oppdatert.'}
end
local function fireEmployee(src, cid)
    local actor = QBCore.Functions.GetPlayer(src)
    local target = employee(cid)
    if not HasBossPermission(actor, 'employees') or not CanManageEmployee(actor, target) then
        return {ok=false, message='Du kan bare si opp lavere rangerte ansatte i egen jobb.'}
    end
    -- Fjern også jobbmedlemskapet i Qbox, ellers kan den oppsagte bytte tilbake til jobben.
    if not exports.qbx_core:RemovePlayerFromJob(cid, actor.PlayerData.job.name) then
        return {ok=false, message='Oppsigelsen kunne ikke lagres.'}
    end
    exports.qbx_core:SetPlayerPrimaryJob(cid, 'unemployed')
    SetAllowedBossSections(cid, actor.PlayerData.job.name, {})
    TriggerEvent('shift_management:server:employmentEnded', cid, actor.PlayerData.job.name)
    return {ok=true, message='Ansatt sagt opp.'}
end
local function registerAction(name, handler)
    QBCore.Functions.CreateCallback(name, function(src, cb, ...) cb(handler(src, ...)) end)
    RegisterNetEvent(name, function(...)
        local result = handler(source, ...)
        TriggerClientEvent('QBCore:Notify', source, result.message, result.ok and 'success' or 'error')
    end)
end
registerAction('qb-bossmenu:server:GradeUpdate', gradeUpdate)
registerAction('qb-bossmenu:server:FireEmployee', fireEmployee)

--- Henter grader direkte fra qbx_core (IKKE via qb-core-broens Shared.Jobs, som kun er et
--- øyeblikksbilde tatt idet qbx_core startet og ikke oppdateres om jobber endres i etterkant).
--- @param jobname string
--- @return table[] grades { level, name, isboss, payment }
local function getJobGrades(jobname)
    local job = exports.qbx_core:GetJob(jobname)
    local grades = {}
    if not job or not job.grades then return grades end

    for level, grade in pairs(job.grades) do
        grades[#grades + 1] = { level = tonumber(level), name = grade.name, isboss = grade.isboss == true, payment = grade.payment or 0 }
    end
    table.sort(grades, function(a, b) return a.level < b.level end)
    return grades
end

-- List grades for own job (brukes til grad-nedtrekk i UI)
QBCore.Functions.CreateCallback('qb-bossmenu:server:GetGrades', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if not HasBossPermission(Player, 'employees') then
        cb({})
        return
    end

    local grades = {}
    for _, grade in ipairs(getJobGrades(Player.PlayerData.job.name)) do
        if grade.level < Player.PlayerData.job.grade.level then grades[#grades+1] = grade end
    end
    cb(grades)
end)

local function hireEmployee(src, recruit, grade)
    local actor = QBCore.Functions.GetPlayer(src)
    local target = QBCore.Functions.GetPlayer(tonumber(recruit))
    grade = tonumber(grade)
    if not HasBossPermission(actor, 'employees') or not gradeAllowed(actor, grade) then
        return {ok=false, message='Velg en gyldig grad under din egen.'}
    end
    if not target or target.PlayerData.citizenid == actor.PlayerData.citizenid
        or (target.PlayerData.job.name == actor.PlayerData.job.name and not CanManageEmployee(actor, target)) then
        return {ok=false, message='Denne personen kan ikke ansettes av deg.'}
    end
    local ped, targetPed = GetPlayerPed(src), GetPlayerPed(target.PlayerData.source)
    if ped == 0 or targetPed == 0 or GetPlayerRoutingBucket(src) ~= GetPlayerRoutingBucket(target.PlayerData.source)
        or #(GetEntityCoords(ped)-GetEntityCoords(targetPed)) > 10.0 then
        return {ok=false, message='Personen må være i nærheten (maks 10 meter).'}
    end
    local newEmployment = target.PlayerData.job.name ~= actor.PlayerData.job.name
    local previousSections = target.PlayerData.job.name == actor.PlayerData.job.name and GetAllowedBossSections(target.PlayerData.citizenid, actor.PlayerData.job.name) or {}
    if not exports.qbx_core:SetJob(target.PlayerData.citizenid, actor.PlayerData.job.name, grade) then
        return {ok=false, message='Ansettelsen kunne ikke lagres.'}
    end
    if newEmployment and RecordDutyEmploymentStart then RecordDutyEmploymentStart(target.PlayerData.citizenid, actor.PlayerData.job.name) end
    SetAllowedBossSections(target.PlayerData.citizenid, actor.PlayerData.job.name, previousSections)
    TriggerClientEvent('shift_management:client:accessChanged', target.PlayerData.source)
    return {ok=true, message='Ansatt lagt til.'}
end
registerAction('qb-bossmenu:server:HireEmployee', hireEmployee)

-- Get closest player sv
QBCore.Functions.CreateCallback('qb-bossmenu:getplayers', function(source, cb)
	local src = source
	local players = {}
    if not HasBossPermission(QBCore.Functions.GetPlayer(src), 'employees') then cb({}) return end
	local PlayerPed = GetPlayerPed(src)
	local pCoords = GetEntityCoords(PlayerPed)
	for _, v in pairs(QBCore.Functions.GetPlayers()) do
		local targetped = GetPlayerPed(v)
		local tCoords = GetEntityCoords(targetped)
		local dist = #(pCoords - tCoords)
		if PlayerPed ~= targetped and dist < 10 then
			local ped = QBCore.Functions.GetPlayer(v)
			players[#players + 1] = {
				id = v,
				coords = GetEntityCoords(targetped),
				name = ped.PlayerData.charinfo.firstname .. ' ' .. ped.PlayerData.charinfo.lastname,
				citizenid = ped.PlayerData.citizenid,
				sources = GetPlayerPed(ped.PlayerData.source),
				sourceplayer = ped.PlayerData.source
			}
		end
	end
	table.sort(players, function(a, b)
		return a.name < b.name
	end)
	cb(players)
end)

-- ØKONOMI / DASHBOARD ---------------------------------------------------

--- Finner IBAN til en bedriftskonto (samme oppslagsmønster som shift_nav bruker for skattefordeling)
--- @param jobname string
--- @return string|nil
local function resolveSocietyIban(jobname)
    local row = MySQL.single.await([[
        SELECT iban FROM tgg_banking_accounts
        WHERE type = 'business' AND closed = 0
          AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt ASC
        LIMIT 1
    ]], { jobname, 'society_' .. jobname, 'society:' .. jobname, jobname })

    return row and row.iban or nil
end

local function getSocietyBalance(jobname)
    local ok, balance = pcall(function()
        return exports['Renewed-Banking']:getAccountMoney(jobname)
    end)
    return ok and tonumber(balance) or 0
end

local function getPendingApplicationCount(jobname)
    local ok, row = pcall(function()
        return MySQL.scalar.await('SELECT COUNT(*) FROM job_applications WHERE job = ? AND status = ?', { jobname, 'pending' })
    end)
    return ok and tonumber(row) or 0
end

QBCore.Functions.CreateCallback('shift_management:server:getDashboard', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if not HasBossPermission(Player, 'dashboard') then
        cb(nil)
        return
    end

    local jobname = Player.PlayerData.job.name
    local totalRanks = #getJobGrades(jobname)

    getEmployeesForJob(jobname, function(employees)
        local iban = resolveSocietyIban(jobname)
        local chart = {}
        local recent = {}

        if iban then
            local rows = MySQL.query.await([[
                SELECT DATE(createdAt) AS day,
                    SUM(CASE WHEN toIban = ? THEN amount ELSE 0 END) AS deposits,
                    SUM(CASE WHEN fromIban = ? THEN amount ELSE 0 END) AS withdrawals
                FROM tgg_banking_transactions
                WHERE (toIban = ? OR fromIban = ?) AND createdAt >= DATE_SUB(NOW(), INTERVAL ? DAY)
                GROUP BY DATE(createdAt)
                ORDER BY day ASC
            ]], { iban, iban, iban, iban, (Config.Dashboard and Config.Dashboard.chartDays or 7) - 1 }) or {}

            for _, row in ipairs(rows) do
                chart[#chart + 1] = { day = row.day, deposits = tonumber(row.deposits) or 0, withdrawals = tonumber(row.withdrawals) or 0 }
            end

            local recentRows = MySQL.query.await([[
                SELECT transactionId, toIban, fromIban, amount, description, createdAt
                FROM tgg_banking_transactions
                WHERE toIban = ? OR fromIban = ?
                ORDER BY createdAt DESC
                LIMIT 5
            ]], { iban, iban }) or {}

            for _, row in ipairs(recentRows) do
                recent[#recent + 1] = {
                    id = row.transactionId,
                    type = row.toIban == iban and 'deposit' or 'withdraw',
                    amount = tonumber(row.amount) or 0,
                    note = row.description,
                    date = row.createdAt,
                }
            end
        end

        local online = 0
        for _, emp in ipairs(employees) do
            if emp.online then online = online + 1 end
        end

        cb({
            job = jobname,
            jobLabel = Player.PlayerData.job.label,
            totalEmployees = #employees,
            totalRanks = totalRanks,
            pendingApplications = getPendingApplicationCount(jobname),
            balance = getSocietyBalance(jobname),
            employeesOnline = online,
            employees = employees,
            chart = chart,
            recentTransactions = recent,
        })
    end)
end)

QBCore.Functions.CreateCallback('shift_management:server:getTransactions', function(source, cb, page)
    local Player = QBCore.Functions.GetPlayer(source)
    if not HasBossPermission(Player, 'transactions') then
        cb(nil)
        return
    end

    local jobname = Player.PlayerData.job.name
    local iban = resolveSocietyIban(jobname)
    if not iban then
        cb({ transactions = {}, total = 0, page = 1 })
        return
    end

    local pageSize = (Config.Dashboard and Config.Dashboard.transactionsPageSize) or 10
    page = math.max(1, tonumber(page) or 1)
    local offset = (page - 1) * pageSize

    local total = MySQL.scalar.await('SELECT COUNT(*) FROM tgg_banking_transactions WHERE toIban = ? OR fromIban = ?', { iban, iban }) or 0

    local rows = MySQL.query.await([[
        SELECT transactionId, toIban, fromIban, amount, description, createdAt
        FROM tgg_banking_transactions
        WHERE toIban = ? OR fromIban = ?
        ORDER BY createdAt DESC
        LIMIT ? OFFSET ?
    ]], { iban, iban, pageSize, offset }) or {}

    local transactions = {}
    for _, row in ipairs(rows) do
        transactions[#transactions + 1] = {
            id = row.transactionId,
            type = row.toIban == iban and 'deposit' or 'withdraw',
            amount = tonumber(row.amount) or 0,
            note = row.description,
            date = row.createdAt,
        }
    end

    cb({ transactions = transactions, total = tonumber(total) or 0, page = page, pageSize = pageSize })
end)

QBCore.Functions.CreateCallback('shift_management:server:depositSociety', function(source, cb, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    amount = math.floor(tonumber(amount) or 0)

    if not HasBossPermission(Player, 'transactions') then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 or amount ~= amount or amount > 100000000 then
        cb({ ok = false, message = 'Ugyldig beløp.' })
        return
    end

    local account = Config.SocietyPayment or 'bank'
    if (Player.PlayerData.money[account] or 0) < amount then
        cb({ ok = false, message = 'Du har ikke nok penger.' })
        return
    end

    if not Player.Functions.RemoveMoney(account, amount, 'shift_management-deposit') then
        cb({ ok = false, message = 'Betalingen feilet.' })
        return
    end

    local jobname = Player.PlayerData.job.name
    local ok, changed = pcall(function()
        return exports['Renewed-Banking']:addAccountMoney(jobname, amount)
    end)

    if not ok or changed ~= true then
        Player.Functions.AddMoney(account, amount, 'shift_management-deposit-refund')
        cb({ ok = false, message = 'Kunne ikke sette inn penger.' })
        return
    end

    cb({ ok = true, message = ('Satte inn %s kr.'):format(amount), balance = getSocietyBalance(jobname) })
end)

QBCore.Functions.CreateCallback('shift_management:server:withdrawSociety', function(source, cb, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    amount = math.floor(tonumber(amount) or 0)

    if not HasBossPermission(Player, 'transactions') then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 or amount ~= amount or amount > 100000000 then
        cb({ ok = false, message = 'Ugyldig beløp.' })
        return
    end

    local jobname = Player.PlayerData.job.name
    if getSocietyBalance(jobname) < amount then
        cb({ ok = false, message = 'Bedriften har ikke nok penger.' })
        return
    end

    local ok, changed = pcall(function()
        return exports['Renewed-Banking']:removeAccountMoney(jobname, amount)
    end)

    if not ok or changed ~= true then
        cb({ ok = false, message = 'Kunne ikke ta ut penger.' })
        return
    end

    local account = Config.SocietyPayment or 'bank'
    if not Player.Functions.AddMoney(account, amount, 'shift_management-withdraw') then
        exports['Renewed-Banking']:addAccountMoney(jobname, amount)
        cb({ok=false, message='Utbetalingen feilet.'})
        return
    end

    cb({ ok = true, message = ('Tok ut %s kr.'):format(amount), balance = getSocietyBalance(jobname) })
end)

QBCore.Functions.CreateCallback('shift_management:server:giveBonus', function(source, cb, citizenid, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    amount = math.floor(tonumber(amount) or 0)

    if not HasBossPermission(Player, 'transactions') then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 or amount ~= amount or amount > 100000000 then
        cb({ ok = false, message = 'Ugyldig beløp.' })
        return
    end

    if citizenid == Player.PlayerData.citizenid then
        cb({ ok = false, message = 'Du kan ikke gi deg selv bonus.' })
        return
    end

    local jobname = Player.PlayerData.job.name
    local Employee = QBCore.Functions.GetPlayerByCitizenId(citizenid) or QBCore.Functions.GetOfflinePlayerByCitizenId(citizenid)
    if not CanManageEmployee(Player, Employee) then
        cb({ ok = false, message = 'Fant ikke ansatt.' })
        return
    end

    if getSocietyBalance(jobname) < amount then
        cb({ ok = false, message = 'Bedriften har ikke nok penger.' })
        return
    end

    local ok, changed = pcall(function()
        return exports['Renewed-Banking']:removeAccountMoney(jobname, amount)
    end)

    if not ok or changed ~= true then
        cb({ ok = false, message = 'Kunne ikke gi bonus.' })
        return
    end

    if not Employee.Functions.AddMoney('bank', amount, 'shift_management-bonus') then
        exports['Renewed-Banking']:addAccountMoney(jobname, amount)
        cb({ok=false, message='Bonus kunne ikke utbetales.'})
        return
    end
    if not Employee.PlayerData.source then Employee.Functions.Save() end
    if Employee.PlayerData.source then
        TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, ('Du fikk %s kr i bonus!'):format(amount), 'success')
    end

    cb({ ok = true, message = ('Ga %s kr i bonus.'):format(amount), balance = getSocietyBalance(jobname) })
end)

RegisterServerEvent('shift_management:server:announcement', function(message)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not HasBossPermission(Player, 'settings') then return end

    message = tostring(message or ''):sub(1, 250)
    if message == '' then return end

    local jobname = Player.PlayerData.job.name
    for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
        local Target = QBCore.Functions.GetPlayer(playerId)
        if Target and Target.PlayerData.job.name == jobname then
            TriggerClientEvent('QBCore:Notify', playerId, ('[%s] %s'):format(Player.PlayerData.job.label, message), 'primary', 8000)
        end
    end
end)

-- Lageret må også sjekke delegerte rettigheter ved selve åpningen, inkludert etter tilbakekalling.
CreateThread(function()
    exports.ox_inventory:registerHook('openInventory', function(payload)
        local id = tostring(payload.inventoryId or '')
        if id:sub(1, 5) ~= 'boss_' then return end
        local actor = QBCore.Functions.GetPlayer(payload.source)
        if not actor or id ~= 'boss_' .. actor.PlayerData.job.name then return false end
        local ok, allowed = pcall(HasBossPermission, actor, 'settings')
        return ok and allowed == true
    end, {inventoryFilter={'^boss_'}})
end)
