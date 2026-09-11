local progress = 0.0
local MAX_STREAM_PROGRESS = 0.92 -- streaming/resource loading reports 100% long before the player actually spawns, so cap it here and let playerSpawned finish the bar
local loadscreenActive = true

-- The NUI (html/index.html) posts here whenever the player changes volume
-- or track, forwarding to the server so it survives past this connection --
-- see server.lua for why that's server-side Kvp keyed by license, not the
-- NUI's own localStorage or the client-side Kvp natives.
RegisterNUICallback('shift_loading:saveAudioState', function(data, cb)
    if type(data) == 'table' then
        TriggerServerEvent('shift_loading:saveAudioState', data)
    end
    cb('ok')
end)

AddEventHandler('loadProgress', function(percent)
    if not loadscreenActive then return end
    progress = math.max(progress, math.min(percent, MAX_STREAM_PROGRESS))
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = progress
    }))
end)

-- Fired by shift-multikarakter while it builds the character-select scene
-- (server round-trip for character data, ped model streaming, camera setup)
-- -- that's the real bottleneck between session-start and the player seeing
-- anything, not the native streaming progress above (which is usually done
-- long before this). Only ever moves forward, so a late/out-of-order event
-- can't make the bar jump backwards.
AddEventHandler('shift_loading:charSelectProgress', function(fraction)
    if not loadscreenActive then return end
    progress = math.max(progress, math.min(fraction, 0.99))
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = progress
    }))
end)

-- The real "done" signal on this server: character-select has been built
-- and is about to be shown. playerSpawned (below) only fires much later --
-- once a character has actually been picked and spawned -- so relying on
-- it alone left the bar stuck under 92% for the entire character-select
-- build. Only fills the bar; shift-multikarakter calls
-- ShutdownLoadingScreenNui() itself right around this point.
AddEventHandler('shift_loading:charSelectReady', function()
    if not loadscreenActive then return end
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = 1.0
    }))
    loadscreenActive = false
end)

AddEventHandler('playerSpawned', function()
    if not loadscreenActive then return end
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = 1.0
    }))
    loadscreenActive = false
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
end)
