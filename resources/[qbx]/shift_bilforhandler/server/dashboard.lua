---@param source integer
---@param dealer string
---@return table? player, integer? gradeLevel
local function getEmployee(source, dealer)
    local player = exports.qbx_core:GetPlayer(source)
    if not player or player.PlayerData.job.name ~= dealer then return nil end
    return player, player.PlayerData.job.grade.level or 0
end

lib.callback.register('shift_bilforhandler:getDashboard', function(source, dealer)
    local dealerCfg = Config.Dealerships[dealer]
    if not dealerCfg then return { ok = false } end

    local player, gradeLevel = getEmployee(source, dealer)
    if not player or gradeLevel < Config.permissions.viewDashboard then
        return { ok = false, reason = 'not_employee' }
    end

    local isBoss = player.PlayerData.job.isboss == true
    local response = {
        ok = true,
        label = dealerCfg.label,
        canRestock = gradeLevel >= Config.permissions.restock,
        canSellAssisted = gradeLevel >= Config.permissions.sellAssisted,
        isBoss = isBoss,
        vehicles = Utils.GetDealerVehicles(dealer),
        stock = Stock.getAll(dealer),
    }

    if isBoss then
        local ok, money = pcall(function() return exports['shift_banking']:GetSocietyAccountMoney(dealer) end)
        response.societyMoney = (ok and tonumber(money)) or 0
        response.recentSales = MySQL.query.await(
            'SELECT kind, model, price, commission, buyer_name, created_at FROM shift_bilforhandler_sales WHERE dealer = ? ORDER BY id DESC LIMIT 25',
            { dealer }
        )
    end

    return response
end)

lib.callback.register('shift_bilforhandler:restock', function(source, dealer, model, quantity)
    local dealerCfg = Config.Dealerships[dealer]
    local vehicleCfg = Utils.GetDealerVehicle(dealer, model)
    if not dealerCfg or not vehicleCfg then return { ok = false, reason = 'invalid' } end

    local player, gradeLevel = getEmployee(source, dealer)
    if not player or gradeLevel < Config.permissions.restock then
        return { ok = false, reason = 'no_permission' }
    end

    quantity = math.max(1, math.min(10, math.floor(tonumber(quantity) or 1)))
    local cost = math.ceil(vehicleCfg.price * Config.restockCostPercent / 100) * quantity

    local ok, money = pcall(function() return exports['shift_banking']:GetSocietyAccountMoney(dealer) end)
    money = (ok and tonumber(money)) or 0
    if money < cost then
        return { ok = false, reason = 'no_funds' }
    end

    pcall(function() exports['shift_banking']:RemoveSocietyMoney(dealer, cost) end)

    SetTimeout(Config.restockDeliveryMs, function()
        Stock.add(dealer, model, quantity)
        TriggerClientEvent('shift_bilforhandler:restockDelivered', source, model, quantity)
    end)

    return { ok = true, cost = cost, etaSeconds = math.floor(Config.restockDeliveryMs / 1000) }
end)
