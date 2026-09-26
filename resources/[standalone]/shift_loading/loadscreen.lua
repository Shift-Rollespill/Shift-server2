local progress = 0.0
local MAX_STREAM_PROGRESS = 0.92 -- streaming/resource loading reports 100% long before the player actually spawns, so cap it here and let playerSpawned finish the bar
local loadscreenActive = true

-- Native loadProgress only tracks GTA streaming assets (peds/vehicles/textures),
-- which is the same for every FiveM server and finishes almost instantly here --
-- it does NOT reflect the server's own resources actually starting on the
-- client, which is most of the real wait. Count those separately via
-- onClientResourceStart against the resource list from server.lua and fold
-- the bigger of the two into the bar.
local totalResources = nil
local startedResources = 0
local seenResources = {}

local function pushStreamProgress(fraction)
    if not loadscreenActive then return end
    progress = math.max(progress, math.min(fraction, MAX_STREAM_PROGRESS))
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = progress
    }))
end

-- shift_loading is `ensure`d partway through server.cfg (inside the
-- [standalone] category) - lots of resources (ox_lib, qbx_core, ox_target,
-- illenium-appearance, etc.) already started for this client before this
-- script even attached the onClientResourceStart handler below, so their
-- start events are gone by the time we could listen for them. Seed those in
-- via GetResourceState once we know the full list, keyed by name so an
-- already-counted resource can't also be double-counted if it's still
-- mid-start when the list arrives and fires onClientResourceStart moments
-- later (both paths route through here).
local function markStarted(name)
    if seenResources[name] then return end
    seenResources[name] = true
    startedResources = startedResources + 1
    if totalResources then
        pushStreamProgress(startedResources / totalResources)
    end
end

-- A single early TriggerServerEvent here is unreliable: this script starts
-- running before the client's network channel to the server is necessarily
-- up (still mid-"connecting"), so the very first request can silently vanish
-- and totalResources then never gets set, which permanently disables the
-- resource-based progress below. Keep asking until an answer arrives.
CreateThread(function()
    while not totalResources and loadscreenActive do
        TriggerServerEvent('shift_loading:requestResources')
        Wait(1000)
    end
end)

AddEventHandler('shift_loading:receiveResources', function(resources)
    totalResources = #resources
    for _, name in ipairs(resources) do
        if GetResourceState(name) == 'started' then
            markStarted(name)
        end
    end
    pushStreamProgress(startedResources / math.max(totalResources, 1))
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    markStarted(resourceName)
end)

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
    pushStreamProgress(percent)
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
