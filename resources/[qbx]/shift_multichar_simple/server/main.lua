local populationConfigured = false

-- Self-isolating a player into the preview bucket has no exploit surface
-- (can only affect your own visibility), same reasoning shift_charselect
-- established -- no extra validation needed here.
RegisterNetEvent('shift_multichar_simple:server:setPreviewBucket', function()
    local src = source
    SetPlayerRoutingBucket(src, Config.Buckets.PreviewBucket)

    if not populationConfigured then
        SetRoutingBucketPopulationEnabled(Config.Buckets.PreviewBucket, Config.Buckets.PopulationEnabled)
        populationConfigured = true
    end
end)

RegisterNetEvent('shift_multichar_simple:server:clearPreviewBucket', function()
    local src = source
    SetPlayerRoutingBucket(src, Config.Buckets.DefaultBucket)
end)

-- Testing/staff utility: flags the player's CURRENT character to be deleted
-- automatically when they disconnect, so test characters don't have to be
-- cleaned up by hand. Flag is captured up front (citizenid resolved right
-- now, while the player is definitely still connected) rather than looked
-- up reactively inside playerDropped -- qbx_core's own playerDropped
-- handler (server/events.lua) clears QBX.Players[src] as the LAST thing it
-- does, and handler execution order between different resources for the
-- same event isn't guaranteed, so relying on player state still being
-- present inside our own playerDropped handler would be a race.
local permCharacters = {}

lib.addCommand('permkarakter', {
    help = 'Slett karakteren automatisk når du logger av serveren (til testkarakterer)',
    restricted = 'group.admin'
}, function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then
        exports.qbx_core:Notify(source, 'Du må være logget inn på en karakter for å bruke denne kommandoen.', 'error')
        return
    end

    permCharacters[source] = player.PlayerData.citizenid
    exports.qbx_core:Notify(source, 'Denne karakteren slettes automatisk når du logger av.', 'success')
end)

-- Not a citizenid switch/logout handler within the same session on purpose
-- -- this is a one-shot testing flag tied to whichever character was active
-- when the command was run, consumed (or left unused) on actual disconnect.
AddEventHandler('playerDropped', function()
    local src = source
    local citizenid = permCharacters[src]
    if not citizenid then return end

    permCharacters[src] = nil
    exports.qbx_core:DeleteCharacter(citizenid)
end)
