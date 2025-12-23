local progress = 0.0

AddEventHandler('loadProgress', function(percent)
    progress = percent

    SendNUIMessage({
        eventName = 'loadProgress',
        loadFraction = progress
    })
end)

-- Når spilleren er ferdig lastet
AddEventHandler('playerSpawned', function()
    SendNUIMessage({
        eventName = 'loadProgress',
        loadFraction = 1.0
    })

    -- Lukker loadingscreen pent
    ShutdownLoadingScreenNui()
end)
