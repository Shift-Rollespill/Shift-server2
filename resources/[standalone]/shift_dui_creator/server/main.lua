local resourceName = GetCurrentResourceName()
local storeFile = 'placements.json'
local placements = {}

local function loadPlacements()
    local raw = LoadResourceFile(resourceName, storeFile)
    if raw and raw ~= '' then
        placements = json.decode(raw) or {}
    end
end

local function savePlacements()
    SaveResourceFile(resourceName, storeFile, json.encode(placements), -1)
end

local function allowed(source)
    return source == 0
        or not Config.AcePermission
        or Config.AcePermission == ''
        or IsPlayerAceAllowed(source, Config.AcePermission)
end

local function validVector(value)
    return type(value) == 'table'
        and type(value.x) == 'number'
        and type(value.y) == 'number'
        and type(value.z) == 'number'
end

local function validPlacement(data)
    return type(data) == 'table'
        and type(data.id) == 'string'
        and #data.id >= 2 and #data.id <= 80
        and validVector(data.pos)
        and validVector(data.normal)
        and validVector(data.up)
        and type(data.width) == 'number' and data.width >= 0.05 and data.width <= 20.0
        and type(data.height) == 'number' and data.height >= 0.05 and data.height <= 20.0
        and (data.prop == nil or (
            type(data.prop) == 'table'
            and type(data.prop.model) == 'number'
            and validVector(data.prop.coords)
            and type(data.prop.heading) == 'number'
        ))
end

loadPlacements()

RegisterNetEvent('shift_dui_creator:requestPlacements', function()
    local src = source
    TriggerClientEvent('shift_dui_creator:sync', src, placements, allowed(src))
end)

RegisterNetEvent('shift_dui_creator:requestPermission', function()
    local src = source
    TriggerClientEvent('shift_dui_creator:permission', src, allowed(src))
end)

RegisterNetEvent('shift_dui_creator:save', function(data)
    local src = source
    if not allowed(src) or not validPlacement(data) then return end

    data.updatedAt = os.time()
    data.updatedBy = GetPlayerName(src) or tostring(src)
    placements[data.id] = data
    savePlacements()
    TriggerClientEvent('shift_dui_creator:placementUpdated', -1, data.id, data)
end)

RegisterNetEvent('shift_dui_creator:delete', function(id)
    local src = source
    if not allowed(src) or type(id) ~= 'string' or not placements[id] then return end
    placements[id] = nil
    savePlacements()
    TriggerClientEvent('shift_dui_creator:placementUpdated', -1, id, false)
end)
