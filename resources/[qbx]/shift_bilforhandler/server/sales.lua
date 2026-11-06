-- Salg til kunde, prøvekjøring og innbytte. Selgeren gjør det i appen; kunden
-- (eller eieren av innbyttebilen) får en bekreftelse på sin skjerm.

local offers = {}      -- [target] = { kind, dealer, seller, expires, ... }
local drives = {}      -- [target] = { vehicle, dealer, token }

local function announce(dealer)
    for _, src in ipairs(Access.employees(dealer)) do TriggerClientEvent('shift_bilforhandler:changed', src) end
end
Sales = { announce = announce }

local function uniquePlate(wanted)
    if wanted and wanted ~= '' and not exports.shift_vehicles:DoesPlayerVehiclePlateExist(wanted) then return wanted end
    local plate
    repeat plate = qbx.generateRandomPlate() until not exports.shift_vehicles:DoesPlayerVehiclePlateExist(plate)
    return plate
end

local function logSale(dealer, kind, model, price, commission, buyer, seller)
    MySQL.insert([[
        INSERT INTO shift_bilforhandler_sales (dealer, kind, model, price, commission, buyer_citizenid, buyer_name, seller_citizenid, seller_name)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]], {
        dealer, kind, model, price, commission,
        buyer and buyer.PlayerData.citizenid or nil, buyer and Access.name(buyer) or nil,
        seller and seller.PlayerData.citizenid or nil, seller and Access.name(seller) or nil,
    })
end

local function offerTo(target, offer, payload)
    offer.expires = os.time() + Config.OfferSeconds
    offers[target] = offer
    payload.seconds = Config.OfferSeconds
    TriggerClientEvent('shift_bilforhandler:offer', target, payload)
end

local function validTarget(src, target)
    target = tonumber(target)
    if not target or target == src or not exports.qbx_core:GetPlayer(target) then return nil, 'Fant ikke kunden.' end
    if Access.distance(src, target) > Config.SaleDistance then return nil, 'Kunden står for langt unna.' end
    if offers[target] and offers[target].expires > os.time() then return nil, 'Kunden svarer allerede på et tilbud.' end
    return target
end

--- Kunder i nærheten av selgeren (for appen).
lib.callback.register('shift_bilforhandler:nearby', function(src)
    if not Access.atApp(src) then return {} end
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        id = tonumber(id)
        if id ~= src then
            local d = Access.distance(src, id)
            if d <= Config.SaleDistance then out[#out + 1] = { id = id, distance = math.floor(d * 10 + 0.5) / 10 } end
        end
    end
    table.sort(out, function(a, b) return a.distance < b.distance end)
    return out
end)

-- ---------------------------------------------------------------------------
-- Salg
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilforhandler:sell', function(src, key, target)
    local seller, dealer, cfg = Access.atApp(src)
    if not seller then return { ok = false, error = 'Du har ikke tilgang.' } end
    local err
    target, err = validTarget(src, target)
    if not target then return { ok = false, error = err } end

    local kind, ref = tostring(key or ''):match('^(%a+):(.+)$')
    local model, price, used
    if kind == 'new' then
        model = ref
        if not Utils.Sells(dealer, model) or Stock.count(dealer, model) <= 0 then return { ok = false, error = 'Bilen er ikke på lager.' } end
        price = Config.vehicles[model].price
    elseif kind == 'used' then
        used = Stock.used(dealer, tonumber(ref))
        if not used then return { ok = false, error = 'Bilen er ikke på lager.' } end
        model, price = used.model, Utils.UsedPrice(Config.vehicles[used.model].price)
    else
        return { ok = false, error = 'Ugyldig bil.' }
    end

    offerTo(target, { kind = 'sale', dealer = dealer, seller = src, model = model, price = price, usedId = used and used.id }, {
        kind = 'sale', dealer = cfg.label, seller = Access.name(seller), model = model, name = Utils.VehicleName(model),
        price = price, used = used ~= nil,
    })
    return { ok = true }
end)

local function completeSale(target, offer, payment)
    local buyer = exports.qbx_core:GetPlayer(target)
    local seller = exports.qbx_core:GetPlayer(offer.seller)
    local cfg = Config.Dealerships[offer.dealer]
    if not buyer or not seller or not cfg then return false, 'Salget ble avbrutt.' end
    if not exports.ox_inventory:CanCarryItem(offer.seller, 'vehicle_key', 1) then
        return false, 'Selgeren har ikke plass til bilnøkkelen i inventaret.'
    end
    payment = payment == 'cash' and 'cash' or 'bank'
    if (buyer.Functions.GetMoney(payment) or 0) < offer.price then
        return false, payment == 'cash' and 'Du har ikke nok kontanter.' or 'Du har ikke nok penger i banken.'
    end

    -- Ta bilen av lageret først (to kunder kan ikke kjøpe den samme).
    local usedCar
    if offer.usedId then
        usedCar = Stock.takeUsed(offer.dealer, offer.usedId)
        if not usedCar then return false, 'Bilen er allerede solgt.' end
    elseif not Stock.take(offer.dealer, offer.model) then
        return false, 'Bilen er ikke lenger på lager.'
    end
    local function restock()
        if usedCar then Stock.returnUsed(offer.dealer, usedCar) else Stock.add(offer.dealer, offer.model, 1) end
    end

    if not buyer.Functions.RemoveMoney(payment, offer.price, ('bilforhandler:%s'):format(offer.model)) then
        restock()
        return false, 'Betalingen gikk ikke gjennom.'
    end

    local props = usedCar and usedCar.props or {}
    props.plate = uniquePlate(usedCar and usedCar.plate)
    local vehicleId = exports.shift_vehicles:CreatePlayerVehicle({ model = offer.model, citizenid = buyer.PlayerData.citizenid, props = props })
    if not vehicleId then
        buyer.Functions.AddMoney(payment, offer.price, 'bilforhandler:refusjon')
        restock()
        return false, 'Kunne ikke registrere bilen. Pengene er tilbakebetalt.'
    end

    local commission = seller and math.floor(offer.price * Config.CommissionPercent / 100) or 0
    if seller and commission > 0 then seller.Functions.AddMoney('bank', commission, 'bilforhandler:provisjon') end
    Money.add(offer.dealer, offer.price - commission, ('Salg %s'):format(Utils.VehicleName(offer.model)))
    logSale(offer.dealer, usedCar and 'sale_used' or 'sale', offer.model, offer.price, commission, buyer, seller)

    local vehicleName = Utils.VehicleName(offer.model)
    local vehicleBrand = Config.vehicles[offer.model] and Config.vehicles[offer.model].brand or ''
    local keyLabel = vehicleBrand ~= '' and not vehicleName:lower():find(vehicleBrand:lower(), 1, true)
        and ('%s %s'):format(vehicleBrand, vehicleName) or vehicleName

    -- Selgeren mottar nøkkelen og gir den videre gjennom inventaret.
    CreateThread(function()
        local ok, netId, veh = pcall(qbx.spawnVehicle, { model = offer.model, spawnSource = cfg.buySpawn, props = props })
        if ok and veh and DoesEntityExist(veh) then
            Entity(veh).state:set('vehicleid', vehicleId, false)
            exports.shift_vehiclekeys:GiveKeys(offer.seller, veh, true, keyLabel)
            TriggerClientEvent('shift_bilforhandler:vehicleReady', target, netId, cfg.label)
        else
            Access.notify(target, 'inform', 'Bilen står i garasjen din.', cfg.label)
        end
    end)

    if seller then
        Access.notify(offer.seller, 'success', ('%s solgt. Bilnøkkelen ligger i inventaret ditt og må gis til kjøperen. Provisjon: %s'):format(Utils.VehicleName(offer.model), Utils.Kr(commission)), cfg.label)
    end
    announce(offer.dealer)
    return true, ('Gratulerer med ny %s! Den står klar utenfor.'):format(Utils.VehicleName(offer.model))
end

-- ---------------------------------------------------------------------------
-- Prøvekjøring
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilforhandler:testDrive', function(src, model, target)
    local seller, dealer, cfg = Access.atApp(src)
    if not seller then return { ok = false, error = 'Du har ikke tilgang.' } end
    if not Utils.Sells(dealer, model) then return { ok = false, error = 'Ugyldig bil.' } end
    local err
    target, err = validTarget(src, target)
    if not target then return { ok = false, error = err } end
    if drives[target] then return { ok = false, error = 'Kunden prøvekjører allerede.' } end
    offerTo(target, { kind = 'testdrive', dealer = dealer, seller = src, model = model }, {
        kind = 'testdrive', dealer = cfg.label, seller = Access.name(seller), model = model, name = Utils.VehicleName(model),
        testSeconds = Config.TestDrive.seconds, ownBucket = Config.TestDrive.ownBucket,
    })
    return { ok = true }
end)

local function endDrive(target, token)
    local drive = drives[target]
    if not drive or (token and drive.token ~= token) then return end
    drives[target] = nil
    if DoesEntityExist(drive.vehicle) then DeleteEntity(drive.vehicle) end
    if Config.TestDrive.ownBucket and GetPlayerName(target) then SetPlayerRoutingBucket(target, 0) end
    local cfg = Config.Dealerships[drive.dealer]
    if GetPlayerName(target) then TriggerClientEvent('shift_bilforhandler:testDriveEnd', target, cfg and cfg.testDrive.returnTo) end
end

local function startDrive(target, offer)
    local cfg = Config.Dealerships[offer.dealer]
    local ped = GetPlayerPed(target)
    if ped == 0 then return false, 'Prøvekjøringen ble avbrutt.' end
    local bucket = Config.TestDrive.ownBucket and (40000 + target) or 0
    if bucket > 0 then SetPlayerRoutingBucket(target, bucket) end
    local ok, netId, veh = pcall(qbx.spawnVehicle, {
        model = offer.model, spawnSource = cfg.testDrive.spawn, warp = ped, bucket = bucket > 0 and bucket or nil,
        props = { plate = ('PROVE%03d'):format(target % 1000) },
    })
    if not ok or not veh then
        if bucket > 0 then SetPlayerRoutingBucket(target, 0) end
        return false, 'Kunne ikke hente frem bilen.'
    end
    local token = math.random(1, 1e9)
    drives[target] = { vehicle = veh, dealer = offer.dealer, token = token }
    exports.shift_vehiclekeys:GiveKeys(target, veh, true)
    TriggerClientEvent('shift_bilforhandler:testDriveStart', target, { seconds = Config.TestDrive.seconds, netId = netId, name = Utils.VehicleName(offer.model) })
    SetTimeout(Config.TestDrive.seconds * 1000, function() endDrive(target, token) end)
    Access.notify(offer.seller, 'success', 'Prøvekjøringen har startet.', cfg.label)
    return true, nil
end

RegisterNetEvent('shift_bilforhandler:endTestDrive', function() endDrive(source) end)

-- ---------------------------------------------------------------------------
-- Innbytte
-- ---------------------------------------------------------------------------
--- Finner en eid bil i innbyttesonen der eieren står ved siden av.
local function findTradeIn(dealer)
    local cfg = Config.Dealerships[dealer]
    if not cfg.tradeIn then return nil end
    for _, veh in ipairs(GetAllVehicles()) do
        local pos = GetEntityCoords(veh)
        -- Leiebiler (shift_bilutleie) står som eide biler mens leien varer, men
        -- kan ikke byttes inn.
        if #(pos - cfg.tradeIn.coords) <= cfg.tradeIn.radius and not Entity(veh).state.bilutleie then
            local plate = qbx.string.trim(GetVehicleNumberPlateText(veh))
            local vehicleId = Entity(veh).state.vehicleid or exports.shift_vehicles:GetVehicleIdByPlate(plate)
            local row = vehicleId and exports.shift_vehicles:GetPlayerVehicle(vehicleId)
            if row and Config.vehicles[row.modelName] then
                local owner = exports.qbx_core:GetPlayerByCitizenId(row.citizenid)
                local ownerSrc = owner and owner.PlayerData.source
                local ownerPed = ownerSrc and GetPlayerPed(ownerSrc)
                local engine = math.max(0, math.min(100, math.floor(GetVehicleEngineHealth(veh) / 10)))
                local body = math.max(0, math.min(100, math.floor(GetVehicleBodyHealth(veh) / 10)))
                local base = Config.vehicles[row.modelName].price
                local max = math.floor(base * Config.TradeInPercent / 100)
                local condition = (engine + body) / 200
                local offer = math.max(math.floor(base * Config.TradeInMinPercent / 100), math.floor(max * condition))
                return {
                    vehicle = veh, vehicleId = vehicleId, plate = plate, model = row.modelName, props = row.props,
                    ownerSrc = ownerSrc, ownerNear = ownerPed and ownerPed ~= 0 and #(GetEntityCoords(ownerPed) - pos) <= 10.0,
                    engine = engine, body = body, base = base, max = max, offer = offer,
                }
            end
        end
    end
end

lib.callback.register('shift_bilforhandler:scanTradeIn', function(src)
    local player, dealer = Access.atApp(src)
    if not player then return { ok = false } end
    local car = findTradeIn(dealer)
    if not car then return { ok = true, found = false } end
    return {
        ok = true, found = true, model = car.model, name = Utils.VehicleName(car.model), brand = Config.vehicles[car.model].brand,
        category = Config.vehicles[car.model].category, plate = car.plate, image = VehicleImage(car.model),
        engine = car.engine, body = car.body, base = car.base, max = car.max, offer = car.offer,
        owner = car.ownerSrc, ownerNear = car.ownerNear, balance = Money.balance(dealer),
    }
end)

lib.callback.register('shift_bilforhandler:offerTradeIn', function(src, plate)
    local seller, dealer, cfg = Access.atApp(src)
    if not seller then return { ok = false, error = 'Du har ikke tilgang.' } end
    local car = findTradeIn(dealer)
    if not car or car.plate ~= plate then return { ok = false, error = 'Bilen står ikke lenger i innbyttesonen.' } end
    if not car.ownerSrc or not car.ownerNear then return { ok = false, error = 'Eieren må stå ved bilen.' } end
    if offers[car.ownerSrc] and offers[car.ownerSrc].expires > os.time() then return { ok = false, error = 'Eieren svarer allerede på et tilbud.' } end
    if Money.balance(dealer) < car.offer then return { ok = false, error = 'Firmakontoen har ikke nok penger.' } end
    offerTo(car.ownerSrc, { kind = 'tradein', dealer = dealer, seller = src, plate = car.plate, price = car.offer }, {
        kind = 'tradein', dealer = cfg.label, seller = Access.name(seller), model = car.model, name = Utils.VehicleName(car.model),
        plate = car.plate, price = car.offer, engine = car.engine, body = car.body,
    })
    return { ok = true }
end)

local function completeTradeIn(target, offer)
    local owner = exports.qbx_core:GetPlayer(target)
    local seller = exports.qbx_core:GetPlayer(offer.seller)
    local car = findTradeIn(offer.dealer)
    if not owner or not car or car.plate ~= offer.plate or car.ownerSrc ~= target then return false, 'Bilen står ikke lenger i innbyttesonen.' end
    local price = math.min(offer.price, car.offer) -- har bilen fått mer skade siden tilbudet, gjelder den nye verdien
    if not Money.remove(offer.dealer, price, ('Innbytte %s'):format(car.plate)) then return false, 'Forhandleren har ikke nok penger.' end
    exports.shift_vehicles:DeletePlayerVehicles('vehicleId', car.vehicleId)
    if DoesEntityExist(car.vehicle) then DeleteEntity(car.vehicle) end
    owner.Functions.AddMoney('bank', price, 'bilforhandler:innbytte')
    Stock.addUsed(offer.dealer, car.model, car.plate, car.props, car.engine, car.body)
    logSale(offer.dealer, 'tradein', car.model, price, 0, owner, seller)
    if seller then Access.notify(offer.seller, 'success', ('%s kjøpt inn for %s.'):format(Utils.VehicleName(car.model), Utils.Kr(price))) end
    announce(offer.dealer)
    return true, ('Solgt. %s er satt inn på kontoen din.'):format(Utils.Kr(price))
end

-- ---------------------------------------------------------------------------
-- Svar fra kunden
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilforhandler:respond', function(src, accept, payment)
    local offer = offers[src]
    offers[src] = nil
    if not offer then return { ok = false, error = 'Tilbudet finnes ikke lenger.' } end
    if offer.expires < os.time() then return { ok = false, error = 'Tilbudet gikk ut.' } end
    if not accept then
        if GetPlayerName(offer.seller) then Access.notify(offer.seller, 'error', 'Kunden takket nei.') end
        return { ok = true }
    end
    local ok, msg
    if offer.kind == 'sale' then ok, msg = completeSale(src, offer, payment)
    elseif offer.kind == 'testdrive' then ok, msg = startDrive(src, offer)
    elseif offer.kind == 'tradein' then ok, msg = completeTradeIn(src, offer) end
    if not ok and GetPlayerName(offer.seller) then Access.notify(offer.seller, 'error', msg or 'Det gikk ikke.') end
    return { ok = ok, error = not ok and msg or nil, message = ok and msg or nil }
end)

AddEventHandler('playerDropped', function()
    local src = source
    offers[src] = nil
    endDrive(src)
end)
