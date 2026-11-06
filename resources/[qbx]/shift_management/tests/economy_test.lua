-- Run from repository root: lua resources/[qbx]/shift_management/tests/economy_test.lua
local assertions = 0
local function check(value, message) assertions = assertions + 1 assert(value, message) end
local function eq(a, b, message) check(a == b, (message or '') .. ' expected ' .. tostring(b) .. ', got ' .. tostring(a)) end

-- Minimal in-memory database for the queries sv_economy.lua runs.
local accounts, economy, transactions = {}, {}, {}
local nextCreated = 0
local function addAccount(iban, owner, balance)
    nextCreated = nextCreated + 1
    accounts[#accounts + 1] = { iban = iban, ownerId = owner, balance = balance, createdAt = nextCreated }
end
local function byIban(iban) for _, a in ipairs(accounts) do if a.iban == iban then return a end end end
local function callable(await) return setmetatable({ await = await }, { __call = function(_, ...) return await(...) end }) end

MySQL = {
    ready = function(fn) fn() end,
    single = { await = function(sql, args)
        assert(sql:find('tgg_banking_accounts'), sql)
        local best
        for _, a in ipairs(accounts) do
            if a.ownerId == args[1] and (not best or a.balance > best.balance) then best = a end
        end
        return best and { iban = best.iban, balance = best.balance } or nil
    end },
    query = { await = function(sql)
        if sql:find('CREATE TABLE') then return {} end
        local rows = {}
        for job, row in pairs(economy) do rows[#rows + 1] = { job = job, status = row.status, since = row.since, seeded = row.seeded } end
        return rows
    end },
    update = callable(function(sql, args)
        if sql:find('balance = balance %- %?') then
            local a = byIban(args[2])
            if a and a.balance >= args[3] then a.balance = a.balance - args[1] return 1 end
            return 0
        elseif sql:find('balance = balance %+ %?') then
            byIban(args[2]).balance = byIban(args[2]).balance + args[1] return 1
        elseif sql:find('SET balance = %? WHERE') then
            byIban(args[2]).balance = args[1] return 1
        elseif sql:find('INSERT INTO shift_management_economy') then
            local row = economy[args[1]] or { state_paid = 0 }
            row.status, row.since, row.seeded = args[2], args[3], args[4]
            economy[args[1]] = row return 1
        elseif sql:find('state_paid = state_paid') then
            economy[args[2]].state_paid = economy[args[2]].state_paid + args[1] return 1
        end
        error('unexpected update: ' .. sql)
    end),
    insert = callable(function(sql, args)
        if sql:find('INSERT IGNORE INTO tgg_banking_accounts') then addAccount(args[1], args[2], 0) return 1 end
        if sql:find('tgg_banking_transactions') then transactions[#transactions + 1] = { to = args[1], from = args[2], amount = args[3], text = args[4] } return 1 end
        error('unexpected insert: ' .. sql)
    end),
}

-- qbx_core
local grades = { [0] = { name = 'Lærling', payment = 1000 }, [1] = { name = 'Sjef', payment = 2000 } }
local jobs = {
    police = { label = 'Politiet', grades = { [0] = { payment = 1100 } } },
    mechanic = { label = 'Auto', grades = grades },
    kebab = { label = 'Amir Kebab', grades = grades },
}
local members = { mechanic = { { citizenid = 'A', grade = 0 }, { citizenid = 'B', grade = 1 } }, kebab = {} }
local online = { A = { PlayerData = { source = 1 } } }
local notifications, removed, ended = {}, {}, {}
exports = setmetatable({
    qbx_core = {
        GetJobs = function() return jobs end,
        GetJob = function(_, name) return jobs[name] end,
        GetGroupMembers = function(_, job) return members[job] or {} end,
        GetPlayerByCitizenId = function(_, cid) return online[cid] end,
        Notify = function(_, src, text) notifications[#notifications + 1] = { src = src, text = text } end,
        RemovePlayerFromJob = function(_, cid, job) removed[#removed + 1] = cid .. ':' .. job return true end,
    },
}, { __call = function() end })

local threads, commands = {}, {}
promise = { new = function() return { resolve = function(self, value) self.value = value self.resolved = true end } end }
Citizen = { Await = function(p) assert(p.resolved, 'unresolved promise') return p.value end }
CreateThread = function(fn) threads[#threads + 1] = coroutine.create(fn) end
Wait = function() coroutine.yield() end
RegisterCommand = function(name, fn) commands[name] = fn end
TriggerEvent = function(name, cid, job) if name == 'shift_management:server:employmentEnded' then ended[#ended + 1] = cid .. ':' .. job end end
TriggerClientEvent = function() end
LoadResourceFile = function() return 'paycheckTimeout = 30,' end
GetPlayerName = function() return 'Admin' end
json = { encode = function() return '{}' end }
print = function() end
SetAllowedBossSections = function() end
ClearBossSections = function() end
local clock = 1000000
os.time = function() return clock end

Config = { Economy = {
    publicJobs = { police = true },
    startCapital = { default = 100000, kebab = 150000 },
    bankruptcy = { enabled = true, graceHours = 48, checkMinutes = 5 },
} }

-- mechanic har konto fra før med 500 kr; kebab har ingen konto.
addAccount('111111', 'mechanic', 500)
local wages = {}
local realExports = exports
exports = setmetatable({}, {
    __index = realExports,
    __call = function(_, name, fn) wages[name] = fn end,
})
dofile('resources/[qbx]/shift_management/server/sv_economy.lua')
local PayWage = wages.PayWage

-- Første oppstart: eksisterende konto beholder saldoen, ny bedrift får startkapital.
eq(MySQL.single.await('tgg_banking_accounts', { 'mechanic' }).balance, 500, 'existing account untouched on first run')
eq(MySQL.single.await('tgg_banking_accounts', { 'kebab' }).balance, 150000, 'new business gets start capital')
eq(economy.mechanic.seeded, 1, 'existing account marked seeded')
eq(economy.police.seeded, 1, 'public job marked seeded')

-- Offentlig etat uten konto: staten betaler.
check(PayWage('police', 1100, 9, 'Ola'), 'public job is always paid')
eq(economy.police.state_paid, 1100, 'state subsidy recorded')

-- Privat bedrift med for lite penger: ingen lønn, betalingsproblemer og varsel til de ansatte.
check(not PayWage('mechanic', 1000, 1, 'A'), 'insolvent business does not pay')
eq(economy.mechanic.status, 'insolvent', 'status insolvent')
eq(economy.mechanic.since, clock, 'deadline starts now')
eq(MySQL.single.await('tgg_banking_accounts', { 'mechanic' }).balance, 500, 'failed wage does not touch balance')
check(#notifications == 1 and notifications[1].src == 1, 'online employee warned once')

-- En billig lønn som går gjennom nullstiller ikke fristen.
clock = clock + 3600
check(PayWage('mechanic', 400, 1, 'A'), 'wage within balance is paid')
eq(economy.mechanic.status, 'insolvent', 'small success keeps insolvency')
eq(economy.mechanic.since, clock - 3600, 'deadline not reset')

-- Fristsjekken: start tråden, kjør én runde.
local loop = threads[1]
coroutine.resume(loop) -- til første Wait
byIban('111111').balance = 2999 -- under lønn for én runde (1000 + 2000)
coroutine.resume(loop)
eq(economy.mechanic.status, 'insolvent', 'below payroll stays insolvent')
byIban('111111').balance = 3000
coroutine.resume(loop)
eq(economy.mechanic.status, 'ok', 'recovers when payroll is covered')

-- Konkurs etter fristen: alle ansatte sies opp, ingen lønn, ingen ansettelser.
byIban('111111').balance = 0
check(not PayWage('mechanic', 1000, 1, 'A'), 'insolvent again')
clock = clock + 48 * 3600
coroutine.resume(loop)
eq(economy.mechanic.status, 'bankrupt', 'bankrupt after grace period')
eq(table.concat(removed, ','), 'A:mechanic,B:mechanic', 'all members removed, also offline')
eq(#ended, 2, 'employmentEnded fired for each')
check(IsBusinessBankrupt('mechanic'), 'global bankrupt check')
check(not PayWage('mechanic', 1000, 1, 'A'), 'bankrupt business pays nothing')
eq(GetEconomyInfo('mechanic').status, 'bankrupt', 'info for boss menu')

-- Gjenåpning med startkapital fra config (default).
commands.gjenapne(0, { 'kebab' })
eq(economy.kebab.status, 'ok', 'cannot reopen a business that is not bankrupt')
commands.gjenapne(0, { 'mechanic' })
eq(economy.mechanic.status, 'ok', 'reopened')
eq(byIban('111111').balance, 100000, 'reopened with default start capital')
local last = transactions[#transactions]
check(last.to == '111111' and last.amount == 100000, 'reopen logged as deposit')

-- /startkapital alle krever bekreftelse, og overstyrer saldo.
commands.startkapital(0, { 'alle' })
eq(MySQL.single.await('tgg_banking_accounts', { 'kebab' }).balance, 150000, 'needs bekreft')
byIban('111111').balance = 7
commands.startkapital(0, { 'mechanic', '250000' })
eq(byIban('111111').balance, 250000, 'custom amount')
commands.startkapital(0, { 'police', '5' })
check(GetEconomyInfo('police').public, 'public job is untouched by startkapital')
commands.startkapital(0, { 'alle', 'bekreft' })
eq(byIban('111111').balance, 100000, 'all reset to config')

-- Ny jobb lagt til etter første oppstart får startkapital første gang den brukes.
jobs.taxi = { label = 'Taxi', grades = { [0] = { payment = 500 } } }
check(PayWage('taxi', 500, nil, 'X'), 'new job is seeded then pays')
eq(MySQL.single.await('tgg_banking_accounts', { 'taxi' }).balance, 99500, 'start capital minus first wage')

io.stdout:write(('PASS: %d assertions (start capital, public subsidy, insolvency, bankruptcy, reopen)\n'):format(assertions))
