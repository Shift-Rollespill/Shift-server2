-- Atferdstester for Flecca-ranet: to ranere, politi, tid, inventar og dispatch i minnet.
-- Kjøres fra ressursmappen:  lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__add = function(a, b) return setmetatable({ x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

local realTime = os.time
local now = 1800000000
os.time = function(t) if t then return realTime(t) end return now end
function Wait() coroutine.yield() end
function CreateThread(fn) local co = coroutine.create(fn) assert(coroutine.resume(co)) end

local players = {}
local function addPlayer(src, job, jtype, onduty, pos) players[src] = { cid = 'CID' .. src, job = job, type = jtype, onduty = onduty, pos = pos } end
function GetPlayerPed(src) return players[src] and src or 0 end
function GetPlayerName(src) return players[src] and ('spiller' .. src) or nil end
function GetEntityCoords(ped) return players[ped].pos end

local inv = {}
local function give(src, item, n) inv[src] = inv[src] or {} inv[src][item] = (inv[src][item] or 0) + (n or 1) end
local function count(src, item) return (inv[src] or {})[item] or 0 end
exports = {
    ox_inventory = {
        Search = function(_, src, _, item) return count(src, item) end,
        RemoveItem = function(_, src, item, n) if count(src, item) < n then return false end inv[src][item] = inv[src][item] - n return true end,
        AddItem = function(_, src, item, n) give(src, item, n) return true end,
        CanCarryItem = function(_, src) return not (_G.fullInventory and _G.fullInventory[src]) end,
    },
    qbx_core = {
        GetPlayer = function(_, src)
            local p = players[src]
            return p and { PlayerData = { citizenid = p.cid, job = { name = p.job, type = p.type, onduty = p.onduty } } } or nil
        end,
        GetDutyCountType = function(_, t)
            local n = 0
            for _, p in pairs(players) do if p.type == t and p.onduty then n = n + 1 end end
            return n
        end,
    },
}

local events, dispatches = {}, {}
function TriggerClientEvent(name, target, ...) events[#events + 1] = { name = name, target = target, args = { ... } } end
function TriggerEvent(name, data) if name == 'ps-dispatch:server:notify' then dispatches[#dispatches + 1] = data end end
local handlers, callbacks = {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }

local rolls = {}
local realRandom = math.random
math.random = function(a, b)
    if #rolls > 0 then local r = table.remove(rolls, 1) if a then return a end return r end
    if a == nil then return realRandom() end
    return realRandom(a, b)
end

do
    local f = io.open('config.lua'); local src = f:read('a'); f:close()
    assert(load((src:gsub('`([^`]*)`', '"%1"')), '@config.lua'))()
end
dofile('server/main.lua')
local function cb(name, src, ...) return callbacks['shift_fleecaran:' .. name](src, ...) end

local B = 2 -- Legion
local bank = Config.Banks[B]
local panel = bank.panel
addPlayer(1, 'unemployed', 'none', false, panel + vec3(0.5, 0, 0))   -- raner
addPlayer(2, 'unemployed', 'none', false, panel + vec3(0.8, 0.3, 0)) -- medraner
addPlayer(10, 'police', 'leo', true, vec3(0, 0, 0))
addPlayer(11, 'police', 'leo', true, vec3(0, 0, 0))

-- ================================================================ krav før start
local ok, err = cb('startHack', 1, B)
eq(err, 'cops', 'for lite politi (2 av 3)')
addPlayer(12, 'police', 'leo', true, vec3(0, 0, 0))
ok, err = cb('startHack', 1, B)
eq(err, 'no_item', 'trenger hackeenhet')
give(1, 'bt_hackdevice', 2)
ok, err = cb('startHack', 1, 99)
eq(err, 'error', 'ukjent bank')
players[1].pos = panel + vec3(10, 0, 0)
ok, err = cb('startHack', 1, B)
eq(err, 'too_far', 'må stå ved panelet')
players[1].pos = panel + vec3(0.5, 0, 0)
players[10].pos = panel + vec3(1, 0, 0)
ok, err = cb('startHack', 10, B)
eq(err, 'police', 'politiet raner ikke')

-- ================================================================ mislykket hacking
check(cb('startHack', 1, B), 'hackingen starter')
eq(#dispatches, 1, 'stille alarm')
eq(dispatches[1].jobs[1], 'leo', 'til politiet')
ok, err = cb('startHack', 2, B)
eq(err, 'busy', 'bare én om gangen')
ok, err = cb('finishHack', 2, B, true)
eq(err, 'error', 'bare den som startet kan fullføre')
rolls = { 0.1 } -- hackeenheten brenner opp
local _, res, broke = cb('finishHack', 1, B, false)
eq(res, 'failed', 'feilet')
eq(broke, true, 'enheten ødelagt')
eq(count(1, 'bt_hackdevice'), 1, 'en enhet igjen')
ok, err = cb('startHack', 1, B)
eq(err, 'cooldown', 'kort pause etter mislykket forsøk')
now = now + Config.FailCooldownSeconds

-- ================================================================ hacking går bra -> tidslås -> åpent
check(cb('startHack', 1, B), 'nytt forsøk')
-- Klienten kan ikke påstå «bestått» umiddelbart: serveren krever at tiden har gått.
do
    local before = count(1, 'bt_hackdevice')
    rolls = { 0.9 }
    local _, r0 = cb('finishHack', 1, B, true)
    eq(r0, 'failed', 'umiddelbart «bestått» regnes som juks')
    eq(FleecaState[B].status, 'idle', 'ranet er avbrutt')
    players[1].pos = Config.Banks[1].panel + vec3(0.5, 0, 0)
    ok, err = cb('startHack', 1, 1)
    eq(err, 'global', 'kort global pause etter mislykket forsøk (alarm-spam)')
    players[1].pos = panel + vec3(0.5, 0, 0)
    now = now + Config.FailCooldownSeconds
    check(cb('startHack', 1, B), 'nytt forsøk etter pausen')
end
now = now + Config.HackMinSeconds
local _, state, secs = cb('finishHack', 1, B, true)
eq(state, 'timelock', 'tidslåsen starter')
eq(secs, Config.TimelockSeconds, 'sekunder')
eq(count(1, 'bt_hackdevice'), 0, 'enheten brukes opp')
give(2, 'drill')
ok, err = cb('startDrill', 2, B, 1)
eq(err, 'closed', 'hvelvet er ikke åpent ennå')
give(2, 'bt_hackdevice')
players[2].pos = Config.Banks[1].panel + vec3(0.5, 0, 0)
ok, err = cb('startHack', 2, 1)
eq(err, 'global', 'bare ett Flecca-ran om gangen')
now = now + Config.TimelockSeconds
FleecaTick()
eq(FleecaState[B].status, 'open', 'hvelvet er åpent')
local last
for i = #events, 1, -1 do if events[i].name == 'shift_fleecaran:state' then last = events[i] break end end
eq(last.target, -1, 'alle får beskjed (døra svinger opp)')
eq(last.args[2].status, 'open', 'åpent i visningen')

-- ================================================================ bankboksene
local function at(l) return bank.lockers[l] + vec3(0.3, 0, 0) end
players[2].pos = at(1)
ok, err = cb('startDrill', 1, B, 1)
eq(err, 'too_far', 'raner 1 står ikke ved boksen')
check(cb('startDrill', 2, B, 1), 'raner 2 borer i boks 1')
players[1].pos = at(1)
give(1, 'drill')
ok, err = cb('startDrill', 1, B, 1)
eq(err, 'busy', 'to kan ikke bore i samme boks')
ok, err = cb('startDrill', 2, B, 2)
eq(err, 'too_far', 'ikke to bokser samtidig (står ved boks 1)')

-- for raskt = mislykket
local _, r1 = cb('finishDrill', 2, B, 1, true)
eq(r1, 'failed', 'serveren godtar ikke instant boring')
eq(FleecaState[B].lockers[1].opened, false, 'boksen er fortsatt lukket')

check(cb('startDrill', 2, B, 1), 'prøver igjen')
now = now + Config.DrillMinSeconds
rolls = {}
local _, r2, got, left = cb('finishDrill', 2, B, 1, true)
eq(r2, 'opened', 'boksen er åpnet')
eq(got[1].item, Config.Rewards.money.item, 'svarte penger')
check(count(2, 'black_money') >= Config.Rewards.money.min, 'fikk pengene')
eq(left, #bank.lockers - 1, 'bokser igjen')
ok, err = cb('startDrill', 1, B, 1)
eq(err, 'opened', 'tom boks')

-- politiet kan ikke bore
players[10].pos = at(4)
give(10, 'drill')
ok, err = cb('startDrill', 10, B, 4)
eq(err, 'police', 'politiet borer ikke bankbokser')
players[10].pos = vec3(0, 0, 0)

-- full sekk: boksen forblir lukket, ingenting forsvinner
players[2].pos = at(5)
check(cb('startDrill', 2, B, 5), 'raner 2 borer i boks 5')
now = now + Config.DrillMinSeconds
fullInventory = { [2] = true }
local okF, rF = cb('finishDrill', 2, B, 5, true)
eq(rF, 'full', 'full sekk gir beskjed')
eq(FleecaState[B].lockers[5].opened, false, 'boksen er fortsatt lukket når sekken er full')
fullInventory = nil

-- drillen går i stykker ved feil
players[1].pos = at(2)
check(cb('startDrill', 1, B, 2), 'raner 1 borer i boks 2')
now = now + Config.DrillMinSeconds
rolls = { 0.1 }
local _, r3, broke2 = cb('finishDrill', 1, B, 2, false)
eq(r3, 'failed', 'boringen feilet')
eq(broke2, true, 'drillen røk')
eq(count(1, 'drill'), 0, 'drillen er borte')
ok, err = cb('startDrill', 1, B, 2)
eq(err, 'no_drill', 'trenger ny drill')

-- logger ut midt i boringen
players[2].pos = at(3)
check(cb('startDrill', 2, B, 3), 'raner 2 borer i boks 3')
_G.source = 2
handlers['playerDropped']()
eq(FleecaState[B].lockers[3].busyBy, nil, 'boksen er ledig igjen')

-- tøm resten
for l = 2, #bank.lockers do
    players[2].pos = at(l)
    check(cb('startDrill', 2, B, l), 'borer boks ' .. l)
    now = now + Config.DrillMinSeconds
    local _, r = cb('finishDrill', 2, B, l, true)
    eq(r, 'opened', 'boks ' .. l)
end
check(FleecaState[B].emptyAt, 'alle bokser tomme')
now = now + Config.ResetAfterEmptyMinutes * 60
FleecaTick()
eq(FleecaState[B].status, 'idle', 'banken nullstilles kort tid etter')
eq(FleecaState[B].lockers[1].opened, false, 'boksene er fylt igjen')

-- ================================================================ pauser
give(1, 'bt_hackdevice')
players[1].pos = panel + vec3(0.5, 0, 0)
ok, err = cb('startHack', 1, B)
eq(err, 'cooldown', 'samme bank har lang pause')
local other = Config.Banks[1]
players[1].pos = other.panel + vec3(0.5, 0, 0)
ok, err = cb('startHack', 1, 1)
eq(err, 'global', 'global pause mellom Flecca-ran')
now = now + Config.GlobalCooldownMinutes * 60

-- ================================================================ politiet låser hvelvet
check(cb('startHack', 1, 1), 'ny bank')
now = now + Config.HackMinSeconds
check(cb('finishHack', 1, 1, true), 'hacket')
now = now + Config.TimelockSeconds
FleecaTick()
eq(FleecaState[1].status, 'open', 'åpent')
ok, err = cb('secure', 1, 1)
eq(err, 'not_police', 'ranerne kan ikke låse')
players[10].pos = other.panel + vec3(1, 0, 0)
check(cb('secure', 10, 1), 'politiet låser hvelvet')
eq(FleecaState[1].status, 'idle', 'ranet er stoppet')

-- ================================================================ tiden går ut
now = now + Config.BankCooldownMinutes * 60
local third = Config.Banks[3]
give(1, 'bt_hackdevice')
players[1].pos = third.panel + vec3(0.5, 0, 0)
check(cb('startHack', 1, 3), 'tredje bank')
now = now + Config.HackMinSeconds
check(cb('finishHack', 1, 3, true), 'hacket')
now = now + Config.TimelockSeconds
FleecaTick()
now = now + Config.ResetMinutes * 60
FleecaTick()
eq(FleecaState[3].status, 'idle', 'banken lukkes etter ' .. Config.ResetMinutes .. ' min')

-- hacker som går fra panelet / bruker for lang tid
now = now + Config.BankCooldownMinutes * 60
give(1, 'bt_hackdevice')
check(cb('startHack', 1, 3), 'starter')
now = now + Config.HackTimeoutSeconds + 1
FleecaTick()
eq(FleecaState[3].status, 'idle', 'hacking uten svar avbrytes')

print(('shift_fleecaran: %d sjekker ok'):format(checks))
