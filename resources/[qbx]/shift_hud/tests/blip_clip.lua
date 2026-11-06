-- Kjor fra repo-roten: lua "resources/[qbx]/shift_hud/tests/blip_clip.lua"
-- Verifiserer blip-klippingen i client/maplab.lua mot et falskt blip-register.
local now = 0
local threads, handlers, commands = {}, {}, {}
local blips = {}          -- id -> { sprite, x, y, display, entity }
local nextId = 100
local kvp = {}
local px, py = 0.0, 0.0
local paused = false

local function add(sprite, x, y, display, entity)
    nextId = nextId + 1
    blips[nextId] = { sprite = sprite, x = x, y = y, display = display or 2, entity = entity or 0 }
    return nextId
end

package.preload['configs.config'] = function() return { debug = true, mapClip = { blipRadius = 100, pauseTrip = false } } end
cache = { ped = 7 }
lib = { notify = function() end }
function print() end
function CreateThread(fn) threads[#threads + 1] = { co = coroutine.create(fn), wake = 0 } end
function Wait(ms) coroutine.yield(ms) end
function GetGameTimer() return now end
function IsPauseMenuActive() return paused end
function GetEntityCoords() return { x = px, y = py, z = 0 } end
function GetNorthRadarBlip() return 900 end
function GetMainPlayerBlipId() return 901 end
function DoesBlipExist(id) return blips[id] ~= nil end
function GetBlipCoords(id) return { x = blips[id].x, y = blips[id].y, z = 0 } end
function GetBlipInfoIdDisplay(id) return blips[id].display end
function GetBlipInfoIdEntityIndex(id) return blips[id].entity end
function SetBlipDisplay(id, d) blips[id].display = d end
function RemoveBlip(id) blips[id] = nil end
function AddBlipForCoord(x, y) return add(1, x, y) end
function SetBlipSprite(id, s) blips[id].sprite = s end
function SetBlipColour() end
function SetBlipScale() end
function SetBlipAsShortRange() end
function ShowNumberOnBlip() end
function GetFirstBlipInfoId(sprite)
    local ids = {}
    for id, b in pairs(blips) do if b.sprite == sprite then ids[#ids + 1] = id end end
    table.sort(ids)
    GetFirstBlipInfoId_list, GetFirstBlipInfoId_i = ids, 1
    return ids[1] or 0
end
local iterators = {}
function GetFirstBlipInfoId(sprite)
    local ids = {}
    for id, b in pairs(blips) do if b.sprite == sprite then ids[#ids + 1] = id end end
    table.sort(ids)
    iterators[sprite] = { ids = ids, i = 1 }
    return ids[1] or 0
end
function GetNextBlipInfoId(sprite)
    local it = iterators[sprite]
    it.i = it.i + 1
    return it.ids[it.i] or 0
end
function AddEventHandler(name, fn) handlers[name] = fn end
function RegisterCommand(name, fn) commands[name] = fn end
function GetCurrentResourceName() return 'shift_hud' end
function LoadData(key) return kvp[key] end
function SaveData(key, value) kvp[key] = value end
local mapClipCalls, bigmap = 0, {}
local circleOn = false
function SetMapClip() mapClipCalls = mapClipCalls + 1 end
function GetMapClip() return { circleRect = circleOn, circleWidth = 1.0, mask1g = false } end
function DisplayRadar() end
function SetRadarBigmapEnabled(v) bigmap[#bigmap + 1] = v end

local function step(untilMs)
    while now < untilMs do
        now = now + 100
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

assert(loadfile('resources/[qbx]/shift_hud/client/maplab.lua'))()

local near   = add(5, 40, 30)           -- 50 m  -> beholdes
local far    = add(5, 300, 0)           -- 300 m -> skjules
local farMM  = add(7, 0, 400, 5)        -- 400 m, bare minikart (5) -> skjules helt
local never  = add(5, 650, 0, 1)        -- vises aldri (1) -> aldri rort
local mainOnly = add(5, 0, 650, 4)      -- bare hovedkart (4) -> aldri rort
local never7 = add(5, 0, -650, 7)       -- vises aldri (7) -> aldri rort
local way    = add(8, 900, 900)         -- veipunkt -> aldri rort
local north  = 900; blips[north] = { sprite = 5, x = 5000, y = 0, display = 2, entity = 0 }
local self_  = add(5, 800, 0, 2, 7)     -- knyttet til spillerens ped -> aldri rort
local already = add(5, 700, 0, 3)       -- allerede bare hovedkart -> uendret

handlers['shift_hud:client:minimapReady']()   -- starter klippingen (radius 100 fra config)
step(3500)
assert(blips[near].display == 2, 'blip innen radius skal beholdes')
assert(blips[far].display == 3, 'blip utenfor radius skjules pa minikartet (vises pa hovedkartet)')
assert(blips[farMM].display == 0, 'blip som bare fantes pa minikartet skjules helt')
assert(blips[way].display == 2, 'veipunktet rores ikke')
assert(blips[north].display == 2 and blips[self_].display == 2, 'nord- og spillerblip rores ikke')
assert(blips[already].display == 3)
assert(blips[never].display == 1 and blips[mainOnly].display == 4 and blips[never7].display == 7,
    'blips som ikke vises pa minikartet skal aldri rores (og aldri begynne a vises pa hovedkartet)')

-- Spilleren gar mot den fjerne blipen: den kommer tilbake med opprinnelig visning.
px = 250.0
step(7000)
assert(blips[far].display == 2, 'blip innen radius igjen skal gjenopprettes')
assert(blips[near].display == 3, 'og den som na er langt unna skjules')

-- Nye blips plukkes opp (ny sprite-type innen skanneintervallet).
local late = add(42, 0, -900)
step(20000)
assert(blips[late].display == 3, 'ny blip utenfor radius skjules etter neste skanning')

-- Andre ressurser endrer visningen: vi overskriver ikke deres endring ved gjenoppretting.
blips[far].display = 2; px = 0.0; step(23000)           -- far er na utenfor -> skjules igjen
assert(blips[far].display == 3)
blips[far].display = 4                                  -- noen andre endrer den mens den er skjult
commands.kartlab(0, { 'blip', 'av' })                   -- slar av klipping
step(26000)
assert(blips[far].display == 4, 'endring fra andre ressurser skal ikke overskrives')
assert(blips[near].display == 2 and blips[late].display == 2 and blips[farMM].display == 5,
    'alt vi skjulte gjenopprettes til opprinnelig visning')

-- Pa igjen med ny radius via kommandoen; lagres.
commands.kartlab(0, { 'blip', '600' })
assert(kvp.mapLab.blipRadius == 600)
step(30000)
assert(blips[late].display == 3 and blips[far].display == 4)

-- Kalibrering: 9 nummererte blips, rores ikke av klippingen, fjernes ved ny kjoring.
local before = 0; for _ in pairs(blips) do before = before + 1 end
commands.kartlab(0, { 'kalibrer' })
local count = 0; for _ in pairs(blips) do count = count + 1 end
assert(count == before + 9)
step(34000)
for id, b in pairs(blips) do
    -- kalibreringsblipsene har sprite 1 og skal ikke vaere skjult
    if b.sprite == 1 then assert(b.display == 2, 'kalibreringsblips skal alltid vises') end
end
commands.kartlab(0, { 'kalibrer' })
count = 0; for _ in pairs(blips) do count = count + 1 end
assert(count == before)

-- Ressursstopp rydder.
commands.kartlab(0, { 'blip', '10' }); step(37000)
assert(blips[near].display == 3)
handlers['onResourceStop']('shift_hud')
assert(blips[near].display == 2)
io.write('PASS: blip-klipping skjuler bare blips utenfor radius, gjenoppretter, respekterer andre ressurser og rydder' .. string.char(10))

-- Oppstart med circleRect pa (config): kartet friskes opp en gang, etter forsinkelsen, og aldri uten circleRect.
bigmap, mapClipCalls = {}, 0
handlers['shift_hud:client:minimapReady']()
step(40000)
assert(#bigmap == 0, 'ingen oppfriskning nar circleRect er av')
circleOn = true
handlers['shift_hud:client:minimapReady']()
step(40500)
assert(#bigmap == 0, 'oppfriskningen venter til visningsanimasjonen er ferdig')
step(42000)
assert(bigmap[1] == true and bigmap[2] == false and #bigmap == 2, 'bigmap pa -> av, nøyaktig en gang')
assert(mapClipCalls >= 1, 'layouten tegnes pa nytt etterpa')
io.write('PASS: oppstart friskes opp en gang nar circleRect er pa' .. string.char(10))
