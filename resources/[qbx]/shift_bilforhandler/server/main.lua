-- Appens data: katalog, lager, saldo og oversikt for sjefer.

-- Bilbilder fra uz_AutoShot (tilleggsbiler). GTA-biler har bilde fra docs.fivem.net.
local photoIndex, photoLoadedAt = nil, 0
function VehicleImage(model)
    if not photoIndex or os.time() - photoLoadedAt > 60 then
        local ok, data = pcall(json.decode, LoadResourceFile('uz_AutoShot', 'image-index.json') or '{}')
        photoIndex = ok and type(data) == 'table' and data or {}
        photoLoadedAt = os.time()
    end
    return photoIndex['vehicles/' .. model .. '.png']
end

local function withImages(list)
    for _, v in ipairs(list) do v.image = VehicleImage(v.model) end
    return list
end

lib.callback.register('shift_bilforhandler:getState', function(src)
    DB.await()
    local player, dealer, cfg, grade, boss = Access.atApp(src)
    if not player then return { ok = false } end
    local stock, stockValue = Stock.list(dealer)
    return {
        ok = true,
        dealer = dealer,
        brand = cfg.brand,
        label = cfg.label,
        short = cfg.short,
        me = { name = Access.name(player), grade = grade, gradeLabel = player.PlayerData.job.grade.name, isBoss = boss, source = src },
        balance = Money.balance(dealer),
        categories = Utils.Categories(dealer),
        catalogue = withImages(Utils.Catalogue(dealer)),
        stock = withImages(stock),
        stockValue = stockValue,
        stockTotal = Stock.total(dealer),
        order = Import.view(dealer),
        showroom = Showroom.view(dealer),
        rules = {
            maxCars = Config.Import.maxCars,
            minutes = Config.Import.minutes,
            importPercent = Config.ImportPercent,
            commission = Config.CommissionPercent,
            usedPercent = Config.UsedPercent,
            testDrive = Config.TestDrive.seconds,
        },
    }
end)

-- ---------------------------------------------------------------------------
-- Oversikt (bare sjefer)
-- ---------------------------------------------------------------------------
local RANGES = { day = 1, week = 7, month = 30 }

lib.callback.register('shift_bilforhandler:getOverview', function(src, range)
    local player, dealer, cfg, _, boss = Access.atApp(src)
    if not player or not boss then return { ok = false } end
    local days = RANGES[range] or 7

    local totals = MySQL.single.await([[
        SELECT
            COALESCE(SUM(CASE WHEN kind IN ('sale','sale_used') THEN price END), 0) AS revenue,
            COALESCE(SUM(CASE WHEN kind IN ('sale','sale_used') THEN 1 END), 0) AS sold,
            COALESCE(SUM(commission), 0) AS commission,
            COALESCE(SUM(CASE WHEN kind = 'tradein' THEN 1 END), 0) AS tradeins
        FROM shift_bilforhandler_sales WHERE dealer = ? AND created_at >= NOW() - INTERVAL ? DAY
    ]], { dealer, days }) or {}
    local prev = MySQL.single.await([[
        SELECT COALESCE(SUM(price), 0) AS revenue FROM shift_bilforhandler_sales
        WHERE dealer = ? AND kind IN ('sale','sale_used') AND created_at >= NOW() - INTERVAL ? DAY AND created_at < NOW() - INTERVAL ? DAY
    ]], { dealer, days * 2, days }) or {}

    -- Salg per dag, siste 7 dager (i dag sist).
    local perDay = {}
    local rows = MySQL.query.await([[
        SELECT DATEDIFF(CURDATE(), DATE(created_at)) AS ago, COUNT(*) AS n FROM shift_bilforhandler_sales
        WHERE dealer = ? AND kind IN ('sale','sale_used') AND created_at >= CURDATE() - INTERVAL 6 DAY GROUP BY ago
    ]], { dealer }) or {}
    local byAgo = {}
    for _, r in ipairs(rows) do byAgo[r.ago] = r.n end
    for ago = 6, 0, -1 do
        perDay[#perDay + 1] = { day = tonumber(os.date('%w', os.time() - ago * 86400)), count = byAgo[ago] or 0 }
    end

    local weekSold = MySQL.scalar.await([[
        SELECT COUNT(*) FROM shift_bilforhandler_sales WHERE dealer = ? AND kind IN ('sale','sale_used')
        AND YEARWEEK(created_at, 1) = YEARWEEK(NOW(), 1)
    ]], { dealer }) or 0

    local sellers = MySQL.query.await([[
        SELECT seller_citizenid AS cid, MAX(seller_name) AS name, COUNT(*) AS sold, COALESCE(SUM(commission), 0) AS commission
        FROM shift_bilforhandler_sales WHERE dealer = ? AND kind IN ('sale','sale_used') AND seller_citizenid IS NOT NULL
        AND created_at >= NOW() - INTERVAL ? DAY GROUP BY seller_citizenid ORDER BY sold DESC, commission DESC LIMIT 4
    ]], { dealer, days }) or {}

    local recent = MySQL.query.await([[
        SELECT kind, model, price, seller_name, buyer_name, UNIX_TIMESTAMP(created_at) AS at
        FROM shift_bilforhandler_sales WHERE dealer = ? ORDER BY id DESC LIMIT 5
    ]], { dealer }) or {}
    for _, r in ipairs(recent) do r.name = Utils.VehicleName(r.model); r.image = VehicleImage(r.model) end

    local orders = MySQL.query.await([[
        SELECT id, name, models, cost, UNIX_TIMESTAMP(created_at) AS at FROM shift_bilforhandler_orders
        WHERE dealer = ? ORDER BY id DESC LIMIT 6
    ]], { dealer }) or {}
    for _, o in ipairs(orders) do
        local models = json.decode(o.models) or {}
        o.count = #models
        o.models = {}
        for i = 1, math.min(3, #models) do o.models[i] = { model = models[i], image = VehicleImage(models[i]) } end
    end

    return {
        ok = true,
        range = range,
        revenue = totals.revenue or 0,
        previous = prev.revenue or 0,
        sold = totals.sold or 0,
        commission = totals.commission or 0,
        tradeins = totals.tradeins or 0,
        perDay = perDay,
        goal = { target = cfg.weeklyGoal or 20, sold = weekSold, dayOfWeek = (tonumber(os.date('%w')) + 6) % 7 + 1 }, -- 1 = mandag (%u finnes ikke i Windows-Lua)
        sellers = sellers,
        recent = recent,
        orders = orders,
        now = os.time(),
    }
end)

-- ---------------------------------------------------------------------------
-- Bilder av tilleggsbiler (uz_AutoShot), som i bilkjøp og Svartverkstedet
-- ---------------------------------------------------------------------------
-- Appen melder fra når en bil verken har uz_AutoShot-bilde eller bilde på
-- docs.fivem.net (= tilleggsbil uten bilde).
local missingImages = {}
RegisterNetEvent('shift_bilforhandler:imageMissing', function(model)
    if type(model) == 'string' and Config.vehicles[model] and not VehicleImage(model) then missingImages[model] = true end
end)

-- /forhandlerfoto                    -> biler appen har meldt uten bilde
-- /forhandlerfoto <modell> [modell …] -> de bilene (også biler som ikke er i katalogen)
RegisterCommand('forhandlerfoto', function(src, args)
    if not Access.isAdmin(src) then return end
    local models = {}
    if args[1] then
        for _, a in ipairs(args) do models[#models + 1] = a:lower() end
    else
        for model in pairs(missingImages) do
            if not VehicleImage(model) then models[#models + 1] = model end
        end
        table.sort(models)
        if #models == 0 and src ~= 0 then
            return Access.notify(src, 'inform', 'Ingen biler mangler bilde (åpne appen og bla i katalogen først, så merker den bilene uten bilde).')
        end
    end
    if src == 0 then return print(('[shift_bilforhandler] %d biler: %s'):format(#models, table.concat(models, ', '))) end
    if GetResourceState('uz_AutoShot') ~= 'started' then return Access.notify(src, 'error', 'uz_AutoShot kjører ikke.') end
    TriggerClientEvent('shift_bilforhandler:capturePhotos', src, models)
end, false)
