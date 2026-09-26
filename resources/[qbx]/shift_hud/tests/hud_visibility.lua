local file = assert(io.open('resources/[qbx]/shift_hud/client/client.lua', 'r'))
local source = file:read('*a')
file:close()
local body = assert(source:match('(local function shouldShowHud%(%).-end)%s+local function shouldShowCompass'))
local state = { isOpen = true, hudDisabled = false, cinematicBarsActive = false, isInvOpen = false }
local paused, pauseState, focused = false, 0, false
local env = {
    hudState = state,
    IsPauseMenuActive = function() return paused end,
    GetPauseMenuState = function() return pauseState end,
    IsNuiFocused = function() return focused end,
}
assert(load(body .. '\nreturn shouldShowHud', 'hud_visibility', 't', env))()
local shown = assert(load(body .. '\nreturn shouldShowHud()', 'hud_visibility', 't', env))
assert(shown())
focused = true
assert(shown(), 'Phone/focused UI keeps the HUD and minimap visible')
focused = false
state.isInvOpen = true
assert(not shown(), 'Inventory hides both')
state.isInvOpen = false
paused = true
assert(not shown(), 'Pause hides both')
paused, pauseState = false, 1
assert(not shown(), 'Pause closing transition still hides both')
pauseState = 0
state.cinematicBarsActive = true
assert(not shown(), 'Cinematic bars hide both')
state.cinematicBarsActive = false
state.isOpen = false
assert(not shown(), 'Explicit HUD off hides both')
print('PASS: minimap visibility follows HUD for phone, inventory, pause and cinematic modes')
