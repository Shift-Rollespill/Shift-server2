local Config = ShiftLienLink
local bankingResources = { 'shift_banking', 'tgg-banking' }

local function player(source)
    return exports.qbx_core:GetPlayer(source)
end

local function playerData(source)
    local ply = player(source)
    return ply and ply.PlayerData or nil
end

local function playerJob(source)
    local data = playerData(source)
    return data and data.job or nil
end

local function citizenId(source)
    local data = playerData(source)
    return data and data.citizenid or nil
end

local function fullNameFromCharinfo(charinfo)
    if type(charinfo) == 'string' then
        charinfo = json.decode(charinfo) or {}
    end

    local first = charinfo.firstname or charinfo.firstName or ''
    local last = charinfo.lastname or charinfo.lastName or ''
    local name = (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')

    return name ~= '' and name or 'Ukjent ansatt'
end

local function decodeJson(value)
    if type(value) == 'table' then return value end
    if type(value) ~= 'string' then return {} end

    return json.decode(value) or {}
end

local function isBoss(job)
    return job and job.grade and (job.grade.isboss or job.isboss)
end

local function isOwner(job)
    if not job then return false end
    if job.isboss or (job.grade and job.grade.isboss) then return true end

    local grade = job.grade or {}
    local gradeName = tostring(grade.name or job.gradeName or ''):lower()
    local gradeLevel = tonumber(grade.level or grade.grade or job.grade_level) or 0

    return gradeName == 'eier' or gradeLevel >= 5
end

local function companyByJob(jobName)
    for _, company in ipairs(Config.Companies) do
        if company.job == jobName then
            return company
        end
    end
end

local function catalogItem(itemName)
    for _, item in ipairs(Config.Catalog) do
        if item.item == itemName then
            return item
        end
    end
end

local function companyShopId(companyJob)
    return ('%s%s'):format(Config.ShopIdPrefix or 'shift_lienlink_company_', companyJob)
end

local function companyJobFromShopId(shopType)
    local prefix = Config.ShopIdPrefix or 'shift_lienlink_company_'

    if type(shopType) ~= 'string' or shopType:sub(1, #prefix) ~= prefix then
        return nil
    end

    return shopType:sub(#prefix + 1)
end

local function companyShopCoords(company)
    return company.shop and company.shop.coords or company.coords
end

local function companyShopTarget(company)
    if company.shop and company.shop.target then
        return company.shop.target
    end

    local coords = companyShopCoords(company)

    return {
        loc = coords,
        length = 2.0,
        width = 1.0,
        heading = 0.0,
        minZ = coords.z - 1.0,
        maxZ = coords.z + 1.0,
        distance = Config.ShopInteractDistance or 2.0
    }
end

local function shopPrice(itemName)
    if Config.ShopPrices and Config.ShopPrices[itemName] ~= nil then
        return math.floor(tonumber(Config.ShopPrices[itemName]) or 0)
    end

    local item = catalogItem(itemName)
    return item and item.price or 0
end

local function validCompany(job)
    return job and job ~= '' and job ~= 'unemployed' and job ~= 'civ'
end

local function bankingCall(exportName, ...)
    local args = table.pack(...)

    if (exportName == 'GetSocietyAccount'
        or exportName == 'GetSocietyAccountMoney'
        or exportName == 'AddSocietyMoney'
        or exportName == 'RemoveSocietyMoney'
        or exportName == 'CreateBusinessAccount')
        and not validCompany(args[1]) then
        return nil
    end

    for _, resource in ipairs(bankingResources) do
        if GetResourceState(resource) == 'started' then
            local ok, result = pcall(function()
                return exports[resource][exportName](table.unpack(args, 1, args.n))
            end)

            if ok and result ~= nil then
                return result
            end
        end
    end
end

local function getCompanyAccountRow(job)
    if not validCompany(job) then return nil end

    local rows = MySQL.query.await([[
        SELECT iban, ownerId, name, type, balance
        FROM tgg_banking_accounts
        WHERE type = 'business'
          AND closed = 0
          AND (ownerId IN (?, ?, ?) OR name = ?)
        ORDER BY balance DESC, createdAt DESC
        LIMIT 1
    ]], { job, 'society_' .. job, 'society:' .. job, job })

    return rows and rows[1] or nil
end

local function getCompanyAccount(job)
    if not validCompany(job) then return nil end

    local row = getCompanyAccountRow(job)
    if row then return row end

    return nil
end

local function companyIban(job)
    local account = getCompanyAccount(job)
    return account and account.iban or nil
end

local function insertBankTransaction(toIban, fromIban, amount, description, playerId)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return end
    description = tostring(description or ''):sub(1, 255)

    MySQL.insert.await([[
        INSERT INTO tgg_banking_transactions
            (toIban, fromIban, cardId, playerId, transactionType, amount, description)
        VALUES (?, ?, NULL, ?, 'custom', ?, ?)
    ]], {
        toIban,
        fromIban,
        playerId and tostring(playerId) or '',
        amount,
        description
    })
end

local function addBankTransaction(toJob, fromJob, amount, description, title, playerId)
    if not toJob and not fromJob then return end

    insertBankTransaction(
        toJob and companyIban(toJob) or nil,
        fromJob and companyIban(fromJob) or nil,
        amount,
        description or title or 'LienLink',
        playerId
    )
end

local function addCompanyBalance(job, amount, description, fromJob, playerId)
    local account = getCompanyAccountRow(job)
    local ok = false

    if account then
        ok = (MySQL.update.await([[
            UPDATE tgg_banking_accounts
            SET balance = balance + ?
            WHERE iban = ?
        ]], { amount, account.iban }) or 0) > 0
    else
        local result = bankingCall('AddSocietyMoney', job, amount)
        ok = result ~= nil and result ~= false
    end

    if ok then
        addBankTransaction(job, fromJob, amount, description, 'LienLink refusjon', playerId)
    end

    return ok
end

local function removeCompanyBalance(job, amount, description, toJob, playerId)
    local account = getCompanyAccountRow(job)
    local ok = false

    if account then
        ok = (MySQL.update.await([[
            UPDATE tgg_banking_accounts
            SET balance = balance - ?
            WHERE iban = ? AND balance >= ?
        ]], { amount, account.iban, amount }) or 0) > 0
    else
        local result = bankingCall('RemoveSocietyMoney', job, amount)
        ok = result ~= nil and result ~= false
    end

    if ok then
        addBankTransaction(toJob, job, amount, description, 'LienLink vareuttak', playerId)
    end

    return ok
end

local function isAvailableForCompany(company, item)
    if not company then return true end

    for _, business in ipairs(item.businesses or {}) do
        if business == company.business then
            return true
        end
    end

    return false
end

local function getPermission(identifier, jobName)
    local row = MySQL.single.await([[
        SELECT can_order, can_manage_prices
        FROM shift_lienlink_permissions
        WHERE citizenid = ? AND job = ?
    ]], { identifier, jobName })

    return {
        canOrder = row and row.can_order == 1 or false,
        canManagePrices = row and row.can_manage_prices == 1 or false
    }
end

local function canOrder(source)
    local job = playerJob(source)
    if not job then return false end
    if job.name == Config.LienLinkJob then return true end
    if isBoss(job) then return true end

    local identifier = citizenId(source)
    if not identifier then return false end

    return getPermission(identifier, job.name).canOrder
end

local function canManageOwnCompany(source)
    local job = playerJob(source)
    return isOwner(job)
end

local function canManagePrices(source)
    local job = playerJob(source)
    if not job or job.name ~= Config.LienLinkJob then return false end
    if isOwner(job) then return true end

    local identifier = citizenId(source)
    if not identifier then return false end

    return getPermission(identifier, job.name).canManagePrices
end

local function canHandleOrders(source)
    local job = playerJob(source)
    return job and job.name == Config.LienLinkJob
end

local function canUseApp(source)
    local job = playerJob(source)
    return job and (job.name == Config.LienLinkJob or companyByJob(job.name) ~= nil)
end

local function notifySource(target, title, content)
    exports['lb-tablet']:SendNotification({
        source = target,
        app = Config.App.identifier,
        title = title,
        content = content
    })
end

local function notifyOx(target, title, description, notifyType)
    TriggerClientEvent('ox_lib:notify', target, {
        title = title,
        description = description,
        type = notifyType or 'inform'
    })
end

local function notifyJob(jobName, title, content)
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        local job = playerJob(src)

        if job and job.name == jobName then
            notifySource(src, title, content)
        end
    end
end

local function orderDto(row)
    local items = type(row.items) == 'string' and json.decode(row.items) or row.items

    return {
        id = row.id,
        companyJob = row.company_job,
        companyName = row.company_name,
        address = row.address,
        coords = {
            x = tonumber(row.x),
            y = tonumber(row.y),
            z = tonumber(row.z)
        },
        status = row.status,
        items = items or {},
        total = row.total,
        notes = row.notes,
        orderedBy = row.ordered_by_name,
        acceptedBy = row.accepted_by_name,
        createdAt = row.created_at,
        acceptedAt = row.accepted_at,
        deliveredAt = row.delivered_at,
        invoiceSentAt = row.invoice_sent_at,
        invoiceSentBy = row.invoice_sent_by_name,
        invoiceId = row.invoice_id
    }
end

local function emptySeries()
    local series = {}

    for i = 29, 0, -1 do
        local time = os.time() - (i * 86400)
        series[#series + 1] = {
            label = os.date('%d.%m', time),
            value = 0
        }
    end

    return series
end

local function publicCatalog(jobName)
    local company = companyByJob(jobName)
    local prices = MySQL.query.await('SELECT item, price FROM shift_lienlink_prices')
    local priceMap = {}

    for _, row in ipairs(prices or {}) do
        priceMap[row.item] = row.price
    end

    local catalog = {}

    for _, item in ipairs(Config.Catalog) do
        if isAvailableForCompany(company, item) then
            catalog[#catalog + 1] = {
                item = item.item,
                label = item.label,
                category = item.category,
                business = company and company.business or 'all',
                image = ('nui://ox_inventory/web/images/%s.png'):format(item.item),
                fallbackImage = item.contents and item.contents[1] and ('nui://ox_inventory/web/images/%s.png'):format(item.contents[1].item) or nil,
                contents = item.contents,
                price = priceMap[item.item] or item.price
            }
        end
    end

    return catalog
end

local function companyShopInventory(companyJob)
    local rows = MySQL.query.await([[
        SELECT item, count
        FROM shift_lienlink_shop_stock
        WHERE company_job = ? AND count > 0
        ORDER BY item ASC
    ]], { companyJob })

    local inventory = {}

    for _, row in ipairs(rows or {}) do
        local item = catalogItem(row.item)

        if item then
            local price = shopPrice(row.item)

            inventory[#inventory + 1] = {
                name = row.item,
                price = price,
                count = math.max(0, math.floor(tonumber(row.count) or 0))
            }
        end
    end

    return inventory
end

local function registerCompanyShop(company)
    if not company then return end

    exports.ox_inventory:RegisterShop(companyShopId(company.job), {
        name = company.shop and company.shop.label or ('%s varemottak'):format(company.name),
        inventory = companyShopInventory(company.job),
        locations = {
            companyShopCoords(company)
        },
        targets = {
            companyShopTarget(company)
        },
        groups = {
            [Config.LienLinkJob] = 0
        }
    })
end

local function registerCompanyShops()
    for _, company in ipairs(Config.Companies) do
        registerCompanyShop(company)
    end
end

local function addOrderItemsToShop(companyJob, items)
    for _, item in ipairs(items or {}) do
        local itemName = item.item
        local count = math.floor(tonumber(item.quantity) or 0)

        if catalogItem(itemName) and count > 0 then
            MySQL.insert.await([[
                INSERT INTO shift_lienlink_shop_stock (company_job, item, count)
                VALUES (?, ?, ?)
                ON DUPLICATE KEY UPDATE count = count + VALUES(count)
            ]], { companyJob, itemName, count })
        end
    end
end

local buyHookRegistered = false

local function registerShopBuyHook()
    if buyHookRegistered then return end

    exports.ox_inventory:registerHook('buyItem', function(payload)
        local companyJob = companyJobFromShopId(payload.shopType)

        if not companyJob then return true end

        local count = math.floor(tonumber(payload.count) or 0)
        local itemName = payload.itemName

        if count <= 0 or not itemName then return false end

        local price = shopPrice(itemName)
        local total = price * count
        local description = ('Vareuttak %sx %s til %s'):format(count, itemName, companyJob)

        if total > 0 and not removeCompanyBalance(Config.LienLinkJob, total, description, companyJob, payload.source) then
            notifyOx(payload.source, 'Uttak stoppet', ('LienLink har ikke nok penger i bedriftskassen til %s kr.'):format(total), 'error')
            return false
        end

        local updated = MySQL.update.await([[
            UPDATE shift_lienlink_shop_stock
            SET count = count - ?
            WHERE company_job = ? AND item = ? AND count >= ?
        ]], { count, companyJob, itemName, count })

        if updated == 0 then
            if total > 0 then
                addCompanyBalance(Config.LienLinkJob, total, ('Refusjon for feilet %s'):format(description), companyJob, payload.source)
            end

            return false
        end

        return true
    end)

    buyHookRegistered = true
end

local function ensureTables()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_lienlink_prices (
            item VARCHAR(64) NOT NULL PRIMARY KEY,
            price INT NOT NULL DEFAULT 0,
            updated_by VARCHAR(64) NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]])

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_lienlink_permissions (
            citizenid VARCHAR(64) NOT NULL,
            job VARCHAR(64) NOT NULL,
            can_order TINYINT(1) NOT NULL DEFAULT 0,
            can_manage_prices TINYINT(1) NOT NULL DEFAULT 0,
            updated_by VARCHAR(64) NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (citizenid, job)
        )
    ]])

    MySQL.query.await('ALTER TABLE shift_lienlink_permissions CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_lienlink_orders (
            id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
            company_job VARCHAR(64) NOT NULL,
            company_name VARCHAR(100) NOT NULL,
            address VARCHAR(160) NOT NULL,
            x DOUBLE NOT NULL,
            y DOUBLE NOT NULL,
            z DOUBLE NOT NULL,
            status VARCHAR(24) NOT NULL DEFAULT 'pending',
            items LONGTEXT NOT NULL,
            total INT NOT NULL DEFAULT 0,
            notes VARCHAR(255) NULL,
            ordered_by VARCHAR(64) NOT NULL,
            ordered_by_name VARCHAR(100) NOT NULL,
            accepted_by VARCHAR(64) NULL,
            accepted_by_name VARCHAR(100) NULL,
            invoice_sent_by VARCHAR(64) NULL,
            invoice_sent_by_name VARCHAR(100) NULL,
            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
            accepted_at TIMESTAMP NULL,
            invoice_sent_at TIMESTAMP NULL,
            delivered_at TIMESTAMP NULL
        )
    ]])

    MySQL.query.await('ALTER TABLE shift_lienlink_orders CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')

    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_lienlink_shop_stock (
            company_job VARCHAR(64) NOT NULL,
            item VARCHAR(64) NOT NULL,
            count INT NOT NULL DEFAULT 0,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (company_job, item)
        )
    ]])

    MySQL.query.await('ALTER TABLE shift_lienlink_shop_stock CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci')

    local function addOrderColumn(name, sql)
        local exists = MySQL.scalar.await('SHOW COLUMNS FROM shift_lienlink_orders LIKE ?', { name })

        if not exists then
            MySQL.query.await(sql)
        end
    end

    addOrderColumn('invoice_sent_by', 'ALTER TABLE shift_lienlink_orders ADD COLUMN invoice_sent_by VARCHAR(64) NULL AFTER accepted_by_name')
    addOrderColumn('invoice_sent_by_name', 'ALTER TABLE shift_lienlink_orders ADD COLUMN invoice_sent_by_name VARCHAR(100) NULL AFTER invoice_sent_by')
    addOrderColumn('invoice_sent_at', 'ALTER TABLE shift_lienlink_orders ADD COLUMN invoice_sent_at TIMESTAMP NULL AFTER accepted_at')
    addOrderColumn('invoice_id', 'ALTER TABLE shift_lienlink_orders ADD COLUMN invoice_id INT NULL AFTER invoice_sent_at')

    local function tableExists(name)
        return MySQL.scalar.await('SHOW TABLES LIKE ?', { name }) ~= nil
    end

    local function tableColumns(name)
        local rows = MySQL.query.await(('SHOW COLUMNS FROM `%s`'):format(name))
        local columns = {}

        for _, row in ipairs(rows or {}) do
            columns[row.Field] = true
        end

        return columns
    end

    local function selectColumns(sourceColumns, wanted, defaults)
        local columns = {}

        for _, column in ipairs(wanted) do
            columns[#columns + 1] = sourceColumns[column] and column or ('%s AS %s'):format(defaults[column] or 'NULL', column)
        end

        return table.concat(columns, ', ')
    end

    if tableExists('lienlink_supply_prices') then
        local wanted = { 'item', 'price', 'updated_by', 'updated_at' }
        local defaults = {
            price = '0',
            updated_at = 'CURRENT_TIMESTAMP'
        }

        MySQL.query.await(([[ 
            INSERT IGNORE INTO shift_lienlink_prices (%s)
            SELECT %s
            FROM lienlink_supply_prices
        ]]):format(table.concat(wanted, ', '), selectColumns(tableColumns('lienlink_supply_prices'), wanted, defaults)))
    end

    if tableExists('lienlink_supply_permissions') then
        local wanted = { 'citizenid', 'job', 'can_order', 'can_manage_prices', 'updated_by', 'updated_at' }
        local defaults = {
            can_order = '0',
            can_manage_prices = '0',
            updated_at = 'CURRENT_TIMESTAMP'
        }

        MySQL.query.await(([[ 
            INSERT IGNORE INTO shift_lienlink_permissions (%s)
            SELECT %s
            FROM lienlink_supply_permissions
        ]]):format(table.concat(wanted, ', '), selectColumns(tableColumns('lienlink_supply_permissions'), wanted, defaults)))
    end

    if tableExists('lienlink_supply_orders') then
        local wanted = {
            'id',
            'company_job',
            'company_name',
            'address',
            'x',
            'y',
            'z',
            'status',
            'items',
            'total',
            'notes',
            'ordered_by',
            'ordered_by_name',
            'accepted_by',
            'accepted_by_name',
            'invoice_sent_by',
            'invoice_sent_by_name',
            'created_at',
            'accepted_at',
            'invoice_sent_at',
            'delivered_at',
            'invoice_id'
        }
        local defaults = {
            id = 'NULL',
            company_name = "'Ukjent bedrift'",
            address = "'Ukjent adresse'",
            x = '0',
            y = '0',
            z = '0',
            status = "'pending'",
            items = "'[]'",
            total = '0',
            ordered_by = "''",
            ordered_by_name = "'Ukjent'",
            created_at = 'CURRENT_TIMESTAMP'
        }

        MySQL.query.await(([[ 
            INSERT IGNORE INTO shift_lienlink_orders (%s)
            SELECT %s
            FROM lienlink_supply_orders
        ]]):format(table.concat(wanted, ', '), selectColumns(tableColumns('lienlink_supply_orders'), wanted, defaults)))
    end

    for _, item in ipairs(Config.Catalog) do
        MySQL.insert.await([[
            INSERT IGNORE INTO shift_lienlink_prices (item, price)
            VALUES (?, ?)
        ]], { item.item, item.price })
    end
end

CreateThread(function()
    ensureTables()
    registerCompanyShops()
    registerShopBuyHook()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= 'ox_inventory' then return end

    Wait(1000)
    registerCompanyShops()
    registerShopBuyHook()
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == 'ox_inventory' then
        buyHookRegistered = false
    end
end)

lib.callback.register('shift_lienlink:getBootstrap', function(source)
    local job = playerJob(source)
    local data = playerData(source)

    if not job or not data then
        return { ok = false, message = 'Fant ikke spillerdata.' }
    end

    if not canUseApp(source) then
        return { ok = false, message = 'Denne appen er kun tilgjengelig for LienLink og godkjente bedrifter.' }
    end

    local permissions = {
        canOrder = canOrder(source),
        canHandleOrders = canHandleOrders(source),
        canManageCompany = canManageOwnCompany(source),
        canManagePrices = canManagePrices(source)
    }

    return {
        ok = true,
        me = {
            citizenid = data.citizenid,
            name = fullNameFromCharinfo(data.charinfo or {}),
            job = job.name,
            jobLabel = job.label or job.name,
            grade = job.grade and (job.grade.name or job.grade.level) or nil
        },
        company = companyByJob(job.name),
        permissions = permissions,
        isLienLink = job.name == Config.LienLinkJob,
        catalog = publicCatalog(job.name)
    }
end)

lib.callback.register('shift_lienlink:getDashboard', function(source)
    local job = playerJob(source)
    if not job then return { ok = false, message = 'Fant ikke jobb.' } end
    if not canUseApp(source) then return { ok = false, message = 'Du har ikke tilgang til LienLink.' } end

    local isLienLink = job.name == Config.LienLinkJob
    local params = {}
    local where = "WHERE status = 'delivered' AND delivered_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)"

    if not isLienLink then
        where = where .. ' AND company_job = ?'
        params[#params + 1] = job.name
    end

    local deliveredRows = MySQL.query.await(([[
        SELECT total, items, DATE_FORMAT(delivered_at, '%%d.%%m') AS label
        FROM shift_lienlink_orders
        %s
    ]]):format(where), params)

    local pending = 0
    if isLienLink then
        pending = MySQL.scalar.await("SELECT COUNT(*) FROM shift_lienlink_orders WHERE status = 'pending'") or 0
    else
        pending = MySQL.scalar.await("SELECT COUNT(*) FROM shift_lienlink_orders WHERE company_job = ? AND status IN ('pending', 'accepted')", { job.name }) or 0
    end

    local total = 0
    local itemCount = 0
    local deliveries = 0
    local failed = 0
    local seriesMap = {}

    for _, row in ipairs(deliveredRows or {}) do
        local amount = tonumber(row.total) or 0
        total = total + amount
        deliveries = deliveries + 1
        seriesMap[row.label] = (seriesMap[row.label] or 0) + amount

        for _, item in ipairs(decodeJson(row.items)) do
            itemCount = itemCount + (tonumber(item.quantity) or 0)
        end
    end

    local series = emptySeries()
    for _, point in ipairs(series) do
        point.value = seriesMap[point.label] or 0
    end

    local activeOrders = {}

    if not isLienLink then
        local activeRows = MySQL.query.await([[
            SELECT *
            FROM shift_lienlink_orders
            WHERE company_job = ? AND status IN ('pending', 'accepted')
            ORDER BY id DESC
            LIMIT 4
        ]], { job.name })

        for _, row in ipairs(activeRows or {}) do
            activeOrders[#activeOrders + 1] = orderDto(row)
        end
    end

    return {
        ok = true,
        isLienLink = isLienLink,
        cards = isLienLink and {
            { label = 'Totalt tjent', value = total, format = 'money', tone = 'green' },
            { label = 'Leveranser gjennomfort', value = deliveries, tone = 'blue' },
            { label = 'Leveranser ikke gjennomfort', value = failed, tone = 'red' },
            { label = 'Nye bestillinger venter', value = pending, tone = 'yellow' }
        } or {
            { label = 'Penger brukt', value = total, format = 'money', tone = 'blue' },
            { label = 'Varer kjopt', value = itemCount, tone = 'purple' },
            { label = 'Aktive bestillinger', value = pending, tone = 'yellow' }
        },
        chart = {
            title = isLienLink and 'Inntekt siste 30 dager' or 'Penger brukt siste 30 dager',
            emptyText = isLienLink and 'Ingen betalinger er gjort enda.' or 'Ingen bestillinger er betalt enda.',
            series = series,
            hasData = total > 0
        },
        activeOrders = activeOrders
    }
end)

lib.callback.register('shift_lienlink:listOrders', function(source, payload)
    local job = playerJob(source)
    if not job then return { ok = false, message = 'Fant ikke jobb.' } end

    local params = {}
    local clauses = {}

    if job.name ~= Config.LienLinkJob then
        clauses[#clauses + 1] = 'company_job = ?'
        params[#params + 1] = job.name
    elseif not canHandleOrders(source) then
        return { ok = false, message = 'Du har ikke tilgang.' }
    end

    local scope = type(payload) == 'table' and payload.scope or nil

    if scope == 'active' then
        clauses[#clauses + 1] = "status IN ('pending', 'accepted')"
    elseif scope == 'history' then
        clauses[#clauses + 1] = "status = 'delivered'"
    end

    local where = #clauses > 0 and ('WHERE ' .. table.concat(clauses, ' AND ')) or ''

    local rows = MySQL.query.await(([[
        SELECT *
        FROM shift_lienlink_orders
        %s
        ORDER BY id DESC
        LIMIT 80
    ]]):format(where), params)

    local orders = {}
    for _, row in ipairs(rows or {}) do
        orders[#orders + 1] = orderDto(row)
    end

    return { ok = true, orders = orders }
end)

lib.callback.register('shift_lienlink:prepareShop', function(source, companyJob)
    if not canHandleOrders(source) then
        return { ok = false, message = 'Kun LienLink kan hente varer.' }
    end

    local company = companyByJob(companyJob)

    if not company then
        return { ok = false, message = 'Fant ikke LienLink-shoppen.' }
    end

    registerCompanyShop(company)

    return { ok = true }
end)

lib.callback.register('shift_lienlink:createOrder', function(source, payload)
    if not canOrder(source) then
        return { ok = false, message = 'Du har ikke tilgang til a bestille varer.' }
    end

    local job = playerJob(source)
    local company = companyByJob(job.name)

    if not company then
        return { ok = false, message = 'Denne bedriften er ikke satt opp for LienLink.' }
    end

    local requested = payload and payload.items or {}
    local notes = payload and payload.notes or nil
    local pricedCatalog = publicCatalog(job.name)
    local priceMap = {}

    for _, item in ipairs(pricedCatalog) do
        priceMap[item.item] = item
    end

    local orderItems = {}
    local total = 0

    for _, requestedItem in ipairs(requested) do
        local qty = math.floor(tonumber(requestedItem.quantity) or 0)
        local catalog = requestedItem.item and priceMap[requestedItem.item]

        if catalog and qty > 0 and qty <= 50 then
            orderItems[#orderItems + 1] = {
                item = catalog.item,
                label = catalog.label,
                quantity = qty,
                price = catalog.price,
                subtotal = catalog.price * qty
            }
            total = total + catalog.price * qty
        end
    end

    if #orderItems == 0 then
        return { ok = false, message = 'Legg til minst en vare.' }
    end

    local data = playerData(source)
    local orderId = MySQL.insert.await([[
        INSERT INTO shift_lienlink_orders
        (company_job, company_name, address, x, y, z, items, total, notes, ordered_by, ordered_by_name)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        company.job,
        company.name,
        company.address,
        company.coords.x,
        company.coords.y,
        company.coords.z,
        json.encode(orderItems),
        total,
        notes,
        data.citizenid,
        fullNameFromCharinfo(data.charinfo or {})
    })

    notifyJob(Config.LienLinkJob, 'Ny LienLink-bestilling', ('%s har bestilt varer for %s kr.'):format(company.name, total))

    return { ok = true, id = orderId }
end)

lib.callback.register('shift_lienlink:acceptOrder', function(source, orderId)
    if not canHandleOrders(source) then
        return { ok = false, message = 'Kun LienLink kan akseptere bestillinger.' }
    end

    local row = MySQL.single.await('SELECT * FROM shift_lienlink_orders WHERE id = ?', { orderId })

    if not row then
        return { ok = false, message = 'Fant ikke bestillingen.' }
    end

    if row.status ~= 'pending' then
        return { ok = false, message = 'Bestillingen er allerede behandlet.' }
    end

    local data = playerData(source)
    local updated = MySQL.update.await([[
        UPDATE shift_lienlink_orders
        SET status = 'accepted', accepted_by = ?, accepted_by_name = ?, accepted_at = NOW()
        WHERE id = ? AND status = 'pending'
    ]], { data.citizenid, fullNameFromCharinfo(data.charinfo or {}), orderId })

    if updated == 0 then
        return { ok = false, message = 'Bestillingen er allerede behandlet.' }
    end

    local company = companyByJob(row.company_job)
    local orderItems = decodeJson(row.items)

    addOrderItemsToShop(row.company_job, orderItems)
    registerCompanyShop(company)

    notifyJob(row.company_job, 'Varene er pa vei', 'LienLink har akseptert bestillingen deres.')
    notifySource(source, 'Varer klare', ('Varene til %s er lagt inn i LienLink-lageret.'):format(row.company_name))

    return { ok = true }
end)

lib.callback.register('shift_lienlink:sendInvoice', function(source, orderId)
    if not canHandleOrders(source) then
        return { ok = false, message = 'Kun LienLink kan sende faktura.' }
    end

    local row = MySQL.single.await('SELECT * FROM shift_lienlink_orders WHERE id = ?', { orderId })

    if not row then
        return { ok = false, message = 'Fant ikke bestillingen.' }
    end

    if row.status ~= 'accepted' then
        return { ok = false, message = 'Faktura kan kun sendes pa aktive leveranser.' }
    end

    if row.invoice_sent_at then
        return { ok = false, message = 'Faktura er allerede sendt.' }
    end

    local data = playerData(source)
    local orderItems = decodeJson(row.items)
    local summary = {}

    for _, item in ipairs(orderItems) do
        summary[#summary + 1] = ('%s x%s'):format(item.label or item.item or 'Vare', item.quantity or 1)
    end

    local invoice = exports['shift-faktura']:CreateInvoice({
        senderCitizenId = data.citizenid,
        senderName = fullNameFromCharinfo(data.charinfo or {}),
        senderType = 'company',
        senderJob = Config.LienLinkJob,
        senderJobLabel = 'LienLink',
        receiverName = row.company_name,
        receiverJob = row.company_job,
        amount = row.total,
        description = ('LienLink ordre #%s: %s'):format(row.id, table.concat(summary, ', ')),
        dueDate = os.date('%Y-%m-%dT%H:%M:%S', os.time() + (7 * 24 * 60 * 60)),
        lateFee = true,
        recurring = false
    })

    if not invoice or not invoice.ok then
        return { ok = false, message = invoice and invoice.msg or 'Kunne ikke opprette faktura.' }
    end

    MySQL.update.await([[
        UPDATE shift_lienlink_orders
        SET invoice_sent_by = ?, invoice_sent_by_name = ?, invoice_sent_at = NOW(), invoice_id = ?
        WHERE id = ? AND status = 'accepted' AND invoice_sent_at IS NULL
    ]], { data.citizenid, fullNameFromCharinfo(data.charinfo or {}), invoice.id, orderId })

    notifyJob(row.company_job, 'Faktura mottatt', ('LienLink har sendt faktura #%s for ordre #%s pa %s kr.'):format(invoice.id, row.id, row.total))
    notifySource(source, 'Faktura sendt', ('Faktura #%s for %s er sendt. Leveransen kan na bekreftes.'):format(invoice.id, row.company_name))

    return { ok = true, invoiceId = invoice.id }
end)

lib.callback.register('shift_lienlink:completeOrder', function(source, orderId)
    if not canHandleOrders(source) then
        return { ok = false, message = 'Kun LienLink kan fullfore leveringer.' }
    end

    local row = MySQL.single.await('SELECT * FROM shift_lienlink_orders WHERE id = ?', { orderId })

    if not row then
        return { ok = false, message = 'Fant ikke bestillingen.' }
    end

    if row.status ~= 'accepted' then
        return { ok = false, message = 'Bestillingen er ikke aktiv.' }
    end

    if not row.invoice_sent_at then
        return { ok = false, message = 'Du ma sende faktura for du kan bekrefte leveransen.' }
    end

    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local target = vector3(tonumber(row.x), tonumber(row.y), tonumber(row.z))

    if #(coords - target) > Config.ArrivalDistance then
        return { ok = false, message = 'Du er ikke ved leveringspunktet enda.' }
    end

    local updated = MySQL.update.await([[
        UPDATE shift_lienlink_orders
        SET status = 'delivered', delivered_at = NOW()
        WHERE id = ? AND status = 'accepted'
    ]], { orderId })

    if updated == 0 then
        return { ok = false, message = 'Leveransen er allerede behandlet.' }
    end

    notifyJob(row.company_job, 'Varene er levert', 'LienLink har kommet frem med varene.')
    notifySource(source, 'Levering fullfort', ('%s er markert som levert.'):format(row.company_name))

    return { ok = true }
end)

lib.callback.register('shift_lienlink:updatePrice', function(source, payload)
    if not canManagePrices(source) then
        return { ok = false, message = 'Du har ikke tilgang til prisjustering.' }
    end

    local itemName = payload and payload.item
    local price = math.floor(tonumber(payload and payload.price) or 0)

    if not catalogItem(itemName) or price < 0 or price > 1000000 then
        return { ok = false, message = 'Ugyldig vare eller pris.' }
    end

    MySQL.insert.await([[
        INSERT INTO shift_lienlink_prices (item, price, updated_by)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE price = VALUES(price), updated_by = VALUES(updated_by)
    ]], { itemName, price, citizenId(source) })

    return { ok = true, catalog = publicCatalog(Config.LienLinkJob) }
end)

lib.callback.register('shift_lienlink:listEmployees', function(source)
    local job = playerJob(source)
    if not job then return { ok = false, message = 'Fant ikke jobb.' } end

    local targetJob = job.name
    local mayManage = canManageOwnCompany(source)

    if not mayManage then
        return { ok = false, message = 'Du har ikke tilgang til management.' }
    end

    local rows = MySQL.query.await([[
        SELECT p.citizenid, p.charinfo, p.job, perm.can_order, perm.can_manage_prices
        FROM players p
        LEFT JOIN shift_lienlink_permissions perm
            ON perm.citizenid COLLATE utf8mb4_unicode_ci = p.citizenid COLLATE utf8mb4_unicode_ci
            AND perm.job COLLATE utf8mb4_unicode_ci = CAST(? AS CHAR) COLLATE utf8mb4_unicode_ci
        WHERE JSON_VALUE(p.job, '$.name') COLLATE utf8mb4_unicode_ci = CAST(? AS CHAR) COLLATE utf8mb4_unicode_ci
        ORDER BY p.citizenid ASC
    ]], { targetJob, targetJob })

    local employees = {}
    local seen = {}

    for _, row in ipairs(rows or {}) do
        local parsedJob = decodeJson(row.job)

        if parsedJob.name == targetJob then
            local grade = parsedJob.grade or {}
            seen[row.citizenid] = true
            employees[#employees + 1] = {
                citizenid = row.citizenid,
                name = fullNameFromCharinfo(row.charinfo),
                grade = grade.name or grade.level or 'Ansatt',
                canOrder = row.can_order == 1,
                canManagePrices = row.can_manage_prices == 1
            }
        end
    end

    for _, onlinePlayer in pairs(exports.qbx_core:GetQBPlayers()) do
        local data = onlinePlayer and onlinePlayer.PlayerData

        if data and data.job and data.job.name == targetJob and not seen[data.citizenid] then
            local grade = data.job.grade or {}
            local permission = getPermission(data.citizenid, targetJob)
            seen[data.citizenid] = true
            employees[#employees + 1] = {
                citizenid = data.citizenid,
                name = fullNameFromCharinfo(data.charinfo),
                grade = grade.name or grade.level or 'Ansatt',
                canOrder = permission.canOrder,
                canManagePrices = permission.canManagePrices
            }
        end
    end

    return { ok = true, employees = employees, lienlink = targetJob == Config.LienLinkJob }
end)

lib.callback.register('shift_lienlink:updateEmployeePermission', function(source, payload)
    local job = playerJob(source)
    if not job then return { ok = false, message = 'Fant ikke jobb.' } end

    local targetJob = job.name
    local targetCitizenId = payload and payload.citizenid

    if not targetCitizenId then
        return { ok = false, message = 'Mangler ansatt.' }
    end

    if targetJob == Config.LienLinkJob then
        if not canManageOwnCompany(source) then
            return { ok = false, message = 'Du kan ikke endre LienLink-tilganger.' }
        end

        MySQL.insert.await([[
            INSERT INTO shift_lienlink_permissions (citizenid, job, can_manage_prices, updated_by)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE can_manage_prices = VALUES(can_manage_prices), updated_by = VALUES(updated_by)
        ]], { targetCitizenId, targetJob, payload.canManagePrices and 1 or 0, citizenId(source) })
    else
        if not canManageOwnCompany(source) then
            return { ok = false, message = 'Du kan ikke endre bedriftstilganger.' }
        end

        MySQL.insert.await([[
            INSERT INTO shift_lienlink_permissions (citizenid, job, can_order, updated_by)
            VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE can_order = VALUES(can_order), updated_by = VALUES(updated_by)
        ]], { targetCitizenId, targetJob, payload.canOrder and 1 or 0, citizenId(source) })
    end

    return { ok = true }
end)

RegisterNetEvent('shift_lienlink:openBox', function(itemName, slot)
    local source = source
    local box = Config.BoxItems[itemName]

    if not box then return end

    local removed = exports.ox_inventory:RemoveItem(source, itemName, 1, nil, slot)

    if not removed then
        notifySource(source, 'Boksen kunne ikke apnes', 'Fant ikke boksen i inventory.')
        return
    end

    for _, content in ipairs(box.contents) do
        exports.ox_inventory:AddItem(source, content.item, content.count)
    end

    notifySource(source, 'Boks apnet', ('Du apnet %s.'):format(box.label))
end)
