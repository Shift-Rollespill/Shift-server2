-- Kjor fra repo-roten: lua "resources/[qbx]/shift_hud/tests/map_clip.lua"
-- Verifiserer klippe-valgene (mapClip) i utils.lua: AV som standard, og nar de
-- slas pa endres BARE 'minimap'-komponenten (sirkel-rekt) / maske-teksturen.
local threads, positions, now, latest = {}, {}, 0, nil
local replacements, removed = {}, {}
local radar
package.preload['configs.config'] = function() return {} end
function CreateThread(fn) threads[#threads + 1] = coroutine.create(fn) end
function Wait(ms) now = now + (ms == 0 and 16 or ms); coroutine.yield() end
function IsPauseMenuActive() return false end
function GetPauseMenuState() return 0 end
function IsBigmapActive() return false end
function SetBigmapActive() end
function GetGameTimer() return now end
local rx, ry, safe = 1920, 1080, 0.95
function GetActiveScreenResolution() return rx, ry end
function GetSafeZoneSize() return safe end
function GetAspectRatio() return rx / ry end
function SetMinimapComponentPosition(name, _, _, x, y, w, h) positions[name] = { x, y, w, h } end
function SendNUIMessage(message) if message.action == 'UPDATE_MINIMAP_BOX' then latest = message.data end end
function DisplayRadar(value) radar = value end
function HideHudAndRadarThisFrame() end
function TriggerEvent() end
function RequestStreamedTextureDict() end
function HasStreamedTextureDictLoaded() return true end
function AddReplaceTexture(_, target, dictionary, replacement)
    assert(dictionary == 'circlemap')
    replacements[target] = replacement
end
function RemoveReplaceTexture(_, target) removed[target] = true; replacements[target] = nil end
function SetMinimapClipType() end
function SetRadarBigmapEnabled() end
function SetBlipAlpha() end
function GetNorthRadarBlip() return 1 end
function RequestScaleformMovie() return 1 end
function HasScaleformMovieLoaded() return true end
function BeginScaleformMovieMethod() end
function EndScaleformMovieMethod() end
assert(loadfile('resources/[qbx]/shift_hud/client/utils.lua'))()

local function near(a, b) assert(math.abs(a - b) < 1e-9, tostring(a) .. ' != ' .. tostring(b)) end
local function same(p, q) for i = 1, 4 do near(p[i], q[i]) end end
local animation = threads[1]
local function redraw() assert(coroutine.resume(animation)) end

assert(SetupMinimap())
local warmer = coroutine.create(WarmupMinimapAfterSpawn)
SetMapHudVisible(true)
while coroutine.status(warmer) ~= 'dead' do assert(coroutine.resume(warmer)) end
-- la visningsanimasjonen bli ferdig
now = now + 1000; redraw(); redraw()

-- 1) Standard: AV. 'minimap' har nøyaktig samme rekt som masken, ingen ekstra tekstur byttet.
local clip = GetMapClip()
assert(clip.circleRect == false and clip.mask1g == false, 'tiltakene skal vaere av som standard')
assert(replacements.radarmask1g == nil)
same(positions.minimap, positions.minimap_mask)
local wide = { table.unpack(positions.minimap) }

-- 2) circleRect: bare 'minimap' flyttes; mask/blur uendret; sentrum og hoyde som for.
SetMapClip({ circleRect = true }); redraw()
local m, mask, blur = positions.minimap, positions.minimap_mask, positions.minimap_blur
same(mask, wide); same(blur, wide)
local safeInset = (1 - safe) / 2
near(m[3], latest.width)                       -- sirkelens bredde i skjermbrokdel
near(m[4], latest.height)                      -- sirkelens hoyde
near(m[1] + m[3] / 2 + safeInset, latest.left + latest.width / 2)   -- samme sentrum som UI-sirkelen
near(m[2] + m[4] / 2 + safeInset, latest.top + latest.height / 2)
near(m[3] * rx, m[4] * ry)                     -- kvadratisk i piksler
assert(m[3] < wide[3], 'sirkel-rekt skal vaere smalere enn det brede')
near(m[3] * (191 / 136), wide[3])              -- det brede = sirkel x stage-aspekt

-- 2b) circleWidth: sentrert pa sirkelen, bredde = sirkel x faktor, klemt til 1.0 .. 191/136.
local circle = { m[1], m[2], m[3], m[4] }
SetMapClip({ circleWidth = 1.2 }); redraw()
local mid = positions.minimap
near(mid[3], circle[3] * 1.2)
near(mid[1] + mid[3] / 2, circle[1] + circle[3] / 2)          -- samme sentrum
near(mid[2], circle[2]); near(mid[4], circle[4])               -- hoyde uendret
SetMapClip({ circleWidth = 191 / 136 }); redraw()
same(positions.minimap, wide)                                    -- full bredde = det opprinnelige brede rektet
SetMapClip({ circleWidth = 9 }); redraw()
same(positions.minimap, wide)                                    -- klemmes oppad
SetMapClip({ circleWidth = 0.2 }); redraw()
same(positions.minimap, circle)                                  -- klemmes nedad til kvadratisk
assert(GetMapClip().circleWidth == 1.0)
same(positions.minimap_mask, wide); same(positions.minimap_blur, wide)   -- maske/blur alltid uendret

-- 3) Tilbake til bredt gir nøyaktig originalen.
SetMapClip({ circleRect = false }); redraw()
same(positions.minimap, wide)

-- 4) mask1g: byttes ut med radarmasksm-teksturen, og fjernes igjen.
SetMapClip({ mask1g = true })
assert(replacements.radarmask1g == 'radarmasksm')
SetMapClip({ mask1g = false })
assert(replacements.radarmask1g == nil and removed.radarmask1g)

-- 5) Ugyldig inndata endrer ingenting.
SetMapClip(nil); SetMapClip({ circleRect = nil })
assert(GetMapClip().circleRect == false)
print('PASS: kartklipping er av som standard; circleRect endrer bare minimap-komponenten; mask1g byttes og fjernes')
