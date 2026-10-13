function SpawnStartingPed()
    local model = Config.TargetPedOptions.model
    Functions.LoadModel(model)
    SpawnedPed = CreatePed(0, model, Config.TargetPedOptions.coords.x, Config.TargetPedOptions.coords.y, Config.TargetPedOptions.coords.z - 1.0, 1.13, false, true)
    SetEntityHeading(SpawnedPed, Config.TargetPedOptions.heading)
    Functions.SpawnedObjects[tostring(SpawnedPed)] = true
    FreezeEntityPosition(SpawnedPed, true)
    SetBlockingOfNonTemporaryEvents(SpawnedPed, true)
    SetEntityInvincible(SpawnedPed, true)
    exports.ox_target:addLocalEntity(SpawnedPed, {
        {
            name = "multiplayerGarbage:startjob",
            event = "multiplayerGarbage:OpenMainMenu",
            icon = "fa-solid fa-handshake-simple",
            label = "Start Job",
            distance = 2.5,
            canInteract = function(entity)
                return #(GetEntityCoords(PlayerPedId()) - vec3(Config.TargetPedOptions.coords.x, Config.TargetPedOptions.coords.y, Config.TargetPedOptions.coords.z)) < 5.0
            end
        },
    })
end

RegisterNetEvent("multiplayerGarbage:OpenMainMenu", function()
    OpenDutyMenu()
end)

function AddDumpstersToTarget(dumpstersModels)
    exports.ox_target:addModel(dumpstersModels, {
        {
            name = "multiplayerGarbage:searchdumpster",
            event = "multiplayerGarbage:searchDumpster",
            icon = "fa-solid fa-trash-can-arrow-up",
            label = _L("Job.Gameplay.SearchDumpster"),
            distance = 2,
            canInteract = function()
                return OnDuty and not Functions.IsInAnim
            end,
        },
    })
end

function AddModelsToTarget(models)
    exports.ox_target:addModel(models, {
        {
            name = "multiplayerGarbage:collectbag",
            event = "multiplayerGarbage:collectBag",
            icon = "fa-solid fa-trash-can-arrow-up",
            label = _L("Job.Gameplay.Pick"),
            distance = 2,
            canInteract = function()
                return OnDuty
            end,
        },
    })
end

function AddJobVehicleToTargetSystem(vehicle)
    local options = {
        {
            name = "multiplayerGarbage:putin",
            event = "multiplayerGarbage:PutIn",
            icon = "fa-solid fa-trash-can",
            label = "Put the garbage in",
            distance = 2,
        },
    }

    if NetworkGetEntityIsNetworked(vehicle) then
        exports.ox_target:addEntity(NetworkGetNetworkIdFromEntity(vehicle), options)
    else
        exports.ox_target:addLocalEntity(vehicle, options)
    end
end

function DeleteEntityFromTarget(entity)
    if NetworkGetEntityIsNetworked(entity) then
        exports.ox_target:removeEntity(NetworkGetNetworkIdFromEntity(entity))
    else
        exports.ox_target:removeLocalEntity(entity)
    end
end
