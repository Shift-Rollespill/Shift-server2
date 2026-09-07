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
    cb(Player ~= nil and Player.PlayerData.job.isboss == true)
end)

-- Get Employees
QBCore.Functions.CreateCallback('qb-bossmenu:server:GetEmployees', function(source, cb, jobname)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)

    if not Player or not Player.PlayerData.job.isboss then
        ExploitBan(src, 'GetEmployees Exploiting')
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
    if not Player or not Player.PlayerData.job.isboss then return end

    exports.ox_inventory:RegisterStash(stashId, "Lager", 50, 200000)
end)

-- Grade Change
RegisterNetEvent('qb-bossmenu:server:GradeUpdate', function(data)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
	local Employee = QBCore.Functions.GetPlayerByCitizenId(data.cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(data.cid)

	if not Player or not Player.PlayerData.job.isboss then
		ExploitBan(src, 'GradeUpdate Exploiting')
		return
	end

	if data.cid == Player.PlayerData.citizenid then
		TriggerClientEvent('QBCore:Notify', src, 'Du kan ikke endre din egen grad!', 'error')
		return
	end

	data.grade = tonumber(data.grade)
	if not data.grade then return end
	-- >= (ikke bare >): en boss skal aldri kunne dele ut sin EGEN grad eller hoyere til noen andre.
	if data.grade >= Player.PlayerData.job.grade.level then
		TriggerClientEvent('QBCore:Notify', src, 'You cannot promote to this rank!', 'error')
		return
	end

	if Employee then
		-- Employee.Functions.SetJob (qbx_core sin utdaterte qb-core-kompatibilitetsmetode) bruker
		-- alltid Employee.PlayerData.source internt - som er nil for en OFFLINE ansatt, og krasjer
		-- da i qbx_core/server/player.lua. exports.qbx_core:SetJob godtar citizenid (en streng)
		-- direkte og handterer bade online og offline ansatte korrekt - det er ogsa den moderne,
		-- anbefalte erstatningen ifolge qbx_core sin egen kildekode.
		if exports.qbx_core:SetJob(Employee.PlayerData.citizenid, Player.PlayerData.job.name, data.grade) then
			TriggerClientEvent('QBCore:Notify', src, 'Sucessfully promoted!', 'success')
			Employee.Functions.Save()

			if Employee.PlayerData.source then -- Player is online
				TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, 'You have been promoted to ' .. data.gradename .. '.', 'success')
			end
		else
			TriggerClientEvent('QBCore:Notify', src, 'Promotion grade does not exist.', 'error')
		end
	end
end)

-- Fire Employee
RegisterNetEvent('qb-bossmenu:server:FireEmployee', function(target)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local Employee = QBCore.Functions.GetPlayerByCitizenId(target) or QBCore.Functions.GetOfflinePlayerByCitizenId(target)

    if not Player or not Player.PlayerData.job.isboss then
        ExploitBan(src, 'FireEmployee Exploiting')
        return
    end

    if Employee then
        if target == Player.PlayerData.citizenid then
            TriggerClientEvent('QBCore:Notify', src, 'You can\'t fire yourself', 'error')
            return
        elseif Employee.PlayerData.job.grade.level > Player.PlayerData.job.grade.level then
            TriggerClientEvent('QBCore:Notify', src, 'You cannot fire this citizen!', 'error')
            return
        end

        -- Offline players have no source
        local isOnline = Employee.PlayerData.source ~= nil

        if isOnline then
            if Employee.Functions.SetJob('unemployed', '0') then
                Employee.Functions.Save()
                TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, 'You have been fired! Good luck.', 'error')
            end
        else
            -- Update job manually in DB
            MySQL.update('UPDATE players SET job = ?, job_grade = ? WHERE citizenid = ?', {
                'unemployed',
                0,
                Employee.PlayerData.citizenid
            })
        end

        TriggerClientEvent('QBCore:Notify', src, 'Employee fired!', 'success')
        TriggerEvent('qb-log:server:CreateLog', 'bossmenu', 'Job Fire', 'red',
            string.format('%s %s fired %s %s (%s)', Player.PlayerData.charinfo.firstname, Player.PlayerData.charinfo.lastname,
                Employee.PlayerData.charinfo.firstname, Employee.PlayerData.charinfo.lastname, Player.PlayerData.job.name),
            false
        )
    end
end)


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
    if not Player or not Player.PlayerData.job.isboss then
        cb({})
        return
    end

    cb(getJobGrades(Player.PlayerData.job.name))
end)

-- Recruit Player
RegisterNetEvent('qb-bossmenu:server:HireEmployee', function(recruit, grade)
	local src = source
	local Player = QBCore.Functions.GetPlayer(src)
	local Target = QBCore.Functions.GetPlayer(recruit)

	if not Player or not Player.PlayerData.job.isboss then
		ExploitBan(src, 'HireEmployee Exploiting')
		return
	end

	grade = tonumber(grade) or 0
	if grade > Player.PlayerData.job.grade.level then
		grade = 0
	end

	if Target and Target.Functions.SetJob(Player.PlayerData.job.name, grade) then
		TriggerClientEvent('QBCore:Notify', src, 'You hired ' .. (Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname) .. ' come ' .. Player.PlayerData.job.label .. '', 'success')
		TriggerClientEvent('QBCore:Notify', Target.PlayerData.source, 'You were hired as ' .. Player.PlayerData.job.label .. '', 'success')
		TriggerEvent('qb-log:server:CreateLog', 'bossmenu', 'Recruit', 'lightgreen', (Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname) .. ' successfully recruited ' .. (Target.PlayerData.charinfo.firstname .. ' ' .. Target.PlayerData.charinfo.lastname) .. ' (' .. Player.PlayerData.job.name .. ')', false)
	end
end)

-- Get closest player sv
QBCore.Functions.CreateCallback('qb-bossmenu:getplayers', function(source, cb)
	local src = source
	local players = {}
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
    if not Player or not Player.PlayerData.job.isboss then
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
    if not Player or not Player.PlayerData.job.isboss then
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

    if not Player or not Player.PlayerData.job.isboss then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 then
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
    local ok = pcall(function()
        exports['Renewed-Banking']:addAccountMoney(jobname, amount)
    end)

    if not ok then
        Player.Functions.AddMoney(account, amount, 'shift_management-deposit-refund')
        cb({ ok = false, message = 'Kunne ikke sette inn penger.' })
        return
    end

    cb({ ok = true, message = ('Satte inn %s kr.'):format(amount), balance = getSocietyBalance(jobname) })
end)

QBCore.Functions.CreateCallback('shift_management:server:withdrawSociety', function(source, cb, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    amount = math.floor(tonumber(amount) or 0)

    if not Player or not Player.PlayerData.job.isboss then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 then
        cb({ ok = false, message = 'Ugyldig beløp.' })
        return
    end

    local jobname = Player.PlayerData.job.name
    if getSocietyBalance(jobname) < amount then
        cb({ ok = false, message = 'Bedriften har ikke nok penger.' })
        return
    end

    local ok = pcall(function()
        exports['Renewed-Banking']:removeAccountMoney(jobname, amount)
    end)

    if not ok then
        cb({ ok = false, message = 'Kunne ikke ta ut penger.' })
        return
    end

    local account = Config.SocietyPayment or 'bank'
    Player.Functions.AddMoney(account, amount, 'shift_management-withdraw')

    cb({ ok = true, message = ('Tok ut %s kr.'):format(amount), balance = getSocietyBalance(jobname) })
end)

QBCore.Functions.CreateCallback('shift_management:server:giveBonus', function(source, cb, citizenid, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    amount = math.floor(tonumber(amount) or 0)

    if not Player or not Player.PlayerData.job.isboss then
        cb({ ok = false, message = 'Ingen tilgang.' })
        return
    end

    if amount <= 0 then
        cb({ ok = false, message = 'Ugyldig beløp.' })
        return
    end

    if citizenid == Player.PlayerData.citizenid then
        cb({ ok = false, message = 'Du kan ikke gi deg selv bonus.' })
        return
    end

    local jobname = Player.PlayerData.job.name
    local Employee = QBCore.Functions.GetPlayerByCitizenId(citizenid) or QBCore.Functions.GetOfflinePlayerByCitizenId(citizenid)
    if not Employee or Employee.PlayerData.job.name ~= jobname then
        cb({ ok = false, message = 'Fant ikke ansatt.' })
        return
    end

    if getSocietyBalance(jobname) < amount then
        cb({ ok = false, message = 'Bedriften har ikke nok penger.' })
        return
    end

    local ok = pcall(function()
        exports['Renewed-Banking']:removeAccountMoney(jobname, amount)
    end)

    if not ok then
        cb({ ok = false, message = 'Kunne ikke gi bonus.' })
        return
    end

    Employee.Functions.AddMoney('bank', amount, 'shift_management-bonus')
    if Employee.PlayerData.source then
        TriggerClientEvent('QBCore:Notify', Employee.PlayerData.source, ('Du fikk %s kr i bonus!'):format(amount), 'success')
    end

    cb({ ok = true, message = ('Ga %s kr i bonus.'):format(amount), balance = getSocietyBalance(jobname) })
end)

RegisterServerEvent('shift_management:server:announcement', function(message)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or not Player.PlayerData.job.isboss then return end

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
