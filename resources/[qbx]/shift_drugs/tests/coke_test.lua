-- Tester for coke-delene: høsting (avstand + tempo), pakking (pose brukes opp) og weed-sikring.
-- Kjøres fra ressursmappen:  lua tests/coke_test.lua
local checks = 0
local function check(v, msg) checks = checks + 1; assert(v, msg) end
local function eq(a, b, msg) check(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
vector3 = vec3
function vec2(x, y) return { x = x, y = y } end
function vector4(x, y, z, w) return { x = x, y = y, z = z, w = w } end

local realTime = os.time
local now = 1800000000
os.time = function(t) if t then return realTime(t) end return now end
local timer = 0
function GetGameTimer() return timer end
function Wait() coroutine.yield() end
function CreateThread(fn) local co = coroutine.create(fn) assert(coroutine.resume(co)) end

local players = {}
function GetPlayerPed(src) return players[src] and ('ped' .. src) or 0 end
function GetEntityCoords(ped) return players[tonumber(ped:sub(4))].pos end
local handlers, callbacks = {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
function TriggerClientEvent() end
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }

local inv, full = {}, {}
local function give(src, item, n) inv[src] = inv[src] or {} inv[src][item] = (inv[src][item] or 0) + n end
local function count(src, item) return (inv[src] or {})[item] or 0 end
exports = { ox_inventory = {
    Search = function(_, src, _, item) return count(src, item) end,
    RemoveItem = function(_, src, item, n) if count(src, item) < n then return false end inv[src][item] = inv[src][item] - n return true end,
    AddItem = function(_, src, item, n) if full[src] and full[src][item] then return false end give(src, item, n) return true end,
} }
MySQL = { query = { await = function() return {} end }, insert = { await = function() return 1 end } }

local realRandom = math.random
Config = {}
local function loadCfx(path)
    local f = io.open(path); local src = f:read('a'); f:close()
    assert(load((src:gsub('`([^`]*)`', '"%1"')), '@' .. path))()
end
loadCfx('config/config_coke.lua')
loadCfx('config/config_meth.lua')
dofile('server/growing_coke.lua')
dofile('server/packing_coke.lua')
local function cb(name, src, ...) return callbacks['shift_drugs:server:' .. name](src, ...) end

-- ================================================================ høsting
local plot = Config.Growing.plots[1]
players[1] = { pos = vec3(plot.coords.x + 1, plot.coords.y, plot.coords.z) }
players[2] = { pos = vec3(0, 0, 0) }
give(1, 'trimming_scissors', 1) give(2, 'trimming_scissors', 1)
now = now + Config.Growing.matureAfterSeconds + 10 -- busken er moden

local ok, err = cb('harvestPlot', 2, plot.id)
eq(err, 'too_far', 'kan ikke høste fra den andre siden av kartet')
eq(count(2, 'coke_leaf'), 0, 'ingen blader uten å stå ved busken')

timer = 100000
ok = cb('harvestPlot', 1, plot.id)
check(ok, 'høster ved busken')
local leaves = count(1, 'coke_leaf')
check(leaves > 0, 'fikk blader')
-- Neste plukk umiddelbart (ny busk eller samme) avvises for fort.
ok, err = cb('harvestPlot', 1, Config.Growing.plots[2].id)
eq(err, 'too_fast', 'for raskt andre plukk')
eq(count(1, 'coke_leaf'), leaves, 'ingen ekstra blader ved for raskt plukk')
timer = timer + Config.Growing.minHarvestGapSeconds * 1000 + 1
players[1].pos = vec3(Config.Growing.plots[2].coords.x, Config.Growing.plots[2].coords.y, Config.Growing.plots[2].coords.z)
ok = cb('harvestPlot', 1, Config.Growing.plots[2].id)
check(ok, 'plukk på nytt etter pausen på en annen busk')
eq(select(2, cb('harvestPlot', 1, 'finnes_ikke')), 'invalid_plot', 'ukjent busk')

-- ================================================================ pakking
give(3, 'coke', 3) give(3, 'empty_bag', 1)
eq(cb('packBag', 3, 'coke'), 'ok', 'pakker coke')
eq(count(3, 'empty_bag'), 0, 'posen er brukt opp')
eq(count(3, 'coke_bag'), 1, 'en pose coke')
eq(cb('packBag', 3, 'coke'), 'no_bag', 'ingen pose = ingen pakking')
eq(count(3, 'coke'), 2, 'coken er urørt uten pose')
give(3, 'empty_bag', 1)
full[3] = { coke_bag = true }
eq(cb('packBag', 3, 'coke'), 'inventory_full', 'full sekk')
eq(count(3, 'empty_bag'), 1, 'posen er tilbake ved full sekk')
eq(count(3, 'coke'), 2, 'coken er tilbake ved full sekk')

print(('coke: %d sjekker ok'):format(checks))
