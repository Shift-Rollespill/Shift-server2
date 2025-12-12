---@type QBX.Core
local QBCore = exports['qb-core']:GetCoreObject()

-- Opprett bestillingstabellen
CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS business_orders (
            id INT AUTO_INCREMENT PRIMARY KEY,
            job VARCHAR(50) NOT NULL,
            description TEXT,
            items LONGTEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            employee_id VARCHAR(50),
            is_invoiced TINYINT(1) DEFAULT 0
        );
    ]])
end)

---@param job string
---@param itemName string
---@return table? menuItem
local function getMenuItem(job, itemName)
    local menus = Config.Businesses[job] and Config.Businesses[job].menus or {}
    for _, m in ipairs(menus) do
        if m.item == itemName then return m end
    end
    return nil
end

-- Hent karakterinfo
lib.callback.register('shift_betaling:server:getCharacterInfo', function(source, playerId)
    local Player = QBCore.Functions.GetPlayer(playerId)
    if not Player then return nil end

    return {
        name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
        citizenid = Player.PlayerData.citizenid
    }
end)

-- Hent alle uferdige bestillinger for meny
lib.callback.register('shift_betaling:server:getPendingOrders', function(source, job)
    local result = MySQL.query.await([[
        SELECT * FROM business_orders
        WHERE job = ? AND is_invoiced = 0
    ]], { job })

    return result or {}
end)

-- Lagre ny bestilling i databasen
RegisterNetEvent('shift_betaling:server:saveOrder', function(job, orderData)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local itemsJson = json.encode(orderData.items or {})
    local insertedId = MySQL.insert.await([[
        INSERT INTO business_orders (job, description, items, employee_id)
        VALUES (?, ?, ?, ?)
    ]], {
        job,
        orderData.description or "",
        itemsJson,
        Player.PlayerData.citizenid
    })

    TriggerClientEvent('shift_betaling:client:orderSaved', src, insertedId)
end)

-- ✅ Fakturer kunden og gi provisjon til ansatt + kvittering
RegisterNetEvent('shift_betaling:server:chargeCustomer', function(employeeId, job, orderData, method)
    local customerSrc = source
    local customer = QBCore.Functions.GetPlayer(customerSrc)
    local employee = QBCore.Functions.GetPlayer(tonumber(employeeId))
    if not customer or not employee then return end

    local total = 0
    local itemList = {}

    -- Beregn total med antall per vare
    for _, item in ipairs(orderData.items or {}) do
        local menuItem = getMenuItem(job, item.item)
        if not menuItem then return end

        local amount = tonumber(item.amount or 1)
        local itemTotal = menuItem.price * amount
        total += itemTotal

        table.insert(itemList, string.format('%s x%s = kr%s', menuItem.item, amount, itemTotal))
    end

    if total <= 0 then return end

    -- Prosentjustering (rabatt eller avgift)
    local percentage = orderData.percentage or 0
    local adjustment = (percentage / 100) * total
    local adjustedTotal = total - adjustment

    local balance = customer.Functions.GetMoney(method)
    if balance < adjustedTotal then
        lib.notify(customerSrc, { description = 'Du har ikke nok penger.', type = 'error' })
        lib.notify(employee.PlayerData.source, { description = 'Kunden har ikke nok penger.', type = 'error' })
        return
    end

    -- Trekker og gir provisjon
    customer.Functions.RemoveMoney(method, adjustedTotal, 'business-charge')
    employee.Functions.AddMoney('cash', math.floor(adjustedTotal * 0.4), 'business-commission')

    lib.notify(employee.PlayerData.source, {
        description = ('Du fikk kr%s i provisjon.'):format(math.floor(adjustedTotal * 0.4)),
        type = 'success'
    })

    -- Lagre bestilling
    local itemsJson = json.encode(orderData.items or {})
    MySQL.insert.await([[
        INSERT INTO business_orders (job, description, items, employee_id, is_invoiced)
        VALUES (?, ?, ?, ?, 1)
    ]], {
        job,
        orderData.description or "",
        itemsJson,
        employee.PlayerData.citizenid
    })

    -- Oppsummering til kunde
    lib.notify(customerSrc, {
        description = ('Du betalte kr%s for:\n%s'):format(adjustedTotal, table.concat(itemList, '\n')),
        type = 'success'
    })
end)

-- Kunden velger betalingsmåte
RegisterNetEvent('shift_betaling:server:askCustomerPayment', function(customerId, job, orderData)
    local src = source
    TriggerClientEvent('shift_betaling:client:choosePaymentMethod', customerId, src, job, orderData)
end)
