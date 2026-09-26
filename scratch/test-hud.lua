local threads, positions, now, latest = {}, {}, 0, nil
package.preload['configs.config'] = function() return {} end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function GetGameTimer() return now end
local rx, ry, safe = 1920, 1080, 1
function GetActiveScreenResolution() return rx, ry end
function GetSafeZoneSize() return safe end
function SetMinimapComponentPosition(name, ax, ay, x, y, w, h) positions[name] = {x,y,w,h} end
function SendNUIMessage(message) if message.action == 'UPDATE_MINIMAP_BOX' then latest = message.data end end
function DisplayRadar(value) radar = value end
function RequestStreamedTextureDict() end
function HasStreamedTextureDictLoaded() return true end
function AddReplaceTexture() end
function SetMinimapClipType() end
function SetRadarBigmapEnabled() end
function SetBlipAlpha() end
function GetNorthRadarBlip() return 1 end
function RequestScaleformMovie() return 1 end
function SetRadarZoom() end
assert(loadfile('resources/[qbx]/shift_hud/client/utils.lua'))()
local setup = coroutine.create(SetupMinimap)
assert(coroutine.resume(setup))
local animation = threads[1]
local function frame(t) now=t; assert(coroutine.resume(animation)) end
local function near(a,b) assert(math.abs(a-b)<0.00001, tostring(a)..' != '..tostring(b)) end
local function aligned()
 local p=positions.minimap
 near((p[1]+p[3]/2)*safe+(1-safe)/2,latest.left+latest.width/2)
 near((p[2]+p[4]/2)*safe+(1-safe)/2,latest.top+latest.height/2)
 near(p[3]*rx,p[4]*ry)
end
SetMapHudVisible(true)
frame(150); near(latest.scale,0.5); aligned()
SetMapHudVisible(false)
frame(150); near(latest.scale,0.5)
frame(300); near(latest.scale,0.25); aligned()
frame(450); near(latest.scale,0); assert(not radar and not latest.visibility)
SetMapHudVisible(true)
frame(750); near(latest.scale,1); assert(radar); aligned()
for _, resolution in ipairs({{1280,720},{1920,1080},{3440,1440},{3840,2160}}) do
 for _, sz in ipairs({1,0.95,0.9}) do
  rx,ry,safe=resolution[1],resolution[2],sz
  setup=coroutine.create(SetupMinimap); assert(coroutine.resume(setup)); aligned()
 end
end
assert(loadfile('resources/[qbx]/shift_hud/client/client.lua'))
print('PASS: animation reversal, endpoints, shared center, circle aspect, 12 resolution/safezone combinations, Lua syntax')
