-- Kjor fra repo-roten: lua "resources/[qbx]/shift_hud/tests/map_trip.lua"
-- Verifiserer pausekart-runden i client/maplab.lua (apner og lukker pausemenyen automatisk).
local now = 0
local threads, handlers, commands = {}, {}, {}
local calls = {}
local pause, pauseState = false, 0
local screenOut, fadeOutDone = false, nil
local hud = { isOpen = false, spawnHidden = true }
local nuiFocused = false
local frontendOpenWorks = true
local closeNeedsTries = 1
local closeCalls = 0

local function rec(s) calls[#calls + 1] = { t = now, s = s } end

package.preload['configs.config'] = function() return { mapClip = { pauseTrip = true } } end
cache = { ped = 1 }
lib = { notify = function() end }
function print() end
function joaat(s) return s end
function CreateThread(fn) threads[#threads + 1] = { co = coroutine.create(fn), wake = now } end
function Wait(ms) coroutine.yield(ms) end
function GetGameTimer() return now end
function IsPauseMenuActive() return pause end
function GetPauseMenuState() return pauseState end
function IsNuiFocused() return nuiFocused end
function IsScreenFadedOut() return screenOut end
function DoScreenFadeOut(ms) rec('fadeOut'); screenOut = true end
function DoScreenFadeIn(ms) rec('fadeIn'); screenOut = false end
function ActivateFrontendMenu(hash)
    rec('open ' .. tostring(hash))
    if frontendOpenWorks then pause, pauseState = true, 15 end
end
function SetFrontendActive(v)
    assert(v == false)
    closeCalls = closeCalls + 1
    rec('close')
    if closeCalls >= closeNeedsTries then pause, pauseState = false, 0 end
end
exports = setmetatable({}, { __index = function(_, res)
    return { getHudState = function() return hud end }
end })
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterCommand(name, fn) commands[name] = fn end
function GetCurrentResourceName() return 'shift_hud' end
function LoadData() return nil end
function SaveData() end
function SetMapClip() end
function GetMapClip() return { circleRect = false, mask1g = false } end
function DisplayRadar() end
function SetRadarBigmapEnabled() end
function GetNorthRadarBlip() return 900 end
function GetMainPlayerBlipId() return 901 end
function DoesBlipExist() return false end
function GetFirstBlipInfoId() return 0 end
function GetEntityCoords() return { x = 0, y = 0, z = 0 } end

local function step(untilMs)
    while now < untilMs do
        now = now + 50
        for i = #threads, 1, -1 do
            local t = threads[i]
            if coroutine.status(t.co) == 'dead' then table.remove(threads, i)
            elseif t.wake <= now then
                local ok, ms = coroutine.resume(t.co)
                assert(ok, ms)
                t.wake = now + (tonumber(ms) or 0)
            end
        end
    end
end
local function names() local r = {} for _, c in ipairs(calls) do r[#r + 1] = c.s end return table.concat(r, ' | ') end

assert(loadfile('resources/[qbx]/shift_hud/client/maplab.lua'))()

-- 1) HUD er ikke synlig enda (spawn-cinematic pagar): ingenting skjer.
handlers['shift_hud:client:minimapReady']()
step(10000)
assert(#calls == 0, 'runden venter til HUD-en vises: ' .. names())

-- 2) HUD vises, men NUI har fokus (f.eks. telefon): fortsatt ingenting.
hud.isOpen, hud.spawnHidden = true, false
nuiFocused = true
step(12000)
assert(#calls == 0, 'venter mens NUI har fokus')

-- 3) Alt klart: fade ut -> apne -> lukk -> fade inn, i riktig rekkefolge, og pausemenyen er lukket til slutt.
nuiFocused = false
step(16000)
assert(names() == 'fadeOut | open FE_MENU_VERSION_MP_PAUSE | close | fadeIn', names())
assert(not pause and pauseState == 0 and not screenOut, 'pausemeny lukket og skjerm tilbake')

-- 4) Bare en gang per okt, selv om kartet melder klart igjen (ny karakter).
calls = {}
handlers['shift_hud:client:minimapReady']()
step(40000)
assert(#calls == 0, 'kun en gang per okt')

-- 5) Manuell kommando kjorer den igjen; krever flere lukke-forsok -> den gir ikke opp for pausemenyen er borte.
closeCalls, closeNeedsTries = 0, 3
commands.kartlab(0, { 'refresh' })
step(46000)
assert(closeCalls == 3 and not pause and not screenOut, 'lukker til menyen faktisk er lukket, og fader tilbake')

-- 6) Apner ikke hvis pausemenyen allerede er apen.
calls = {}
pause, pauseState = true, 15
commands.kartlab(0, { 'refresh' })
step(50000)
assert(#calls == 0, 'rorer ikke en allerede apen pausemeny')
pause, pauseState = false, 0

-- 7) Selv om GTA ikke apner menyen: ingen svart skjerm blir staende.
frontendOpenWorks = false
calls, closeCalls, closeNeedsTries = {}, 0, 1
commands.kartlab(0, { 'refresh' })
step(60000)
assert(not screenOut and calls[#calls].s == 'fadeIn', 'skjermen fades alltid tilbake')

-- 8) Allerede svart skjerm (f.eks. under en cinematic): ingen ekstra fade.
frontendOpenWorks = true
screenOut = true
calls, closeCalls, closeNeedsTries = {}, 0, 1
commands.kartlab(0, { 'refresh' })
step(66000)
assert(names() == 'open FE_MENU_VERSION_MP_PAUSE | close' and screenOut, names())
io.write('PASS: pausekart-runden venter pa HUD, kjorer en gang, lukker alltid menyen og fader alltid tilbake' .. string.char(10))
