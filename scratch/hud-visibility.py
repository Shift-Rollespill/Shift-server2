from pathlib import Path
p=Path('resources/[qbx]/shift_hud/client/client.lua')
s=p.read_text()
a=s.index('local function shouldShowHud()')
b=s.index('local function sendNUIMessage',a)
s=s[:a]+'''local function shouldShowHud()
    return hudState.isOpen and not hudState.hudDisabled
        and not hudState.cinematicBarsActive and not hudState.isInvOpen
        and not IsPauseMenuActive() and GetPauseMenuState() == 0
end

local function shouldShowCompass()
    return shouldShowHud()
end

'''+s[b:]
a=s.index('local minimapVisible = nil')
b=s.index('local function toggleSettings',a)
s=s[:a]+'''-- The map follows the same visibility rule as player/vehicle HUD components.
-- Opening a phone or another focused UI leaves them and the map visible.
CreateThread(function()
    local previous
    while true do
        local visible = shouldShowHud()
        if visible ~= previous then
            previous = visible
            SetMapHudVisible(visible)
        end
        Wait(0)
    end
end)

'''+s[b:]
s='\n'.join(line for line in s.split('\n') if 'toggleMinimap(' not in line)
s=s.replace('''        if not cache.vehicle then
            if shouldShowCompass() then''','''        if not cache.vehicle or not GetIsVehicleEngineRunning(cache.vehicle) then
            if shouldShowCompass() then''')
p.write_text(s)
