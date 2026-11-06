-- Kjøres fra ressursmappen:  lua tests/server_test.lua
local checks = 0
local function eq(a, b, msg) checks = checks + 1 assert(a == b, (msg or '') .. ': ' .. tostring(a) .. ' ~= ' .. tostring(b)) end

local V = {}
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
local now = 1000
os.time = function() return now end

local players, duty = {}, { mechanic = 0, mechanic2 = 0 }
function GetPlayerPed(src) return players[src] and src or 0 end
function GetEntityCoords(ped) return players[ped].pos end
exports = { qbx_core = {
    GetPlayer = function(_, src) local p = players[src] return p and { PlayerData = { job = p.job } } end,
    GetDutyCountJob = function(_, job) return duty[job] or 0 end,
} }
local cbs = {}
lib = { callback = { register = function(n, f) cbs[n] = f end } }
function AddEventHandler() end

dofile('config.lua')
dofile('server/main.lua')
local function can(src) return cbs['shift_politireparasjon:canRepair'](src, 1) end
local function finish(src) return cbs['shift_politireparasjon:finish'](src, 1) end

local bench = Config.Benches[1].coords
players[1] = { pos = vec3(bench.x + 1, bench.y, bench.z), job = { name = 'police', type = 'leo', onduty = true } }
players[2] = { pos = vec3(bench.x, bench.y, bench.z), job = { name = 'police', type = 'leo', onduty = false } }
players[3] = { pos = vec3(bench.x, bench.y, bench.z), job = { name = 'mechanic', type = 'bodyshop', onduty = true } }
players[4] = { pos = vec3(bench.x + 50, bench.y, bench.z), job = { name = 'police', type = 'leo', onduty = true } }

eq(can(1), true, 'politi på vakt ved benken')
local _, why = can(2) eq(why, 'job', 'av vakt')
_, why = can(3) eq(why, 'job', 'mekaniker kan ikke')
_, why = can(4) eq(why, 'far', 'for langt unna')
duty.mechanic2 = 1
_, why = can(1) eq(why, 'mechanics', 'mekaniker på vakt stopper benken')
eq(finish(1), false, 'kan ikke fullføre heller')
duty.mechanic2 = 0
eq(finish(1), true, 'reparert')
_, why = can(1) eq(why, 'cooldown', 'pause etter reparasjon')
now = now + Config.CooldownSeconds
eq(can(1), true, 'kan igjen etter pausen')
print(('shift_politireparasjon: %d sjekker ok'):format(checks))
