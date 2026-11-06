-- Tester for shift_airdrop (serverlogikk) med falske qbx_core / ox_inventory / ox_lib. Kjøres fra ressursmappen:
--   lua tests/server_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

math.randomseed(7)
local T = { cb = {}, events = {}, timers = {}, threads = {}, now = 1000000, ms = 0, police = 3,
            players = {}, items = {}, stashes = {}, cmds = {}, handlers = {}, failAdd = false }

lib = { callback = { register = function(n, f) T.cb[n] = f end },
        addCommand = function(n, _, f) T.cmds[n] = f end }
os.time = function() return T.now end
function GetGameTimer() return T.ms end
function GetCurrentResourceName() return 'shift_airdrop' end
function SetTimeout(ms, f) T.timers[#T.timers + 1] = { ms = ms, f = f } end
function TriggerClientEvent(name, target, ...) T.events[#T.events + 1] = { name = name, target = target, args = { ... } } end
function AddEventHandler(n, f) T.handlers[n] = f end
function GetPlayerPed(src) return T.players[src] and src or 0 end
function GetEntityCoords(src) return T.players[src].coords end
function GetPlayerName(src) return 'P' .. tostring(src) end
function SetEntityCoords() end
function GetPlayers()
    local out = {}
    for src in pairs(T.players) do out[#out + 1] = tostring(src) end
    table.sort(out)
    return out
end
function Wait() coroutine.yield() end
function CreateThread(fn)
    local co = coroutine.create(fn)
    T.threads[#T.threads + 1] = co
    assert(coroutine.resume(co))
end
local function tick() for _, co in ipairs(T.threads) do assert(coroutine.resume(co)) end end

exports = {
    qbx_core = {
        GetDutyCountType = function() return T.police end,
        GetPlayer = function(_, src)
            local p = T.players[src]
            return p and p.cid and { PlayerData = { citizenid = p.cid } } or nil
        end,
    },
    ox_inventory = {
        GetSlot = function(_, src, slot) return T.items[src] and T.items[src][slot] end,
        RemoveItem = function(_, src, _, _, _, slot) T.items[src][slot] = nil return true end,
        SetMetadata = function(_, src, slot, md) T.items[src][slot].metadata = md end,
        RegisterStash = function(_, id) T.stashes[id] = {} end,
        AddItem = function(_, id, item)
            if T.failAdd then return false end
            local s = T.stashes[id]; s[#s + 1] = item return true
        end,
        ClearInventory = function(_, id) T.stashes[id] = nil end,
    },
}

dofile('config.lua')
dofile('server/main.lua')

local function player(src, cid, x, y, z) T.players[src] = { cid = cid, coords = vec3(x or 0, y or 0, z or 0) } end
local function move(src, x, y, z) T.players[src].coords = vec3(x, y, z) end
local function giveBurner(src, slot, uses)
    T.items[src] = T.items[src] or {}
    T.items[src][slot or 1] = { name = 'burner_phone', metadata = uses and { uses = uses } or nil }
end
local function call(n, ...) return T.cb[n](...) end
local function eventsOf(name, target)
    local out = {}
    for _, e in ipairs(T.events) do if e.name == name and (target == nil or e.target == target) then out[#out + 1] = e end end
    return out
end
local function runTimers(upto)
    for _, t in ipairs(T.timers) do if t.ms <= upto and not t.done then t.done = true t.f() end end
end
local function zoneXYZ(i) local c = Config.zones[i].coords return c.x, c.y, c.z end
local function dropIn(zone)
    for i = #T.events, 1, -1 do
        local e = T.events[i]
        if e.name == 'shift_airdrop:drop' and e.args[1].zone == zone then return e.args[1].id end
    end
end

-- 1. For få politi
player(1, 'A1'); giveBurner(1)
T.police = 2
eq(call('shift_airdrop:call', 1, 1), false, 'avvist uten 3 politi')
check(T.items[1][1] ~= nil, 'telefonen beholdes')

-- 2. Vellykket bestilling. Spiller 21 står langt unna alle soner.
T.police = 3
player(21, 'FAR21', 90000, 90000, 0)
local okc, _, info = call('shift_airdrop:call', 1, 1)
check(okc == true and info and info.id, 'godkjent bestilling')
eq(#eventsOf('shift_airdrop:drop', -1), 0, 'drop kringkastes ikke til alle (-1)')
eq(#eventsOf('shift_airdrop:drop', 21), 0, 'spiller langt unna får ikke koordinatene')
eq(T.items[1][1].metadata.uses, 2, 'uses talt ned til 2')

-- 3. Cooldown og flere spillere
player(2, 'B2'); giveBurner(2)
eq(call('shift_airdrop:call', 2, 1), false, 'global cooldown stopper spiller 2')
T.now = T.now + Config.globalCooldown + 1
eq(call('shift_airdrop:call', 1, 1), false, 'personlig cooldown stopper spiller 1')
check(call('shift_airdrop:call', 2, 1), 'spiller 2 slipper gjennom etter global cooldown')
T.now = T.now + Config.globalCooldown + 1

-- ugyldige slots og feil item
player(7, 'G7'); giveBurner(7)
for _, bad in ipairs({ 99, 'x', -1, 0, 1.5, 0 / 0, math.huge, {}, false }) do
    eq(call('shift_airdrop:call', 7, bad), false, 'ugyldig slot avvises: ' .. tostring(bad))
end
eq(call('shift_airdrop:call', 7, nil), false, 'nil som slot avvises')
T.items[7][2] = { name = 'WEAPON_PISTOL' }
eq(call('shift_airdrop:call', 7, 2), false, 'feil item i slot avvises')
check(T.items[7][2] ~= nil, 'feil item røres ikke')
player(8, nil); giveBurner(8)
eq(call('shift_airdrop:call', 8, 1), false, 'spiller uten karakter avvises')

-- 4. Siste bruk fjerner telefonen
player(3, 'C3'); giveBurner(3, 1, 1)
check(call('shift_airdrop:call', 3, 1), 'bestilling med siste bruk ok')
check(T.items[3][1] == nil, 'burner fjernet ved 0 bruk')

-- 5. Kontrollert drop i sone 2 (admin) og åpning
local ax, ay, az = zoneXYZ(2)
player(30, 'ADM30', ax, ay, az)
T.cmds['airdrop'](30, { sone = 2 })
local dropId = dropIn(2)
check(dropId, 'drop i sone 2 laget')
eq(#eventsOf('shift_airdrop:drop', 30), 1, 'spiller i sonen fikk drop-eventet')
local stateBefore = call('shift_airdrop:sync', 30)
check(#stateBefore >= 1 and stateBefore[1].coords, 'sync gir drops i nærheten med koordinater')
for _, i in ipairs(stateBefore) do check(i.stash == nil, 'sync lekker ikke stash-id') end

runTimers(100000) -- alle drops er landet
local p4, p5, p6 = 40, 41, 42
player(p4, 'D4', ax, ay, az); player(p5, 'E5', ax + 1, ay, az); player(p6, 'F6', ax + 500, ay, az)
eq(call('shift_airdrop:open', p4, dropId), false, 'åpne uten begin avvises')
eq(call('shift_airdrop:begin', p6, dropId), false, 'begin fra 500 m avvises')
check(call('shift_airdrop:begin', p4, dropId), 'begin ved kassen ok')
T.ms = T.ms + 1000
eq(call('shift_airdrop:open', p4, dropId), false, 'åpne etter 1 s (progress hoppet over) avvises')
T.ms = T.ms + Config.openTime
call('shift_airdrop:begin', p5, dropId)

-- ugyldige id-er kaster ikke feil
for _, bad in ipairs({ 'x', {}, 0 / 0, -1, 1e9, false }) do
    eq(call('shift_airdrop:begin', p4, bad), false, 'begin med ugyldig id')
    eq(call('shift_airdrop:open', p4, bad), false, 'open med ugyldig id')
end
eq(call('shift_airdrop:begin', p4, nil), false, 'begin uten id')

-- feil under fylling: kassen forblir lukket og kan åpnes på nytt, uten halvfylt stash
T.failAdd = true
eq(call('shift_airdrop:open', p4, dropId), false, 'fylling feiler: åpning avvises')
local nStash = 0
for _ in pairs(T.stashes) do nStash = nStash + 1 end
eq(nStash, 0, 'halvfylt stash ryddes bort')
T.failAdd = false

local ok, stash = call('shift_airdrop:open', p4, dropId)
check(ok == true and stash, 'åpne etter full tid gir stash')
check(stash:match('^airdrop_%d+_%d+_%d+_%d+$'), 'stash-id har tilfeldig suffiks: ' .. tostring(stash))
check(#T.stashes[stash] == 2 or #T.stashes[stash] == 3, 'stash har våpen + ammo (+ evt. blueprint)')
check(T.stashes[stash][1] == 'WEAPON_SMG' or T.stashes[stash][1] == 'WEAPON_MACHINEPISTOL', 'våpen er SMG eller maskinpistol')
local opened = eventsOf('shift_airdrop:opened')
eq(#opened, 1, 'opened-event sendt én gang')
check(opened[1].args[2] == nil, 'opened-event uten stash-id')
local ok2, stash2 = call('shift_airdrop:open', p5, dropId)
check(ok2 == true and stash2 == stash, 'spiller 5 ser i samme åpnede kasse')
local n = 0
for _ in pairs(T.stashes) do n = n + 1 end
eq(n, 1, 'kassen opprettes kun én gang')
eq(call('shift_airdrop:open', p6, dropId), false, 'spiller 500 m unna kan ikke åpne')
eq(call('shift_airdrop:begin', p4, dropId), false, 'begin på allerede åpnet kasse avvises')

-- avstandssjekk i planet: innenfor ok, utenfor nei, 70 m høyde nei, z-feil i config (30 m) ok
player(50, 'R50', ax + Config.interactRange - 1, ay, az)
check(call('shift_airdrop:open', 50, dropId), 'åpnet kasse kan sees innenfor interactRange')
move(50, ax + Config.interactRange + 1, ay, az)
eq(call('shift_airdrop:open', 50, dropId), false, 'utenfor interactRange avvises')
move(50, ax, ay, az + 70)
eq(call('shift_airdrop:open', 50, dropId), false, '70 m over kassen avvises')
move(50, ax, ay, az - 30)
check(call('shift_airdrop:open', 50, dropId), 'z-feil i config på 30 m tåles')

-- 6. Nærhetsbasert avsløring: spiller langt unna får drop først når han kommer nær
local bx, by, bz = zoneXYZ(5)
player(60, 'W60', bx + 5000, by, bz)
player(62, 'O62', bx, by, bz) -- observatør i sonen, får drop-eventet med en gang
T.cmds['airdrop'](30, { sone = 5 })
local id5 = dropIn(5)
check(id5, 'drop i sone 5 laget')
eq(#eventsOf('shift_airdrop:drop', 60), 0, 'spiller 5 km unna får ikke drop-eventet')
eq(#call('shift_airdrop:sync', 60), 0, 'sync gir ingenting til spiller 5 km unna')
tick()
eq(#eventsOf('shift_airdrop:known', 60), 0, 'ingen push til spiller langt unna')
move(60, bx + 100, by, bz)
tick()
eq(#eventsOf('shift_airdrop:known', 60), 1, 'push når spilleren kommer nær')
tick()
eq(#eventsOf('shift_airdrop:known', 60), 1, 'push sendes bare én gang')
local known = eventsOf('shift_airdrop:known', 60)[1]
check(known.args[2].x == bx and known.args[1].stash == nil, 'known har koordinater, ikke stash-id')
-- sync markerer som informert (ingen dobbel push)
player(61, 'W61', bx + 50, by, bz)
eq(#call('shift_airdrop:sync', 61), 1, 'sync gir drop i nærheten')
tick()
eq(#eventsOf('shift_airdrop:known', 61), 0, 'ingen push etter sync')
-- frakobling rydder opp
source = 40
call('shift_airdrop:begin', 40, id5)
T.handlers['playerDropped']()
for _, d in pairs({ 1 }) do check(true, 'playerDropped kaster ikke') end

-- 7. Opprydding
T.handlers['onResourceStop']('annen_ressurs')
check(T.stashes[stash] ~= nil, 'annen ressurs stoppet: ikke rør stash')
T.handlers['onResourceStop']('shift_airdrop')
check(T.stashes[stash] == nil, 'ressursstopp rydder åpnede kasser')

runTimers(100000000)
check(#eventsOf('shift_airdrop:remove') >= 1, 'kasse fjernet hos klientene')
eq(call('shift_airdrop:open', p4, dropId), false, 'åpne etter fjerning avvises')
eq(#call('shift_airdrop:sync', p4), 0, 'sync tom etter opprydding')

print(('OK – %d sjekker'):format(checks))
