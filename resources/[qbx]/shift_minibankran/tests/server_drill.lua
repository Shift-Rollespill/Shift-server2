-- Server: drillState-validering (Trello #129)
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
local pos = { [3] = vec3(100, 200.8, 30), [4] = vec3(100, 260, 30) }
GetPlayerPed = function(s) return pos[s] and s or 0 end
GetEntityCoords = function(p) return pos[p] end
GetGameTimer = function() return 0 end
GetPlayerIdentifierByType = function(s) return 'license:' .. s end
GetResourceState = function() return 'missing' end
GetCurrentResourceName = function() return 'shift_minibankran' end
exports = setmetatable({}, { __index = function() return { Search = function() return 1 end, GetDutyCountType = function() return 1 end } end })
local cfgsrc = io.open(arg[1] .. '/shared/config.lua'):read('a'):gsub('`([%w_]+)`', '1')
load(cfgsrc)()
dofile(arg[1] .. '/shared/util.lua')
dofile(arg[1] .. '/server/main.lua')
local key = AtmKey(vec3(100, 200, 30))
local function fire(src, ...) source = src evs['shift_minibankran:drillState'](...) end
local function drills() local n = 0 for _, s in ipairs(sent) do if s[1] == 'shift_minibankran:client:drill' then n = n + 1 end end return n end
fire(3, key, true) assert(drills() == 0, 'ukjent minibank skal ignoreres')
source = 3 assert(cbs['shift_minibankran:begin'](3, key, vec3(100, 200, 30), 1).ok)
fire(4, key, true) assert(drills() == 0, 'annen spiller enn pryeren skal ignoreres')
fire(3, 'tull', true) assert(drills() == 0, 'ugyldig nøkkel')
fire(3, key, true) assert(drills() == 1 and sent[#sent][5] == true, 'pryeren skal kringkastes')
fire(3, key, true) assert(drills() == 1, 'ingen dobbel på')
fire(4, key, false) assert(drills() == 1, 'andre kan ikke slå av')
fire(3, key, false) assert(drills() == 2 and sent[#sent][5] == false, 'av')
fire(3, key, false) assert(drills() == 2, 'ingen dobbel av')
fire(3, key, true) assert(drills() == 3)
source = 3 evs.playerDropped() assert(drills() == 4 and sent[#sent][5] == false, 'playerDropped slår av')
print('server drillState: alle 10 sjekker OK')
