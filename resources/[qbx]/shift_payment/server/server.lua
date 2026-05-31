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
    local src = source
    local customer = exports.qbx_core:GetPlayer(src)
    if not customer then return end

    -- Valider betalingsmetode
    if method ~= 'cash' and method ~= 'bank' then
        lib.notify(src, { description = 'Ugyldig betalingsmetode.', type = 'error' })
        return
    end

    -- Valider ansatt (QBX)
    local employee =
        exports.qbx_core:GetPlayer(tonumber(employeeId)) or
        exports.qbx_core:GetPlayerByCitizenId(employeeId)

    if not employee or employee.PlayerData.job.name ~= job then
        lib.notify(src, { description = 'Ugyldig ansatt.', type = 'error' })
        return
    end

    -- Kalkuler total
    local total = 0
    local receipt = {}

    for _, item in ipairs(orderData.items or {}) do
        local amount = tonumber(item.amount) or 1
        local price = tonumber(item.price)
        if not price or price <= 0 then return end

        local sum = price * amount
        total += sum
        receipt[#receipt + 1] = string.format('%s x%s = kr%s', item.item, amount, sum)
    end

    if total <= 0 then return end

    local percentage = tonumber(orderData.percentage) or 0
    local discount = math.floor((percentage / 100) * total)
    local finalPrice = total - discount

    -- Sjekk saldo
    if customer.Functions.GetMoney(method) < finalPrice then
        lib.notify(src, { description = 'Du har ikke nok penger.', type = 'error' })
        return
    end

    -- Trekk penger
    if not customer.Functions.RemoveMoney(method, finalPrice, 'business-payment') then
        lib.notify(src, { description = 'Kunne ikke trekke penger.', type = 'error' })
        return
    end

    -- Sørg for at society-konto finnes
    if type(job) ~= 'string' or job == '' then
        lib.notify(src, { description = 'Mangler gyldig bedrift for betalingen.', type = 'error' })
        return
    end

    local acc = exports['shift_banking']:GetSocietyAccount(job)
    if not acc then
        local created = exports['shift_banking']:CreateBusinessAccount(job, 0, job, "#00A8FF")
        if not created or not created.success then
            lib.notify(src, { description = 'Kunne ikke opprette bedriftskonto.', type = 'error' })
            return
        end
    end

    -- Legg penger til bedrift
    exports['shift_banking']:AddSocietyMoney(job, finalPrice)


    -- Merk ordre som betalt
    MySQL.update.await([[
        UPDATE business_orders
        SET is_invoiced = 1
        WHERE id = ?
    ]], { orderData.id })

    -- Kvittering
    lib.notify(src, {
        description = ('Du betalte kr%s\n\n%s'):format(finalPrice, table.concat(receipt, '\n')),
        type = 'success'
    })
end)


-- Kunden velger betalingsmåte
RegisterNetEvent('shift_betaling:server:askCustomerPayment', function(customerId, job, orderData)
    local src = source
    TriggerClientEvent('shift_betaling:client:choosePaymentMethod', customerId, src, job, orderData)
end)
