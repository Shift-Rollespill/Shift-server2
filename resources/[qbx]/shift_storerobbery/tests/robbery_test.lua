-- Run from the resource folder: lua tests/security_test.lua
package.path = './?.lua;' .. package.path
local callbacks, events, timers, positions, buckets = {}, {}, {}, {}, {}
local records, sequence, writes, failWrite = {}, 0, 0, false
local function clone(v)
    if type(v) ~= 'table' then return v end
    local result = {}; for k, value in pairs(v) do result[k] = clone(value) end
    return result
end
json = {
    encode = function(value)
        sequence = sequence + 1; local key = tostring(sequence)
        records[key] = clone(value); return key
    end,
    decode = function(value) return value == '{}' and {} or clone(assert(records[value])) end,
}
local mt = {}
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, mt) end
vec3 = vector3
mt.__sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end
mt.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
GlobalState = {}
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
function GetResourceState() return 'missing' end
function GetCurrentResourceName() return 'shift_storerobbery' end
function LoadResourceFile() return '{}' end
function SaveResourceFile() writes = writes + 1; return not failWrite end
function GetPlayerPed(player) return positions[player] and player or 0 end
function GetEntityCoords(player) return assert(positions[player]) end
function GetPlayerRoutingBucket(player) return buckets[player] or 0 end
function GetIdentifier(player) return positions[player] and 'citizen-' .. player end
function IsPlayerAceAllowed(player) return player == 1 end
function SetTimeout(ms, fn) timers[#timers + 1] = { ms = ms, fn = fn } end
function AddEventHandler(name, fn)
    events[name] = events[name] or {}; table.insert(events[name], fn)
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function RegisterCommand() end
function TriggerClientEvent() end
function locale(key) return key end
function EventLog() end
function GetName() return 'Test' end
function GetPoliceCount() return 2 end
function GetItemCount() return 1 end
function RemoveItem() end
local rewards = 0
function AddItem() rewards = rewards + 1 end
function AddMoney() rewards = rewards + 1 end
function PlayerLog() end
local function emit(name, player)
    source = player
    for _, fn in ipairs(events[name] or {}) do fn() end
end
local stores = require 'data.default'
positions[1],positions[2]=stores.registers[1],stores.registers[1]
dofile('server/main.lua')
local shared = require 'config.shared'
shared.setup.global.enable = false
shared.setup.cooldown = 0
local issuedNote
local noteCount,full=0,false
exports={ox_inventory={AddItem=function(_,player,item,count,metadata)
    assert(item=='store_safe_note'); if full then return false end; noteCount=noteCount+1; issuedNote=metadata; return true
end}}
local start = callbacks['lation_247robbery:StartRobbery']
assert(start(1))
assert(not start(2),'Second player started in occupied store')
local oldTimeout = timers[#timers].fn
emit('shift_storerobbery:cancelRegister', 1)
assert(not GlobalState.started, 'Cancel left robbery active')
positions[1] = stores.registers[2]
assert(start(1), 'Next store could not be robbed')
oldTimeout()
assert(GlobalState.started, 'Old timeout reset newer robbery')
positions[1] = stores.registers[3]
emit('lation_247robbery:CompleteRegisterRobbery', 1)
assert(rewards == 0, 'Paid register reward at another store')
positions[1] = stores.registers[2]
emit('lation_247robbery:CompleteRegisterRobbery', 1)
assert(rewards > 0)
local afterRegister = rewards
emit('lation_247robbery:CompleteRegisterRobbery', 1)
assert(rewards == afterRegister, 'Duplicate register reward')
assert(not issuedNote,'Register still gives a note')
local hack=callbacks['shift_storerobbery:computerNote']
assert(not hack(1),'Note awarded away from computer')
positions[1]=stores.computers[3]
assert(not hack(1),'Wrong store computer accepted')
positions[1]=stores.computers[2]
full=true;assert(not hack(1),'Full inventory accepted');full=false
assert(hack(1),'Successful PC hack gave no note')
assert(hack(1) and noteCount==1,'Duplicate PC reward')
positions[1] = stores.safes[3]
emit('lation_247robbery:CompleteSafeRobbery', 1)
assert(rewards == afterRegister, 'Paid safe reward at another store')
positions[1] = stores.safes[2]
emit('lation_247robbery:CompleteSafeRobbery', 1)
assert(rewards==afterRegister,'Safe payout bypassed code verification')
assert(issuedNote and issuedNote.code:match('^%d%d%d%d$'))
assert(not callbacks['shift_storerobbery:checkSafeCode'](1,'invalid'))
assert(callbacks['shift_storerobbery:checkSafeCode'](1,issuedNote.code))
local realTime=os.time
os.time=function() return realTime()+100 end
emit('lation_247robbery:CompleteSafeRobbery', 1)
assert(rewards > afterRegister and not GlobalState.started)
positions[2] = stores.registers[3]
assert(start(2))
emit('playerDropped', 2)
assert(not GlobalState.started, 'Disconnect left robbery active')
assert(not callbacks['shift_storerobbery:checkSafeCode'](1,issuedNote.code),'Old note authorized a finished robbery')
print('PASS: PC note, full inventory retry, duplicate protection, store ownership, safe verification and cleanup')
