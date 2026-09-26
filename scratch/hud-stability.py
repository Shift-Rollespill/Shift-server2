from pathlib import Path
p=Path('resources/[qbx]/shift_hud/client/utils.lua')
s=p.read_text(encoding='utf-8')
a=s.index('function PreventBigmapFromStayingActive()')
b=s.index('-- Native radar and React',a)
s=s[:a]+s[b:]
s=s.replace('local MAP_DURATION = 300','''local MAP_DURATION = 300
-- Both streamed minimap.gfx files have a 191x136 authored stage.
-- A square native viewport squeezes every blip horizontally by 136/191.
-- Preserve that stage aspect; the clipping texture crops it to the UI circle.
local MINIMAP_STAGE_ASPECT = 191.0 / 136.0
local mapSetupStarted = false
local mapReady = false
local layoutDirty = true''')
a=s.index('local function DrawMapFrame()')
b=s.index('\nfunction SetMapHudVisible',a)
s=s[:a]+'''local function DrawMapFrame()
    if not mapBox or not mapReady then return end
    local box = mapBox
    SendReactMessage('UPDATE_MINIMAP_BOX', {
        top = box.top, left = box.left, width = box.width, height = box.height,
        scale = mapScale, visibility = mapScale > 0.001
    })

    -- The pause map owns the renderer until its closing transition has ended.
    -- Never resize/reload that renderer behind the pause screen.
    if IsPauseMenuActive() or GetPauseMenuState() ~= 0 then
        layoutDirty = true
        return
    end

    -- Keep a valid full-size layout while hidden; do not leave GTA with a
    -- near-zero render target that must be reconstructed on the next show.
    local scale = mapScale > 0.001 and mapScale or 1.0
    local width = box.width * scale * MINIMAP_STAGE_ASPECT
    local height = box.height * scale
    local left = box.left + box.width / 2 - width / 2
    local top = box.top + (box.height - height) / 2
    local safe = GetSafeZoneSize()
    local x = (left - (1 - safe) / 2) / safe
    local y = (top - (1 - safe) / 2) / safe
    local w, h = width / safe, height / safe
    SetMinimapComponentPosition('minimap', 'L', 'T', x, y, w, h)
    SetMinimapComponentPosition('minimap_mask', 'L', 'T', x, y, w, h)
    SetMinimapComponentPosition('minimap_blur', 'L', 'T', x, y, w, h)
    DisplayRadar(mapScale > 0.001)
    layoutDirty = false
end
''' +s[b:]
s=s.replace('    DrawMapFrame()\nend\n\nCreateThread', '    layoutDirty = true\n    DrawMapFrame()\nend\n\nCreateThread',1)
a=s.index('CreateThread(function()\n    while true do\n        if mapScale ~= mapTarget')
b=s.index('\nif config.dontTiltMinimap',a)
s=s[:a]+'''CreateThread(function()
    local wasPaused = false
    while true do
        local paused = IsPauseMenuActive() or GetPauseMenuState() ~= 0
        if mapReady and not paused then
            -- Close an externally requested expanded radar once. Never enable
            -- it here: the old true/false pulse reloaded map tiles every frame.
            if IsBigmapActive() then
                SetBigmapActive(false, false)
                layoutDirty = true
            end
            if wasPaused then layoutDirty = true end
        end
        wasPaused = paused
        if mapScale ~= mapTarget then
            local progress = math.min((GetGameTimer() - mapStarted) / MAP_DURATION, 1.0)
            local eased = progress * progress * (3.0 - 2.0 * progress)
            mapScale = mapFrom + (mapTarget - mapFrom) * eased
            if progress == 1.0 then mapScale = mapTarget end
            DrawMapFrame()
        elseif layoutDirty and mapReady and not paused then
            DrawMapFrame()
        end
        Wait(mapScale ~= mapTarget and 0 or 50)
    end
end)

function SetupMinimap()
    -- Login and resource-start can both call this. Only one setup/watch loop
    -- may own the radar; duplicate loops used to repeatedly reset it.
    if mapSetupStarted then return mapReady end
    mapSetupStarted = true
    RequestStreamedTextureDict('shift_hud_circle_v2', false)
    while not HasStreamedTextureDictLoaded('shift_hud_circle_v2') do Wait(100) end
    AddReplaceTexture('platform:/textures/graphics', 'radarmasksm',
        'shift_hud_circle_v2', 'radarmasksm')
    SetMinimapClipType(1)
    minimap = RequestScaleformMovie('minimap')
    while not HasScaleformMovieLoaded(minimap) do Wait(0) end
    mapReady = true
    UpdateMinimapPosition()

    -- A one-time initialization is separate from normal visibility/animation.
    -- Wait out pause before touching the minimap, and hide the refresh frame.
    while IsPauseMenuActive() or GetPauseMenuState() ~= 0 do Wait(100) end
    SetRadarBigmapEnabled(true, false)
    SetRadarBigmapEnabled(false, false)
    SetBlipAlpha(GetNorthRadarBlip(), 0)
    -- shift_kart owns zoom and its custom map tiles. Do not override its 1100
    -- with 10 here, which made the map zoom jump between two resources.

    CreateThread(function()
        local lastResX, lastResY = GetActiveScreenResolution()
        local lastSafeZone = GetSafeZoneSize()
        while true do
            Wait(500)
            local rx, ry = GetActiveScreenResolution()
            local sz = GetSafeZoneSize()
            if rx ~= lastResX or ry ~= lastResY or sz ~= lastSafeZone then
                lastResX, lastResY, lastSafeZone = rx, ry, sz
                UpdateMinimapPosition()
            end
        end
    end)
    return true
end
''' +s[b:]
p.write_text(s,encoding='utf-8')
p=Path('resources/[qbx]/shift_hud/tools/build_circle_mask.py');s=p.read_text();s=s.replace("'shift_hud_circle.ytd'", "'shift_hud_circle_v2.ytd'");s=s.replace('((bx + px + sx) / width * 2 - 1) ** 2', '(((bx + px + sx) / width * 2 - 1) * STAGE_ASPECT) ** 2');s=s.replace('ROOT = Path', 'STAGE_ASPECT = 191 / 136\n\nROOT = Path');s=s.replace('full UV circle', 'circle cropped from an undistorted 191:136 stage');s=s.replace('Use a circle in UV space instead, so its visible bounds fill the minimap box.', 'The native viewport preserves the 191:136 stage to avoid squashed blips.\nCrop that rectangle to a circle matching the square NUI border.');p.write_text(s)
