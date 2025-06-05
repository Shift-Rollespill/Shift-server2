local QBCore = exports['qb-core']:GetCoreObject()
local spawnedProps = {}

-- Spawn props
CreateThread(function()
    for _, prop in pairs(Config.Props) do
        local model = prop.model
        local coords = prop.coords

        if not HasModelLoaded(model) then
            RequestModel(model)
            local timeout = GetGameTimer() + 2500

            while not HasModelLoaded(model) and GetGameTimer() < timeout do
                Wait(50)
            end
        end

        if HasModelLoaded(model) then
            local obj = CreateObjectNoOffset(model, coords.x, coords.y, coords.z - 1.0, true, false, true)
            PlaceObjectOnGroundProperly(obj)
            SetEntityHeading(obj, coords.w)
            FreezeEntityPosition(obj, true)
            SetModelAsNoLongerNeeded(model)

            table.insert(spawnedProps, obj)
        else
            print(("Model %s failed to load. Skipped."):format(model))
        end
    end
end)

-- Fjern props
function RemoveSpawnedProps()
    for _, obj in pairs(spawnedProps) do
        if DoesEntityExist(obj) then
            DeleteEntity(obj)
        end
    end
    spawnedProps = {}
end

-- Admin-kommando
RegisterNetEvent("myprops:remove")
AddEventHandler("myprops:remove", function()
    for _, obj in pairs(spawnedProps) do
        if DoesEntityExist(obj) then
            DeleteEntity(obj)
        end
    end
    spawnedProps = {}
    TriggerEvent("chat:addMessage", {
        args = {"System", "Alle props er fjernet."}
    })
end)
