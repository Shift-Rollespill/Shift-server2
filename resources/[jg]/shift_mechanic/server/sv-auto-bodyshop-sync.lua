local function getMechanicIds()
  local ids = {}

  for mechanicId in pairs(Config.MechanicLocations or {}) do
    ids[#ids + 1] = mechanicId
  end

  return ids
end

local function syncConfiguredMechanics()
  local ids = getMechanicIds()
  if #ids == 0 then return end

  if #ids == 1 then
    MySQL.update.await("DELETE FROM mechanic_data WHERE name <> ?", { ids[1] })
  else
    local placeholders = ("?,"):rep(#ids):sub(1, -2)
    MySQL.update.await(("DELETE FROM mechanic_data WHERE name NOT IN (%s)"):format(placeholders), ids)
  end

  for _, mechanicId in ipairs(ids) do
    local mechanic = Config.MechanicLocations[mechanicId]
    local label = mechanic.label or mechanicId:gsub("_", " "):gsub("(%a)([%w']*)", function(first, rest)
      return first:upper() .. rest:lower()
    end)

    MySQL.insert.await([[
      INSERT INTO mechanic_data (name, label)
      VALUES (?, ?)
      ON DUPLICATE KEY UPDATE label = VALUES(label)
    ]], { mechanicId, label })
  end
end

CreateThread(function()
  while GetResourceState("oxmysql") ~= "started" do
    Wait(250)
  end

  syncConfiguredMechanics()
end)
