local KEY_ITEM = 'vehicle_key'
local DEFAULT_COLOR = '#2C9FE7'

local allowedColors = {
    ['#2C9FE7'] = true,
    ['#27A82B'] = true,
    ['#E7BB2C'] = true,
    ['#E7422C'] = true,
    ['#8E4DAB'] = true,
}

local function normalizePlate(plate)
    if type(plate) ~= 'string' then return end
    plate = plate:upper():gsub('^%s*(.-)%s*$', '%1')
    return plate ~= '' and plate or nil
end

local function getPlate(vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    return normalizePlate(GetVehicleNumberPlateText(vehicle))
end

local function getVehicleLabel(vehicle)
    local data = exports.qbx_core:GetVehiclesByHash(GetEntityModel(vehicle))
    if data then
        local brand = type(data.brand) == 'string' and data.brand:gsub('^%s*(.-)%s*$', '%1') or ''
        local name = type(data.name) == 'string' and data.name:gsub('^%s*(.-)%s*$', '%1') or ''
        if brand ~= '' and name ~= '' and not name:lower():find(brand:lower(), 1, true) then
            return ('%s %s'):format(brand, name)
        end
        if name ~= '' then return name end
        if brand ~= '' then return brand end
    end
    return 'Bilnøkkel'
end

local function getKeySlots(source, plate)
    return exports.ox_inventory:GetSlotsWithItem(source, KEY_ITEM, { plate = normalizePlate(plate) }) or {}
end

function RemoveKeysByPlate(source, plate, skipNotification)
    plate = normalizePlate(plate)
    if not plate then return false end

    local slots = getKeySlots(source, plate)
    local removed = false
    for i = 1, #slots do
        local slot = slots[i]
        if exports.ox_inventory:RemoveItem(source, KEY_ITEM, slot.count, nil, slot.slot) then
            removed = true
        end
    end

    if removed then
        TriggerClientEvent('qbx_vehiclekeys:client:OnLostKeys', source)
        if not skipNotification then
            exports.qbx_core:Notify(source, locale('notify.keys_removed'))
        end
    end
    return removed
end

exports('RemoveKeysByPlate', RemoveKeysByPlate)

function RemoveKeys(source, vehicle, skipNotification)
    return RemoveKeysByPlate(source, getPlate(vehicle), skipNotification)
end

exports('RemoveKeys', RemoveKeys)

function GiveKeys(source, vehicle, skipNotification, vehicleLabel)
    if not exports.qbx_core:GetPlayer(source) then return false end

    local plate = getPlate(vehicle)
    if not plate then return false end
    if #getKeySlots(source, plate) > 0 then return true end

    vehicleLabel = type(vehicleLabel) == 'string' and vehicleLabel:gsub('^%s*(.-)%s*$', '%1'):sub(1, 80) or nil
    local added = exports.ox_inventory:AddItem(source, KEY_ITEM, 1, {
        plate = plate,
        vehicleModel = GetEntityModel(vehicle),
        label = vehicleLabel and vehicleLabel ~= '' and vehicleLabel or getVehicleLabel(vehicle),
        keyColor = DEFAULT_COLOR,
    })

    if not added then
        exports.qbx_core:Notify(source, locale('notify.inventory_full'), 'error')
        return false
    end

    if not skipNotification then
        exports.qbx_core:Notify(source, locale('notify.keys_taken'))
    end
    return true
end

exports('GiveKeys', GiveKeys)

function HasKeys(source, vehicle)
    local plate = getPlate(vehicle)
    return plate ~= nil and #getKeySlots(source, plate) > 0
end

exports('HasKeys', HasKeys)

lib.callback.register('qbx_vehiclekeys:server:hasKeys', function(source, netId)
    return HasKeys(source, NetworkGetEntityFromNetworkId(netId))
end)

lib.callback.register('qbx_vehiclekeys:server:giveKeys', function(source, netId, vehicleLabel)
    return GiveKeys(source, NetworkGetEntityFromNetworkId(netId), false, vehicleLabel)
end)

RegisterNetEvent('shift_vehiclekeys:server:setKeyColor', function(slot, color)
    local source = source
    if type(slot) ~= 'number' or not allowedColors[color] then return end

    local item = exports.ox_inventory:GetSlot(source, slot)
    if not item or item.name ~= KEY_ITEM or type(item.metadata) ~= 'table' then return end

    local metadata = {}
    for key, value in pairs(item.metadata) do
        metadata[key] = value
    end
    metadata.keyColor = color
    exports.ox_inventory:SetMetadata(source, slot, metadata)
end)

AddStateBagChangeHandler('vehicleid', '', function(bagName, _, vehicleId)
    local vehicle = GetEntityFromStateBagName(bagName)
    if not vehicle or vehicle == 0 then return end
    local playerVehicle = exports.shift_vehicles:GetPlayerVehicle(vehicleId)
    local owner = playerVehicle and playerVehicle.citizenid
    if not owner then return end
    Entity(vehicle).state:set('owner', owner, true)
end)
