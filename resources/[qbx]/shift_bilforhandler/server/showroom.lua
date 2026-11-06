-- Utstillingsbilene (dreieskivene i PDM, faste plasser på Route 68). Bilene settes
-- ut lokalt hos hver spiller; serveren husker bare modell og farge per plass.
Showroom = {}
local slots = {}  -- [dealer][slot] = { model, color }

local function defaults(dealer)
    local out = {}
    for i, s in ipairs(Config.Dealerships[dealer].showroom or {}) do out[i] = { model = s.model, color = s.color or 0 } end
    return out
end

AddEventHandler('shift_bilforhandler:dbReady', function()
    for dealer in pairs(Config.Dealerships) do slots[dealer] = defaults(dealer) end
    for _, row in ipairs(MySQL.query.await('SELECT dealer, slot, model, color FROM shift_bilforhandler_showroom') or {}) do
        if slots[row.dealer] and slots[row.dealer][row.slot] then
            slots[row.dealer][row.slot] = { model = row.model, color = row.color }
        end
    end
    TriggerClientEvent('shift_bilforhandler:showroom', -1, slots)
end)

function Showroom.view(dealer)
    local out = {}
    for i, s in ipairs(slots[dealer] or {}) do
        out[i] = { slot = i, model = s.model, name = Utils.VehicleName(s.model), color = s.color, image = VehicleImage(s.model), rotates = Config.Dealerships[dealer].showroom[i].rotate ~= nil }
    end
    return out
end

lib.callback.register('shift_bilforhandler:getShowroom', function()
    DB.await()
    return slots
end)

lib.callback.register('shift_bilforhandler:setShowroom', function(src, slot, model, color)
    local player, dealer = Access.atApp(src)
    if not player then return { ok = false, error = 'Du har ikke tilgang.' } end
    slot = tonumber(slot)
    if not slot or not slots[dealer][slot] then return { ok = false, error = 'Ugyldig plass.' } end
    if not Utils.Sells(dealer, model) then return { ok = false, error = 'Ugyldig bil.' } end
    local onStock = Stock.count(dealer, model) > 0
    if not onStock then
        for _, car in ipairs(Stock.list(dealer)) do if car.model == model then onStock = true break end end
    end
    if not onStock then return { ok = false, error = 'Bilen må være på lager for å stilles ut.' } end
    color = math.max(0, math.min(160, math.floor(tonumber(color) or 0)))
    slots[dealer][slot] = { model = model, color = color }
    MySQL.insert('INSERT INTO shift_bilforhandler_showroom (dealer, slot, model, color) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE model = VALUES(model), color = VALUES(color)', { dealer, slot, model, color })
    TriggerClientEvent('shift_bilforhandler:showroom', -1, slots)
    return { ok = true, showroom = Showroom.view(dealer) }
end)
