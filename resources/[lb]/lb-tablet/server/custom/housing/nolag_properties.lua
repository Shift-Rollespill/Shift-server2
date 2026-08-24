if Config.HousingScript ~= "nolag_properties" then
    return
end

local resourceName = "nolag_properties"

while GetResourceState(resourceName) ~= "started" do
    debugprint("Waiting for nolag_properties to start...")
    Wait(1000)
end

while not Queries do
    debugprint("Waiting for framework queries to load...")
    Wait(1000)
end

local selectPropertyQuery = FormatString([[
    SELECT
        po.identifier AS owner,
        p.id AS propertyid,
        p.label AS property_label,
        p.address AS property_address,
        {SELECT_NAME} AS owner_name,
        property_profile.id AS profile_id,
        property_profile.avatar

    FROM properties p

    INNER JOIN properties_owners po
        ON po.id = p.ownerid
        AND po.type = 'user'

    LEFT JOIN {USER_TABLE} user
        ON {USER_IDENTIFIER} = po.identifier

    LEFT JOIN lbtablet_mdt_profiles property_profile
        ON property_profile.profile_id = CONCAT('owner:', po.identifier, ',id:', p.id)
        AND property_profile.department = ?
        AND property_profile.profile_type = 'property'
]], {
    SELECT_NAME = Queries.Users.Select.name,
    USER_TABLE = Queries.Users.Table,
    USER_IDENTIFIER = Queries.Users.Select.identifier
})

---@param owner string
---@param id number
---@return string
local function EncodePropertyId(owner, id)
    return "owner:" .. owner .. ",id:" .. id
end

---@param id string
---@return string?, number?
local function DecodePropertyId(id)
    local owner, propertyId = string.match(id, "owner:(.+),id:([^,]+)$")

    return owner, propertyId and tonumber(propertyId)
end

local function FormatProperty(property)
    property.label = property.property_label or property.property_address or tostring(property.propertyid)
    property.id = EncodePropertyId(property.owner, property.propertyid)

    property.owner = {
        name = property.owner_name,
        identifier = property.owner
    }

    property.owner_name = nil
    property.propertyid = nil
    property.property_label = nil
    property.property_address = nil

    return property
end

---@param id string
---@return string?
function GetPropertyLabel(id)
    local _, propertyId = DecodePropertyId(id)

    if not propertyId then
        debugprint("Failed to decode property id", id)
        return
    end

    local property = MySQL.single.await(
        "SELECT label, address FROM properties WHERE id = ?",
        { propertyId }
    )

    return (property and (property.label or property.address)) or tostring(propertyId)
end

---@param mdt string
---@param search? string
---@param page? number
---@param filter { tags?: number[] }
---@return table[]
function SearchProperties(mdt, search, page, filter)
    ---@type any[]
    local params = { mdt }
    local where = {}

    filter = filter or {}

    if filter.tags then
        for i = 1, #filter.tags do
            where[#where+1] = "EXISTS (SELECT 1 FROM lbtablet_mdt_applied_tags WHERE tag_id = ? AND applied_id = property_profile.id AND applied_type = 'property')"
            params[#params+1] = filter.tags[i]
        end
    end

    if search and search ~= "" then
        where[#where+1] = FormatString(
            "(CAST(p.id AS CHAR) LIKE ? OR p.label LIKE ? OR p.address LIKE ? OR {NAME} LIKE ?)",
            { NAME = Queries.Users.Select.name }
        )

        local searchParam = "%" .. search .. "%"

        params[#params+1] = searchParam
        params[#params+1] = searchParam
        params[#params+1] = searchParam
        params[#params+1] = searchParam
    end

    params[#params+1] = (page or 0) * 10
    params[#params+1] = 10

    local searchQuery = FormatString([[
        {SELECT_PROPERTY}
        {WHERE_FILTER}
        LIMIT ?, ?
    ]], {
        SELECT_PROPERTY = selectPropertyQuery,
        WHERE_FILTER = #where > 0 and ("WHERE " .. table.concat(where, " AND ")) or "",
    })

    local properties = MySQL.query.await(searchQuery, params) or {}

    for i = 1, #properties do
        properties[i] = FormatProperty(properties[i])
    end

    return properties
end

---@param mdt string
---@param id string
function GetProperty(mdt, id)
    local owner, propertyId = DecodePropertyId(id)

    if not owner or not propertyId then
        debugprint("Failed to decode property id", id)
        return
    end

    local selectQuery = selectPropertyQuery .. " WHERE po.identifier = ? AND p.id = ?"
    local property = MySQL.single.await(selectQuery, { mdt, owner, propertyId })

    if not property then
        return
    end

    return FormatProperty(property)
end

---@param identifier string
---@return { id: string, label: string }[]
function GetPlayerProperties(identifier)
    local ownedProperties = MySQL.query.await([[
        SELECT
            p.id AS id,
            p.label AS label,
            p.address AS address

        FROM properties p
        INNER JOIN properties_owners po
            ON po.id = p.ownerid
            AND po.type = 'user'
        WHERE po.identifier = ?
    ]], { identifier }) or {}

    for i = 1, #ownedProperties do
        local property = ownedProperties[i]

        ownedProperties[i] = {
            id = EncodePropertyId(identifier, property.id),
            label = property.label or property.address or tostring(property.id)
        }
    end

    return ownedProperties
end
