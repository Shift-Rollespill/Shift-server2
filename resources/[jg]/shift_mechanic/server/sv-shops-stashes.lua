--
-- Shops
--

RegisterNetEvent("jg-mechanic:server:buy-item", function(shopIndex, itemIndex, qty, mechanicId)
  local src = source

  local mechanicConfig = Config.MechanicLocations[mechanicId]
  if not mechanicConfig then return end

  local convertedMechanicId = mechanicConfig and mechanicConfig.job or nil
  if not convertedMechanicId then
    Framework.Server.Notify(src, Locale.shopNameError, "error")
    return
  end

  local item = mechanicConfig.shops?[shopIndex]?.items?[itemIndex]
  if not item then
    Framework.Server.Notify(src, Locale.failedGiveItem, "error")
    return
  end

  local itemName, itemLabel = item.name, item.label
  local totalCost = item.price * qty

  if Config.UseSocietyFund then
    local success = Management.Server.RemoveFromSocietyFund(src, mechanicId, totalCost)
    if not success then return end
  else
    local playerBalance = Framework.Server.GetPlayerBalance(src, Config.PlayerBalance or "bank")
    if playerBalance < totalCost then
      Framework.Server.Notify(src, Locale.notEnoughMoney, "error")
      return
    end

    Framework.Server.PlayerRemoveMoney(src, totalCost, Config.PlayerBalance or "bank")
  end

  local itemGiven = Framework.Server.GiveItem(src, itemName, qty)
  if not itemGiven then
    Framework.Server.Notify(src, Locale.failedGiveItem, "error")
    return
  end

  Framework.Server.Notify(src, Locale.purchaseSuccess:format(qty, itemLabel), "success")
  Logs.Server.Event(src, "Shop", "Shop: Item Purchased", "success", {
    { key = "Mechanic", value = mechanicId },
    { key = "Item", value = itemName },
    { key = "Quantity", value = qty },
    { key = "Total Cost", value = totalCost },
    { key = "Fund Source", value = Config.UseSocietyFund and "society" or (Config.PlayerBalance or "bank") }
  })
end)

--
-- Stashes
--

local function registerStash(mechanicId, mechanicConfig, stashIndex, stash)
  if not stash.coords then return end

  local stashId = mechanicId .. "_" .. stash.name:gsub(" ", "_"):lower() .. "_" .. stashIndex
  Framework.Server.RegisterInventoryStash(
    stashId,
    stash.name,
    stash.slots or 50,
    stash.weight or 50000,
    stash.coords,
    mechanicConfig.job
  )
end

CreateThread(function()
  for mechanicId, mechanicConfig in pairs(Config.MechanicLocations) do
    if not mechanicConfig.stashes then goto continue end

    for stashIndex, stash in ipairs(mechanicConfig.stashes) do
      registerStash(mechanicId, mechanicConfig, stashIndex, stash)
    end

    ::continue::
  end
end)
