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
    ShutdownLoadingScreenNui()
end)
