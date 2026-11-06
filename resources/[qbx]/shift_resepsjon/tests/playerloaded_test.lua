-- Test: QBCore:Server:PlayerLoaded i shift_resepsjon er serverintern og stoler ikke på tabellen som sendes med.
-- Kjøres fra ressursmappen:  lua tests/playerloaded_test.lua
local handlers, netEvents, setMeta = {}, {}, {}
local noop = setmetatable({}, { __call = function() end, __index = function() return function() end end })
MySQL = setmetatable({}, { __index = function() return noop end })
lib = setmetatable({ callback = { register = function() end } }, { __index = function() return function() end end })
function CreateThread() end
function Wait() end
function RegisterNetEvent(name, fn) netEvents[name] = fn end
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterCommand() end
function locale(k) return k end
Config = setmetatable({}, { __index = function() return {} end })

local real = {
    [5] = { PlayerData = { source = 5, metadata = { licences = { driver = true } } } }, -- har førerkort
    [6] = { PlayerData = { source = 6, metadata = {} } },                               -- mangler licences
}
exports = setmetatable({}, { __index = function(_, resource)
    return setmetatable({}, { __index = function(_, fn)
        return function(_, ...)
            if resource == 'qbx_core' and fn == 'GetPlayer' then return real[(...)] end
            if resource == 'qbx_core' and fn == 'SetMetadata' then
                local id, key, value = ...
                setMeta[#setMeta + 1] = { id = id, key = key, value = value }
            end
        end
    end })
end })

dofile('server.lua')

assert(handlers['QBCore:Server:PlayerLoaded'], 'handler mangler')
assert(not netEvents['QBCore:Server:PlayerLoaded'], 'PlayerLoaded må ikke registreres som nettverks-event (klient kunne forfalsket det)')

local fire = handlers['QBCore:Server:PlayerLoaded']

-- forfalsket tabell som peker på spiller 5 (som har førerkort) uten licences: ingenting skal skje
fire({ PlayerData = { source = 5, metadata = {} } })
assert(#setMeta == 0, 'falsk payload nullstilte en annen spillers licences')

-- ekte spiller uten licences får tom tabell
fire({ PlayerData = { source = 6, metadata = {} } })
assert(#setMeta == 1 and setMeta[1].id == 6 and setMeta[1].key == 'licences', 'spiller uten licences skal få tom tabell')

-- ugyldig input kaster ikke
fire(nil); fire({}); fire({ PlayerData = {} }); fire({ PlayerData = { source = 999 } })
assert(#setMeta == 1)

print('PASS: shift_resepsjon PlayerLoaded (internt event, bruker ekte spillerdata)')
