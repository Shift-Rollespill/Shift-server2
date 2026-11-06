-- Test av shift_payment:getCharacterNames (fakturamottakere med karakternavn).
-- Kjøres fra ressursmappen:  lua tests/character_names_test.lua
local callbacks, events = {}, {}

-- MySQL: alt kan kalles, ingenting skjer
local noop = setmetatable({}, { __call = function() end, __index = function() return function() end end })
MySQL = setmetatable({}, { __index = function() return noop end })
lib = { callback = { register = function(name, fn) callbacks[name] = fn end } }
function CreateThread() end -- seeding/migrering kjøres ikke i testen
function Wait() end
function RegisterNetEvent(name, fn) events[name] = fn end
function GetPlayerPed() return 0 end

local players = {
    [1] = { PlayerData = { charinfo = { firstname = 'Ola', lastname = 'Nordmann' } } },
    [2] = { PlayerData = { charinfo = { firstname = 'Kari', lastname = 'Hansen' } } },
    [3] = { PlayerData = {} }, -- ingen charinfo ennå
}
exports = setmetatable({}, { __index = function(_, resource)
    return setmetatable({}, { __index = function(_, fn)
        return function(_, ...)
            if resource == 'qbx_core' and fn == 'GetPlayer' then return players[select(1, ...)] end
        end
    end })
end })

Config = {}
dofile('server/server.lua')

local get = assert(callbacks['shift_payment:getCharacterNames'], 'shift_payment:getCharacterNames er ikke registrert på serveren')

local list = get(1, { 1, 2, 3, 99, 'x', '2' })
assert(#list == 3, 'forventet 3 treff (1, 2 og "2" som tall), fikk ' .. #list)
assert(list[1].id == 1 and list[1].name == 'Ola Nordmann')
assert(list[2].id == 2 and list[2].name == 'Kari Hansen')
assert(list[3].id == 2, 'tallstreng skal tolkes som server-id')

assert(#get(1, nil) == 0 and #get(1, 'abc') == 0 and #get(1, {}) == 0, 'ugyldig input skal gi tom liste')

local many = {}
for i = 1, 500 do many[i] = 1 end
assert(#get(1, many) == 128, 'listen skal kuttes ved 128 oppføringer')

print('PASS: shift_payment:getCharacterNames (navn, ugyldig input, grense 128)')
