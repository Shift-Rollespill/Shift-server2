local function hasAccess(source, helipad)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return false end

    local job = player.PlayerData.job
    if not job or job.name ~= helipad.job then return false end
    if helipad.requireDuty and not job.onduty then return false end

    return true
end

local slots = {}
local issuedHelicopters = {}

for name, helipad in pairs(Config.Helipads) do
    slots[name] = {}
    for slotId = 1, helipad.stock or 2 do
        slots[name][slotId] = {
            available = true,
            properties = nil
        }
    end
end

local function getAvailableCount(helipadName)
    local count = 0
    for _, slot in ipairs(slots[helipadName]) do
        if slot.available then count = count + 1 end
    end
    return count
end

local function getAvailableSlot(helipadName)
    for slotId, slot in ipairs(slots[helipadName]) do
        if slot.available then return slotId, slot end
    end
end

lib.callback.register('shift_helipad:server:canSpawn', function(source, helipadName)
    local helipad = Config.Helipads[helipadName]
    if not helipad then return false end

    if not hasAccess(source, helipad) then
        exports.qbx_core:Notify(source, 'Du har ikke tilgang til dette helikopteret.', 'error')
        return false
    end

    local available = getAvailableCount(helipadName)
    if available <= 0 then
        exports.qbx_core:Notify(source, 'Det er ingen helikoptre igjen før neste restart.', 'error')
        return false
    end

    return true, available
end)

lib.callback.register('shift_helipad:server:registerHelicopter', function(source, netId, helipadName)
    local helipad = Config.Helipads[helipadName]
    if not helipad or not hasAccess(source, helipad) then return false end

    local slotId, slot = getAvailableSlot(helipadName)
    if not slot then return false end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    for _ = 1, 20 do
        if vehicle ~= 0 and DoesEntityExist(vehicle) then break end
        Wait(50)
        vehicle = NetworkGetEntityFromNetworkId(netId)
    end

    if vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    if GetEntityModel(vehicle) ~= joaat(helipad.model) then return false end

    local vehicleCoords = GetEntityCoords(vehicle)
    local spawnCoords = helipad.spawn.xyz
    if #(vehicleCoords - spawnCoords) > 15.0 then return false end

    slot.available = false
    issuedHelicopters[netId] = {
        helipadName = helipadName,
        slotId = slotId
    }
    Entity(vehicle).state:set('shiftHelipad', helipadName, true)

    exports.shift_vehiclekeys:GiveKeys(source, vehicle)
    return true, getAvailableCount(helipadName), slot.properties
end)

lib.callback.register('shift_helipad:server:returnHelicopter', function(source, netId, helipadName, properties)
    local helipad = Config.Helipads[helipadName]
    if not helipad or not hasAccess(source, helipad) then return false end

    local issued = issuedHelicopters[netId]
    if not issued or issued.helipadName ~= helipadName then return false end

    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    if #(GetEntityCoords(vehicle) - helipad.interaction) > Config.ReturnRadius then return false end

    if GetEntityHealth(vehicle) <= 0 then
        exports.qbx_core:Notify(source, 'Et ødelagt helikopter kan ikke leveres tilbake.', 'error')
        return false
    end

    local slot = slots[helipadName][issued.slotId]
    slot.properties = type(properties) == 'table' and properties or nil
    slot.available = true
    issuedHelicopters[netId] = nil
    DeleteEntity(vehicle)

    return true, getAvailableCount(helipadName)
end)
