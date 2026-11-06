-- Atferdstester for shift_berging sin server: flere spillere (politi, bergere, kunder) spiller ut
-- hele flyten med database, kjøretøy og telefon i minnet.
-- Kjøres fra ressursmappen:  lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

-- ---------------------------------------------------------------- vektorer som i CfxLua
local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

-- ---------------------------------------------------------------- tid og tråder
local realTime = os.time
local now = 1800000000
os.time = function(t) if t then return realTime(t) end return now end
local threads = {}
function Wait() coroutine.yield() end
function CreateThread(fn)
    local co = coroutine.create(fn)
    assert(coroutine.resume(co))
    threads[#threads + 1] = co
end
local function tick() for _, co in ipairs(threads) do if coroutine.status(co) == 'suspended' then assert(coroutine.resume(co)) end end end
function SetTimeout() end

-- ---------------------------------------------------------------- spillere og kjøretøy
local players = {}  -- [src] = { cid, first, last, job, type, onduty, pos }
local function addPlayer(src, first, job, jtype, onduty, pos)
    players[src] = { cid = 'CID' .. src, first = first, last = 'Test', job = job, type = jtype, onduty = onduty, pos = pos or vec3(0, 0, 0) }
end
function GetPlayerName(src) return players[src] and players[src].first or nil end
function GetPlayerPed(src) return players[src] and ('ped' .. src) or 0 end

local vehicles = {} -- [entity] = { plate, pos, net }
local function addVehicle(ent, plate, pos) vehicles[ent] = { plate = plate, pos = pos, net = ent + 1000 } end
function GetEntityCoords(e)
    if type(e) == 'string' then return players[tonumber(e:sub(4))].pos end
    return vehicles[e].pos
end
function NetworkGetEntityFromNetworkId(net) for e, v in pairs(vehicles) do if v.net == net then return e end end return 0 end
function NetworkGetNetworkIdFromEntity(e) return vehicles[e].net end
function DoesEntityExist(e) return vehicles[e] ~= nil end
function GetEntityType(e) return vehicles[e] and 2 or 0 end
function GetVehicleNumberPlateText(e) return ' ' .. vehicles[e].plate .. '  ' end -- GTA fyller ut med mellomrom
function GetVehicleBodyHealth() return 912.4 end
function GetVehicleEngineHealth() return 980.0 end
local seatsOccupied = {} -- [entity] = true
function GetPedInVehicleSeat(e, seat) return (seat == -1 and seatsOccupied[e]) and 77 or 0 end
local entityStates = {}
function Entity(e) entityStates[e] = entityStates[e] or {} return { state = entityStates[e] } end
local deleted = {}
function DeleteEntity(e) deleted[e] = true vehicles[e] = nil end

local statebags = {}
function Player(src)
    statebags[src] = statebags[src] or {}
    return { state = { set = function(_, k, v) statebags[src][k] = v end } }
end

-- ---------------------------------------------------------------- hendelser, varsler, exports
local clientEvents, dispatches, notes = {}, {}, {}
function TriggerClientEvent(name, src, data) clientEvents[#clientEvents + 1] = { name = name, src = src, data = data } end
function TriggerEvent(name, data) if name == 'ps-dispatch:server:notify' then dispatches[#dispatches + 1] = data end end
local handlers, callbacks = {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterNetEvent(name, fn) handlers[name] = fn end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
json = { encode = function(v) return v end }
function GetResourceState() return 'started' end

local function playerObj(src)
    local p = players[src]
    if not p then return nil end
    return { PlayerData = { source = src, citizenid = p.cid, charinfo = { firstname = p.first, lastname = p.last }, job = { name = p.job, type = p.type, onduty = p.onduty } } }
end
exports = {
    qbx_core = {
        GetPlayer = function(_, src) return playerObj(src) end,
        GetDutyCountJob = function(_, job)
            local list = {}
            for src, p in pairs(players) do if p.job == job and p.onduty then list[#list + 1] = src end end
            table.sort(list)
            return #list, list
        end,
        SetJobDuty = function(_, src, on) players[src].onduty = on; handlers['QBCore:Server:SetDuty'](src, on) end,
    },
    shift_telefon = {
        SendNotification = function(_, src, data) notes[#notes + 1] = { src = src, title = data.title, body = data.content }; return true end,
        GetEquippedPhoneNumber = function(_, src) return '4' .. string.format('%07d', src) end,
    },
}
local function notesFor(src, title)
    local n = 0
    for _, x in ipairs(notes) do if x.src == src and (not title or x.title == title) then n = n + 1 end end
    return n
end

-- ---------------------------------------------------------------- database i minnet
local raceHook
local accounts = { police = { iban = 'NO-POL', balance = 100000 }, bergning = { iban = 'NO-BRG', balance = 5000 } }
local txs, history, impounds = {}, {}, {}
local function q(sql, a)
    if sql:find('CREATE TABLE') then return {} end
    if sql:find('FROM tgg_banking_accounts') then return accounts[a[1]] and { iban = accounts[a[1]].iban, balance = accounts[a[1]].balance } or nil end
    if sql:find('SET balance = balance %-') then
        for _, acc in pairs(accounts) do
            if acc.iban == a[2] then if acc.balance < a[3] then return 0 end acc.balance = acc.balance - a[1] return 1 end
        end
        return 0
    end
    if sql:find('SET balance = balance %+') then for _, acc in pairs(accounts) do if acc.iban == a[2] then acc.balance = acc.balance + a[1] end end return 1 end
    if sql:find('INSERT INTO tgg_banking_transactions') then txs[#txs + 1] = a return 1 end
    if sql:find('INSERT INTO shift_berging_oppdrag') then history[#history + 1] = a return #history end
    if sql:find('FROM shift_berging_oppdrag') then
        local out = {}
        for _, h in ipairs(history) do if h[2] == a[1] then out[#out + 1] = { kind = h[1], customer = h[4], plate = h[5], place = h[6], reason = h[7], payout = h[8], at = '22.10 20:00' } end end
        return out
    end
    if sql:find('UPDATE player_vehicles SET impound = 1') then
        if raceHook then local h = raceHook raceHook = nil h() end
        if a[7] == 'OWNED1' or a[7] == 'POLB' then impounds[#impounds + 1] = a return 1 end
        return 0
    end
    error('ukjent spørring: ' .. sql)
end
local function api() return setmetatable({ await = q }, { __call = function(_, sql, a) return q(sql, a) end }) end
MySQL = { query = api(), single = api(), insert = api(), update = api(), scalar = api() }

-- ---------------------------------------------------------------- last ressursen
dofile('config.lua')
dofile('server/main.lua')
local cb = function(name, src, ...) return callbacks['shift_berging:' .. name](src, ...) end

local YARD = Config.Yard.coords
-- Spillere: to bergere (A=1, B=2), en kunde (C=10), en kunde til (D=11), politi (P=20), politi av vakt (Q=21)
addPlayer(1, 'Jonas', 'bergning', 'bergning', false, vec3(100, 0, 0))
addPlayer(2, 'Ola', 'bergning', 'bergning', false, vec3(200, 0, 0))
addPlayer(10, 'Mia', 'unemployed', 'none', false, vec3(1100, 0, 0))
addPlayer(11, 'Per', 'kebab', 'none', true, vec3(5000, 0, 0))
addPlayer(20, 'Kari', 'police', 'leo', true, vec3(3000, 0, 0))
addPlayer(21, 'Lars', 'police', 'leo', false, vec3(3000, 0, 0))

-- ================================================================ kunde: ingen på vakt
local r = cb('order', 10, { reason = 'Motorstopp', place = 'Thorvald Meyers gate', area = 'Grünerløkka' })
eq(r.error, 'Ingen bergere er på vakt nå.', 'ingen på vakt')
local init = cb('init', 10)
eq(init.role, 'kunde', 'Mia er kunde')
eq(init.available, 0, 'ingen tilgjengelig')

-- ================================================================ berger går på vakt via appen
eq(cb('duty', 1), true, 'Jonas går på vakt')
eq(cb('duty', 10), nil, 'kunde kan ikke gå på vakt i firmaet')
init = cb('init', 1)
eq(init.role, 'berger', 'Jonas er berger')
eq(init.onDuty, true, 'Jonas på vakt')
eq(#init.jobs, 0, 'ingen oppdrag ennå')

-- ================================================================ kunde bestiller
now = now + 60
r = cb('order', 10, { reason = 'Feil grunn', place = 'x', area = 'y' })
eq(r.error, 'Velg hva som har skjedd.', 'ukjent grunn avvises')
-- Feil grunn teller ikke som bestilling, så Mia kan prøve igjen med en gang.
r = cb('order', 10, { reason = 'Motorstopp', note = 'Står i krysset', place = 'Thorvald Meyers gate', area = 'Grünerløkka', plate = 'BR 55201', model = 'Bravado Buffalo' })
check(r.ok, 'bestilling ok: ' .. tostring(r.error))
eq(#dispatches, 1, 'dispatch sendt')
eq(dispatches[1].jobs[1], 'bergning', 'dispatch bare til bergning')
eq(dispatches[1].coords.x, 1100, 'posisjonen tas fra serveren')
eq(notesFor(1, 'Nytt oppdrag'), 1, 'Jonas fikk telefonvarsel')
r = cb('order', 10, { reason = 'Punktering', place = 'x', area = 'y' })
eq(r.error, 'Du har allerede en bestilling.', 'bare én bestilling per kunde')

init = cb('init', 10)
eq(init.order.status, 'open', 'Mia ser ventende bestilling')
init = cb('init', 1)
eq(#init.jobs, 1, 'Jonas ser oppdraget')
eq(init.jobs[1].title, 'Motorstopp · Bravado Buffalo', 'tittel med modell')
check(init.jobs[1].sub:find('1,0 km', 1, true), 'avstand vises: ' .. init.jobs[1].sub)

-- ================================================================ to bergere vil ha samme oppdrag
eq(cb('duty', 2), true, 'Ola går på vakt')
local id = init.jobs[1].id
r = cb('accept', 1, id)
check(r.ok, 'Jonas tar oppdraget')
eq(r.coords.x, 1100, 'GPS-punkt til kunden')
eq(statebags[1].bergingJob.kind, 'kunde', 'statebag satt for Jonas')
r = cb('accept', 2, id)
eq(r.error, 'Noen andre har tatt oppdraget.', 'Ola kommer for sent')
eq(notesFor(10, 'Berger på vei'), 1, 'Mia får beskjed')

init = cb('init', 10)
eq(init.order.status, 'taken', 'Mia ser at bergeren kommer')
eq(init.order.worker, 'Jonas Test', 'navnet på bergeren')
eq(init.order.number, '40000001', 'Mia kan ringe bergeren')
eq(init.order.eta, 2, 'ca. 2 min (1000 m / 700)')
init = cb('init', 2)
eq(init.jobs[1].taken, true, 'Ola ser at det er tatt')
eq(init.jobs[1].sub, 'Tatt av Jonas Test', 'Ola ser hvem')
init = cb('init', 1)
eq(init.active.kind, 'kunde', 'Jonas har aktivt oppdrag')
eq(init.active.canCall, true, 'Jonas kan ringe kunden')

-- Jonas gir fra seg oppdraget, Ola tar det og fullfører.
check(cb('release', 1), 'Jonas gir fra seg')
eq(statebags[1].bergingJob, nil, 'statebag fjernet')
eq(notesFor(2, 'Oppdrag ledig igjen'), 1, 'Ola får beskjed om at det er ledig')
check(cb('accept', 2, id).ok, 'Ola tar det')
eq(cb('finish', 1), false, 'Jonas kan ikke fullføre andres oppdrag')
check(cb('finish', 2), 'Ola fullfører')
eq(#history, 1, 'historikk lagret')
eq(history[1][2], 'CID2', 'historikk på Ola')
eq(notesFor(10, 'Tauing fullført'), 1, 'Mia får takk')
init = cb('init', 10)
eq(init.order, nil, 'Mia har ingen bestilling lenger')
init = cb('init', 2)
eq(#init.history, 1, 'Ola ser historikken')

-- ================================================================ bergere kan ikke bestille selv, spam-vern
r = cb('order', 1, { reason = 'Motorstopp', place = 'x', area = 'y' })
eq(r.error, 'Du er selv på vakt.', 'berger på vakt kan ikke bestille')
r = cb('order', 10, { reason = 'Motorstopp', place = 'x', area = 'y' })
eq(r.error, 'Vent litt før du bestiller igjen.', 'spam-vern')

-- ================================================================ politiet bestiller inntauing
addVehicle(500, 'OWNED1', vec3(3003, 0, 0))
addVehicle(501, 'NPC123', vec3(3200, 0, 0))
r = cb('policeOrder', 21, { netId = 1500, reason = 'Feilparkert' })
eq(r.error, 'Du må være på vakt i politiet.', 'politi av vakt avvises')
r = cb('policeOrder', 10, { netId = 1500, reason = 'Feilparkert' })
eq(r.error, 'Du må være på vakt i politiet.', 'sivil avvises')
r = cb('policeOrder', 20, { netId = 1501, reason = 'Feilparkert' })
eq(r.error, 'Du står for langt unna kjøretøyet.', 'for langt unna')
r = cb('policeOrder', 20, { netId = 1500, reason = 'Feilparkert på fortau', hours = 24, fee = 99999999, retrievable = true, model = 'Karin Sultan RS', place = 'Tøyengata', area = 'Grønland' })
check(r.ok, 'politibestilling ok: ' .. tostring(r.error))
eq(dispatches[#dispatches].plate, 'OWNED1', 'skiltet uten mellomrom')
now = now + 10
r = cb('policeOrder', 20, { netId = 1500, reason = 'igjen' })
eq(r.error, 'Kjøretøyet er allerede bestilt tauet.', 'samme bil to ganger')
eq(cb('policeFallback', 20, 1500), 'waiting', 'for tidlig å taue selv')

init = cb('init', 1)
local pid
for _, j in ipairs(init.jobs) do if j.kind == 'politi' then pid = j.id end end
check(pid, 'Jonas ser politioppdraget')
r = cb('accept', 1, pid)
check(r.ok, 'Jonas tar politioppdraget')
eq(notesFor(20, 'Inntauing godtatt'), 1, 'politiet får beskjed')
eq(cb('policeFallback', 20, 1500), 'taken', 'politiet ser at noen kommer')
init = cb('init', 1)
local rows = {}
for _, row in ipairs(init.active.rows) do rows[row[1]] = row[2] end
eq(rows['Gebyr for eier'], Config.MaxFee .. ' kr', 'gebyret er begrenset til maks')
eq(rows['Bestilt av'], 'Kari Test, politiet', 'hvem som bestilte')
eq(init.active.canCall, false, 'politioppdrag har ikke kundenummer')
eq(cb('finish', 1), false, 'politioppdrag kan ikke «fullføres» i appen')

-- Levering: feil bil, utenfor plassen, så riktig.
r = cb('deliver', 1, { netId = 1501, fuel = 40 })
eq(r.error, 'Dette er ikke kjøretøyet i oppdraget.', 'feil bil')
r = cb('deliver', 1, { netId = 1500, fuel = 40 })
eq(r.error, 'Kjøretøyet må stå på inntauingsplassen.', 'ikke på plassen ennå')
r = cb('deliver', 2, { netId = 1500, fuel = 40 })
eq(r.error, 'Du har ikke et inntauingsoppdrag.', 'Ola har ikke oppdraget')
vehicles[500].pos = vec3(YARD.x + 5, YARD.y, YARD.z)
r = cb('deliver', 1, { netId = 1500, fuel = 40 })
eq(r.error, 'Du må stå ved kjøretøyet.', 'bergeren må stå ved bilen (ingen levering på avstand)')
players[1].pos = vec3(YARD.x, YARD.y + 8, YARD.z)
seatsOccupied[500] = true
r = cb('deliver', 1, { netId = 1500, fuel = 40 })
eq(r.error, 'Det sitter noen i kjøretøyet.', 'bil med folk i kan ikke leveres')
seatsOccupied[500] = nil
-- Samme skilt på en annen bil (annen netId) godtas ikke.
addVehicle(503, 'OWNED1', vec3(YARD.x + 2, YARD.y, YARD.z))
r = cb('deliver', 1, { netId = 1503, fuel = 40 })
eq(r.error, 'Dette er ikke kjøretøyet i oppdraget.', 'dobbeltgjenger med samme skilt avvises')
vehicles[503] = nil
entityStates[500] = { fuel = 63.7 }
-- To samtidige leveringer (race): den andre må avvises mens SQL-en kjører.
local raceResult
raceHook = function() raceResult = cb('deliver', 1, { netId = 1500, fuel = 40 }) end
local polBefore, brgBefore = accounts.police.balance, accounts.bergning.balance
r = cb('deliver', 1, { netId = 1500, fuel = 140 })
check(r.ok, 'levert: ' .. tostring(r.error))
eq(raceResult and raceResult.error, 'Kjøretøyet registreres allerede.', 'samtidig levering avvist (ingen dobbeltutbetaling)')
eq(r.owned, true, 'bilen var eid av en spiller')
check(deleted[500], 'bilen er fjernet fra verden')
local imp = impounds[1]
eq(imp[1], 1, 'eier kan hente selv')
eq(imp[2].charname, 'Kari Test', 'impound_data: hvem')
eq(imp[2].reason, 'Feilparkert på fortau', 'impound_data: årsak')
eq(imp[2].retrieval_cost, Config.MaxFee, 'impound_data: gebyr')
check(imp[2].retrieval_date:match('^%d%d%d%d%-%d%d%-%d%dT%d%d:%d%d:%d%dZ$'), 'impound_data: dato i ISO-format')
eq(imp[3], 'Bergning Inntauing', 'riktig inntauing')
eq(imp[4], 63, 'drivstoff leses fra kjøretøyets statebag, ikke fra klienten')
eq(imp[5], 912, 'karosseri')
eq(accounts.police.balance, polBefore - Config.PolicePayout, 'politiet betalte')
eq(accounts.bergning.balance, brgBefore + Config.PolicePayout, 'firmaet fikk betalt')
eq(notesFor(20, 'Kjøretøy levert'), 1, 'politiet får beskjed om levering')
eq(statebags[1].bergingJob, nil, 'statebag fjernet etter levering')
eq(history[#history][8], Config.PolicePayout, 'historikk med utbetaling')

-- ================================================================ ingen svarer: politiet tauer selv etter 10 min
addVehicle(502, 'POLB', vec3(3002, 0, 0))
now = now + 10
check(cb('policeOrder', 20, { netId = 1502, reason = 'Beslag', hours = 4 }).ok, 'ny politibestilling')
eq(cb('policeFallback', 20, 1502), 'waiting', 'venter')
now = now + Config.FallbackMinutes * 60 + 1
eq(cb('policeFallback', 20, 1502), 'released', 'politiet kan taue selv')
eq(cb('policeFallback', 20, 1502), false, 'bestillingen er borte')

-- ================================================================ tom politikonto: staten betaler
accounts.police.balance = 100
check(cb('policeOrder', 20, { netId = 1502, reason = 'Beslag', hours = 4 }).ok, 'bestiller igjen')
local list = cb('init', 2).jobs
check(cb('accept', 2, list[#list].id).ok, 'Ola tar den')
vehicles[502].pos = vec3(YARD.x, YARD.y + 3, YARD.z)
players[2].pos = vec3(YARD.x + 10, YARD.y, YARD.z)
brgBefore = accounts.bergning.balance
check(cb('deliver', 2, { netId = 1502, fuel = 30 }).ok, 'levert')
eq(accounts.police.balance, 100, 'politiet kunne ikke betale')
eq(accounts.bergning.balance, brgBefore + Config.PolicePayout, 'firmaet fikk likevel betalt')

-- ================================================================ misbruksvern ved bestilling
addVehicle(510, 'YARD01', vec3(YARD.x + 5, YARD.y, YARD.z))
players[20].pos = vec3(YARD.x + 6, YARD.y, YARD.z)
now = now + 10
r = cb('policeOrder', 20, { netId = 1510, reason = 'Juks' })
eq(r.error, 'Kjøretøyet står for nær inntauingsplassen til å bestilles tauet.', 'bil ved inntauingen kan ikke bestilles')
addVehicle(511, '   ', vec3(3003, 0, 0))
players[20].pos = vec3(3000, 0, 0)
r = cb('policeOrder', 20, { netId = 1511, reason = 'Juks' })
eq(r.error, 'Kjøretøyet har ikke skilt.', 'bil uten skilt avvises')
-- Maks åpne bestillinger per politi.
Config.MaxOpenPoliceOrders = 1
addVehicle(512, 'CAP001', vec3(3004, 0, 0))
addVehicle(513, 'CAP002', vec3(3005, 0, 0))
now = now + 10
check(cb('policeOrder', 20, { netId = 1512, reason = 'a' }).ok, 'første bestilling')
now = now + 10
r = cb('policeOrder', 20, { netId = 1513, reason = 'b' })
eq(r.error, 'Du har for mange åpne bestillinger.', 'tak på åpne bestillinger')
Config.MaxOpenPoliceOrders = 5
-- Ryd: fjern bestillingen ved å la den gå ut.
now = now + 10
vehicles[512].pos = vec3(3004, 0, 0)

-- ================================================================ betaling uten firmakonto trekker ikke politiet
do
    local saved = accounts.bergning
    accounts.bergning = nil
    local before = accounts.police.balance
    local list2 = cb('init', 2).jobs
    local jid
    for _, j in ipairs(list2) do if j.title:find('CAP001', 1, true) then jid = j.id end end
    check(jid, 'fant CAP001-oppdraget')
    check(cb('accept', 2, jid).ok, 'Ola tar CAP001')
    vehicles[512].pos = vec3(YARD.x, YARD.y + 4, YARD.z)
    players[2].pos = vec3(YARD.x + 5, YARD.y, YARD.z)
    check(cb('deliver', 2, { netId = 1512, fuel = 10 }).ok, 'levert uten firmakonto')
    eq(accounts.police.balance, before, 'politikontoen er urørt når firmaet ikke har konto')
    accounts.bergning = saved
end

-- ================================================================ går av vakt med aktivt oppdrag
now = now + 120
check(cb('order', 10, { reason = 'Kollisjon', place = 'x', area = 'y' }).ok, 'Mia bestiller igjen')
list = cb('init', 1).jobs
check(cb('accept', 1, list[1].id).ok, 'Jonas tar den')
eq(cb('duty', 1), false, 'Jonas går av vakt')
eq(cb('init', 10).order.status, 'open', 'oppdraget er ledig igjen')
eq(statebags[1].bergingJob, nil, 'statebag fjernet ved vaktslutt')
eq(cb('accept', 1, list[1].id).error, 'Du må være på vakt.', 'av vakt kan ikke ta oppdrag')

-- ================================================================ kunden forlater byen
check(cb('accept', 2, list[1].id).ok, 'Ola tar den')
local before = notesFor(2, 'Oppdraget er avlyst')
_G.source = 10
handlers['playerDropped']()
eq(notesFor(2, 'Oppdraget er avlyst'), before + 1, 'Ola får beskjed')
eq(statebags[2].bergingJob, nil, 'Olas statebag fjernet')
eq(#cb('init', 2).jobs, 0, 'listen er tom')

-- ================================================================ ubesvart oppdrag går ut
now = now + 60
check(cb('order', 11, { reason = 'Punktering', place = 'x', area = 'y' }).ok, 'Per bestiller')
now = now + Config.OpenMinutes * 60 + 61
tick()
eq(notesFor(11, 'Ingen tok oppdraget'), 1, 'Per får beskjed om at ingen tok det')
eq(cb('init', 11).order, nil, 'bestillingen er borte')

-- ================================================================ kunden avlyser selv
now = now + 60
check(cb('order', 11, { reason = 'Står fast', place = 'x', area = 'y' }).ok, 'Per bestiller igjen')
check(cb('cancel', 11), 'Per avlyser')
eq(cb('cancel', 11), false, 'ingenting å avlyse')
eq(#cb('init', 2).jobs, 0, 'Ola ser ingen oppdrag')

print(('shift_berging: %d sjekker ok'):format(checks))
