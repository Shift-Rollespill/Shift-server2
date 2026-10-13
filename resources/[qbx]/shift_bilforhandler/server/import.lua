-- Import: bestill 1–6 biler i appen -> lastebil (gbvoyager) ved butikken -> kjør til
-- havna, der står hengeren (tr2) ferdig lastet med bilene -> rygg inn til den, den
-- kobles på -> kjør tilbake og rygg hengeren inn på parkeringsfeltet ved butikken
-- -> E: bilene som står på hengeren, går på lager, og oppdraget er ferdig.
--
-- Bilene er låst til plassen sin på hengeren (Config.TrailerSlots). Det er klienten
-- som eier bilen som fester den (AttachEntityToEntity finnes bare på klienten).
--
-- Lastebilen og bilene har samme skilt (IMP + ordrenummer). Den som bestilte får én
-- nøkkel som virker på alt, og den tas bort når oppdraget er over.

Import = {}
local active = {}   -- [dealer] = ordre

local STAGE_LABEL = {
    truck = 'Hent lastebilen', pickup = 'Kjører til havna', transport = 'Kjører lasset hjem',
}

local function now() return os.time() end

local function netOf(entity)
    return entity and DoesEntityExist(entity) and NetworkGetNetworkIdFromEntity(entity) or nil
end

local function health(entity, body)
    if not entity or not DoesEntityExist(entity) then return 100 end
    local value = body and GetVehicleBodyHealth(entity) or GetVehicleEngineHealth(entity)
    return math.max(0, math.min(100, math.floor(value / 10)))
end

local function carStatus(car)
    if car.stored then return 'stored' end
    if car.lost then return 'lost' end
    if not car.entity then return 'waiting' end
    return 'loaded'
end

--- Det appen og klientene trenger å vite.
function Import.view(dealer)
    local o = active[dealer]
    if not o then return nil end
    local cfg = Config.Dealerships[dealer]
    local cars, counts = {}, { loaded = 0, stored = 0, lost = 0, waiting = 0 }
    for i, car in ipairs(o.cars) do
        local status = carStatus(car)
        counts[status] = counts[status] + 1
        cars[i] = { model = car.model, name = Utils.VehicleName(car.model), image = VehicleImage and VehicleImage(car.model), status = status, slot = car.slot, net = not car.stored and netOf(car.entity) or nil }
    end
    return {
        id = o.id, dealer = dealer, stage = o.stage, stageLabel = STAGE_LABEL[o.stage],
        owner = o.name, ownerSrc = o.owner, createdAt = o.createdAt, cost = o.cost, plate = o.plate,
        cars = cars, total = #o.cars, loaded = counts.loaded, stored = counts.stored, lost = counts.lost,
        waiting = counts.waiting,
        secondsLeft = math.max(0, o.deadline - now()),
        truck = netOf(o.truck), trailer = netOf(o.trailer), trailerReady = o.trailer ~= nil,
        truckHealth = health(o.truck), trailerHealth = health(o.trailer, true),
        trailerSpot = cfg.import.trailer, park = cfg.import.park,
    }
end

local function broadcast(dealer)
    local view = Import.view(dealer)
    for _, src in ipairs(Access.employees(dealer)) do
        TriggerClientEvent('shift_bilforhandler:importUpdate', src, dealer, view)
    end
    Sales.announce(dealer)
end

local function removeVehicles(o, cars)
    for _, e in ipairs({ o.truck, o.trailer }) do
        if e and DoesEntityExist(e) then DeleteEntity(e) end
    end
    if cars then
        for _, car in ipairs(o.cars) do
            if car.entity and not car.stored and DoesEntityExist(car.entity) then DeleteEntity(car.entity) end
        end
    end
end

local function finish(dealer, status, reason)
    local o = active[dealer]
    if not o then return end
    active[dealer] = nil
    -- Feilet: lastebil, henger og bilene som ikke er på lager forsvinner.
    removeVehicles(o, status ~= 'delivered')
    local stored = 0
    for _, car in ipairs(o.cars) do if car.stored then stored = stored + 1 end end
    MySQL.update('UPDATE shift_bilforhandler_orders SET status = ?, stored = ?, finished_at = NOW() WHERE id = ?', { status, stored, o.id })
    if GetPlayerName(o.owner) then pcall(function() exports.shift_vehiclekeys:RemoveKeysByPlate(o.owner, o.plate, true) end) end
    local cfg = Config.Dealerships[dealer]
    for _, src in ipairs(Access.employees(dealer)) do
        if status == 'delivered' then
            Access.notify(src, 'success', ('Importen er ferdig: %d av %d biler på lager. Lastebilen er levert tilbake.'):format(stored, #o.cars), cfg.short .. ' · Import')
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

local function vehicleNear(coords, radius, except)
    for _, veh in ipairs(GetAllVehicles()) do
        if veh ~= except and #(GetEntityCoords(veh) - coords) <= radius then return true end
    end
    return false
end

local function checkDone(dealer)
    local o = active[dealer]
    if not o then return end
    for _, car in ipairs(o.cars) do
        if not car.stored and not car.lost then return end
    end
    -- Alle bilene er på lager (eller tapt): lastebilen hentes om litt.
    SetTimeout(5000, function() if active[dealer] == o then finish(dealer, 'delivered') end end)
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

    -- Lastebilplassen må være fri (ingen penger trekkes ellers).
    local ts = cfg.import.truckSpawn
    if vehicleNear(ts.xyz, Config.Import.clearRadius) then
        return { ok = false, error = 'Lastebilplassen er opptatt. Flytt kjøretøyet som står der, og prøv igjen.' }
    end

    if not Money.remove(dealer, cost, ('Import av %d biler'):format(#models)) then
        return { ok = false, error = 'Firmakontoen har ikke nok penger.' }
    end

    local name = Access.name(player)
    local id = MySQL.insert.await('INSERT INTO shift_bilforhandler_orders (dealer, citizenid, name, models, cost) VALUES (?, ?, ?, ?, ?)',
        { dealer, player.PlayerData.citizenid, name, json.encode(models), cost })
    local cars = {}
    for i, model in ipairs(models) do cars[i] = { model = model, slot = i } end
    local o = {
        id = id, dealer = dealer, owner = src, citizenid = player.PlayerData.citizenid, name = name,
        cars = cars, cost = cost, stage = 'truck', plate = ('IMP%05d'):format(id % 100000),
        createdAt = now(), deadline = now() + Config.Import.minutes * 60, lastSeen = now(),
    }
    active[dealer] = o

    o.truck = spawn(Config.Import.truck, ts, o.plate)
    if not o.truck then
        active[dealer] = nil
        Money.add(dealer, cost, 'Import avbrutt (refusjon)')
        MySQL.update('UPDATE shift_bilforhandler_orders SET status = ?, finished_at = NOW() WHERE id = ?', { 'cancelled', id })
        return { ok = false, error = 'Kunne ikke hente frem lastebilen. Pengene er tilbakeført.' }
    end
    Entity(o.truck).state:set('shiftImport', { dealer = dealer, id = id, role = 'truck' }, true)
    -- Én nøkkel (skiltet) virker på lastebilen og alle bilene i ordren.
    exports.shift_vehiclekeys:GiveKeys(src, o.truck, true, ('Import #%d'):format(id))
    broadcast(dealer)
    return { ok = true, id = id }
end)

lib.callback.register('shift_bilforhandler:cancelOrder', function(src)
    local player, dealer, _, _, boss = Access.atApp(src)
    local o = player and active[dealer]
    if not o then return { ok = false, error = 'Ingen aktiv import.' } end
    if o.citizenid ~= player.PlayerData.citizenid and not boss then return { ok = false, error = 'Bare den som bestilte eller en sjef kan avbryte.' } end
    finish(dealer, 'cancelled', ('%s avbrøt importen. Bilene som ikke er på lager, er tapt.'):format(Access.name(player)))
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

-- Lastebilen nærmer seg havna: hengeren med bilene settes ut (en spiller må være i
-- nærheten for at kjøretøyene skal få en eier). Bilene henger fryst over hengeren til
-- klienten som eier dem, har festet dem på plassen sin.
lib.callback.register('shift_bilforhandler:nearTrailer', function(src)
    local o, dealer = orderFor(src)
    if not o or o.trailer or o.spawning or (o.stage ~= 'pickup' and o.stage ~= 'truck') then return { ok = false } end
    local spot = Config.Dealerships[dealer].import.trailer
    if not o.truck or not DoesEntityExist(o.truck) or #(GetEntityCoords(o.truck) - spot.xyz) > Config.Import.spawnDistance + 30.0 then return { ok = false } end
    if vehicleNear(spot.xyz, Config.Import.clearRadius + 4.0, o.truck) then return { ok = false, busy = true } end
    o.spawning = true
    CreateThread(function()
        local trailer = spawn(Config.Import.trailer, spot, o.plate)
        if active[dealer] ~= o then if trailer then DeleteEntity(trailer) end return end
        o.spawning = false
        if not trailer then return end
        o.trailer = trailer
        FreezeEntityPosition(trailer, false)
        Entity(trailer).state:set('shiftImport', { dealer = dealer, id = o.id, role = 'trailer' }, true)
        for i, car in ipairs(o.cars) do
            local p = spot.xyz + vec3(0.0, 0.0, 6.0 + i * 3.0)
            local veh = spawn(car.model, vec4(p.x, p.y, p.z, spot.w), o.plate)
            if active[dealer] ~= o then if veh then DeleteEntity(veh) end return end
            if veh then
                car.entity = veh
                FreezeEntityPosition(veh, true)
                Entity(veh).state:set('shiftImportCar', { dealer = dealer, order = o.id, model = car.model, slot = car.slot }, true)
            else
                car.lost = true
            end
        end
        broadcast(dealer)
    end)
    return { ok = true }
end)

-- Lastebilen er koblet til hengeren.
lib.callback.register('shift_bilforhandler:hooked', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'pickup' or not o.trailer then return false end
    if #(GetEntityCoords(o.truck) - GetEntityCoords(o.trailer)) > 20.0 then return false end
    o.stage = 'transport'
    broadcast(dealer)
    return true
end)

-- Hengeren er rygget inn på parkeringsfeltet og står riktig (klienten viser feltet
-- og sjekker nøyaktig; serveren sjekker grovt at den står der). Bilene som står på
-- hengeren, går på lager, og oppdraget er ferdig.
lib.callback.register('shift_bilforhandler:park', function(src)
    local o, dealer = orderFor(src)
    if not o or o.stage ~= 'transport' or not o.trailer or not DoesEntityExist(o.trailer) or o.parked then return { ok = false } end
    local spot = Config.Dealerships[dealer].import.park
    local pos = GetEntityCoords(o.trailer)
    local diff = math.abs((GetEntityHeading(o.trailer) - spot.w + 180.0) % 360.0 - 180.0)
    if #(vec3(pos.x, pos.y, 0.0) - vec3(spot.x, spot.y, 0.0)) > 9.0 or diff > Config.Parking.heading + 5.0 then
        return { ok = false, error = 'Hengeren står ikke på parkeringsfeltet.' }
    end
    if #GetEntityVelocity(o.trailer) > 1.0 then return { ok = false, error = 'Stå helt stille.' } end
    o.parked = true
    local stored = 0
    for _, car in ipairs(o.cars) do
        if car.entity and not car.lost and not car.stored and DoesEntityExist(car.entity) then
            car.stored = true
            stored = stored + 1
            Stock.add(dealer, car.model, 1)
            Entity(car.entity).state:set('shiftImportCar', nil, true)
            DeleteEntity(car.entity)
        end
    end
    MySQL.update('UPDATE shift_bilforhandler_orders SET stored = ? WHERE id = ?', { stored, o.id })
    broadcast(dealer)
    -- Sjåføren går ut før lastebilen og hengeren hentes.
    SetTimeout(4000, function() if active[dealer] == o then finish(dealer, 'delivered') end end)
    return { ok = true, stored = stored, total = #o.cars }
end)

-- ---------------------------------------------------------------------------
-- Vakt: ødelagt lastebil/henger, forlatt eller for sent = det som ikke er på lager, er tapt
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        local any = next(active) ~= nil
        Wait(any and 2000 or 5000)
        for dealer, o in pairs(active) do
            local cfg = Config.Dealerships[dealer]
            -- Biler som er borte (kjørt i sjøen og ryddet bort o.l.) er tapt.
            local changed = false
            for _, car in ipairs(o.cars) do
                if car.entity and not car.stored and not car.lost and not DoesEntityExist(car.entity) then car.lost = true changed = true end
            end
            if changed then checkDone(dealer) broadcast(dealer) end

            if not DoesEntityExist(o.truck) or (o.trailer and not DoesEntityExist(o.trailer)) then
                finish(dealer, 'failed', 'Lastebilen eller hengeren forsvant. Bilene som ikke er på lager, er tapt.')
            elseif GetVehicleEngineHealth(o.truck) < Config.Import.minEngine or GetEntityHealth(o.truck) <= 0 then
                finish(dealer, 'failed', 'Lastebilen ble ødelagt. Bilene som ikke er på lager, er tapt.')
            elseif o.trailer and GetVehicleBodyHealth(o.trailer) < 100.0 then
                finish(dealer, 'failed', 'Hengeren ble ødelagt. Bilene som ikke er på lager, er tapt.')
            elseif now() > o.deadline then
                finish(dealer, 'failed', 'Fristen gikk ut. Bilene som ikke er på lager, er tapt.')
            else
                local truckPos = GetEntityCoords(o.truck)
                -- Står lastebilen ved butikken, er den ikke forlatt.
                local near = o.stage == 'truck' or #(truckPos - cfg.area.coords) <= cfg.area.radius
                if not near then
                    for _, src in ipairs(Access.employees(dealer)) do
                        local ped = GetPlayerPed(src)
                        if ped ~= 0 and #(GetEntityCoords(ped) - truckPos) <= Config.Import.abandonRadius then near = true break end
                    end
                end
                if near then o.lastSeen = now() end
                if now() - o.lastSeen > Config.Import.abandonSeconds then
                    finish(dealer, 'failed', 'Lastebilen ble forlatt. Bilene som ikke er på lager, er tapt.')
                end
            end
        end
    end
end)

-- Posisjonen til lastebilen til alle ansatte (blipen på kartet), også når den er
-- for langt unna til at klienten ser den selv.
CreateThread(function()
    while true do
        Wait(2000)
        for dealer, o in pairs(active) do
            if o.truck and DoesEntityExist(o.truck) then
                local p = GetEntityCoords(o.truck)
                local pos = { x = p.x, y = p.y, z = p.z, h = GetEntityHeading(o.truck) }
                for _, src in ipairs(Access.employees(dealer)) do
                    TriggerClientEvent('shift_bilforhandler:importPos', src, o.id, pos)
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
    for _, o in pairs(active) do removeVehicles(o, true) end
end)
