local threads, positions, now, latest = {}, {}, 0, nil
local pause, pauseState, bigmap = false, 0, false
local writes, refreshes, collapses, zooms = 0, 0, 0, 0
local advanceTime, hiddenWarmupFrames = false, 0
local emitted = {}
local requested = {}
local replacements = {}
package.preload['configs.config'] = function() return {} end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait(ms)
 if advanceTime then now=now+(ms==0 and 16 or ms) end
 coroutine.yield()
end
function IsPauseMenuActive() return pause end
function GetPauseMenuState() return pauseState end
function IsBigmapActive() return bigmap end
function SetBigmapActive(value) assert(not value); bigmap=value; collapses=collapses+1 end
function GetGameTimer() return now end
local rx, ry, safe = 1920, 1080, 1
function GetActiveScreenResolution() return rx, ry end
function GetSafeZoneSize() return safe end
function SetMinimapComponentPosition(name, ax, ay, x, y, w, h)
 positions[name] = {x,y,w,h}; writes=writes+1
end
function SendNUIMessage(message) if message.action == 'UPDATE_MINIMAP_BOX' then latest = message.data end end
function DisplayRadar(value) radar = value end
function HideHudAndRadarThisFrame() hiddenWarmupFrames=hiddenWarmupFrames+1 end
function TriggerEvent(name) emitted[name]=(emitted[name] or 0)+1 end
function RequestStreamedTextureDict(dict) requested[dict]=true end
function HasStreamedTextureDictLoaded(dict)
 return dict == 'circlemap' or now >= 512
end
function AddReplaceTexture(_, target, dictionary, replacement)
 assert(dictionary == 'circlemap')
 replacements[target] = replacement
end
function SetMinimapClipType() end
function SetRadarBigmapEnabled(value) refreshes=refreshes+1; bigmap=value end
function SetBlipAlpha() end
function GetNorthRadarBlip() return 1 end
function RequestScaleformMovie() return 1 end
function HasScaleformMovieLoaded() return true end
function SetRadarZoom() zooms=zooms+1 end
function BeginScaleformMovieMethod(_, method) assert(method == 'HIDE_SATNAV') end
function EndScaleformMovieMethod() end
assert(loadfile('resources/[qbx]/shift_hud/client/utils.lua'))()
assert(SetupMinimap())
assert(replacements.radarmasksm == 'radarmasksm')
assert(replacements.radarmasklg == 'radarmasklg')
local initializedRefreshes = refreshes
assert(initializedRefreshes == 0, 'radar must not refresh before spawn')
assert(SetupMinimap())
assert(#threads == 3 and refreshes == initializedRefreshes, 'setup must be idempotent')
local animation, satnav, monitor = threads[1], threads[2], threads[3]
assert(coroutine.resume(satnav))
assert(coroutine.resume(monitor))
SetMapHudVisible(true)
local warmer = coroutine.create(WarmupMinimapAfterSpawn)
advanceTime=true
while coroutine.status(warmer) ~= 'dead' do assert(coroutine.resume(warmer)) end
advanceTime=false
assert(refreshes == 2 and hiddenWarmupFrames > 0 and now >= 512)
assert(requested.circlemap and requested.minimap_0_0 and requested.minimap_sea_2_1)
assert(emitted['shift_hud:client:minimapReady'] == 1)
initializedRefreshes = refreshes
local base = now
local function frame(t) now=base+t; assert(coroutine.resume(animation)) end
local function near(a,b) assert(math.abs(a-b)<0.00001, tostring(a)..' != '..tostring(b)) end
local function aligned()
 local p=positions.minimap
 near((p[1]+p[3]/2)*safe+(1-safe)/2,latest.left+latest.width/2)
 near((p[2]+p[4]/2)*safe+(1-safe)/2,latest.top+latest.height/2)
 -- Each authored pixel gets the same screen scale: blips are not squashed.
 near(p[3]*rx/191,p[4]*ry/136)
 -- Visible mask coverage matches the square NUI border exactly.
 local visibleScale = latest.scale > 0.001 and latest.scale or 1
 near(p[3]*safe*136/191,latest.width*visibleScale)
 near(p[4]*safe,latest.height*visibleScale)
end
frame(150); near(latest.scale,0.5); aligned()
SetMapHudVisible(false)
frame(150); near(latest.scale,0.5)
frame(300); near(latest.scale,0.25); aligned()
frame(450); near(latest.scale,0); assert(not radar and not latest.visibility); aligned()
SetMapHudVisible(true)
frame(750); near(latest.scale,1); assert(radar); aligned()
-- Pause must never mutate the native layout, including the closing transition.
pause=true; pauseState=15
local before=writes
SetMapHudVisible(false); frame(1050)
assert(writes==before and not latest.visibility)
pause=false; pauseState=1; frame(1100)
assert(writes==before)
pauseState=0; frame(1150); aligned()
SetMapHudVisible(true); frame(1450); aligned()
-- An expanded radar from another resource is collapsed once, never enabled.
bigmap=true; frame(1500); assert(not bigmap and collapses==1)
frame(1550); assert(collapses==1)
for _, resolution in ipairs({{1280,720},{1920,1080},{3440,1440},{3840,2160}}) do
 for _, sz in ipairs({1,0.95,0.9}) do
  rx,ry,safe=resolution[1],resolution[2],sz
  assert(coroutine.resume(monitor)); aligned()
 end
end
assert(refreshes==initializedRefreshes, 'no bigmap reloads during animation, pause or resize')
assert(zooms==0, 'HUD must not fight shift_kart zoom')
SetMapHudVisible(false)
frame(1850)
local hiddenSpawn = coroutine.create(WarmupMinimapAfterSpawn)
advanceTime=true
while coroutine.status(hiddenSpawn) ~= 'dead' do assert(coroutine.resume(hiddenSpawn)) end
advanceTime=false
assert(not radar and emitted['shift_hud:client:minimapReady'] == 2,
 'a second spawn with HUD disabled must leave the radar hidden')
assert(loadfile('resources/[qbx]/shift_hud/client/client.lua'))
print('PASS: reversal, pause lifecycle, one-time setup, no reload pulses, no zoom conflicts, undistorted blips and circular crop across 12 display settings')

-- Check the companion map resource restores zoom once after pause, not every
-- frame or on a timer. Normalize FiveM's hash literals for stock Lua parsing.
threads = {}
local handlers = {}
function AddEventHandler(name, fn) handlers[name]=fn end
function SetMapZoomDataLevel() end
function SetRadarZoom(value) assert(value == 1100); zooms=zooms+1 end
local source = assert(io.open('resources/[sanders-ting]/shift_kart/client.lua', 'r'))
local code = source:read('*a'); source:close()
assert(load((code:gsub('`[^`]+`', '0'))))()
assert(coroutine.resume(threads[1])); assert(zooms == 1)
local zoomMonitor = threads[2]
assert(coroutine.resume(zoomMonitor)); assert(zooms == 1)
pause=true; pauseState=15
assert(coroutine.resume(zoomMonitor)); assert(zooms == 1)
pause=false; pauseState=1
assert(coroutine.resume(zoomMonitor)); assert(zooms == 1)
pauseState=0
assert(coroutine.resume(zoomMonitor)); assert(zooms == 2)
assert(coroutine.resume(zoomMonitor)); assert(zooms == 2)
assert(handlers['shift_hud:client:minimapReady'])
handlers['shift_hud:client:minimapReady']()
assert(zooms == 3, 'spawn warmup must restore the companion map zoom')
print('PASS: shift_kart restores zoom once after the pause-map closing transition')
