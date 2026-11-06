-- Holder styr på hvem som har fullført tutorialen.
--   Config.Mode = 'character' -> lagres i karakterens metadata (qbx_core)
--   Config.Mode = 'license'   -> lagres i ressursens KVP, per Rockstar-lisens

local function getLicense(src)
    return GetPlayerIdentifierByType(src, 'license2') or GetPlayerIdentifierByType(src, 'license')
end

local function kvpKey(license)
    return ('%s:%s'):format(Config.MetadataKey, license)
end

---@param src number
---@return boolean
local function hasCompleted(src)
    if Config.Mode == 'license' then
        local license = getLicense(src)
        if not license then return true end -- ingen lisens? ikke mas om tutorial
        return GetResourceKvpInt(kvpKey(license)) == 1
    end

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return true end

    local metadata = player.PlayerData.metadata or {}
    return metadata[Config.MetadataKey] == true
end

---@param src number
---@param done boolean
local function setCompleted(src, done)
    if Config.Mode == 'license' then
        local license = getLicense(src)
        if not license then return end
        if done then
            SetResourceKvpInt(kvpKey(license), 1)
        else
            DeleteResourceKvp(kvpKey(license))
        end
        return
    end

    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local ok = pcall(function()
        exports.qbx_core:SetMetadata(src, Config.MetadataKey, done)
    end)

    if not ok then
        player.Functions.SetMetaData(Config.MetadataKey, done)
    end
end

lib.callback.register('shift_tutorial:server:shouldShow', function(source)
    return not hasCompleted(source)
end)

RegisterNetEvent('shift_tutorial:server:complete', function(skipped)
    local src = source
    setCompleted(src, true)

    if Config.Debug then
        print(('[shift_tutorial] %s (%s) %s tutorialen'):format(GetPlayerName(src), src, skipped and 'hoppet over' or 'fullførte'))
    end
end)

if Config.ResetCommand then
    lib.addCommand(Config.ResetCommand, {
        help = 'Nullstill tutorialen for en spiller, så den vises igjen',
        params = {
            { name = 'target', type = 'playerId', help = 'Spiller-ID', optional = true },
        },
        restricted = Config.ResetPermission,
    }, function(source, args)
        local target = args.target or source
        if not GetPlayerName(target) then return end

        setCompleted(target, false)
        exports.qbx_core:Notify(source, ('Tutorialen er nullstilt for %s.'):format(GetPlayerName(target)), 'success')
        -- Start den med en gang for spilleren.
        TriggerClientEvent('shift_tutorial:client:start', target)
    end)
end

-- Brukes av shift_multikarakter når spilleren velger «Hopp over» på
-- tutorial-steget når en ny karakter lages. Følger Config.Mode som over.
exports('SetCompleted', function(src, done)
    setCompleted(src, done ~= false)
end)

exports('HasCompleted', function(src)
    return hasCompleted(src)
end)
