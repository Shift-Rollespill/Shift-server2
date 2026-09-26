-- Feltreparasjon med repair_kit -- egen, enkel flyt ved siden av jg-mechanic sin escrow-beskyttede
-- reparasjonsmeny (client/cl-fixing.lua, som vi ikke kan redigere). Denne fikser KUN motorhelse,
-- ikke karosseri/dekk -- se server/sv-quick-repair.lua og data/items.lua i ox_inventory.
--
-- Flyt: bruk repair_kit -> verktøyskassen kommer rett i hånden -> ox_target viser "E REPARER"
-- KUN når du sikter på panseret -> "pickup"-animasjon mens du setter den ned foran bilen ->
-- panseret åpnes -> /e mechanic2 + progressbar -> panseret lukkes, verktøyskassen
-- forsvinner (den leveres ikke tilbake), notify. Bruk repair_kit igjen mens du holder kassen
-- for å legge den bort.
--
-- Targetet og prompten forankres til bilens engine-bone, midt under panseret.

local FIELD_REPAIR_ENGINE_HEALTH = 400.0 -- Nok til å kjøre trygt -- ikke en full reparasjon.
local FIELD_REPAIR_DURATION = 8000 -- ms
local BONNET_OPEN_DELAY = 1200 -- Let the bonnet finish opening before the emote starts.

local toolboxModel = `prop_tool_box_04`
local pickupAnim = { dict = "random@domestic", clip = "pickup_low" } -- samme som /e pickup

local holdingToolbox = false
local heldProp = nil
local groundProp = nil
local repairing = false

---Plays `anim` on `ped` and blocks the calling thread for its actual duration.
local function playAnimAndWait(ped, anim)
  lib.requestAnimDict(anim.dict)

  local durationMs = math.floor((GetAnimDuration(anim.dict, anim.clip) or 0) * 1000)
  if durationMs <= 0 then durationMs = 2000 end

  TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, durationMs, 0, 0.0, false, false, false)
  Wait(durationMs)

  RemoveAnimDict(anim.dict)
end

local function attachToolbox(ped)
  lib.requestModel(toolboxModel)
  heldProp = CreateObject(toolboxModel, GetEntityCoords(ped), true, true, false)

  -- Bone/offset verified against scully_emotemenu's own prop_tool_box_04 placement data.
  local bone = GetPedBoneIndex(ped, 28422) -- SKEL_R_Hand
  AttachEntityToEntity(heldProp, ped, bone, 0.396, 0.041, -0.003, -90.0, 0.0, 90.0, true, true, false, true, 2, true)
  SetModelAsNoLongerNeeded(toolboxModel)
end

local function removeHeldToolbox()
  if heldProp and DoesEntityExist(heldProp) then
    DeleteEntity(heldProp)
  end
  heldProp = nil
  holdingToolbox = false
end

local function removeGroundToolbox()
  if groundProp and DoesEntityExist(groundProp) then
    DeleteEntity(groundProp)
  end
  groundProp = nil
end

local function doFieldRepair(vehicle)
  if repairing or not holdingToolbox or not DoesEntityExist(vehicle) then return end

  repairing = true
  local ped = PlayerPedId()
  holdingToolbox = false -- bruk-igjen-for-å-legge-bort gjelder ikke lenger nå som den er i bruk

  playAnimAndWait(ped, pickupAnim)

  -- Sett ned verktøyskassen foran bilen
  if heldProp and DoesEntityExist(heldProp) then
    DetachEntity(heldProp, true, false)
    local dropCoords = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, 2.2, 0.0)
    local found, groundZ = GetGroundZFor_3dCoord(dropCoords.x, dropCoords.y, dropCoords.z + 3.0, false)
    SetEntityCoords(heldProp, dropCoords.x, dropCoords.y, found and groundZ or dropCoords.z, false, false, false, false)
    PlaceObjectOnGroundProperly(heldProp)
    groundProp = heldProp
    heldProp = nil
  end

  SetVehicleDoorOpen(vehicle, 4, false, false) -- Panser
  Wait(BONNET_OPEN_DELAY)
  ExecuteCommand("e mechanic2")

  Framework.Client.ProgressBar("Reparerer motor...", FIELD_REPAIR_DURATION, false, false, function()
    ExecuteCommand("e c")
    if GetVehicleEngineHealth(vehicle) < FIELD_REPAIR_ENGINE_HEALTH then
      SetVehicleEngineHealth(vehicle, FIELD_REPAIR_ENGINE_HEALTH)
    end
    SetVehicleUndriveable(vehicle, false)
    SetVehicleDoorShut(vehicle, 4, false)

    TriggerServerEvent("shift_mechanic:server:finishQuickEngineRepair")

    removeGroundToolbox()
    repairing = false
    Framework.Client.Notify("Motoren er lappet. Dra til en mekaniker for full reparasjon.", "success")
  end, function()
    ExecuteCommand("e c")
    SetVehicleDoorShut(vehicle, 4, false)
    removeGroundToolbox()
    repairing = false
  end)
end

CreateThread(function()
  exports.ox_target:addGlobalVehicle({
    {
      name = "shift_mechanic:quickEngineRepair",
      label = "Reparer",
      bones = { "engine" },
      anchorBone = "engine",
      distance = 2.0,
      exclusive = true,
      targetPriority = 30,
      canInteract = function(vehicle)
        return holdingToolbox and not repairing and DoesEntityExist(vehicle)
      end,
      onSelect = function(data)
        doFieldRepair(data.entity)
      end,
    }
  })
end)

-- repair_kit er en bryter: bruk den for å ta frem kassen, bruk den igjen mens du holder den
-- for å legge den bort (ingen tastebinding, ingen animasjon -- den skal bare komme i hånden).
RegisterNetEvent("shift_mechanic:client:quickEngineRepair", function()
  if holdingToolbox then
    removeHeldToolbox()
    return
  end

  attachToolbox(PlayerPedId())
  holdingToolbox = true
end)

AddEventHandler("onResourceStop", function(resource)
  if resource ~= GetCurrentResourceName() then return end
  removeHeldToolbox()
  removeGroundToolbox()
  if repairing then ExecuteCommand("e c") end
end)
