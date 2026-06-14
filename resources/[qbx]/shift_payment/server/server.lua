local QBCore = exports['qb-core']:GetCoreObject()

-- NOTE: legg til 'order_receipt' item i ox_inventory/data/items.lua:
-- ['order_receipt'] = { label = 'Kvittering', weight = 0, stack = false, close = true, description = 'En kvittering fra et lokalt foretak.' }

-- Opprett tabeller
MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_orders (
        id            VARCHAR(30)  PRIMARY KEY,
        job           VARCHAR(50)  NOT NULL,
        customer_name VARCHAR(100),
        order_type    VARCHAR(50),
        table_num     VARCHAR(10),
        items         LONGTEXT,
        status        VARCHAR(20)  NOT NULL DEFAULT 'on_progress',
        payment_status VARCHAR(10) NOT NULL DEFAULT 'unpaid',
        total         INT          NOT NULL DEFAULT 0,
        employee_source INT,
        created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
    )
]])

MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_products (
        id       VARCHAR(10)  PRIMARY KEY,
        job      VARCHAR(50)  NOT NULL,
        item     VARCHAR(100) NOT NULL,
        label    VARCHAR(100),
        category VARCHAR(50)  DEFAULT 'Ukategorisert',
        price    INT          NOT NULL DEFAULT 0,
        status   VARCHAR(20)  NOT NULL DEFAULT 'available',
        INDEX (job)
    )
]])

MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_settings (
        job          VARCHAR(50)  PRIMARY KEY,
        shop_name    VARCHAR(100),
        shop_phone   VARCHAR(50),
        shop_address VARCHAR(200),
        shop_logo    VARCHAR(500)
    )
]])

-- Seed produkter fra config (kun hvis tabellen er tom for den bedriften)
CreateThread(function()
    Wait(2000)
    for job, biz in pairs(Config.Businesses) do
        local existing = MySQL.query.await('SELECT COUNT(*) as cnt FROM shift_payment_products WHERE job = ?', { job })
        if existing and existing[1] and existing[1].cnt == 0 then
            for _, m in ipairs(biz.menus or {}) do
                local prodId = ('PD-%04d'):format(math.random(1000, 9999))
                MySQL.insert('INSERT IGNORE INTO shift_payment_products (id, job, item, label, category, price, status) VALUES (?, ?, ?, ?, ?, ?, ?)', {
                    prodId, job, m.item, m.item, m.category or 'Ukategorisert', m.price, 'available',
                })
            end
        end
    end
end)

-- ox_inventory: item-bruk apner kvittering-NUI for kunden
if GetResourceState('ox_inventory') == 'started' then
    exports.ox_inventory:registerHook('useItem', function(payload)
        if payload.item.name == 'order_receipt' then
            TriggerClientEvent('shift_payment:client:openReceipt', payload.source, payload.item.metadata)
            return false
        end
    end)
end

-- ==================== HELPERS ====================

local function generateOrderId()
    local t = os.date('*t')
    return ('ORD-%04d%02d%02d%02d%02d%02d'):format(t.year, t.month, t.day, t.hour, t.min, t.sec)
end

-- ==================== CALLBACKS ====================

-- Hent produkter + innstillinger for en bedrift (brukes ved POS-apning)
lib.callback.register('shift_payment:getBusinessData', function(source, job)
    if not job then return nil end
    local biz = Config.Businesses[job]
    if not biz then return nil end

    local products = MySQL.query.await(
        'SELECT * FROM shift_payment_products WHERE job = ? ORDER BY category, label',
        { job }
    )
    local settings = MySQL.query.await(
        'SELECT * FROM shift_payment_settings WHERE job = ?',
        { job }
    )
    local s = settings and settings[1] or {}

    return {
        action   = 'open',
        job      = job,
        label    = s.shop_name or biz.label,
        items    = products or {},
        settings = s,
    }
end)

-- Hent kun produkter (brukes fra produktfanen)
lib.callback.register('shift_payment:getProducts', function(source, job)
    if not job then return {} end
    return MySQL.query.await('SELECT * FROM shift_payment_products WHERE job = ? ORDER BY category, label', { job }) or {}
end)

-- Hent aktive ordrer for en bedrift
lib.callback.register('shift_payment:getOrders', function(source, job)
    if not job then return {} end
    return MySQL.query.await(
        'SELECT * FROM shift_payment_orders WHERE job = ? AND status != ? ORDER BY created_at DESC LIMIT 50',
        { job, 'cancelled' }
    ) or {}
end)

-- ==================== PRODUCT MANAGEMENT ====================

RegisterNetEvent('shift_betaling:server:addProduct', function(data)
    local src = source
    local job  = data.job
    local biz  = Config.Businesses[job]
    if not biz then return end

    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    local prodId = ('PD-%04d'):format(math.random(1000, 9999))
    MySQL.insert('INSERT INTO shift_payment_products (id, job, item, label, category, price, status) VALUES (?, ?, ?, ?, ?, ?, ?)', {
        prodId, job,
        data.item    or '',
        data.label   or data.item or '',
        data.category or 'Ukategorisert',
        tonumber(data.price) or 0,
        data.status  or 'available',
    })
end)

RegisterNetEvent('shift_betaling:server:updateProduct', function(data)
    local src = source
    local prod = MySQL.query.await('SELECT job FROM shift_payment_products WHERE id = ?', { data.id })
    if not prod or not prod[1] then return end
    local job = prod[1].job

    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    MySQL.update('UPDATE shift_payment_products SET label=?, category=?, price=?, status=? WHERE id=?', {
        data.label    or '',
        data.category or 'Ukategorisert',
        tonumber(data.price) or 0,
        data.status   or 'available',
        data.id,
    })
end)

RegisterNetEvent('shift_betaling:server:deleteProduct', function(data)
    local src = source
    local prod = MySQL.query.await('SELECT job FROM shift_payment_products WHERE id = ?', { data.id })
    if not prod or not prod[1] then return end
    local job = prod[1].job

    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    MySQL.query('DELETE FROM shift_payment_products WHERE id = ?', { data.id })
end)

-- ==================== SETTINGS ====================

RegisterNetEvent('shift_betaling:server:saveSettings', function(data)
    local src = source
    local job = data.job
    if not job or not Config.Businesses[job] then return end

    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    MySQL.query([[
        INSERT INTO shift_payment_settings (job, shop_name, shop_phone, shop_address, shop_logo)
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE shop_name=VALUES(shop_name), shop_phone=VALUES(shop_phone),
                                shop_address=VALUES(shop_address), shop_logo=VALUES(shop_logo)
    ]], { job, data.shop_name or '', data.shop_phone or '', data.shop_address or '', data.shop_logo or '' })

    lib.notify(src, { description = 'Innstillinger lagret.', type = 'success' })
end)

-- ==================== ORDERS ====================

RegisterNetEvent('shift_betaling:server:sendInvoice', function(recipientId, job, orderData)
    local src    = source
    local target = tonumber(recipientId)
    if not target then return end

    local business = Config.Businesses[job]
    if not business then return end

    -- Hent oppdatert bedriftsnavn fra innstillinger hvis tilgjengelig
    local settingsRows = MySQL.query.await('SELECT * FROM shift_payment_settings WHERE job = ?', { job })
    local s = settingsRows and settingsRows[1] or {}

    local total = 0
    local items = orderData.items or {}
    for _, it in ipairs(items) do
        total = total + (tonumber(it.price) or 0) * (tonumber(it.amount) or 1)
    end
    if total <= 0 then return end

    local orderId = generateOrderId()
    local t       = os.date('*t')
    local dateStr = ('%02d/%02d/%04d'):format(t.day, t.month, t.year)
    local timeStr = ('%02d:%02d'):format(t.hour, t.min)

    MySQL.insert('INSERT INTO shift_payment_orders (id, job, customer_name, order_type, table_num, items, total, employee_source) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        orderId, job,
        orderData.orderName or 'Ukjent',
        orderData.orderType or '',
        orderData.tableNum  or '',
        json.encode(items),
        total, src,
    })

    local receiptMeta = {
        orderId        = orderId,
        business       = s.shop_name    or business.label,
        address        = s.shop_address or business.address or 'Los Santos',
        phone          = s.shop_phone   or business.phone   or '—',
        logo           = s.shop_logo    or '',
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
        description = ('Du har mottatt en faktura pa kr%s fra %s. Sjekk inventaret ditt.'):format(total, receiptMeta.business),
        type = 'inform', duration = 8000,
    })
    lib.notify(src, {
        description = ('Faktura pa kr%s sendt til spiller #%s.'):format(total, target),
        type = 'success',
    })
end)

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

    local bizName = Config.Businesses[job] and Config.Businesses[job].label or job
    lib.notify(src, {
        description = ('Betalt kr%s til %s!'):format(final, bizName),
        type = 'success', duration = 6000,
    })

    local empSrc = tonumber(employeeSource)
    if empSrc and empSrc > 0 then
        local emp = exports.qbx_core:GetPlayer(empSrc)
        if emp then
            lib.notify(empSrc, {
                description = ('Betaling mottatt: kr%s fra spiller #%s'):format(final, src),
                type = 'success', duration = 5000,
            })
        end
    end
end)

RegisterNetEvent('shift_betaling:server:updateOrderStatus', function(orderId, status)
    if status ~= 'ready' and status ~= 'on_progress' then return end
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { status, orderId })
end)

RegisterNetEvent('shift_betaling:server:cancelOrder', function(orderId)
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { 'cancelled', orderId })
end)
