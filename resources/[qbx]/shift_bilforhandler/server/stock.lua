-- Lager: nye biler (antall per modell) og brukte biler (én rad per bil, fra innbytte).
Stock = {}

local newStock = {}   -- [dealer][model] = antall
local used = {}       -- [dealer] = { [id] = { id, model, plate, props, engine, body } }

AddEventHandler('shift_bilforhandler:dbReady', function()
    for _, row in ipairs(MySQL.query.await('SELECT dealer, model, stock FROM shift_bilforhandler_stock') or {}) do
        newStock[row.dealer] = newStock[row.dealer] or {}
        newStock[row.dealer][row.model] = row.stock
    end
    for _, row in ipairs(MySQL.query.await('SELECT id, dealer, model, plate, props, engine, body FROM shift_bilforhandler_used') or {}) do
        used[row.dealer] = used[row.dealer] or {}
        used[row.dealer][row.id] = { id = row.id, model = row.model, plate = row.plate, props = row.props and json.decode(row.props) or nil, engine = row.engine, body = row.body }
    end
end)

function Stock.count(dealer, model)
    return (newStock[dealer] and newStock[dealer][model]) or 0
end

function Stock.add(dealer, model, delta)
    newStock[dealer] = newStock[dealer] or {}
    local value = math.max(0, Stock.count(dealer, model) + delta)
    newStock[dealer][model] = value
    MySQL.insert('INSERT INTO shift_bilforhandler_stock (dealer, model, stock) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE stock = VALUES(stock)', { dealer, model, value })
    return value
end

--- Tar én ny bil av lageret hvis den finnes.
function Stock.take(dealer, model)
    if Stock.count(dealer, model) <= 0 then return false end
    Stock.add(dealer, model, -1)
    return true
end

function Stock.used(dealer, id)
    return used[dealer] and used[dealer][id]
end

function Stock.addUsed(dealer, model, plate, props, engine, body)
    local id = MySQL.insert.await('INSERT INTO shift_bilforhandler_used (dealer, model, plate, props, engine, body) VALUES (?, ?, ?, ?, ?, ?)',
        { dealer, model, plate, props and json.encode(props) or nil, engine, body })
    used[dealer] = used[dealer] or {}
    used[dealer][id] = { id = id, model = model, plate = plate, props = props, engine = engine, body = body }
    return id
end

function Stock.takeUsed(dealer, id)
    local car = Stock.used(dealer, id)
    if not car then return nil end
    used[dealer][id] = nil
    MySQL.query('DELETE FROM shift_bilforhandler_used WHERE id = ?', { id })
    return car
end

function Stock.returnUsed(dealer, car)
    used[dealer] = used[dealer] or {}
    used[dealer][car.id] = car
    MySQL.insert('INSERT INTO shift_bilforhandler_used (id, dealer, model, plate, props, engine, body) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { car.id, dealer, car.model, car.plate, car.props and json.encode(car.props) or nil, car.engine, car.body })
end

--- Alt på lager, klart for appen: nye biler med antall > 0 og brukte biler.
function Stock.list(dealer)
    local out, value = {}, 0
    for model, count in pairs(newStock[dealer] or {}) do
        local v = Config.vehicles[model]
        if count > 0 and v then
            out[#out + 1] = { key = 'new:' .. model, model = model, name = Utils.VehicleName(model), brand = v.brand, category = v.category, price = v.price, count = count, used = false }
            value = value + v.price * count
        end
    end
    for id, car in pairs(used[dealer] or {}) do
        local v = Config.vehicles[car.model]
        if v then
            local price = Utils.UsedPrice(v.price)
            out[#out + 1] = { key = 'used:' .. id, id = id, model = car.model, name = Utils.VehicleName(car.model), brand = v.brand, category = v.category, price = price, count = 1, used = true, plate = car.plate, engine = car.engine, body = car.body }
            value = value + price
        end
    end
    table.sort(out, function(a, b)
        if a.used ~= b.used then return not a.used end
        return a.name < b.name
    end)
    return out, value
end

function Stock.total(dealer)
    local n = 0
    for _, c in pairs(newStock[dealer] or {}) do n = n + c end
    for _ in pairs(used[dealer] or {}) do n = n + 1 end
    return n
end

exports('GetStock', Stock.count)
exports('AddStock', Stock.add)
