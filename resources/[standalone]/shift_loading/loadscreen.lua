local progress = 0.0
local MAX_STREAM_PROGRESS = 0.92 -- streaming/resource loading reports 100% long before the player actually spawns, so cap it here and let playerSpawned finish the bar

AddEventHandler('loadProgress', function(percent)
    progress = math.min(percent, MAX_STREAM_PROGRESS)
    SendNUIMessage({
        eventName = 'loadProgress',
        loadFraction = progress
    })
end)

AddEventHandler('playerSpawned', function()
    SendNUIMessage({
        eventName = 'loadProgress',
        loadFraction = 1.0
    })
    -- Retried, not called once -- a single ShutdownLoadingScreenNui() call can race this
    -- page's own NUI frame still being set up (seen in F8: "SEND_NUI_MESSAGE: resource
    -- shift_loading has no UI frame"), silently failing to dismiss and leaving this
    -- resource's full-screen loading art stuck on top of everything indefinitely. Costs
    -- nothing once it's actually dismissed.
    for _ = 1, 6 do
        ShutdownLoadingScreenNui()
        Wait(250)
    end
end)
