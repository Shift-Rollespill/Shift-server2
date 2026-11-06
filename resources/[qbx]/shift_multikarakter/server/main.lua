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
---------------------------------------------------------------------------
-- Karakterinfo: bankvalg, velkomstbonus og «hopp over tutorial»
---------------------------------------------------------------------------
-- Flyt: klienten kaller beginCreate (fortsatt i karaktervalget, ikke logget
-- inn) -> qbx_core:server:createCharacter -> karakterskaperen (illenium) ->
-- bank- og tutorialstegene -> finishCreate med valgene.
--
-- Valgene godtas bare for en karakter som faktisk ble laget nå:
--   * beginCreate krever at spilleren IKKE er logget inn på en karakter, og
--     husker hvilke citizenid-er lisensen allerede eier.
--   * finishCreate krever at karakteren spilleren nå er logget inn på IKKE
--     var blant dem, at det har gått under 30 minutter, og at karakteren ikke
--     allerede er satt opp (metadata SETUP_KEY).
-- Dermed kan ingen gi en gammel karakter velkomstbonus ved å kalle
-- hendelsene selv.

local SETUP_KEY = 'multikarakterOppsett'
local PENDING_TTL = 30 * 60
local pendingCreate = {} -- src -> { owned = { [citizenid] = true }, at = os.time() }

local function findBank(id)
    local cfg = Config.BankChoice
    if not cfg or not cfg.Enabled or type(id) ~= 'string' then return nil end
    for _, bank in ipairs(cfg.Banks or {}) do
        if bank.id == id then return bank end
    end
    return nil
end

local function getLicenses(src)
    return GetPlayerIdentifierByType(src, 'license2'), GetPlayerIdentifierByType(src, 'license')
end

local function setMeta(src, player, key, value)
    local ok = pcall(function() exports.qbx_core:SetMetadata(src, key, value) end)
    if not ok and player and player.Functions and player.Functions.SetMetaData then
        player.Functions.SetMetaData(key, value)
    end
end

local function bonusKvpKey(license)
    return ('velkomstbonus:%s'):format(license)
end

lib.callback.register('shift_multikarakter:server:beginCreate', function(source)
    local src = source
    if exports.qbx_core:GetPlayer(src) then return false end -- allerede logget inn

    local license2, license = getLicenses(src)
    if not license2 and not license then return false end

    local owned = {}
    local rows = MySQL.query.await('SELECT citizenid FROM players WHERE license = ? OR license = ?', {
        license2 or '', license or ''
    }) or {}
    for _, row in ipairs(rows) do owned[row.citizenid] = true end

    pendingCreate[src] = { owned = owned, at = os.time() }
    return true
end)

lib.callback.register('shift_multikarakter:server:finishCreate', function(source, choices)
    local src = source
    choices = type(choices) == 'table' and choices or {}
    local pending = pendingCreate[src]
    pendingCreate[src] = nil
    if not pending or os.time() - pending.at > PENDING_TTL then return false end

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return false end

    local data = player.PlayerData
    local citizenid = data.citizenid
    if not citizenid or pending.owned[citizenid] then return false end
    if (data.metadata or {})[SETUP_KEY] then return false end

    setMeta(src, player, SETUP_KEY, true)
    local result = { bank = false, bonus = 0, tutorialSkipped = false }

    -- Bank + velkomstbonus
    local bank = findBank(choices.bank)
    if bank then
        local cfg = Config.BankChoice
        setMeta(src, player, cfg.MetadataKey or 'bank', bank.id)
        result.bank = bank.id

        local bonus = math.floor(tonumber(bank.bonus) or 0)
        if bonus > 0 then
            local license2, license = getLicenses(src)
            local licenseKey = license2 or license
            local alreadyPaid = cfg.BonusOncePerLicense and licenseKey
                and GetResourceKvpInt(bonusKvpKey(licenseKey)) == 1

            if not alreadyPaid then
                local paid = false
                local ok = pcall(function()
                    paid = exports.qbx_core:AddMoney(src, 'bank', bonus, cfg.BonusReason or 'velkomstbonus') ~= false
                end)
                if not ok and player.Functions and player.Functions.AddMoney then
                    paid = player.Functions.AddMoney('bank', bonus, cfg.BonusReason or 'velkomstbonus') ~= false
                end
                if paid then
                    result.bonus = bonus
                    if cfg.BonusOncePerLicense and licenseKey then
                        SetResourceKvpInt(bonusKvpKey(licenseKey), 1)
                    end
                end
            end
        end
    end

    -- Hopp over tutorialen
    if choices.tutorial == 'skip' and GetResourceState('shift_tutorial') == 'started' then
        local ok = pcall(function() exports.shift_tutorial:SetCompleted(src, true) end)
        result.tutorialSkipped = ok
    end

    return result
end)

--- Banken en spiller valgte, med fordelene fra config, slik at andre
--- ressurser (f.eks. shift_telefon eller butikker) kan bruke dem:
---   local bank = exports.shift_multikarakter:GetPlayerBank(source)
---   if bank and bank.effects.cashback then ... end
--- Gir nil hvis spilleren ikke har valgt bank ennå.
exports('GetPlayerBank', function(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil end
    local key = (Config.BankChoice and Config.BankChoice.MetadataKey) or 'bank'
    local bank = findBank((player.PlayerData.metadata or {})[key])
    if not bank then return nil end
    return { id = bank.id, label = bank.label, effects = bank.effects or {} }
end)

AddEventHandler('playerDropped', function()
    local src = source
    releasePreviewBucket(src)
    pendingCreate[src] = nil

    local citizenid = permCharacters[src]
    if not citizenid then return end

    permCharacters[src] = nil
    exports.qbx_core:DeleteCharacter(citizenid)
end)
