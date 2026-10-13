if GetConvarInt('ox_target:defaults', 1) ~= 1 then return end

local api = require 'client.api'
local GetEntityBoneIndexByName = GetEntityBoneIndexByName
local GetEntityBonePosition_2 = GetEntityBonePosition_2
local GetVehicleDoorLockStatus = GetVehicleDoorLockStatus

local bones = {
    [0] = 'dside_f',
    [1] = 'pside_f',
    [2] = 'dside_r',
    [3] = 'pside_r'
}

---@param vehicle number
---@param door number
local function toggleDoor(vehicle, door)
    if GetVehicleDoorLockStatus(vehicle) ~= 2 then
        if GetVehicleDoorAngleRatio(vehicle, door) > 0.0 then
            SetVehicleDoorShut(vehicle, door, false)
        else
            SetVehicleDoorOpen(vehicle, door, false, false)
        end
    end
end

---@param entity number
---@param coords vector3
---@param door number
---@param useOffset boolean?
---@return boolean?
local function canInteractWithDoor(entity, coords, door, useOffset)
    if not GetIsDoorValid(entity, door) or GetVehicleDoorLockStatus(entity) > 1 or IsVehicleDoorDamaged(entity, door) or cache.vehicle then return end

    if useOffset then return true end

    local boneName = bones[door]

    if not boneName then return false end

    local boneId = GetEntityBoneIndexByName(entity, 'door_' .. boneName)

    if boneId ~= -1 then
        return #(coords - GetEntityBonePosition_2(entity, boneId)) < 0.5 or
            #(coords - GetEntityBonePosition_2(entity, GetEntityBoneIndexByName(entity, 'seat_' .. boneName))) < 0.72
    end
end

local function onSelectDoor(data, door)
    local entity = data.entity

    if NetworkGetEntityOwner(entity) == cache.playerId then
        return toggleDoor(entity, door)
    end

    TriggerServerEvent('ox_target:toggleEntityDoor', VehToNet(entity), door)
end

RegisterNetEvent('ox_target:toggleEntityDoor', function(netId, door)
    local entity = NetToVeh(netId)
    toggleDoor(entity, door)
end)

-- Prompt anchors for the v2 world prompt. The part bones (door_*, bonnet,
-- boot) sit at the hinge, which put the prompt at the very front edge of a
-- door / right under the windscreen. Doors use the handle bone instead; the
-- bonnet and boot use the middle of the lid.
local function localBone(entity, name)
    local id = GetEntityBoneIndexByName(entity, name)
    if id == -1 then return end
    -- The native takes x, y, z separately - passing the vector3 gave a point
    -- ~770 m away, so the bonnet/boot were never the nearest part.
    local w = GetEntityBonePosition_2(entity, id)
    return GetOffsetFromEntityGivenWorldCoords(entity, w.x, w.y, w.z)
end

local function doorAnchor(side)
    return function(entity)
        local handle = GetEntityBoneIndexByName(entity, 'handle_' .. side)
        if handle ~= -1 then return GetEntityBonePosition_2(entity, handle) end

        -- No handle bone: ~half a door length behind the hinge.
        local p = localBone(entity, 'door_' .. side)
        if p then return GetOffsetFromEntityInWorldCoords(entity, p.x, p.y - 0.5, p.z) end
    end
end

local function lidAnchor(boneName, front)
    return function(entity)
        local min, max = GetModelDimensions(GetEntityModel(entity))
        local edge = front and max.y or min.y
        local p = localBone(entity, boneName)

        if p then
            return GetOffsetFromEntityInWorldCoords(entity, 0.0, (p.y + edge) * 0.5, p.z)
        end

        return GetOffsetFromEntityInWorldCoords(entity, 0.0, edge * 0.75, max.z * 0.35)
    end
end

-- Only the part closest to where the player is aiming may show, so e.g. the
-- front and rear door never appear together as E and G.
local partAnchors = {
    [0] = doorAnchor('dside_f'),
    [1] = doorAnchor('pside_f'),
    [2] = doorAnchor('dside_r'),
    [3] = doorAnchor('pside_r'),
    [4] = lidAnchor('bonnet', true),
    [5] = lidAnchor('boot', false),
}

local MAX_PART_AIM_DISTANCE = 1.0



---@return boolean?
local function canInteractWithPart(entity, coords, door)
    if not GetIsDoorValid(entity, door) or GetVehicleDoorLockStatus(entity) > 1
        or IsVehicleDoorDamaged(entity, door) or cache.vehicle then return end

    local best, bestDist

    for part, anchor in pairs(partAnchors) do
        if GetIsDoorValid(entity, part) then
            local p = anchor(entity)

            if p then
                local dist = #(coords - p)
                if not bestDist or dist < bestDist then best, bestDist = part, dist end
            end
        end
    end

    -- Bonnet/boot lids are larger than a door handle, so allow a bit more.
    local maxDist = door >= 4 and MAX_PART_AIM_DISTANCE * 1.5 or MAX_PART_AIM_DISTANCE
    return best == door and bestDist < maxDist
end

-- Re-enabled: built-in door/bonnet/boot options. `anchorCoords` (above) places the
-- v2 world prompt on the part itself instead of the vehicle's centre.
api.addGlobalVehicle({
    {
        name = 'ox_target:driverF',
        anchorCoords = doorAnchor('dside_f'),
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car-side',
        label = locale('toggle_front_driver_door'),
        bones = { 'door_dside_f', 'seat_dside_f' },
        distance = 2,
        canInteract = function(entity, distance, coords, name)
            return canInteractWithPart(entity, coords, 0)
        end,
        onSelect = function(data)
            onSelectDoor(data, 0)
        end
    },
    {
        name = 'ox_target:passengerF',
        anchorCoords = doorAnchor('pside_f'),
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car-side',
        label = locale('toggle_front_passenger_door'),
        bones = { 'door_pside_f', 'seat_pside_f' },
        distance = 2,
        canInteract = function(entity, distance, coords, name)
            return canInteractWithPart(entity, coords, 1)
        end,
        onSelect = function(data)
            onSelectDoor(data, 1)
        end
    },
    {
        name = 'ox_target:driverR',
        anchorCoords = doorAnchor('dside_r'),
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car-side',
        label = locale('toggle_rear_driver_door'),
        bones = { 'door_dside_r', 'seat_dside_r' },
        distance = 2,
        canInteract = function(entity, distance, coords)
            return canInteractWithPart(entity, coords, 2)
        end,
        onSelect = function(data)
            onSelectDoor(data, 2)
        end
    },
    {
        name = 'ox_target:passengerR',
        anchorCoords = doorAnchor('pside_r'),
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car-side',
        label = locale('toggle_rear_passenger_door'),
        bones = { 'door_pside_r', 'seat_pside_r' },
        distance = 2,
        canInteract = function(entity, distance, coords)
            return canInteractWithPart(entity, coords, 3)
        end,
        onSelect = function(data)
            onSelectDoor(data, 3)
        end
    },
    {
        name = 'ox_target:bonnet',
        anchorCoords = lidAnchor('bonnet', true),
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car',
        label = locale('toggle_hood'),
        distance = 2,
        canInteract = function(entity, distance, coords)
            return canInteractWithPart(entity, coords, 4)
        end,
        onSelect = function(data)
            onSelectDoor(data, 4)
        end
    },
    {
        name = 'ox_target:trunk',
        anchorCoords = lidAnchor('boot', false),
        -- Shown as G next to the existing "E Bagasjerom" (inventory) option:
        -- kept alongside an exclusive winner, and ordered after it.
        promptKey = 'G',
        stackWithExclusive = true,
        targetPriority = -1,
        promptGroup = 'vehicle_part',
        icon = 'fa-solid fa-car-rear',
        label = locale('toggle_trunk'),
        distance = 2,
        canInteract = function(entity, distance, coords, name)
            return canInteractWithPart(entity, coords, 5)
        end,
        onSelect = function(data)
            onSelectDoor(data, 5)
        end
    }
})
