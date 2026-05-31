local exchangeZones = {}

local function exchangeNitrous(action)
  local success, message, messageType = lib.callback.await("jg-mechanic:server:nitrous-exchange", false, action)

  if message then
    Framework.Client.Notify(message, messageType or (success and "success" or "error"))
  end
end

CreateThread(function()
  local exchange = Config.NitrousExchange

  if not exchange or not exchange.enabled or Config.Target ~= "ox_target" then return end

  lib.registerContext({
    id = "jg_mechanic_nitrous_exchange",
    title = "Nitrousleverandør",
    options = {
      {
        title = "Selg tom nitrousflaske",
        description = ("%s kr per flaske"):format(exchange.sellPrice or 0),
        icon = "money-bill",
        onSelect = function()
          exchangeNitrous("sell")
        end
      },
      {
        title = "Bytt til fylt nitrousflaske",
        description = ("%s kr og én tom flaske"):format(exchange.refillPrice or 0),
        icon = "flask",
        onSelect = function()
          exchangeNitrous("refill")
        end
      }
    }
  })

  for index, location in ipairs(exchange.locations or {}) do
    exchangeZones[#exchangeZones + 1] = exports.ox_target:addBoxZone({
      coords = location.coords,
      size = location.size,
      rotation = location.rotation or 0.0,
      options = {
        {
          name = ("jg_mechanic_nitrous_exchange_%s"):format(index),
          icon = "fa-solid fa-flask",
          label = "Nitrousleverandør",
          distance = location.distance or 2.0,
          onSelect = function()
            lib.showContext("jg_mechanic_nitrous_exchange")
          end,
        },
      }
    })
  end
end)

AddEventHandler("onResourceStop", function(resource)
  if resource ~= GetCurrentResourceName() then return end

  for _, exchangeZone in ipairs(exchangeZones) do
    exports.ox_target:removeZone(exchangeZone)
  end
end)
