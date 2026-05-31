local function isNearExchange(src)
  local exchange = Config.NitrousExchange
  if not exchange or not exchange.enabled then return false end

  local ped = GetPlayerPed(src)
  if ped == 0 then return false end

  local coords = GetEntityCoords(ped)

  for _, location in ipairs(exchange.locations or {}) do
    if #(coords - location.coords) <= 5.0 then
      return true
    end
  end

  return false
end

local function getPlayer(src)
  return Framework.Server.GetPlayer(src)
end

local function removeCash(src, amount)
  if amount <= 0 then return true end

  local player = getPlayer(src)
  if not player then return false end

  return player.Functions.RemoveMoney("cash", amount, "nitrous-bottle-exchange")
end

local function addCash(src, amount)
  if amount <= 0 then return true end

  local player = getPlayer(src)
  if not player then return false end

  return player.Functions.AddMoney("cash", amount, "empty-nitrous-bottle-sale")
end

lib.callback.register("jg-mechanic:server:nitrous-exchange", function(src, action)
  local exchange = Config.NitrousExchange

  if not isNearExchange(src) then
    return false, "Du er for langt unna nitrousstasjonen.", "error"
  end

  if not Framework.Server.HasItem(src, "empty_nitrous_bottle", 1) then
    return false, "Du har ingen tom nitrousflaske.", "error"
  end

  if action == "sell" then
    if not Framework.Server.RemoveItem(src, "empty_nitrous_bottle", 1) then
      return false, "Kunne ikke ta den tomme nitrousflasken.", "error"
    end

    if not addCash(src, exchange.sellPrice or 0) then
      Framework.Server.GiveItem(src, "empty_nitrous_bottle", 1)
      return false, "Kunne ikke betale for flasken.", "error"
    end

    return true, ("Du solgte en tom nitrousflaske for %s kr."):format(exchange.sellPrice or 0), "success"
  end

  if action == "refill" then
    if Config.Inventory == "ox_inventory" and not exports.ox_inventory:CanCarryItem(src, "nitrous_bottle", 1) then
      return false, "Du har ikke plass til en fylt nitrousflaske.", "error"
    end

    if not removeCash(src, exchange.refillPrice or 0) then
      return false, "Du har ikke nok kontanter til byttet.", "error"
    end

    if not Framework.Server.RemoveItem(src, "empty_nitrous_bottle", 1) then
      addCash(src, exchange.refillPrice or 0)
      return false, "Kunne ikke ta den tomme nitrousflasken.", "error"
    end

    if not Framework.Server.GiveItem(src, "nitrous_bottle", 1) then
      Framework.Server.GiveItem(src, "empty_nitrous_bottle", 1)
      addCash(src, exchange.refillPrice or 0)
      return false, "Kunne ikke gi deg en fylt nitrousflaske.", "error"
    end

    return true, ("Du byttet inn en tom flaske mot en fylt nitrousflaske for %s kr."):format(exchange.refillPrice or 0), "success"
  end

  return false, "Ugyldig nitrous-valg.", "error"
end)
