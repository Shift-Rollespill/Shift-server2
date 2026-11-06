-- Atferdstester for shift_minibankran sin server: validering, cooldowns, trinn i rekkefølge,
-- loot kan bare tas én gang og bare i nærheten. Kjøres fra ressursmappen:
--   lua tests/server_test.lua .
local dir = arg[1] or '.'
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V3 = {}
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V3) end
V3.__sub = function(a, b) return vec3(a.x - b.x, a.y - b.y, a.z - b.z) end
V3.__len = function(a) return math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2) end

local cbs, evs, sent = {}, {}, {}
lib = { callback = { register = function(n, f) cbs[n] = f end }, logger = function() end }
GlobalState = {}
RegisterNetEvent = function(n, f) evs[n] = f end
AddEventHandler = function(n, f) evs[n] = f end
TriggerClientEvent = function(n, target, ...) sent[#sent + 1] = { n, target, ... } end
SetTimeout = function() end
local pos = {}
GetPlayerPed = function(s) return pos[s] and s or 0 end
GetEntityCoords = function(p) return pos[p] end
local timer = 0
GetGameTimer = function() return timer end
GetPlayerIdentifierByType = function(s) return 'license:' .. s end
GetResourceState = function() return 'missing' end
GetCurrentResourceName = function() return 'shift_minibankran' end
local police, drills, inv = 1, 1, {}
exports = setmetatable({}, { __index = function(_, name)
    return setmetatable({}, { __index = function(_, fn)
        return function(_, ...)
            local a = { ... }
            if fn == 'GetDutyCountType' then return police end
            if fn == 'Search' then return drills end
            if fn == 'CanCarryItem' then return not inv.full end
            if fn == 'AddItem' then inv[a[2]] = (inv[a[2]] or 0) + a[3] return true end
            return true
        end
    end })
end })
local realRandom = math.random

local cfgsrc = io.open(dir .. '/shared/config.lua'):read('a'):gsub('`([%w_]+)`', '1')
load(cfgsrc)()
dofile(dir .. '/shared/util.lua')
dofile(dir .. '/server/main.lua')

local at = vec3(100, 200, 30)
local key = AtmKey(at)
local function begin(src, k, c, side) return cbs['shift_minibankran:begin'](src, k, c, side) end
local function stage(src, k, n) return cbs['shift_minibankran:stage'](src, k, n) end
local function collect(src, k, i) return cbs['shift_minibankran:collect'](src, k, i) end

pos[1] = vec3(100, 201, 30)  -- raner
pos[2] = vec3(100, 202, 30)  -- tilskuer
pos[3] = vec3(900, 900, 30)  -- langt unna

-- ================================================================ validering av begin
eq(begin(1, 'tull', at, 1).ok, false, 'ugyldig nøkkel')
eq(begin(1, key, { x = 1, y = 2 }, 1).ok, false, 'mangler z')
eq(begin(1, key, vec3(500, 500, 30), 1).ok, false, 'nøkkel stemmer ikke med koordinatene')
eq(begin(3, key, at, 1).reason, 'error.too-far', 'må stå ved minibanken')
police = 0
eq(begin(1, key, at, 1).reason, 'error.no-police', 'krever politi på vakt')
police = 1
drills = 0
eq(begin(1, key, at, 1).reason, 'error.missing-item', 'krever drill')
drills = 1

-- Mislykkede forsøk legger ikke igjen poster i minnet (kan ikke fylles med søppelnøkler).
local function countAtms()
    -- atms er lokal; tell via hvor mange ganger lockedState-en ville bli bygget: bruk reset-hendelser
    return 0
end

-- ================================================================ vellykket start og trinn i rekkefølge
local r = begin(1, key, at, 1)
check(r.ok, 'ranet starter: ' .. tostring(r.reason))
eq(begin(2, key, at, 1).reason, 'error.busy', 'bare én som pryer')
eq(stage(2, key, 1), false, 'tilskueren kan ikke melde trinn')
eq(stage(1, key, 2), false, 'trinn i feil rekkefølge')
eq(stage(1, key, 1), false, 'for raskt trinn avvises')
timer = timer + 5000
eq(stage(1, key, 1), true, 'trinn 1 etter nok tid')
eq(stage(1, key, 1), false, 'samme trinn to ganger')
timer = timer + 5000
eq(stage(1, key, 2), true, 'trinn 2')
pos[1] = vec3(300, 300, 30)
timer = timer + 5000
eq(stage(1, key, 3), false, 'må stå ved minibanken for siste trinn')
pos[1] = vec3(100, 201, 30)
eq(stage(1, key, 3), true, 'siste trinn åpner minibanken')
check(GlobalState.shiftMinibankLocked[key], 'minibanken er låst/åpnet')
eq(begin(2, key, at, 1).reason, 'error.already-open', 'allerede åpen')

-- ================================================================ loot kan bare tas én gang, bare i nærheten
local c1 = collect(2, key, 1)
check(c1.ok, 'tilskueren kan plukke opp')
eq(collect(2, key, 1).ok, false, 'samme haug to ganger')
eq(collect(2, key, 1.5).ok, false, 'ugyldig haug-indeks')
eq(collect(2, key, 'x').ok, false, 'ikke-tall som indeks')
eq(collect(3, key, 2).reason, 'error.too-far', 'må være nær')
inv.full = true
eq(collect(2, key, 2).reason, 'error.full', 'full sekk')
inv.full = nil
check(collect(2, key, 2).ok, 'haug 2 etter at sekken er tom igjen')
check(inv.rolled_cash >= Config.loot.stackMin * 2 - 1, 'pengene havnet i sekken')

-- ================================================================ cooldown per spiller (lisens), ikke per minibank
local at2 = vec3(400, 401, 30)
pos[1] = vec3(400, 402, 30)
eq(begin(1, AtmKey(at2), at2, 1).reason, 'error.cooldown-player', 'samme spiller kan ikke rane en ny minibank rett etter')
-- En annen spiller kan, og et avbrutt/mislykket forsøk etterlater ingenting.
pos[2] = vec3(400, 402, 30)
check(begin(2, AtmKey(at2), at2, 1).ok, 'spiller 2 kan rane en annen minibank')
-- Avbryter og lar spiller 1 ta over (pryingBy frigjøres)
evs['shift_minibankran:abort'] = evs['shift_minibankran:abort']
source = 2
evs['shift_minibankran:abort'](AtmKey(at2))
eq(stage(2, AtmKey(at2), 1), false, 'etter avbrudd kan ikke trinn meldes')

-- ================================================================ ugyldige koordinater lager ikke poster
-- Spiller 3 prøver mange søppelkoordinater uten drill: ingenting skal lagres (ingen minnelekkasje).
drills = 0
pos[3] = vec3(900, 900, 30)
for i = 1, 50 do
    local c = vec3(900 + i * 0.1, 900, 30)
    eq(begin(3, AtmKey(c), c, 1).ok, false, 'uten drill')
end
drills = 1
local function atmCount()
    local f, i = cbs['shift_minibankran:begin'], 1
    while true do
        local name, val = debug.getupvalue(f, i)
        if not name then return nil end
        if name == 'atms' then local n = 0 for _ in pairs(val) do n = n + 1 end return n end
        i = i + 1
    end
end
pos[1] = vec3(700, 700, 30) -- spiller 1 har cooldown
local before = atmCount()
check(before, 'fant atms-tabellen')
for i = 1, 50 do
    local c = vec3(700 + i * 0.04, 700, 30)
    eq(begin(1, AtmKey(c), c, 1).reason, 'error.cooldown-player', 'cooldown gjelder')
end
eq(atmCount(), before, 'avviste forsøk lagrer ingen minibankposter')

print(('shift_minibankran server: %d sjekker ok'):format(checks))
