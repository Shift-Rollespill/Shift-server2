from pathlib import Path
p=Path('resources/[qbx]/shift_hud/tests/minimap_mask.py');s=p.read_text();s=s.replace('from build_circle_mask import SOURCE, DESTINATION, texture_data','from build_circle_mask import SOURCE, DESTINATION, STAGE_ASPECT, texture_data');a=s.index('# The old pixel-space circle');b=s.index('for degrees in range(360):',a);s=s[:a]+'''# The crop is narrower inside the landscape stage, but circular on screen.
assert sample(0, height // 2) == 0
assert sample(width - 1, height // 2) == 0
assert sample(width // 2, 0) > 200
assert sample(width // 2, height - 1) > 200
left = math.ceil(width * (1 - 1 / STAGE_ASPECT) / 2)
right = width - 1 - left
assert sample(left, height // 2) > 127
assert sample(right, height // 2) > 127
''' +s[b:];s=s.replace('(1 + radius * math.cos(angle)) * width', '(1 + radius * math.cos(angle) / STAGE_ASPECT) * width');s=s.replace('mask fills all four edges; circular UV boundary', 'mask matches UI circle on a 191:136 native stage; circular boundary');p.write_text(s)
p=Path('resources/[qbx]/shift_hud/tests/minimap.lua')
p.write_text('''local threads, positions, now, latest = {}, {}, 0, nil
local pause, pauseState, bigmap = false, 0, false
local writes, refreshes, collapses, zooms = 0, 0, 0, 0
package.preload['configs.config'] = function() return {} end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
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
function RequestStreamedTextureDict() end
function HasStreamedTextureDictLoaded() return true end
function AddReplaceTexture(_, _, dictionary) assert(dictionary == 'shift_hud_circle_v2') end
function SetMinimapClipType() end
function SetRadarBigmapEnabled(value) refreshes=refreshes+1; bigmap=value end
function SetBlipAlpha() end
function GetNorthRadarBlip() return 1 end
function RequestScaleformMovie() return 1 end
function HasScaleformMovieLoaded() return true end
function SetRadarZoom() zooms=zooms+1 end
assert(loadfile('resources/[qbx]/shift_hud/client/utils.lua'))()
assert(SetupMinimap())
local initializedRefreshes = refreshes
assert(initializedRefreshes == 2)
assert(SetupMinimap())
assert(#threads == 2 and refreshes == initializedRefreshes, 'setup must be idempotent')
local animation, monitor = threads[1], threads[2]
assert(coroutine.resume(monitor))
local function frame(t) now=t; assert(coroutine.resume(animation)) end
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
SetMapHudVisible(true)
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
assert(loadfile('resources/[qbx]/shift_hud/client/client.lua'))
print('PASS: reversal, pause lifecycle, one-time setup, no reload pulses, no zoom conflicts, undistorted blips and circular crop across 12 display settings')
''',encoding='utf-8')
p=Path('resources/[qbx]/shift_hud/client/utils.lua');s=p.read_text().replace('-- Wait out pause before touching the minimap, and hide the refresh frame.', '-- Wait out pause before the single initial layout refresh.');p.write_text(s)
