CollisionAccess = {}

-- Checks whether a player identifier is explicitly allowed in config.
local function hasAllowedIdentifier(source, identifiers)
    if type(identifiers) ~= 'table' or #identifiers == 0 then
        return false
    end

    local allowed = {}

    for i = 1, #identifiers do
        local identifier = identifiers[i]

        if type(identifier) == 'string' and identifier ~= '' then
            allowed[identifier] = true
        end
    end

    -- Player identifiers are compared exactly to avoid accidental partial matches.
    for i = 0, GetNumPlayerIdentifiers(source) - 1 do
        local identifier = GetPlayerIdentifier(source, i)

        if identifier and allowed[identifier] then
            return true
        end
    end

    return false
end

-- Checks configured ACE permissions and identifier allowlists.
function CollisionAccess.isAllowed(source, config)
    source = tonumber(source)

    if not source or source <= 0 then
        return false
    end

    local uiConfig = type(config.Ui) == 'table' and config.Ui or {}
    local adminConfig = type(uiConfig.Admin) == 'table' and uiConfig.Admin or {}
    local acePermissions = adminConfig.AcePermissions

    -- ACE permissions are preferred because they integrate with the server permission system.
    if type(acePermissions) == 'table' then
        for i = 1, #acePermissions do
            local permission = acePermissions[i]

            if type(permission) == 'string' and permission ~= '' and IsPlayerAceAllowed(source, permission) then
                return true
            end
        end
    end

    -- Identifier allowlists are a fallback for servers that do not want to manage ACEs.
    return hasAllowedIdentifier(source, adminConfig.Identifiers)
end
