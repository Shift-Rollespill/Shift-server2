from pathlib import Path
p=Path('resources/[qbx]/shift_hud/client/utils.lua')
s=p.read_text(encoding='utf-8')
a=s.index('-- Ported from a known-working reference')
b=s.index('\n\nfunction SetupMinimap()',a)
s=s[:a]+'''-- Native radar and React consume the same frame, geometry and scale.
local mapBox
local mapScale = 0.0
local mapTarget = 0.0
local mapFrom = 0.0
local mapStarted = 0
local MAP_DURATION = 300

local function DrawMapFrame()
    if not mapBox then return end
    local box = mapBox
    local scale = math.max(mapScale, 0.001)
    local width, height = box.width * scale, box.height * scale
    local left = box.left + (box.width - width) / 2
    local top = box.top + (box.height - height) / 2
    local safe = GetSafeZoneSize()
    local x = (left - (1 - safe) / 2) / safe
    local y = (top - (1 - safe) / 2) / safe
    local w, h = width / safe, height / safe
    SetMinimapComponentPosition('minimap', 'L', 'T', x, y, w, h)
    SetMinimapComponentPosition('minimap_mask', 'L', 'T', x, y, w, h)
    SetMinimapComponentPosition('minimap_blur', 'L', 'T', x, y, w, h)
    DisplayRadar(mapScale > 0.001)
    SendReactMessage('UPDATE_MINIMAP_BOX', {
        top = box.top, left = box.left, width = box.width, height = box.height,
        scale = mapScale, visibility = mapScale > 0.001
    })
end

function SetMapHudVisible(visible)
    local target = visible and 1.0 or 0.0
    if target == mapTarget then return end
    mapFrom, mapTarget, mapStarted = mapScale, target, GetGameTimer()
end

local function UpdateMinimapPosition()
    local resX, resY = GetActiveScreenResolution()
    if resX <= 0 or resY <= 0 then return end
    -- Reference: 144px diameter at 1280x720, 24px from the right edge.
    -- Use screen height to preserve size on ultrawide displays.
    local height = 0.2
    local width = height * resY / resX
    mapBox = { left = 1.0 - 0.01875 - width, top = 0.0625,
        width = width, height = height }
    DrawMapFrame()
end

CreateThread(function()
    while true do
        if mapScale ~= mapTarget then
            local progress = math.min((GetGameTimer() - mapStarted) / MAP_DURATION, 1.0)
            local eased = progress * progress * (3.0 - 2.0 * progress)
            mapScale = mapFrom + (mapTarget - mapFrom) * eased
            if progress == 1.0 then mapScale = mapTarget end
            DrawMapFrame()
        end
        Wait(0)
    end
end)
''' +s[b:]
p.write_text(s,encoding='utf-8')
p=Path('resources/[qbx]/shift_hud/web/src/typings/stats.ts');s=p.read_text();s=s.replace('export interface MinimapStore {','export interface MinimapStore {\n  scale: number;');p.write_text(s)
p=Path('resources/[qbx]/shift_hud/web/src/stores/stats.ts');s=p.read_text();s=s.replace('export const minimapStore = create<MinimapStore>((set) => ({','export const minimapStore = create<MinimapStore>((set) => ({\n  scale: isEnvBrowser() ? 1 : 0,');s=s.replace('top: isEnvBrowser() ? 0.11 : 0,','top: isEnvBrowser() ? 0.0625 : 0,').replace('left: isEnvBrowser() ? 0.807 : 0,','left: isEnvBrowser() ? 0.86875 : 0,').replace('width: isEnvBrowser() ? 0.12 : 0,','width: isEnvBrowser() ? 0.1125 : 0,').replace('height: isEnvBrowser() ? 0.12 * (16 / 9) : 0,','height: isEnvBrowser() ? 0.2 : 0,');p.write_text(s)
