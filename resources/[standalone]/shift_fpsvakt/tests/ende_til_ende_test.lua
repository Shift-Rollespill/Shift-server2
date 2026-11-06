-- Kjører client.lua med falske natives i 12 virtuelle minutter, sender sammendragene
-- gjennom Agg.merge og lager rapporten. Fanger logikkfeil som luac ikke ser.
-- Kjør fra ressursmappen: lua tests/ende_til_ende_test.lua
package.path = './shared/?.lua;' .. package.path
local Agg = require('agg')

local failures = 0
local function check(name, cond, detail)
    if cond then print('OK    ' .. name) else failures = failures + 1; print('FEIL  ' .. name .. (detail and ('  (' .. detail .. ')') or '')) end
end

-- vec3 med lengde-operator
local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end
function vec3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

local clock, frames, second = 0, 0, 0
local pos = vec3(440, -980, 30)
local sent = {}
local inInterior, phoneOpen = false, false

function require(name) return Agg end
LocalPlayer = { state = { isLoggedIn = false } }
function GetGameTimer() return clock end
function GetFrameCount() return frames end
function PlayerPedId() return 1 end
function GetEntityCoords() return pos end
function GetEntityHeading() return (second * 5) % 360 end -- spilleren snur seg 5°/s: aktiv (ikke AFK)
function GetGameplayCamRelativeHeading() return 0.0 end
function IsPauseMenuActive() return false end
function IsScreenFadedIn() return true end
function IsPlayerSwitchInProgress() return false end
function GetNameOfZone() return 'DOWNT' end
function GetLabelText() return 'Downtown' end
function GetActivePlayers() return { 0, 1, 2 } end
function GetPlayerPed(id) return id + 1 end
function GetVehiclePedIsIn() return 0 end
function GetEntitySpeed() return 0 end
function GetInteriorFromEntity() return inInterior and 77 or 0 end
function GetInteriorLocationAndNamehash() return vec3(441, -981, 30), 123456 end
function GetNumberOfStreamingRequests() return inInterior and 40 or 2 end
function GetActiveScreenResolution() return 2560, 1440 end
function TriggerServerEvent(name, batch) sent[#sent + 1] = batch end

local co
function CreateThread(fn) co = coroutine.create(fn) end
function Wait(ms) coroutine.yield(ms) end

dofile('client.lua')
for s = 1, 12 * 60 do
    second = s
    if s == 5 then LocalPlayer.state.isLoggedIn = true end
    -- 70 FPS normalt; minutt 6-7 inne i et interiør med 25 FPS; telefon åpen minutt 9.
    inInterior = s > 360 and s <= 420
    phoneOpen = s > 540 and s <= 600
    LocalPlayer.state.telefonOpen = phoneOpen
    local fps = inInterior and 25 or 70
    clock = clock + 1000
    frames = frames + fps
    local ok, err = coroutine.resume(co)
    assert(ok, err)
end

check('to sammendrag sendt på 12 min', #sent == 2, tostring(#sent))
local period = Agg.newPeriod(0)
for i, b in ipairs(sent) do check('sammendrag ' .. i .. ' godtatt', Agg.merge(period, b, 1, i * 300)) end
check('spawn-situasjon telt', period.situations.spawn and period.situations.spawn.n > 0)
check('interiør registrert', period.interiors['123456'] and period.interiors['123456'].n >= 50, period.interiors['123456'] and tostring(period.interiors['123456'].n))
check('fall registrert i interiøret', period.interiors['123456'] and period.interiors['123456'].drop >= 50)
check('fall-hendelse med kontekst', #period.drops >= 1 and period.drops[1].interior == '123456' and period.drops[1].reqs == 40)
check('fall-varighet ca. 60 s', period.drops[1] and period.drops[1].secs >= 55, period.drops[1] and tostring(period.drops[1].secs))
check('telefon-situasjon telt', period.situations.telefon and period.situations.telefon.n >= 55)
check('oppløsning med', period.resolutions['2560x1440'] == 2)
local text = Agg.report(period, { minSecs = 60 })
check('rapport nevner interiøret', text:find('123456', 1, true) ~= nil)
check('rapport nevner Downtown', text:find('Downtown', 1, true) ~= nil)
if failures > 0 then print(text) end

-- AFK: står helt stille i 2 min -> bare de første 30 s telles.
sent, LocalPlayer.state.isLoggedIn, clock, frames = {}, true, 0, 0
function GetEntityHeading() return 0.0 end
dofile('client.lua')
for _ = 1, 310 do clock = clock + 1000; frames = frames + 60; assert(coroutine.resume(co)) end
check('AFK teller ikke', sent[1] and sent[1].total.n <= 31, sent[1] and tostring(sent[1].total.n))

print(failures == 0 and 'ALLE TESTER OK' or (failures .. ' FEIL'))
os.exit(failures == 0 and 0 or 1)
