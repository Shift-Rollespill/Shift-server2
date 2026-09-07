local populationConfigured = {} -- bucket id -> true once its population toggle has been applied
local bucketOccupants = {}      -- bucket id -> src of whoever is currently previewing there
local playerPreviewBucket = {}  -- src -> the preview bucket they currently hold

-- Lowest bucket id (from PreviewBucketBase upward) nobody currently holds --
-- guarantees two players opening character select at the same time never
-- land in the same bucket, without needing to iterate every connected
-- player to check.
local function findFreePreviewBucket()
    local bucket = Config.Buckets.PreviewBucketBase
    while bucketOccupants[bucket] do
        bucket = bucket + 1
    end
    return bucket
end

local function releasePreviewBucket(src)
    local bucket = playerPreviewBucket[src]
    if not bucket then return end
    playerPreviewBucket[src] = nil
    if bucketOccupants[bucket] == src then
        bucketOccupants[bucket] = nil
    end
end

-- Self-isolating a player into their own preview bucket has no exploit
-- surface (can only affect your own visibility), same reasoning
-- shift_charselect established -- no extra validation needed here.
-- Registered as a callback (not a fire-and-forget event) so the client can
-- await the bucket switch actually landing before it dismisses the loading
-- screen or shows the ped.
lib.callback.register('shift_multikarakter:server:setPreviewBucket', function(source)
    local src = source
    releasePreviewBucket(src)

    local bucket = findFreePreviewBucket()
    bucketOccupants[bucket] = src
    playerPreviewBucket[src] = bucket

    if not populationConfigured[bucket] then
        SetRoutingBucketPopulationEnabled(bucket, Config.Buckets.PopulationEnabled)
        populationConfigured[bucket] = true
    end

    SetPlayerRoutingBucket(src, bucket)
    return bucket
end)

RegisterNetEvent('shift_multikarakter:server:clearPreviewBucket', function()
    local src = source
    releasePreviewBucket(src)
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
    releasePreviewBucket(src)

    local citizenid = permCharacters[src]
    if not citizenid then return end

    permCharacters[src] = nil
    exports.qbx_core:DeleteCharacter(citizenid)
end)
