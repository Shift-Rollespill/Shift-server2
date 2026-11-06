-- Kjor fra repo-roten: lua "resources/[qbx]/shift_hud/tests/gps_route.lua"
-- Verifiserer gpsroute.lua: GTAs egen GPS-linje skjules bare mens NUI-linja vises
-- paa minikartet, og settes tilbake for pausekart/animasjon/uten veipunkt.
local threads, now = {}, 0
local sent, colours, handlers, commands, saved = {}, {}, {}, {}, nil
package.preload['configs.config'] = function()
    return { debug = true, gpsRoute = { radius = 100, hudColour = 142 },
        waypointSettings = { color = { r = 77, g = 171, b = 247, a = 255 } } }
end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function GetGameTimer() return now end
local waypoint, shown = false, true
function IsWaypointActive() return waypoint end
function IsMapHudFullyShown() return shown end
function SendReactMessage(action, data) sent[#sent + 1] = { action = action, data = data } end
cache = { ped = 1 }
function GetEntityCoords() return { x = 10.0, y = 20.0, z = 0.0 } end
function GetEntityVelocity() return { x = 1.0, y = 2.0, z = 0.0 } end
function GetCamHeadingDegrees() return 45.0 end
function GetHudColour() return 77, 171, 247, 255 end
function ReplaceHudColourWithRgba(index, r, g, b, a) colours[#colours + 1] = { index, r, g, b, a } end
-- Ruten er 60 m lang og gaar rett mot ost; veipunktet ligger paa slutten.
function GetPosAlongGpsTypeRoute(_, distance)
    if distance > 60 then return false, nil end
    return true, { x = 10.0 + distance, y = 20.0, z = 0.0 }
end
local blipAlpha, gpsActive, routeOn = {}, true, true
function SetBlipAlpha(blip, alpha) blipAlpha[blip] = alpha end
function SetGpsActive(active) gpsActive = active end
function SetBlipRoute(_, enabled) routeOn = enabled end
function GetFirstBlipInfoId() return 5 end
function DoesBlipExist() return true end
function GetBlipInfoIdCoord() return { x = 70.0, y = 20.0, z = 0.0 } end
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterCommand(name, fn) commands[name] = fn end
function GetCurrentResourceName() return 'shift_hud' end
function LoadData() return nil end
function SaveData(_, value) saved = value end
print = function() end

assert(loadfile('resources/[qbx]/shift_hud/client/gpsroute.lua'))()
local thread = threads[1]
local function step(ms) now = now + ms; assert(coroutine.resume(thread)) end
local function lastColour() return colours[#colours] end
local function messages(action)
    local list = {}
    for _, m in ipairs(sent) do if m.action == action then list[#list + 1] = m.data end end
    return list
end

step(0) -- Wait(500) i starten
step(600)

-- Uten veipunkt skjer ingenting: ingen meldinger, GTAs linje urort.
step(100); step(100)
assert(#sent == 0 and #colours == 0, 'ingenting skal sendes uten veipunkt')

-- Veipunkt + kartet helt fremme: NUI far ruten, GTAs linje skjules (alfa 0).
waypoint = true
step(100)
local route = messages('UPDATE_ROUTE_LINE')
assert(#route == 1 and route[1].active and route[1].radius == 100 and route[1].color == 'rgb(77,171,247)')
local pts = route[1].points
assert(#pts >= 6 and #pts % 2 == 0)
assert(pts[#pts - 1] == 70.0 and pts[#pts] == 20.0, 'ruten ender paa veipunktet')
assert(pts[1] > 10.0 and pts[2] == 20.0)
assert(route[1].dest.x == 70.0 and route[1].dest.y == 20.0)
local pos = messages('UPDATE_ROUTE_POS')
assert(#pos >= 1 and pos[1].x == 10.0 and pos[1].y == 20.0 and pos[1].vx == 1.0 and pos[1].h == 45.0)
local hide = lastColour()
assert(hide[1] == 142 and hide[2] == 77 and hide[3] == 171 and hide[4] == 247 and hide[5] == 0, 'GTAs linje skjules')

assert(blipAlpha[5] == 0, 'veipunkt-blippen skjules ogsa (blipalfa)')
assert(gpsActive and routeOn, 'gpsaktiv/ruteav er av som standard')

-- Stille bil og kamera: ingen nye posisjonsmeldinger (ingen spam), men ruten fornyes.
local posCount = #messages('UPDATE_ROUTE_POS')
step(40)
assert(#messages('UPDATE_ROUTE_POS') == posCount)
step(300)
assert(#messages('UPDATE_ROUTE_LINE') >= 2, 'ruten hentes paa nytt jevnlig')

-- Pausemeny/animasjon/telefon: NUI-linja fjernes og GTAs linje kommer tilbake (alfa 255).
shown = false
step(100)
local last = messages('UPDATE_ROUTE_LINE'); last = last[#last]
assert(last.active == false)
assert(lastColour()[5] == 255, 'GTAs linje vises igjen utenfor minikartet')
assert(blipAlpha[5] == 255, 'blippen vises igjen utenfor minikartet')

-- Veipunkt fjernet mens kartet vises: ingenting skjult.
shown, waypoint = true, false
step(100)
assert(lastColour()[5] == 255)

-- /kartrute sammenlign: begge linjer vises (GTAs blir ikke skjult).
waypoint = true
commands.kartrute(0, { 'sammenlign' })
local before = #colours
step(100)
assert(messages('UPDATE_ROUTE_LINE')[#messages('UPDATE_ROUTE_LINE')].compare == true)
assert(lastColour()[5] == 255 and #colours == before, 'sammenlign skjuler ikke GTAs linje')
commands.kartrute(0, { 'sammenlign' }) -- av igjen
step(100)
assert(lastColour()[5] == 0)

-- /kartrute radius: endrer radius live og lagrer den.
commands.kartrute(0, { 'radius', '250' })
assert(saved and saved.radius == 250.0)
step(300)
local latest = messages('UPDATE_ROUTE_LINE'); latest = latest[#latest]
assert(latest.radius == 250.0)
commands.kartrute(0, { 'radius', '1' })
assert(saved.radius == 20.0, 'radius klemmes til minst 20 m')

-- /kartrute skjul: metodene byttes live; en native som feiler stopper aldri traden.
commands.kartrute(0, { 'skjul', 'gpsaktiv', 'ruteav' })
step(100)
assert(gpsActive == false and routeOn == false, 'valgte metoder brukes')
assert(lastColour()[5] == 255, 'farge er ikke lenger valgt og er gjenopprettet')
local realBlipAlpha = SetBlipAlpha
SetGpsActive = nil -- simulerer en native som ikke finnes
commands.kartrute(0, { 'skjul', 'gpsaktiv', 'farge' })
step(100); step(100)
assert(lastColour()[5] == 0, 'de andre metodene virker selv om gpsaktiv feiler')
assert(routeOn == true, 'ruteav er gjenopprettet')
SetGpsActive = function(active) gpsActive = active end

-- /kartrute av: ingen NUI-linje, ingenting skjult.
commands.kartrute(0, { 'av' })
step(100)
assert(lastColour()[5] == 255)
local lastRoute = messages('UPDATE_ROUTE_LINE'); assert(lastRoute[#lastRoute].active == false)
commands.kartrute(0, { 'pa' })
step(100)

-- Ressursen stoppes: GTAs linje settes alltid tilbake.
handlers.onResourceStop('shift_hud')
assert(lastColour()[5] == 255)

print = io.write
print('PASS: GTAs GPS-linje skjules bare mens NUI-linja vises paa minikartet, og kommer tilbake ved pause, uten veipunkt og ved stopp\n')
