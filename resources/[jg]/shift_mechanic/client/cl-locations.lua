Locations = Locations or {}
Locations.Client = Locations.Client or {}

local blips, zones = {}, {}
local mechanicLabels = {}

local function getMechanicBlipName(mechanicId)
  local label = mechanicLabels[mechanicId]
  if label and label ~= "" then return label end

  local mechanicConfig = Config.MechanicLocations[mechanicId]
  if mechanicConfig and mechanicConfig.label and mechanicConfig.label ~= "" then
    return mechanicConfig.label
  end

  return mechanicId
end

local function setBlipName(blip, name)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentString(name)
  EndTextCommandSetBlipName(blip)
end

---@param mechanicId string
---@param coords vector3
---@param blipId integer
---@param blipColour integer
---@param blipScale number
local function createBlip(mechanicId, coords, blipId, blipColour, blipScale)
  local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
  SetBlipSprite(blip, blipId)
  SetBlipColour(blip, blipColour)
  SetBlipScale(blip, blipScale)
  SetBlipAsShortRange(blip, true)
  setBlipName(blip, getMechanicBlipName(mechanicId))

  blips[mechanicId] = blips[mechanicId] or {}
  blips[mechanicId][#blips[mechanicId] + 1] = blip

  return blip
end

-- 
-- Create all mechanic mod menu zones
-- 

function Locations.Client.CreateZonesAndBlips()
  local mechanicsData = lib.callback.await("jg-mechanic:server:get-mechanic-locations-data", false) or {}
  local employeeStatus = {}

  for _, mechanicData in pairs(mechanicsData) do
    employeeStatus[mechanicData.name] = mechanicData.isEmployee == true
    mechanicLabels[mechanicData.name] = mechanicData.label
  end

  -- Create shops & stashes
  ShopsStashes.Client.CreateShops(employeeStatus)
  ShopsStashes.Client.CreateStashes(employeeStatus)

  for _, zone in ipairs(zones) do zone:remove() end  -- Remove existing zones
  for _, mechanicBlips in pairs(blips) do
    for _, blip in ipairs(mechanicBlips) do RemoveBlip(blip) end
  end
  blips, zones = {}, {}

  -- 
  -- Mod/Tuning Menus
  --

  for _, mechanicData in pairs(mechanicsData) do
    local name, label = mechanicData.name, mechanicData.label -- from DB
    local mechanicConfig = Config.MechanicLocations[name] or {} -- from Config
    local locations, blip, mods = mechanicConfig.locations, mechanicConfig.blip, mechanicConfig.mods
    local isMechanicEmployee = employeeStatus[name] == true

    if locations and type(locations) == "table" and #locations > 0 and mods then
      for _, location in ipairs(locations) do
        if not location.employeeOnly or isMechanicEmployee then
          zones[#zones+1] = lib.zones.box({
            coords = location.coords,
            size = vector3(location.size, location.size, location.size),
            debug = Config.DebugZones,
            onEnter = function() Mods.Client.OnEnterZone(name, mechanicLabels[name] or label) end,
            onExit = Mods.Client.OnExitZone
          })
    
          if blip and location.showBlip then
            createBlip(name, location.coords, blip.id, blip.color, blip.scale)
          end
        end
      end
    end
  end

  -- 
  -- Car Lifts
  -- 

  local lifts, attempts, maxAttempts = false, 0, 3
  while not lifts and attempts < maxAttempts do
    lifts = lib.callback.await("jg-mechanic:server:get-created-lifts")
    attempts += 1
    Wait(2500)
  end

  if not lifts then return end

  for mechanicId, mechanicLifts in pairs(lifts) do
    if mechanicLifts and Config.MechanicLocations[mechanicId] then
      local mechanicType = Config.MechanicLocations[mechanicId].type
      local isMechanicEmployee = employeeStatus[mechanicId] == true

      if mechanicType == "self-service" or (mechanicType == "owned" and isMechanicEmployee) then
        for _, lift in ipairs(mechanicLifts) do
          zones[#zones+1] = lib.zones.box({
            coords = lift.coords,
            size = vector3(5.5, 5.5, 5.5),
            rotation = lift.coords.w,
            debug = Config.DebugZones,
            onEnter = function() CarLift.Client.OnEnterZone(lift) end,
            onExit = CarLift.Client.OnExitZone
          })
        end
      end
    end
  end


end

RegisterNetEvent("jg-mechanic:client:refresh-mechanic-zones-and-blips", function()
  Wait(1000)
  Locations.Client.CreateZonesAndBlips()
end)

RegisterNetEvent("jg-mechanic:client:update-mechanic-label", function(mechanicId, label)
  if not mechanicId or label == nil then return end

  mechanicLabels[mechanicId] = label
  for _, blip in ipairs(blips[mechanicId] or {}) do
    setBlipName(blip, getMechanicBlipName(mechanicId))
  end
end)

CreateThread(function()
  Wait(1000)
  Locations.Client.CreateZonesAndBlips()
end)
