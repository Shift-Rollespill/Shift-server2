local QBCore = exports['qb-core']:GetCoreObject()

-- NOTE: legg til 'order_receipt' item i ox_inventory/data/items.lua:
-- ['order_receipt'] = { label = 'Kvittering', weight = 0, stack = false, close = true, description = 'En kvittering fra et lokalt foretak.' }

-- Opprett tabell ved oppstart
MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_orders (
        id           VARCHAR(30)  PRIMARY KEY,
        job          VARCHAR(50)  NOT NULL,
        customer_name VARCHAR(100),
        order_type   VARCHAR(50),
        table_num    VARCHAR(10),
        items        LONGTEXT,
        status       VARCHAR(20)  NOT NULL DEFAULT 'on_progress',
        payment_status VARCHAR(10) NOT NULL DEFAULT 'unpaid',
        total        INT          NOT NULL DEFAULT 0,
        employee_source INT,
        created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
    )
]])

local function generateOrderId()
    local t = os.date('*t')
    return ('ORD-%04d%02d%02d%02d%02d%02d'):format(t.year, t.month, t.day, t.hour, t.min, t.sec)
end

-- ox_inventory: bruk av kvitteringsitem åpner NUI for kunden
if GetResourceState('ox_inventory') == 'started' then
    exports.ox_inventory:registerHook('useItem', function(payload)
        if payload.item.name == 'order_receipt' then
            TriggerClientEvent('shift_payment:client:openReceipt', payload.source, payload.item.metadata)
            return false
        end
    end)
end

-- Ansatt sender faktura til kunde — oppretter ordre og gir kvitteringsitem
RegisterNetEvent('shift_betaling:server:sendInvoice', function(recipientId, job, orderData)
    local src    = source
    local target = tonumber(recipientId)
    if not target then return end

    local business = Config.Businesses[job]
    if not business then return end

    local total  = 0
    local items  = orderData.items or {}
    for _, it in ipairs(items) do
        local price  = tonumber(it.price) or 0
        local amount = tonumber(it.amount) or 1
        total = total + price * amount
    end
    if total <= 0 then return end

    local orderId = generateOrderId()
    local t       = os.date('*t')
    local dateStr = ('%02d/%02d/%04d'):format(t.day, t.month, t.year)
    local timeStr = ('%02d:%02d'):format(t.hour, t.min)

    MySQL.insert('INSERT INTO shift_payment_orders (id, job, customer_name, order_type, table_num, items, total, employee_source) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        orderId,
        job,
        orderData.orderName or 'Ukjent',
        orderData.orderType or '',
        orderData.tableNum  or '',
        json.encode(items),
        total,
        src,
    })

    local receiptMeta = {
        orderId        = orderId,
        business       = business.label,
        address        = business.address or 'Los Santos',
        phone          = business.phone   or '—',
        job            = job,
        items          = items,
        total          = total,
        orderType      = orderData.orderType or '',
        tableNum       = orderData.tableNum  or '',
        date           = dateStr,
        time           = timeStr,
        isPaid         = false,
        employeeSource = src,
    }

    exports.ox_inventory:AddItem(target, 'order_receipt', 1, receiptMeta)

    lib.notify(target, {
        description = ('Du har mottatt en faktura pa kr%s fra %s. Sjekk inventaret ditt for kvittering.'):format(total, business.label),
        type        = 'inform',
        duration    = 8000,
    })

    lib.notify(src, {
        description = ('Faktura pa kr%s sendt til spiller #%s.'):format(total, target),
        type        = 'success',
    })
end)

-- Kunden betaler fra kvittering-NUI
RegisterNetEvent('shift_betaling:server:payReceipt', function(orderId, method, employeeSource)
    local src = source
    if method ~= 'cash' and method ~= 'bank' then return end

    local rows = MySQL.query.await('SELECT * FROM shift_payment_orders WHERE id = ? AND payment_status = ?', { orderId, 'unpaid' })
    if not rows or #rows == 0 then
        lib.notify(src, { description = 'Ordre ikke funnet eller allerede betalt.', type = 'error' })
        return
    end
    local order = rows[1]
    local final = tonumber(order.total) or 0
    if final <= 0 then return end

    local customer = exports.qbx_core:GetPlayer(src)
    if not customer then return end

    if customer.Functions.GetMoney(method) < final then
        lib.notify(src, { description = 'Du har ikke nok penger.', type = 'error' })
        return
    end

    if not customer.Functions.RemoveMoney(method, final, 'business-payment') then
        lib.notify(src, { description = 'Kunne ikke trekke penger.', type = 'error' })
        return
    end

    local job = order.job
    local acc = exports['shift_banking']:GetSocietyAccount(job)
    if not acc then
        local created = exports['shift_banking']:CreateBusinessAccount(job, 0, job, '#00A8FF')
        if not created or not created.success then
            customer.Functions.AddMoney(method, final)
            lib.notify(src, { description = 'Betalingsfeil. Kontakt admin.', type = 'error' })
            return
        end
    end

    exports['shift_banking']:AddSocietyMoney(job, final)

    MySQL.update('UPDATE shift_payment_orders SET payment_status = ? WHERE id = ?', { 'paid', orderId })

    exports.ox_inventory:RemoveItem(src, 'order_receipt', 1)

    lib.notify(src, {
        description = ('Betalt kr%s til %s!'):format(final, Config.Businesses[job] and Config.Businesses[job].label or job),
        type        = 'success',
        duration    = 6000,
    })

    local empSrc = tonumber(employeeSource)
    if empSrc and empSrc > 0 then
        local emp = exports.qbx_core:GetPlayer(empSrc)
        if emp then
            lib.notify(empSrc, {
                description = ('Betaling mottatt: kr%s fra spiller #%s'):format(final, src),
                type        = 'success',
                duration    = 5000,
            })
        end
    end
end)

-- Ansatt merker ordre som klar
RegisterNetEvent('shift_betaling:server:updateOrderStatus', function(orderId, status)
    if status ~= 'ready' and status ~= 'on_progress' then return end
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { status, orderId })
end)

-- Avbryt ordre
RegisterNetEvent('shift_betaling:server:cancelOrder', function(orderId)
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { 'cancelled', orderId })
end)

-- Hent aktive ordrer for en bedrift
lib.callback.register('shift_payment:getOrders', function(source, job)
    if not job then return {} end
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return {} end
    local orders = MySQL.query.await(
        'SELECT * FROM shift_payment_orders WHERE job = ? AND status != ? ORDER BY created_at DESC LIMIT 50',
        { job, 'cancelled' }
    )
    return orders or {}
end)
