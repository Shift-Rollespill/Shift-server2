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
    if not customer then return end

    -- Valider at ansatte finnes og har riktig jobb
    local employee = QBCore.Functions.GetPlayerByCitizenId(employeeId)
    if not employee or employee.PlayerData.job.name ~= job then
        return
    end

    local total = 0
    local itemList = {}

    for _, item in ipairs(orderData.items or {}) do
        local amount = tonumber(item.amount or 1)
        local price = tonumber(item.price)

        if not price or price <= 0 then return end

        local itemTotal = price * amount
        total += itemTotal

        table.insert(itemList, string.format('%s x%s = kr%s', item.item, amount, itemTotal))
    end

    if total <= 0 then return end

    local percentage = tonumber(orderData.percentage) or 0
    local adjustment = (percentage / 100) * total
    local adjustedTotal = math.floor(total - adjustment)

    local balance = customer.Functions.GetMoney(method)
    if balance < adjustedTotal then
        lib.notify(customerSrc, { description = 'Du har ikke nok penger.', type = 'error' })
        return
    end

    -- Trekk penger fra kunden
    customer.Functions.RemoveMoney(method, adjustedTotal, 'business-payment')

    -- Legg penger på society-konto
    local success = exports['tgg-banking']:AddSocietyMoney(job, adjustedTotal)
    if not success then
        lib.notify(customerSrc, { description = 'Feil ved overføring til bedrift.', type = 'error' })
        return
    end

    -- Logg transaksjon
    exports['tgg-banking']:AddTransaction(
        job,
        customer.PlayerData.citizenid,
        'custom',
        adjustedTotal,
        'Betaling til ' .. job,
        customer.PlayerData.citizenid
    )

    -- Lagre bestilling som fakturert
MySQL.update.await([[
    UPDATE business_orders
    SET is_invoiced = 1
    WHERE id = ?
]], { orderData.id })


    -- Kvittering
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
