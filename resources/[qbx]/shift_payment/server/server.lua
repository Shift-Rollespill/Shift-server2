-- NOTE: legg til 'order_receipt' item i ox_inventory/data/items.lua:
-- ['order_receipt'] = { label = 'Kvittering', weight = 0, stack = false, close = true, description = 'En kvittering fra et lokalt foretak.' }

-- Opprett tabeller
MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_orders (
        id             VARCHAR(30)  PRIMARY KEY,
        job            VARCHAR(50)  NOT NULL,
        customer_name  VARCHAR(100),
        order_type     VARCHAR(50),
        table_num      VARCHAR(10),
        items          LONGTEXT,
        status         VARCHAR(20)  NOT NULL DEFAULT 'on_progress',
        payment_status VARCHAR(10)  NOT NULL DEFAULT 'unpaid',
        subtotal       INT          NOT NULL DEFAULT 0,
        tax            INT          NOT NULL DEFAULT 0,
        total          INT          NOT NULL DEFAULT 0,
        employee_source INT,
        created_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
    )
]])

-- Migrasjon: legg til kolonner sekvensielt hvis de mangler
CreateThread(function()
    MySQL.query.await([[ALTER TABLE shift_payment_orders ADD COLUMN IF NOT EXISTS subtotal INT NOT NULL DEFAULT 0]])
    MySQL.query.await([[ALTER TABLE shift_payment_orders ADD COLUMN IF NOT EXISTS tax INT NOT NULL DEFAULT 0]])
    MySQL.query.await([[UPDATE shift_payment_orders SET subtotal = total WHERE subtotal = 0 AND total > 0]])
    MySQL.query.await([[ALTER TABLE shift_payment_orders ADD COLUMN IF NOT EXISTS coupon_code VARCHAR(50) DEFAULT NULL]])
    MySQL.query.await([[ALTER TABLE shift_payment_products ADD COLUMN IF NOT EXISTS ingredients TEXT DEFAULT NULL]])
end)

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

MySQL.query([[
    CREATE TABLE IF NOT EXISTS shift_payment_coupons (
        id         INT AUTO_INCREMENT PRIMARY KEY,
        job        VARCHAR(50)  NOT NULL,
        code       VARCHAR(50)  NOT NULL,
        type       VARCHAR(10)  NOT NULL DEFAULT 'percent',
        value      INT          NOT NULL DEFAULT 0,
        max_uses   INT          DEFAULT NULL,
        used_count INT          NOT NULL DEFAULT 0,
        expires    VARCHAR(20)  DEFAULT NULL,
        status     VARCHAR(10)  NOT NULL DEFAULT 'active',
        UNIQUE KEY job_code (job, code)
    )
]])

-- Bedrifter som har byttet nøkkel i Config.Businesses (gammel -> ny jobb). Flyttingen er
-- idempotent: når det gamle navnet ikke finnes i noen tabell lenger, gjør den ingenting.
local RENAMED_BUSINESSES = {
    amirkebab = 'kebab', -- terminalen var satt opp for en jobb som ikke finnes i jobs.lua
}

local function businessAccount(job)
    return MySQL.single.await([[
        SELECT iban, balance FROM tgg_banking_accounts
        WHERE type = 'business' AND closed = 0 AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt ASC LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })
end

local function migrateRenamedBusinesses()
    for old, new in pairs(RENAMED_BUSINESSES) do
        local queries = {
            { query = 'UPDATE shift_payment_products SET job = ? WHERE job = ?', values = { new, old } },
            { query = 'UPDATE shift_payment_orders SET job = ? WHERE job = ?', values = { new, old } },
            -- settings har job som nøkkel og coupons (job, code) unik: behold den nye ved kollisjon.
            { query = 'UPDATE IGNORE shift_payment_settings SET job = ? WHERE job = ?', values = { new, old } },
            { query = 'DELETE FROM shift_payment_settings WHERE job = ?', values = { old } },
            { query = 'UPDATE IGNORE shift_payment_coupons SET job = ? WHERE job = ?', values = { new, old } },
            { query = 'DELETE FROM shift_payment_coupons WHERE job = ?', values = { old } },
        }

        -- Pengene på den gamle bedriftskontoen flyttes til den nye jobbens konto.
        local from, to = businessAccount(old), businessAccount(new)
        if from and to and from.iban ~= to.iban then
            local amount = math.floor(tonumber(from.balance) or 0)
            queries[#queries + 1] = { query = 'UPDATE tgg_banking_accounts SET balance = balance + ? WHERE iban = ?', values = { amount, to.iban } }
            queries[#queries + 1] = { query = 'UPDATE tgg_banking_accounts SET balance = 0, closed = 1 WHERE iban = ?', values = { from.iban } }
            if amount > 0 then
                queries[#queries + 1] = { query = [[INSERT INTO tgg_banking_transactions (toIban, fromIban, cardId, playerId, transactionType, amount, description)
                    VALUES (?, ?, NULL, 'shift_payment', 'custom', ?, ?)]], values = { to.iban, from.iban, amount, ('Flyttet fra gammel konto (%s)'):format(old) } }
            end
        elseif from and not to then
            queries[#queries + 1] = { query = 'UPDATE tgg_banking_accounts SET ownerId = ? WHERE iban = ?', values = { new, from.iban } }
        end

        if not MySQL.transaction.await(queries) then
            print(('^1[shift_payment] Kunne ikke flytte %s til %s^0'):format(old, new))
        end
    end
end

-- Seed produkter fra config (kun hvis tabellen er tom for den bedriften)
CreateThread(function()
    Wait(2000)
    -- Må skje før seedingen, ellers får den nye jobben en ny meny i tillegg til den gamle.
    migrateRenamedBusinesses()
    for job, biz in pairs(Config.Businesses) do
        local existing = MySQL.query.await('SELECT COUNT(*) as cnt FROM shift_payment_products WHERE job = ?', { job })
        if existing and existing[1] and existing[1].cnt == 0 then
            for _, m in ipairs(biz.menus or {}) do
                local prodId = ('PD-%04d'):format(math.random(1000, 9999))
                MySQL.insert('INSERT IGNORE INTO shift_payment_products (id, job, item, label, category, price, status, ingredients) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
                    prodId, job,
                    m.item,
                    m.label or m.item,
                    m.category or 'Ukategorisert',
                    m.price,
                    'available',
                    (m.ingredients ~= nil and m.ingredients ~= '') and m.ingredients or nil,
                })
            end
        end
    end
end)

-- Kvittering åpnes client-side via client.event i ox_inventory/data/items.lua
-- Server trenger ikke gjøre noe for å åpne NUI-en

-- ==================== HELPERS ====================

local function generateOrderId()
    local t = os.date('*t')
    -- Tilfeldig suffiks hindrer PK-kollisjon når to ordrer opprettes samme sekund
    return ('ORD-%04d%02d%02d%02d%02d%02d%03d'):format(t.year, t.month, t.day, t.hour, t.min, t.sec, math.random(0, 999))
end

-- Verifiser at spilleren er ansatt i bedriften
local function getEmployee(src, job)
    if not job or not Config.Businesses[job] then return nil end
    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return nil end
    return employee
end

local function getRevenueTaxRate(job)
    local ok, rate = pcall(function()
        return exports['shift_nav']:GetRevenueTax(job)
    end)
    if ok and rate and type(rate) == 'number' then
        return rate
    end
    return 0.0
end

local function distributeExternalTax(amount, job)
    if amount <= 0 then return end
    pcall(function()
        exports['shift_nav']:DistributeExternalTax(amount, job)
    end)
end

-- ==================== CALLBACKS ====================

-- Karakternavn til fakturamottakere (klienten faller tilbake til FiveM-navn hvis denne mangler)
lib.callback.register('shift_payment:getCharacterNames', function(source, serverIds)
    local players = {}
    if type(serverIds) ~= 'table' then return players end

    for i = 1, math.min(#serverIds, 128) do
        local id = tonumber(serverIds[i])
        local player = id and exports.qbx_core:GetPlayer(id)
        local charinfo = player and player.PlayerData and player.PlayerData.charinfo
        if charinfo then
            players[#players + 1] = {
                id = id,
                name = ('%s %s'):format(charinfo.firstname or '', charinfo.lastname or ''),
            }
        end
    end

    return players
end)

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

    -- qbx_core sets isboss on PlayerData.job directly (not inside .grade)
    local isBoss = false
    local employee = exports.qbx_core:GetPlayer(source)
    if employee then
        isBoss = employee.PlayerData.job.isboss == true
    end

    local coupons = MySQL.query.await('SELECT * FROM shift_payment_coupons WHERE job = ?', { job }) or {}

    return {
        action   = 'open',
        job      = job,
        label    = s.shop_name or biz.label,
        items    = products or {},
        settings = s,
        taxRate  = getRevenueTaxRate(job),
        isBoss   = isBoss,
        coupons  = coupons,
    }
end)

-- ==================== COUPONS ====================

RegisterNetEvent('shift_betaling:server:addCoupon', function(data)
    local src = source
    local job = data.job
    if not job or not Config.Businesses[job] then return end
    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    MySQL.query([[
        INSERT INTO shift_payment_coupons (job, code, type, value, max_uses, expires, status)
        VALUES (?, ?, ?, ?, ?, ?, 'active')
        ON DUPLICATE KEY UPDATE type=VALUES(type), value=VALUES(value), max_uses=VALUES(max_uses), expires=VALUES(expires), status='active'
    ]], {
        job,
        data.code    or '',
        data.type    or 'percent',
        tonumber(data.value) or 0,
        tonumber(data.maxUses) or nil,
        data.expires or nil,
    })
end)

RegisterNetEvent('shift_betaling:server:deleteCoupon', function(data)
    local src = source
    local job = data.job
    if not job then return end
    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end
    MySQL.query('DELETE FROM shift_payment_coupons WHERE job = ? AND code = ?', { job, data.code or '' })
end)

lib.callback.register('shift_payment:getProducts', function(source, job)
    if not job then return {} end
    return MySQL.query.await('SELECT * FROM shift_payment_products WHERE job = ? ORDER BY category, label', { job }) or {}
end)

lib.callback.register('shift_payment:getOrders', function(source, job)
    if not job then return {} end
    return MySQL.query.await(
        'SELECT * FROM shift_payment_orders WHERE job = ? AND status != ? ORDER BY created_at DESC LIMIT 50',
        { job, 'cancelled' }
    ) or {}
end)

lib.callback.register('shift_payment:getOrderStatus', function(source, orderId)
    if not orderId then return nil end
    local rows = MySQL.query.await('SELECT status, payment_status FROM shift_payment_orders WHERE id = ?', { orderId })
    if rows and rows[1] then return rows[1] end
    return nil
end)

lib.callback.register('shift_payment:getCancelledOrders', function(source, job)
    if not job then return {} end
    return MySQL.query.await(
        'SELECT * FROM shift_payment_orders WHERE job = ? AND status = ? ORDER BY created_at DESC LIMIT 30',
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
    MySQL.insert('INSERT INTO shift_payment_products (id, job, item, label, category, price, status, ingredients) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        prodId, job,
        data.item    or '',
        data.label   or data.item or '',
        data.category or 'Ukategorisert',
        tonumber(data.price) or 0,
        data.status  or 'available',
        data.ingredients ~= '' and data.ingredients or nil,
    })
end)

RegisterNetEvent('shift_betaling:server:updateProduct', function(data)
    local src = source
    local prod = MySQL.query.await('SELECT job FROM shift_payment_products WHERE id = ?', { data.id })
    if not prod or not prod[1] then return end
    local job = prod[1].job

    local employee = exports.qbx_core:GetPlayer(src)
    if not employee or employee.PlayerData.job.name ~= job then return end

    MySQL.update('UPDATE shift_payment_products SET label=?, category=?, price=?, status=?, ingredients=? WHERE id=?', {
        data.label    or '',
        data.category or 'Ukategorisert',
        tonumber(data.price) or 0,
        data.status   or 'available',
        data.ingredients ~= '' and data.ingredients or nil,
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
    if type(orderData) ~= 'table' then return end

    local business = Config.Businesses[job]
    if not business then return end

    -- Kun ansatte i bedriften kan sende faktura
    if not getEmployee(src, job) then return end

    -- Mottakeren må være en faktisk spiller på serveren
    if not exports.qbx_core:GetPlayer(target) then return end

    local settingsRows = MySQL.query.await('SELECT * FROM shift_payment_settings WHERE job = ?', { job })
    local s = settingsRows and settingsRows[1] or {}

    local rawSubtotal = 0
    local items = orderData.items or {}
    for _, it in ipairs(items) do
        rawSubtotal = rawSubtotal + (tonumber(it.price) or 0) * (tonumber(it.amount) or 1)
    end
    if rawSubtotal <= 0 then return end

    local taxRate    = getRevenueTaxRate(job)
    local rawTax     = math.floor(rawSubtotal * taxRate / 100 + 0.5)
    local grandTotal = rawSubtotal + rawTax
    local discount   = math.min(grandTotal, math.max(0, tonumber(orderData.discount) or 0))
    local total      = grandTotal - discount
    local subtotal   = rawSubtotal
    local tax        = rawTax
    -- Respect employee price override if client sent a different total
    local clientTotal = tonumber(orderData.total)
    if clientTotal and clientTotal > 0 and clientTotal ~= total then
        total = clientTotal
    end

    local orderId = generateOrderId()
    local t       = os.date('*t')
    local dateStr = ('%02d/%02d/%04d'):format(t.day, t.month, t.year)
    local timeStr = ('%02d:%02d'):format(t.hour, t.min)

    local couponCode = orderData.couponCode and orderData.couponCode ~= '' and orderData.couponCode or nil
    MySQL.insert('INSERT INTO shift_payment_orders (id, job, customer_name, order_type, table_num, items, subtotal, tax, total, employee_source, coupon_code) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', {
        orderId, job,
        orderData.orderName or 'Ukjent',
        orderData.orderType or '',
        orderData.tableNum  or '',
        json.encode(items),
        subtotal, tax, total, src, couponCode,
    })

    local receiptMeta = {
        orderId        = orderId,
        business       = s.shop_name    or business.label,
        address        = s.shop_address or business.address or 'Los Santos',
        phone          = s.shop_phone   or business.phone   or '—',
        logo           = s.shop_logo    or '',
        job            = job,
        items          = items,
        subtotal       = subtotal,
        discount       = discount,
        tax            = tax,
        total          = total,
        taxRate        = taxRate,
        orderType      = orderData.orderType or '',
        tableNum       = orderData.tableNum  or '',
        date           = dateStr,
        time           = timeStr,
        isPaid         = false,
        employeeSource = src,
        paymentMethod  = orderData.method or 'cash',
    }

    exports.ox_inventory:AddItem(target, 'order_receipt', 1, receiptMeta)

    if orderData.couponCode and orderData.couponCode ~= '' then
        MySQL.query('UPDATE shift_payment_coupons SET used_count = used_count + 1 WHERE job = ? AND code = ?', { job, orderData.couponCode })
    end
end)

RegisterNetEvent('shift_betaling:server:payReceipt', function(orderId, method, employeeSource)
    local src = source
    if method ~= 'cash' and method ~= 'bank' then return end

    local rows = MySQL.query.await('SELECT * FROM shift_payment_orders WHERE id = ? AND payment_status = ? AND status != ?', { orderId, 'unpaid', 'cancelled' })
    if not rows or #rows == 0 then
        lib.notify(src, { description = 'Ordre ikke funnet eller allerede betalt.', type = 'error' })
        return
    end
    local order    = rows[1]
    local total    = tonumber(order.total) or 0
    if total <= 0 then return end
    local rawSub   = tonumber(order.subtotal) or total
    local rawTax   = tonumber(order.tax) or 0
    local rawGrand = rawSub + rawTax

    local customer = exports.qbx_core:GetPlayer(src)
    if not customer then return end

    if customer.Functions.GetMoney(method) < total then
        if method == 'bank' then
            TriggerClientEvent('shift_payment:phoneNotify', src, {
                app     = 'shift-faktura',
                title   = 'Bank',
                content = 'Du har ikke nok midler',
            })
        else
            lib.notify(src, { description = 'Du har ikke nok kontanter.', type = 'error' })
        end
        return
    end
    if not customer.Functions.RemoveMoney(method, total, 'business-payment') then
        lib.notify(src, { description = 'Betalingsfeil. Kontakt admin.', type = 'error' })
        return
    end

    -- Atomisk lås: hindrer at samme ordre betales to ganger samtidig
    local claimed = MySQL.update.await('UPDATE shift_payment_orders SET payment_status = ? WHERE id = ? AND payment_status = ?', { 'paid', orderId, 'unpaid' })
    if not claimed or claimed < 1 then
        customer.Functions.AddMoney(method, total, 'business-payment-refund')
        lib.notify(src, { description = 'Ordren er allerede betalt.', type = 'error' })
        return
    end

    local job = order.job
    local acc = exports['shift_banking']:GetSocietyAccount(job)
    if not acc then
        local created = exports['shift_banking']:CreateBusinessAccount(job, 0, job, '#00A8FF')
        if not created or not created.success then
            customer.Functions.AddMoney(method, total, 'business-payment-refund')
            MySQL.update('UPDATE shift_payment_orders SET payment_status = ? WHERE id = ?', { 'unpaid', orderId })
            lib.notify(src, { description = 'Betalingsfeil. Kontakt admin.', type = 'error' })
            return
        end
    end

    -- Bedriften far delsum (uten avgift), avgiften distribueres til politi/ambulanse/NAV
    local bizAmount = total
    local taxAmount = 0
    if rawGrand > 0 and rawTax > 0 then
        taxAmount = math.floor(total * rawTax / rawGrand + 0.5)
        bizAmount = total - taxAmount
    end
    exports['shift_banking']:AddSocietyMoney(job, bizAmount)
    if taxAmount > 0 then
        distributeExternalTax(taxAmount, job)
    end

    -- Fjern kvitteringen som hører til akkurat denne ordren (spilleren kan ha flere)
    local slots = exports.ox_inventory:Search(src, 'slots', 'order_receipt') or {}
    for _, slotItem in pairs(slots) do
        if slotItem.metadata and slotItem.metadata.orderId == orderId then
            exports.ox_inventory:RemoveItem(src, 'order_receipt', 1, nil, slotItem.slot)
            break
        end
    end

    local bizName = Config.Businesses[job] and Config.Businesses[job].label or job
    -- Only send lb-phone notification for bank payments, not cash
    if method == 'bank' then
        TriggerClientEvent('shift_payment:phoneNotify', src, {
            app     = 'shift-faktura',
            title   = 'Bank',
            content = ('Betalte %s kr fra %s'):format(total, bizName),
        })
    end

    local empSrc = tonumber(employeeSource)
    if empSrc and empSrc > 0 then
        local emp = exports.qbx_core:GetPlayer(empSrc)
        if emp then
            lib.notify(empSrc, {
                description = ('Betaling mottatt: kr%s fra spiller #%s'):format(total, src),
                type = 'success', duration = 5000,
            })
        end
    end
end)

RegisterNetEvent('shift_betaling:server:updateOrderStatus', function(orderId, status)
    local src = source
    if status ~= 'ready' and status ~= 'on_progress' then return end
    local row = MySQL.single.await('SELECT job FROM shift_payment_orders WHERE id = ?', { orderId })
    if not row or not getEmployee(src, row.job) then return end
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { status, orderId })
end)

RegisterNetEvent('shift_betaling:server:cancelOrder', function(orderId)
    local src = source
    local row = MySQL.single.await('SELECT job FROM shift_payment_orders WHERE id = ?', { orderId })
    if not row or not getEmployee(src, row.job) then return end
    MySQL.update('UPDATE shift_payment_orders SET status = ? WHERE id = ?', { 'cancelled', orderId })
end)
