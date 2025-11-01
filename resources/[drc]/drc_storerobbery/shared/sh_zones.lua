local isServerSide = IsDuplicityVersion() 
local glm = require("glm")
local glm_polygon_new = glm.polygon.new
local glm_polygon_contains = glm.polygon.contains
local zones = {}
local inZones = {}

CreateThread(function()
    Wait(1000)
    for storeIndex, store in pairs(Config.Stores) do
        Config.Stores[storeIndex].zone = MakeZone({
            points = store.Location.Zone.Points,
            Height = store.Location.Zone.Height,
            onEnter = function()
                TriggerServerEvent("drc_storerobbery:zone:entered", storeIndex)
            end,
            onExit = function()
                TriggerServerEvent("drc_storerobbery:zone:leaved", storeIndex)
            end
        })
    end
end)

function MakeZone(zoneData)
    zoneData.id = #zones + 1
    if not zoneData.points then
        zoneData.radius = zoneData.radius or 1.0
        zoneData.isCoordsContainsInZone = function(coords)
            return #(zoneData.coords - coords) < zoneData.radius
        end
        goto skip
    end
    zoneData.offsetUp = zoneData.offsetUp or 20.0
    zoneData.offsetDown = zoneData.offsetDown or 20.0
    zoneData.polygon = glm.polygon.new(zoneData.points)
    zoneData.coords = zoneData.polygon:centroid()
    zoneData.thickness = 4
    zoneData.isCoordsContainsInZone = function(coords)
        local minZ = zoneData.Height and zoneData.Height.minZ or (zoneData.coords.z - zoneData.offsetDown)
        local maxZ = zoneData.Height and zoneData.Height.maxZ or (zoneData.coords.z + zoneData.offsetUp)
        if coords.z < minZ or coords.z > maxZ then
            return false
        end
        return glm.polygon.contains(zoneData.polygon, coords, 20)
    end
    ::skip::
    zones[zoneData.id] = zoneData
    return zones[zoneData.id]
end

function RemoveZone(zoneID)
    if not zones[zoneID] then
        return
    end
    zones[zoneID] = nil
    inZones[zoneID] = nil
end

if not isServerSide then
    CreateThread(function()
        while not CachedData do
            Wait(100)
        end
        while true do
            for _, zoneData in pairs(zones) do
                local isInZone = zoneData.isCoordsContainsInZone(GetEntityCoords(CachedData.PlayerPedId))
                if isInZone and not inZones[zoneData.id] then
                    inZones[zoneData.id] = true
                    if zoneData.onEnter then
                        zoneData.onEnter()
                    end
                end
                if not isInZone and inZones[zoneData.id] then
                    inZones[zoneData.id] = nil
                    if zoneData.onExit then
                        zoneData.onExit()
                    end
                end
            end
            Wait(300)
        end
    end)

    CreateThread(function()
        if not Config.Debug then
            return
        end
        while true do
            for _, zoneData in pairs(zones) do
                if zoneData.polygon then
                    local minZ, maxZ
                    if zoneData.Height then
                        minZ = zoneData.Height.minZ
                        maxZ = zoneData.Height.maxZ
                    else
                        local polyCenterZ = zoneData.coords.z
                        minZ = polyCenterZ - zoneData.offsetDown
                        maxZ = polyCenterZ + zoneData.offsetUp
                    end
                    for i = 1, #zoneData.polygon do
                        local cornerA = zoneData.polygon[i]
                        local cornerB = (zoneData.polygon[i + 1] or zoneData.polygon[1])
                        local aBottom = vector3(cornerA.x, cornerA.y, minZ)
                        local bBottom = vector3(cornerB.x, cornerB.y, minZ)
                        local aTop = vector3(cornerA.x, cornerA.y, maxZ)
                        local bTop = vector3(cornerB.x, cornerB.y, maxZ)
                        DrawLine(aBottom.x, aBottom.y, aBottom.z, bBottom.x, bBottom.y, bBottom.z, 255, 0, 0, 225)
                        DrawLine(aTop.x, aTop.y, aTop.z, bTop.x, bTop.y, bTop.z, 255, 0, 0, 225)
                        DrawLine(aBottom.x, aBottom.y, aBottom.z, aTop.x, aTop.y, aTop.z, 255, 0, 0, 225)
                        DrawLine(bBottom.x, bBottom.y, bBottom.z, bTop.x, bTop.y, bTop.z, 255, 0, 0, 225)
                    end
                end
                if zoneData.radius then
                    DrawMarker(28, zoneData.coords.x, zoneData.coords.y, zoneData.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, zoneData.radius, zoneData.radius, zoneData.radius, 0, 0, 255, 48, false, false, 0, false, false, false, false)
                end
            end
            Wait(5)
        end
    end)
end
