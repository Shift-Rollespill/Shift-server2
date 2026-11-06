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
local presentedAspect
function GetActiveScreenResolution() return rx, ry end
function GetSafeZoneSize() return safe end
function GetAspectRatio() return presentedAspect or rx/ry end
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
local function aligned(expectedScale)
 local p=positions.minimap
 local mask=positions.minimap_mask
 local blur=positions.minimap_blur
 local safeInset=(1-safe)/2
 local baseHeight=0.2*safe
 local baseWidth=baseHeight/GetAspectRatio(false)
 local expectedHeight=baseHeight*expectedScale
 local expectedWidth=baseWidth*expectedScale
 near(latest.height,expectedHeight)
 near(latest.width,expectedWidth)
 near(latest.top,safeInset+0.0625*safe+(baseHeight-expectedHeight)/2)
 near(latest.left,1-safeInset-0.01875*safe-baseWidth+(baseWidth-expectedWidth)/2)
 near(latest.scale,1)
 -- Simulate GTA's L/T safe-zone anchoring independently: it adds the inset
 -- without scaling the supplied position or dimensions.
 near(p[1]+p[3]/2+safeInset,latest.left+latest.width/2)
 near(p[2]+p[4]/2+safeInset,latest.top+latest.height/2)
 -- All native layers use the same resolved frame as the NUI component.
 local viewportWidth=ry*GetAspectRatio(false)
 near(p[3]*viewportWidth/191,p[4]*ry/136)
 -- GTA's map is always full size; only the React ring animates its scale.
 near(p[3]*136/191,baseWidth)
 near(p[4],baseHeight)
 near(mask[1],p[1]); near(mask[2],p[2]); near(mask[3],p[3]); near(mask[4],p[4])
 near(blur[1],p[1]); near(blur[2],p[2]); near(blur[3],p[3]); near(blur[4],p[4])
end
local animationWrites=writes
frame(150); aligned(0.5); assert(not radar, 'native map waits until the ring is fully shown')
SetMapHudVisible(false)
frame(150); aligned(0.5); assert(not radar)
frame(300); aligned(0.25); assert(not radar)
frame(450); assert(not radar and not latest.visibility); aligned(1)
SetMapHudVisible(true)
frame(600); assert(not radar); aligned(0.5)
frame(750); assert(radar); aligned(1)
assert(writes==animationWrites, 'animation must never resize the native map')
-- Pause must never mutate the native layout, including the closing transition.
pause=true; pauseState=15
local before=writes
SetMapHudVisible(false); frame(1050)
assert(writes==before and not latest.visibility)
pause=false; pauseState=1; frame(1100)
assert(writes==before)
pauseState=0; frame(1150); aligned(1)
SetMapHudVisible(true); frame(1450); aligned(1)
-- An expanded radar from another resource is collapsed once, never enabled.
bigmap=true; frame(1500); assert(not bigmap and collapses==1)
frame(1550); assert(collapses==1)
for _, resolution in ipairs({{1024,768},{1280,1024},{1280,720},{1920,1080},{2560,1080},{3440,1440},{3840,1080},{3840,2160}}) do
 for _, sz in ipairs({1,0.95,0.9}) do
  rx,ry,safe=resolution[1],resolution[2],sz
  assert(coroutine.resume(monitor)); aligned(1)
 end
end
-- Stretched/windowed configurations can present a different aspect than the
-- configured render resolution. The runtime aspect must win in that case.
rx,ry,safe,presentedAspect=1920,1080,0.95,32/9
assert(coroutine.resume(monitor)); aligned(1)
presentedAspect=nil
assert(refreshes==initializedRefreshes, 'no bigmap reloads during animation, pause or resize')
assert(zooms==0, 'HUD must not fight shift_kart zoom')
SetMapHudVisible(false)
frame(1560); assert(not radar, 'native map hides as soon as the ring starts closing')
frame(1850)
local hiddenSpawn = coroutine.create(WarmupMinimapAfterSpawn)
advanceTime=true
while coroutine.status(hiddenSpawn) ~= 'dead' do assert(coroutine.resume(hiddenSpawn)) end
advanceTime=false
assert(not radar and emitted['shift_hud:client:minimapReady'] == 2,
 'a second spawn with HUD disabled must leave the radar hidden')
assert(loadfile('resources/[qbx]/shift_hud/client/client.lua'))
print('PASS: map, mask, blur and React UI share one frame across 25 display settings; only the React ring animates')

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
