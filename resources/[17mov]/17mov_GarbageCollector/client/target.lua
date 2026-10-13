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

-- ===========================================================================
-- Shift: kaste søppel i bilen med [G]
-- Valget vises i samme prompt og på samme punkt som "[E] Bagasjerom"
-- (ox_inventory), som "[G] Kast søppel i bilen" over den. Det krever
-- `stackWithExclusive` / `promptKey` i ox_target (client/main.lua og
-- web/v2/main.js). Selve innkastet håndteres som før av
-- "multiplayerGarbage:PutIn" i den låste delen av scriptet.
-- ===========================================================================
local CarriedBag = nil
local BagHooksUsed = false

-- Kalles av scriptet når en pose plukkes opp / slippes (se client/functions.lua)
local _OnBagPickup = OnBagPickup
function OnBagPickup(entity)
    BagHooksUsed = true
    CarriedBag = entity
    if _OnBagPickup then _OnBagPickup(entity) end
end

local _OnBagDetach = OnBagDetach
function OnBagDetach(entity)
    BagHooksUsed = true
    CarriedBag = nil
    if _OnBagDetach then _OnBagDetach(entity) end
end

local function IsCarryingBag()
    if not BagHooksUsed then return true end -- fallback hvis scriptet ikke bruker hookene
    if CarriedBag and DoesEntityExist(CarriedBag) and IsEntityAttached(CarriedBag) then
        return true
    end
    CarriedBag = nil
    return false
end

-- Nøyaktig samme punkt som ox_inventory bruker for "Bagasjerom"
-- (getTrunkTargetCoords i ox_inventory/modules/inventory/client.lua).
local function GetTrunkPromptCoords(vehicle)
    local min, max = GetModelDimensions(GetEntityModel(vehicle))

    local plateLight = GetEntityBoneIndexByName(vehicle, 'platelight')
    if plateLight ~= -1 then
        local plateCoords = GetEntityBonePosition_2(vehicle, plateLight)
        local plateLocal = GetOffsetFromEntityGivenWorldCoords(vehicle, plateCoords.x, plateCoords.y, plateCoords.z)
        if plateLocal.y <= min.y + 1.0 then return plateCoords end
    end

    return GetOffsetFromEntityInWorldCoords(vehicle, 0.0, min.y - 0.05, min.z + (max.z - min.z) * 0.42)
end

function AddJobVehicleToTargetSystem(vehicle)
    local options = {
        {
            name = "multiplayerGarbage:putin",
            event = "multiplayerGarbage:PutIn",
            icon = "fa-solid fa-trash-can",
            label = "Kast søppel i bilen",
            distance = 4.0,
            promptKey = "G",
            stackWithExclusive = true,  -- vises sammen med "Bagasjerom" i stedet for å bli skjult
            targetPriority = 20,        -- over "Bagasjerom" (10), så prompten står på samme punkt
            anchorCoords = GetTrunkPromptCoords,
            canInteract = function(entity)
                if not OnDuty or not IsCarryingBag() then return false end
                local rear = GetTrunkPromptCoords(entity)
                return #(GetEntityCoords(PlayerPedId()).xy - rear.xy) < 3.0
            end,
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

-- Shift: blå omriss (accent #00b4c8) rundt søppelbøtter/poser i stedet for grønt.
-- Den låste delen av scriptet setter selv en grønn farge, så nativen
-- overstyres for denne ressursen: uansett hvilken farge scriptet ber om,
-- blir omrisset blått. (target.lua lastes før client.lua, se fxmanifest.)
local _SetEntityDrawOutlineColor = SetEntityDrawOutlineColor
SetEntityDrawOutlineColor = function(r, g, b, a)
    return _SetEntityDrawOutlineColor(0, 180, 200, a or 255)
end
