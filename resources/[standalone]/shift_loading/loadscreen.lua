local progress = 0.0

AddEventHandler('loadProgress', function(percent)
    progress = percent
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
