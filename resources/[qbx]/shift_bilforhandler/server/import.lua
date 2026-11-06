-- Import: bestill 1–6 biler i appen -> lastebil (packer) ved butikken -> kjør til
-- havna, der står en henger (tr2) klar med bilene -> koble på hengeren -> kjør
-- tilbake til leveringssonen -> «Kjør av bil» på hengeren -> kjør hver bil inn i
-- lagersonen (lager +1).
--
-- Bilene på hengeren er bare pynt hos hver spiller (tilstanden «shiftCargo» på
-- hengeren). Først når en bil lastes av, blir den en ekte bil i nettverket.

Import = {}
local active = {}   -- [dealer] = ordre

local STAGE_LABEL = {
    truck = 'Hent lastebilen', pickup = 'Kjører til havna', hitch = 'Kobler på hengeren', ['return'] = 'Kjører tilbake', unload = 'Last av bilene',
}

local function now() return os.time() end

local function netOf(entity)
    return entity and DoesEntityExist(entity) and NetworkGetNetworkIdFromEntity(entity) or nil
end

local function health(entity, body)
    if not entity or not DoesEntityExist(entity) then return 0 end
    local value = body and GetVehicleBodyHealth(entity) or GetVehicleEngineHealth(entity)
    return math.max(0, math.min(100, math.floor(value / 10)))
end

--- Det appen og klientene trenger å vite.
function Import.view(dealer)
    local o = active[dealer]
    if not o then return nil end
    local cfg = Config.Dealerships[dealer]
    local models = {}
    for i, model in ipairs(o.models) do
        models[i] = { model = model, name = Utils.VehicleName(model), image = VehicleImage and VehicleImage(model) }
    end
    return {
        id = o.id, dealer = dealer, stage = o.stage, stageLabel = STAGE_LABEL[o.stage],
        owner = o.name, ownerSrc = o.owner, createdAt = o.createdAt, cost = o.cost,
        models = models, cargo = #o.cargo, unloaded = o.unloaded, stored = o.stored,
        secondsLeft = math.max(0, o.deadline - now()),
        truck = netOf(o.truck), trailer = netOf(o.trailer),
        truckHealth = health(o.truck), trailerHealth = o.trailer and health(o.trailer, true) or 100,
        pickup = cfg.import.pickup, delivery = cfg.import.delivery, store = cfg.import.store,
    }
end

-- Antall hengere med last (klientene leter bare etter hengere når det finnes noen).
local function updateCargoCount()
    local n = 0
    for _, o in pairs(active) do if o.trailer and #o.cargo > 0 then n = n + 1 end end
    GlobalState.shiftBfCargo = n
end

local function broadcast(dealer)
    updateCargoCount()
    local view = Import.view(dealer)
    for _, src in ipairs(Access.employees(dealer)) do
        TriggerClientEvent('shift_bilforhandler:importUpdate', src, dealer, view)
    end
    Sales.announce(dealer)
end

local function removeVehicles(o)
    for _, e in ipairs({ o.truck, o.trailer }) do
        if e and DoesEntityExist(e) then DeleteEntity(e) end
    end
end

local function finish(dealer, status, reason)
    local o = active[dealer]
    if not o then return end
    active[dealer] = nil
    removeVehicles(o)
    MySQL.update('UPDATE shift_bilforhandler_orders SET status = ?, stored = ?, finished_at = NOW() WHERE id = ?', { status, o.stored, o.id })
    local cfg = Config.Dealerships[dealer]
    for _, src in ipairs(Access.employees(dealer)) do
        if status == 'delivered' then
            Access.notify(src, 'success', ('%d biler er levert til lageret.'):format(o.stored), cfg.short .. ' · Import')
        else
            Access.notify(src, 'error', reason or 'Importoppdraget feilet.', cfg.short .. ' · Import')
        end
    end
    broadcast(dealer)
end

local function spawn(model, coords, plate)
    local ok, netId, veh = pcall(qbx.spawnVehicle, { model = model, spawnSource = coords, props = { plate = plate } })
    if ok and veh and DoesEntityExist(veh) then return veh, netId end
    return nil
end

local function behind(coords, heading, distance)
    local rad = math.rad(heading)
    return vec3(coords.x + math.sin(rad) * distance, coords.y - math.cos(rad) * distance, coords.z)
end

-- ---------------------------------------------------------------------------
-- Bestilling
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilforhandler:order', function(src, cart)
    local player, dealer, cfg = Access.atApp(src)
    if not player then return { ok = false, error = 'Du har ikke tilgang.' } end
    if active[dealer] then return { ok = false, error = 'Et importoppdrag pågår allerede.' } end
    if type(cart) ~= 'table' or #cart < 1 or #cart > Config.Import.maxCars then
        return { ok = false, error = ('Velg mellom 1 og %d biler.'):format(Config.Import.maxCars) }
    end
    local models, cost = {}, 0
    for i = 1, #cart do
        local model = tostring(cart[i])
        if not Utils.Sells(dealer, model) then return { ok = false, error = 'Ugyldig bil i handlekurven.' } end
        models[#models + 1] = model
        cost = cost + Utils.ImportPrice(Config.vehicles[model].price)
    end
    if not Money.remove(dealer, cost, ('Import av %d biler'):format(#models)) then
        return { ok = false, error = 'Firmakontoen har ikke nok penger.' }
    end

    local name = Access.name(player)
    local id = MySQL.insert.await('INSERT INTO shift_bilforhandler_orders (dealer, citizenid, name, models, cost) VALUES (?, ?, ?, ?, ?)',
        { dealer, player.PlayerData.citizenid, name, json.encode(models), cost })
    local o = {
        id = id, dealer = dealer, owner = src, citizenid = player.PlayerData.citizenid, name = name,
        models = models, cargo = {}, cost = cost, stage = 'truck', unloaded = 0, stored = 0,
        createdAt = now(), deadline = now() + Config.Import.minutes * 60, lastSeen = now(),
    }
    active[dealer] = o

    local ts = cfg.import.truckSpawn
    local plate = ('IMP%05d'):format(id % 100000)
    o.plate = plate
    o.truck = spawn(Config.Import.truck, ts, plate)
    if not o.truck then
        removeVehicles(o)
        active[dealer] = nil
        Money.add(dealer, cost, 'Import avbrutt (refusjon)')
        MySQL.update('UPDATE shift_bilforhandler_orders SET status = ?, finished_at = NOW() WHERE id = ?', { 'cancelled', id })
        return { ok = false, error = 'Kunne ikke hente frem lastebilen. Pengene er tilbakeført.' }
    end
    Entity(o.truck).state:set('shiftImport', { dealer = dealer, id = id, role = 'truck' }, true)
    for _, emp in ipairs(Access.employees(dealer)) do
        exports.shift_vehiclekeys:GiveKeys(emp, o.truck, true)
    end
    broadcast(dealer)
    return { ok = true, id = id }
end)

lib.callback.register('shift_bilforhandler:cancelOrder', function(src)
    local player, dealer, _, _, boss = Access.atApp(src)
    local o = player and active[dealer]
    if not o then return { ok = false, error = 'Ingen aktiv import.' } end
    if o.citizenid ~= player.PlayerData.citizenid and not boss then return { ok = false, error = 'Bare den som bestilte eller en sjef kan avbryte.' } end
    finish(dealer, 'cancelled', ('%s avbrøt importen. Lasset er tapt.'):format(Access.name(player)))
    return { ok = true }
end)

-- ---------------------------------------------------------------------------
-- Underveis (klienten melder, serveren sjekker posisjonene selv)
-- ---------------------------------------------------------------------------
local function orderFor(src)
    local player, dealer = Access.employee(src)
    return player and active[dealer], dealer
end

-- Lastebilen er kjørt ut (spilleren har satt seg i den).
RegisterNetEvent('shift_bilforhandler:importStarted', function()
    local o, dealer = orderFor(source)
    if o and o.stage == 'truck' then o.stage = 'pickup' broadcast(dealer) end
end)

-- Lastebilen nærmer seg havna: hengeren med bilene settes ut, klar til å kobles på.
lib.callback.register('shift_bilforhandler:arrivePickup', function(src)
    local o, dealer = orderFor(src)
    if not o or (o.stage ~= 'pickup' and o.stage ~= 'truck') then return false end
    local cfg = Config.Dealerships[dealer]
    if #(GetEntityCoords(o.truck) - cfg.import.pickup.xyz) > 220.0 then return false end
    local p = cfg.import.trailerSpot or cfg.import.pickup
    o.trailer = spawn(Config.Import.trailer, p, o.plate)
    if not o.trailer then return false end
    Entity(o.trailer).state:set('shiftImport', { dealer = dealer, id = o.id, role = 'trailer' }, true)
    o.cargo = {}
    for i, model in ipairs(o.models) do o.cargo[i] = model end
    Entity(o.trailer).state:set('shiftCargo', o.cargo, true)
    o.stage = 'hitch'
    broadcast(dealer)
    return true
end)

-- Hengeren er koblet på lastebilen.
lib.callback.register('shift_bilforhandler:hitched', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'hitch' or not o.trailer then return false end
    if #(GetEntityCoords(o.trailer) - GetEntityCoords(o.truck)) > 16.0 then return false end
    o.stage = 'return'
    broadcast(dealer)
    return true
end)

-- Lastebilen står i den blå sirkelen ved butikken og spilleren trykker E:
-- alle bilene på hengeren settes rett på lager, og oppdraget er ferdig.
lib.callback.register('shift_bilforhandler:deliverAll', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'return' or not o.trailer then return { ok = false } end
    local cfg = Config.Dealerships[dealer]
    local ped = GetPlayerPed(src)
    if GetVehiclePedIsIn(ped, false) ~= o.truck then return { ok = false, error = 'Du må sitte i lastebilen.' } end
    if #(GetEntityCoords(o.truck) - cfg.import.delivery) > 8.0 then return { ok = false, error = 'Kjør inn i den blå sirkelen.' } end
    if #(GetEntityCoords(o.trailer) - GetEntityCoords(o.truck)) > 20.0 then return { ok = false, error = 'Hengeren er ikke med.' } end
    for _, model in ipairs(o.cargo) do Stock.add(dealer, model, 1) end
    o.stored, o.unloaded = #o.cargo, #o.cargo
    o.cargo = {}
    Entity(o.trailer).state:set('shiftCargo', o.cargo, true)
    finish(dealer, 'delivered')
    return { ok = true }
end)

lib.callback.register('shift_bilforhandler:arriveDelivery', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'return' then return false end
    local cfg = Config.Dealerships[dealer]
    if #(GetEntityCoords(o.trailer) - cfg.import.delivery) > Config.Import.deliveryRadius + 4.0 then return false end
    o.stage = 'unload'
    broadcast(dealer)
    return true
end)

lib.callback.register('shift_bilforhandler:unload', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'unload' or #o.cargo == 0 then return { ok = false } end
    local ped = GetPlayerPed(src)
    if #(GetEntityCoords(ped) - GetEntityCoords(o.trailer)) > 14.0 then return { ok = false, error = 'Du står for langt unna hengeren.' } end
    local model = table.remove(o.cargo, 1)
    Entity(o.trailer).state:set('shiftCargo', o.cargo, true)
    local heading = GetEntityHeading(o.trailer)
    local pos = behind(GetEntityCoords(o.trailer), heading, 12.0 + (o.unloaded % 2) * 1.0)
    local veh, netId = spawn(model, vec4(pos.x, pos.y, pos.z + 0.3, heading), Config.Import.plate)
    if not veh then
        table.insert(o.cargo, 1, model)
        Entity(o.trailer).state:set('shiftCargo', o.cargo, true)
        return { ok = false, error = 'Fikk ikke satt ned bilen. Prøv igjen.' }
    end
    Entity(veh).state:set('shiftImportCar', { dealer = dealer, order = o.id, model = model }, true)
    exports.shift_vehiclekeys:GiveKeys(src, veh, true)
    o.unloaded = o.unloaded + 1
    if #o.cargo == 0 then
        -- Alt er av hengeren: oppdraget er fullført, lastebilen hentes om litt.
        SetTimeout(8000, function() if active[dealer] == o then finish(dealer, 'delivered') end end)
    end
    broadcast(dealer)
    return { ok = true, netId = netId, name = Utils.VehicleName(model) }
end)

lib.callback.register('shift_bilforhandler:store', function(src, netId)
    local player, dealer, cfg = Access.employee(src)
    if not player then return { ok = false } end
    local veh = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return { ok = false } end
    local info = Entity(veh).state.shiftImportCar
    if not info or info.dealer ~= dealer then return { ok = false } end
    if #(GetEntityCoords(veh) - cfg.import.store) > Config.Import.storeRadius + 3.0 then return { ok = false, error = 'Kjør bilen helt inn i lagersonen.' } end
    Entity(veh).state:set('shiftImportCar', nil, true)
    DeleteEntity(veh)
    Stock.add(dealer, info.model, 1)
    MySQL.update('UPDATE shift_bilforhandler_orders SET stored = stored + 1 WHERE id = ?', { info.order })
    local o = active[dealer]
    if o and o.id == info.order then o.stored = o.stored + 1 end
    broadcast(dealer)
    return { ok = true, name = Utils.VehicleName(info.model), stock = Stock.count(dealer, info.model) }
end)

-- ---------------------------------------------------------------------------
-- Vakt: ødelagt, forlatt eller for sent = lasset er tapt
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        local any = next(active) ~= nil
        Wait(any and 2000 or 5000)
        for dealer, o in pairs(active) do
            if not DoesEntityExist(o.truck) or (o.trailer and not DoesEntityExist(o.trailer)) then
                finish(dealer, 'failed', 'Lastebilen eller hengeren forsvant. Lasset er tapt.')
            elseif GetVehicleEngineHealth(o.truck) < Config.Import.minEngine or GetEntityHealth(o.truck) <= 0 then
                finish(dealer, 'failed', 'Lastebilen ble ødelagt. Lasset er tapt.')
            elseif o.trailer and GetVehicleBodyHealth(o.trailer) < 100.0 then
                finish(dealer, 'failed', 'Hengeren ble ødelagt. Lasset er tapt.')
            elseif now() > o.deadline and not (o.stage == 'unload' and #o.cargo == 0) then
                finish(dealer, 'failed', 'Fristen gikk ut. Lasset er tapt.')
            else
                local truckPos = GetEntityCoords(o.truck)
                local near = false
                for _, src in ipairs(Access.employees(dealer)) do
                    local ped = GetPlayerPed(src)
                    if ped ~= 0 and #(GetEntityCoords(ped) - truckPos) <= Config.Import.abandonRadius then near = true break end
                end
                if near or o.stage == 'truck' then o.lastSeen = now() end
                if now() - o.lastSeen > Config.Import.abandonSeconds then
                    finish(dealer, 'failed', 'Lastebilen ble forlatt. Lasset er tapt.')
                end
            end
        end
    end
end)

-- Nye ansatte som logger inn under et oppdrag, får vite om det.
lib.callback.register('shift_bilforhandler:importState', function(src)
    local player, dealer = Access.employee(src)
    if not player then return nil end
    return Import.view(dealer), dealer
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for _, o in pairs(active) do removeVehicles(o) end
    GlobalState.shiftBfCargo = 0
end)
