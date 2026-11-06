-- Test: hud:server:GainStress / RelieveStress (brukt av vehiclekeys, sit, consumables, ps-buffs, wasabi)
-- havner i shift_stress. Kjøres fra ressursmappen:  lua tests/hud_compat_test.lua
local netEvents, metadata, now = {}, { [1] = { stress = 10 } }, 100000
local function noop() end
RegisterNetEvent = function(name, fn) netEvents[name] = fn end
AddEventHandler = noop
RegisterCommand = noop
CreateThread = noop
function Wait() end
SetTimeout = noop
function GetGameTimer() return now end
function GetPlayerName() return 'Test' end
function GetPlayers() return {} end
function IsPlayerAceAllowed() return false end
function GetCurrentResourceName() return 'shift_stress' end
function GetResourceState() return 'missing' end
local realPrint = print
function print() end
lib = setmetatable({ callback = { register = noop } }, { __index = function() return noop end })
exports = setmetatable({}, { __call = noop, __index = function(_, resource)
    return setmetatable({}, { __index = function(_, fn)
        return function(_, src, key, value)
            if resource == 'qbx_core' and fn == 'GetMetadata' then return metadata[src] and metadata[src][key] end
            if resource == 'qbx_core' and fn == 'SetMetadata' then metadata[src][key] = value end
        end
    end })
end })
function vector3(x, y, z) return { x = x, y = y, z = z } end
vec3 = vector3
function GetEntityCoords() return { x = 0, y = 0, z = 0 } end
function GetPlayerPed() return 0 end

dofile('config.lua')
dofile('shared/funksjoner.lua')
dofile('server/hoved.lua')

local gain = assert(netEvents['hud:server:GainStress'], 'hud:server:GainStress mangler')
local relieve = assert(netEvents['hud:server:RelieveStress'], 'hud:server:RelieveStress mangler')

source = 1
gain(3)
assert(metadata[1].stress == 13, 'GainStress skal øke stress, ble ' .. tostring(metadata[1].stress))

now = now + 10000 -- forbi nettverkscooldownen
gain(1000)
assert(metadata[1].stress <= 38, 'GainStress skal kuttes til maksEndringPerKall (25), ble ' .. tostring(metadata[1].stress))

now = now + 10000
relieve(5)
assert(metadata[1].stress <= 33 and metadata[1].stress >= 8, 'RelieveStress skal fjerne stress')
local before = metadata[1].stress

-- ugyldige verdier endrer ingenting
now = now + 10000
gain('abc'); gain(-5); gain(0); gain(nil); gain(0/0); gain(math.huge)
relieve('x'); relieve(-1); relieve(nil)
assert(metadata[1].stress == before, 'ugyldig input endret stress')

-- cooldown: to kall rett etter hverandre teller bare ett
now = now + 10000
local s0 = metadata[1].stress
gain(2); gain(2)
assert(metadata[1].stress == s0 + 2, 'cooldown skal blokkere det andre kallet')

-- relieve 100 nuller
now = now + 10000
relieve(100)
assert(metadata[1].stress == 0)

realPrint('PASS: shift_stress hud:server:GainStress/RelieveStress (verdi, tak, ugyldig input, cooldown)')
