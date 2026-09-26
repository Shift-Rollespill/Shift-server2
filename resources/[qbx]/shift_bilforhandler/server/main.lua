local pendingAssistedOffers = {} -- [buyerSource] = { dealer, model, sellerSource, expires }

---@param dealer string
---@param amount integer
local function addSocietyMoney(dealer, amount)
    local ok = pcall(function()
        exports['shift_banking']:AddSocietyMoney(dealer, amount)
    end)
    return ok
end

---@param dealer string
---@param amount integer
local function removeSocietyMoney(dealer, amount)
    local ok = pcall(function()
        exports['shift_banking']:RemoveSocietyMoney(dealer, amount)
    end)
    return ok
end

---@param dealer string
---@return integer
local function getSocietyMoney(dealer)
    local ok, value = pcall(function()
        return exports['shift_banking']:GetSocietyAccountMoney(dealer)
    end)
    return (ok and tonumber(value)) or 0
end

---@return string plate
local function generateUniquePlate()
    local plate
    repeat
        plate = qbx.generateRandomPlate()
    until not exports.shift_vehicles:DoesPlayerVehiclePlateExist(plate)
    return plate
end

local function logSale(dealer, kind, model, price, commission, buyerCitizenid, buyerName, sellerCitizenid)
    MySQL.insert(
        'INSERT INTO shift_bilforhandler_sales (dealer, kind, model, price, commission, buyer_citizenid, buyer_name, seller_citizenid) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        { dealer, kind, model, price, commission, buyerCitizenid, buyerName, sellerCitizenid }
    )
end

---@param dealer string
---@param citizenid string
---@param model string
---@return integer? vehicleId, string? plate, string? errorReason
local function createVehicleForCitizen(dealer, citizenid, model)
    local plate = generateUniquePlate()
    local vehicleId, err = exports.shift_vehicles:CreatePlayerVehicle({
        model = model,
        citizenid = citizenid,
        props = { plate = plate },
    })

    if err or not vehicleId then
        return nil, nil, 'create_failed'
    end

    return vehicleId, plate, nil
end

lib.callback.register('shift_bilforhandler:getCatalogue', function(source, dealer)
    local dealerCfg = Config.Dealerships[dealer]
    if not dealerCfg then return { ok = false } end

    return {
        ok = true,
        label = dealerCfg.label,
        categories = dealerCfg.categories,
        vehicles = Utils.GetDealerVehicles(dealer),
        stock = Stock.getAll(dealer),
        useStock = (dealerCfg.useStock == nil) and Config.useStock or dealerCfg.useStock,
    }
end)

lib.callback.register('shift_bilforhandler:buyVehicle', function(source, dealer, model)
    local dealerCfg = Config.Dealerships[dealer]
    local vehicleCfg = Utils.GetDealerVehicle(dealer, model)
    if not dealerCfg or not vehicleCfg then return { ok = false, reason = 'invalid' } end

    local player = exports.qbx_core:GetPlayer(source)
    if not player then return { ok = false, reason = 'invalid' } end

    if not Stock.tryConsume(dealer, model) then
        return { ok = false, reason = 'no_stock' }
    end

    local price = vehicleCfg.price
    if player.PlayerData.money.bank < price then
        Stock.release(dealer, model)
        return { ok = false, reason = 'no_money' }
    end

    if not player.Functions.RemoveMoney('bank', price, ('shift_bilforhandler:buy:%s'):format(model)) then
        Stock.release(dealer, model)
        return { ok = false, reason = 'no_money' }
    end

    local vehicleId, plate, err = createVehicleForCitizen(dealer, player.PlayerData.citizenid, model)
    if err then
        player.Functions.AddMoney('bank', price, 'shift_bilforhandler:refund')
        Stock.release(dealer, model)
        return { ok = false, reason = 'create_failed' }
    end

    addSocietyMoney(dealer, price)

    local charname = ('%s %s'):format(player.PlayerData.charinfo.firstname, player.PlayerData.charinfo.lastname)
    logSale(dealer, 'catalogue', model, price, 0, player.PlayerData.citizenid, charname, nil)

    return {
        ok = true,
        plate = plate,
        model = model,
        spawnCoords = dealerCfg.buySpawn,
    }
end)

RegisterNetEvent('shift_bilforhandler:vehicleSpawned', function(netId)
    local src = source
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle == 0 or not DoesEntityExist(vehicle) then return end

    Wait(250) -- gi nettverket tid til å registrere kjøretøyet før nøkler deles ut
    exports.shift_vehiclekeys:GiveKeys(src, vehicle, true)
end)

lib.callback.register('shift_bilforhandler:sellVehicle', function(source, dealer, plate)
    local dealerCfg = Config.Dealerships[dealer]
    if not dealerCfg then return { ok = false, reason = 'invalid' } end

    local player = exports.qbx_core:GetPlayer(source)
    if not player then return { ok = false, reason = 'invalid' } end

    local vehicleId = exports.shift_vehicles:GetVehicleIdByPlate(plate)
    if not vehicleId then return { ok = false, reason = 'not_found' } end

    local vehicleRow = exports.shift_vehicles:GetPlayerVehicle(vehicleId)
    if not vehicleRow or vehicleRow.citizenid ~= player.PlayerData.citizenid then
        return { ok = false, reason = 'not_owner' }
    end

    local vehicleCfg = Config.vehicles[vehicleRow.modelName]
    if not vehicleCfg then return { ok = false, reason = 'not_valued' } end

    local buyBackPercent = (dealerCfg.commission and dealerCfg.commission.buyBackPercent) or Config.buyBackPercent
    local price = math.floor(vehicleCfg.price * buyBackPercent / 100)

    if getSocietyMoney(dealer) < price then
        return { ok = false, reason = 'dealer_broke' }
    end

    removeSocietyMoney(dealer, price)
    player.Functions.AddMoney('bank', price, 'shift_bilforhandler:tradein')
    exports.shift_vehicles:DeletePlayerVehicles('plate', plate)

    logSale(dealer, 'tradein', vehicleRow.modelName, price, 0, player.PlayerData.citizenid, nil, nil)

    return { ok = true, price = price }
end)

lib.callback.register('shift_bilforhandler:startTestDrive', function(source, dealer, model)
    local dealerCfg = Config.Dealerships[dealer]
    local vehicleCfg = Utils.GetDealerVehicle(dealer, model)
    if not dealerCfg or not vehicleCfg then return { ok = false } end

    local bucket = source + 100000 -- enkel, kollisjonsfri bucket per spiller for prøvekjøring
    SetPlayerRoutingBucket(source, bucket)

    return {
        ok = true,
        seconds = Config.testDrive.defaultTimeSeconds,
        spawnCoords = dealerCfg.testDriveSpawn,
        bucket = bucket,
    }
end)

RegisterNetEvent('shift_bilforhandler:endTestDrive', function()
    local src = source
    SetPlayerRoutingBucket(src, 0)
end)

-- Ansatt-assistert salg: ansatt velger en modell, kunden får en forespørsel, kunden betaler.
lib.callback.register('shift_bilforhandler:requestAssistedSale', function(source, dealer, targetServerId, model)
    local dealerCfg = Config.Dealerships[dealer]
    local vehicleCfg = Utils.GetDealerVehicle(dealer, model)
    if not dealerCfg or not vehicleCfg then return { ok = false, reason = 'invalid' } end

    local seller = exports.qbx_core:GetPlayer(source)
    if not seller or seller.PlayerData.job.name ~= dealer then
        return { ok = false, reason = 'not_employee' }
    end
    if (seller.PlayerData.job.grade.level or 0) < Config.permissions.sellAssisted then
        return { ok = false, reason = 'no_permission' }
    end

    local buyerPed = GetPlayerPed(targetServerId)
    if targetServerId == source or not buyerPed or buyerPed == 0 then
        return { ok = false, reason = 'invalid_target' }
    end

    local sellerCoords = GetEntityCoords(GetPlayerPed(source))
    local buyerCoords = GetEntityCoords(buyerPed)
    if #(sellerCoords - buyerCoords) > 5.0 then
        return { ok = false, reason = 'too_far' }
    end

    pendingAssistedOffers[targetServerId] = {
        dealer = dealer,
        model = model,
        sellerSource = source,
        expires = GetGameTimer() + 30000,
    }

    TriggerClientEvent('shift_bilforhandler:assistedSaleOffer', targetServerId, {
        dealer = dealer,
        dealerLabel = dealerCfg.label,
        model = model,
        name = vehicleCfg.name,
        price = vehicleCfg.price,
    })

    return { ok = true }
end)

lib.callback.register('shift_bilforhandler:acceptAssistedSale', function(source, accept)
    local offer = pendingAssistedOffers[source]
    pendingAssistedOffers[source] = nil

    if not offer or GetGameTimer() > offer.expires then
        return { ok = false, reason = 'expired' }
    end
    if not accept then return { ok = false, reason = 'declined' } end

    local dealer, model = offer.dealer, offer.model
    local dealerCfg = Config.Dealerships[dealer]
    local vehicleCfg = Utils.GetDealerVehicle(dealer, model)
    if not dealerCfg or not vehicleCfg then return { ok = false, reason = 'invalid' } end

    local buyer = exports.qbx_core:GetPlayer(source)
    local seller = exports.qbx_core:GetPlayer(offer.sellerSource)
    if not buyer or not seller then return { ok = false, reason = 'invalid' } end

    if not Stock.tryConsume(dealer, model) then
        return { ok = false, reason = 'no_stock' }
    end

    local price = vehicleCfg.price
    if buyer.PlayerData.money.bank < price then
        Stock.release(dealer, model)
        return { ok = false, reason = 'no_money' }
    end

    buyer.Functions.RemoveMoney('bank', price, ('shift_bilforhandler:buy:%s'):format(model))

    local vehicleId, plate, err = createVehicleForCitizen(dealer, buyer.PlayerData.citizenid, model)
    if err then
        buyer.Functions.AddMoney('bank', price, 'shift_bilforhandler:refund')
        Stock.release(dealer, model)
        return { ok = false, reason = 'create_failed' }
    end

    local sellCommissionPercent = (dealerCfg.commission and dealerCfg.commission.sellCommissionPercent) or Config.sellCommissionPercent
    local commission = math.floor(price * sellCommissionPercent / 100)
    seller.Functions.AddMoney('cash', commission, 'shift_bilforhandler:commission')
    addSocietyMoney(dealer, price - commission)

    local charname = ('%s %s'):format(buyer.PlayerData.charinfo.firstname, buyer.PlayerData.charinfo.lastname)
    logSale(dealer, 'assisted', model, price, commission, buyer.PlayerData.citizenid, charname, seller.PlayerData.citizenid)

    TriggerClientEvent('shift_bilforhandler:assistedSaleDelivered', offer.sellerSource, vehicleCfg.name, commission)

    return {
        ok = true,
        plate = plate,
        model = model,
        spawnCoords = dealerCfg.buySpawn,
    }
end)
