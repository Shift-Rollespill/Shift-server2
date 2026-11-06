-- ---------------------------------------------------------------------------
-- shift_bilutleie – server
--
-- Leie:      tabletten (FruitOS) -> betal leie + depositum (bank/kontant) ->
--            bilen settes på en ledig parkeringsplass, nøkler i inventaret.
-- Levering:  hvor som helst: «Lever leiebil» på bilen (ox_target). Bilen
--            fjernes og depositumet kommer tilbake (minus skader).
-- Utløp:     tiden ute -> bilen fjernes når den står tom, depositumet beholdes.
-- Ødelagt:   bilen fjernes, depositumet beholdes.
-- Forsvunnet (restart o.l.): hentes gratis igjen ved tabletten.
-- ---------------------------------------------------------------------------

local RENTALS = 'shift_bilutleie_rentals'
local SPOTS = 'shift_bilutleie_spots'

local rentals = {}      -- [id] = rad fra databasen (bare aktive)
local spots = {}        -- liste { id, x, y, z, h }
local warned = {}       -- [id] = { [sekunder] = true }
local busy = {}         -- [src] = true mens en bestilling behandles

local function notify(src, text, kind)
    exports.qbx_core:Notify(src, text, kind or 'inform')
end

local function trim(s) return (tostring(s or ''):gsub('^%s+', ''):gsub('%s+$', '')) end

-- ---------------------------------------------------------------------------
-- Database
-- ---------------------------------------------------------------------------
CreateThread(function()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(50) NOT NULL,
            `model` VARCHAR(60) NOT NULL,
            `label` VARCHAR(80) NOT NULL,
            `plate` VARCHAR(8) NOT NULL,
            `days` INT NOT NULL,
            `price` INT NOT NULL,
            `deposit` INT NOT NULL,
            `payment` VARCHAR(10) NOT NULL,
            `started_at` INT NOT NULL,
            `expires_at` INT NOT NULL,
            `status` VARCHAR(16) NOT NULL DEFAULT 'active',
            `refund` INT NOT NULL DEFAULT 0,
            `ended_at` INT NULL,
            PRIMARY KEY (`id`),
            KEY `citizenid` (`citizenid`),
            KEY `status` (`status`)
        )
    ]]):format(RENTALS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `x` FLOAT NOT NULL, `y` FLOAT NOT NULL, `z` FLOAT NOT NULL, `h` FLOAT NOT NULL,
            PRIMARY KEY (`id`)
        )
    ]]):format(SPOTS))

    -- paid = 0: depositum som skal betales ut når spilleren logger inn (bilen
    -- ble levert automatisk fra garasjen mens spilleren var borte).
    MySQL.query.await(('ALTER TABLE `%s` ADD COLUMN IF NOT EXISTS `paid` TINYINT(1) NOT NULL DEFAULT 1'):format(RENTALS))

    for _, row in ipairs(MySQL.query.await(('SELECT * FROM `%s` WHERE status = ?'):format(RENTALS), { 'active' }) or {}) do
        rentals[row.id] = row
        EnsureGarageRow(row)
    end
    spots = MySQL.query.await(('SELECT * FROM `%s`'):format(SPOTS)) or {}
    local count = 0
    for _ in pairs(rentals) do count = count + 1 end
    print(('[shift_bilutleie] %d aktive leier, %d parkeringsplasser.'):format(count, #spots))
end)

-- Forteller spilleren om hen har en leiebil ute (klienten viser da «Lever
-- leiebil» i radialmenyen når hen står ved den; ellers sjekker den ingenting).
local function syncActive(citizenid)
    local player = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    if not player then return end
    -- Listen brukes til Escalera-seksjonen i radialmenyen (client/main.lua).
    local list = {}
    for _, rental in pairs(rentals) do
        if rental.citizenid == citizenid then
            list[#list + 1] = { id = rental.id, label = rental.label, plate = rental.plate }
        end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    TriggerClientEvent('shift_bilutleie:active', player.PlayerData.source, list)
end

RegisterNetEvent('shift_bilutleie:requestActive', function()
    local player = exports.qbx_core:GetPlayer(source)
    if player then syncActive(player.PlayerData.citizenid) end
end)

local function endRental(rental, status, refund, unpaid)
    rentals[rental.id] = nil
    warned[rental.id] = nil
    syncActive(rental.citizenid)
    MySQL.update(('UPDATE `%s` SET status = ?, refund = ?, ended_at = ?, paid = ? WHERE id = ?'):format(RENTALS),
        { status, refund or 0, os.time(), unpaid and 0 or 1, rental.id })
    -- Bilen fjernes fra garasjen/kjøretøylisten.
    MySQL.query('DELETE FROM player_vehicles WHERE plate = ?', { rental.plate })
end

-- ---------------------------------------------------------------------------
-- Garasje (shift_garages): leiebilen ligger som et vanlig kjøretøy i
-- player_vehicles mens leien varer, så den kan parkeres og hentes i garasjen.
-- Raden slettes når leien avsluttes.
-- ---------------------------------------------------------------------------
function EnsureGarageRow(rental)
    if MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1', { rental.plate }) then return true end
    -- Settes inn direkte (ikke via shift_vehicles), så ingen andre script kan
    -- stoppe det. shift_garages: ute (in_garage = 0), fullt drivstoff.
    local hash = joaat(rental.model)
    local props = { plate = rental.plate, model = hash, fuelLevel = 100.0, engineHealth = 1000.0, bodyHealth = 1000.0 }
    -- id settes selv (MAX + 1): player_vehicles.id har ikke AUTO_INCREMENT i
    -- databasen deres, så uten id feiler INSERT («Field 'id' doesn't have a default value»).
    local ok, id = pcall(MySQL.insert.await, [[
        INSERT INTO player_vehicles (id, license, citizenid, vehicle, hash, mods, plate, state, fuel, engine, body, in_garage)
        SELECT COALESCE(MAX(id), 0) + 1, (SELECT license FROM players WHERE citizenid = ?), ?, ?, ?, ?, ?, 0, 100, 1000, 1000, 0
        FROM player_vehicles
    ]], { rental.citizenid, rental.citizenid, rental.model, tostring(hash), json.encode(props), rental.plate })
    local exists = MySQL.scalar.await('SELECT id FROM player_vehicles WHERE plate = ? LIMIT 1', { rental.plate })
    if exists then id = exists end
    if not ok or not exists then
        print(('[shift_bilutleie] Kunne ikke legge %s i garasjelisten: %s'):format(rental.plate, tostring(id)))
        return false
    end
    print(('[shift_bilutleie] %s lagt i garasjelisten (player_vehicles id %s).'):format(rental.plate, id))
    return true
end

-- 'garage' | 'impound' | nil (ute / ukjent), og lagret skade.
local function garageStatus(rental)
    -- SELECT *: tåler at enkelte kolonner mangler i tabellen.
    local ok, row = pcall(MySQL.single.await, 'SELECT * FROM player_vehicles WHERE plate = ? LIMIT 1', { rental.plate })
    if not ok then print('[shift_bilutleie] Feil ved oppslag i player_vehicles: ' .. tostring(row)) return nil end
    if not row then return nil end
    if tonumber(row.impound) == 1 then return 'impound', row end
    if tonumber(row.in_garage) == 1 then return 'garage', row end
    return nil, row
end

local function conditionRefund(deposit, body, engine)
    body = math.max(0.0, math.min(1000.0, tonumber(body) or 1000.0))
    engine = math.max(0.0, math.min(1000.0, tonumber(engine) or 1000.0))
    local condition = math.min(body, engine) / 1000.0
    if condition >= 0.95 then return deposit end
    return math.floor(deposit * condition + 0.5)
end

-- ---------------------------------------------------------------------------
-- Hjelpere
-- ---------------------------------------------------------------------------
local function atRentalTablet(src)
    if GetResourceState('shift_fruitos') ~= 'started' then return false end
    return exports.shift_fruitos:PlayerHasApp(src, 'bilutleie') == true
end

local function findVehicle(model)
    if type(model) ~= 'string' then return nil end
    for _, vehicle in ipairs(Config.Vehicles) do
        if vehicle.model == model then return vehicle end
    end
end

local function depositFor(vehicle)
    return math.floor(tonumber(vehicle and vehicle.deposit) or Config.Deposit or 0)
end

local function playerByCitizen(citizenid)
    local player = exports.qbx_core:GetPlayerByCitizenId(citizenid)
    return player and player.PlayerData.source, player
end

-- Alle biler i verden etter skilt. Bygges én gang og deles av alle leiene i
-- samme runde, i stedet for at hver leie går gjennom alle bilene.
local function vehiclesByPlate()
    local map = {}
    for _, veh in ipairs(GetAllVehicles()) do
        map[trim(GetVehicleNumberPlateText(veh))] = veh
    end
    return map
end

-- Leiebilen i verden (finnes bare hvis noen er i nærheten / den ikke er fjernet).
-- byPlate (valgfri): ferdig oppslag fra vehiclesByPlate().
local function rentalEntity(rental, byPlate)
    if rental.entity and DoesEntityExist(rental.entity) and trim(GetVehicleNumberPlateText(rental.entity)) == rental.plate then
        return rental.entity
    end
    rental.entity = nil
    local veh = (byPlate or vehiclesByPlate())[rental.plate]
    if veh then rental.entity = veh end
    return veh
end

local function occupied(veh)
    for seat = -1, 6 do
        if GetPedInVehicleSeat(veh, seat) ~= 0 then return true end
    end
    return false
end

local function wrecked(veh)
    return GetVehicleEngineHealth(veh) <= -3900.0 or GetEntityHealth(veh) <= 0
end

local function removeVehicle(rental, veh)
    veh = veh or rentalEntity(rental)
    if veh and DoesEntityExist(veh) then
        -- Ellers kan qbx_core sette ut bilen igjen (persistens for eide biler).
        pcall(function() exports.qbx_core:DisablePersistence(veh) end)
        Entity(veh).state:set('bilutleie', nil, true)
        DeleteEntity(veh)
    end
    rental.entity = nil
    local src = playerByCitizen(rental.citizenid)
    if src and GetResourceState('shift_vehiclekeys') == 'started' then
        pcall(function() exports.shift_vehiclekeys:RemoveKeysByPlate(src, rental.plate, true) end)
    end
end

local function tagVehicle(rental, veh)
    rental.entity = veh
    if Entity(veh).state.bilutleie then return end
    Entity(veh).state:set('bilutleie', {
        id = rental.id, citizenid = rental.citizenid, label = rental.label, plate = rental.plate,
        deposit = rental.deposit, expires = rental.expires_at
    }, true)
end

local function rentalByPlate(plate)
    plate = trim(plate):upper()
    for _, rental in pairs(rentals) do
        if rental.plate == plate then return rental end
    end
end

local function activeFor(citizenid)
    local list = {}
    for _, rental in pairs(rentals) do
        if rental.citizenid == citizenid then list[#list + 1] = rental end
    end
    table.sort(list, function(a, b) return a.id < b.id end)
    return list
end

-- Ledig parkeringsplass nærmest punktet (innen Config.SpotRadius).
local function freeSpot(near)
    local vehicles = {}
    for _, veh in ipairs(GetAllVehicles()) do vehicles[#vehicles + 1] = GetEntityCoords(veh) end
    local clear = (Config.SpotClearance or 2.5) ^ 2
    local best, bestDist
    for _, spot in ipairs(spots) do
        local p = vec3(spot.x, spot.y, spot.z)
        local d = #(p - near)
        if d <= (Config.SpotRadius or 150.0) and (not bestDist or d < bestDist) then
            local free = true
            for _, v in ipairs(vehicles) do
                local dx, dy, dz = v.x - p.x, v.y - p.y, v.z - p.z
                if dx * dx + dy * dy + dz * dz < clear then free = false break end
            end
            if free then best, bestDist = spot, d end
        end
    end
    return best
end

local function anySpotNear(near)
    for _, spot in ipairs(spots) do
        if #(vec3(spot.x, spot.y, spot.z) - near) <= (Config.SpotRadius or 150.0) then return true end
    end
    return false
end

local function newPlate()
    -- Norsk skilt: «LI 12345» (prefiks, mellomrom, tall; 8 tegn totalt).
    local prefix = (Config.PlatePrefix or 'LI'):upper():sub(1, 5)
    local digits = 8 - #prefix - 1
    for _ = 1, 50 do
        local plate = ('%s %0' .. digits .. 'd'):format(prefix, math.random(math.floor(10 ^ (digits - 1)), math.floor(10 ^ digits - 1)))
        local taken = false
        for _, rental in pairs(rentals) do if rental.plate == plate then taken = true break end end
        if not taken then
            taken = MySQL.scalar.await('SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1', { plate }) ~= nil
        end
        if not taken then return plate end
    end
end

-- Setter ut bilen på plassen, gir nøkler og viser veien.
local function spawnRental(src, rental, spot)
    -- Skiltet settes her og ikke via props: qbx_core gir eierklienten bare 1 s
    -- til å sette det, og rekker ikke klienten å laste modellen (sjeldnere
    -- biler som ingot) feiler alle tre forsøkene.
    local ok, netId, veh = pcall(qbx.spawnVehicle, {
        model = rental.model,
        spawnSource = vec4(spot.x, spot.y, spot.z, spot.h)
    })
    if not ok or not netId or not veh or not DoesEntityExist(veh) then
        print(('[shift_bilutleie] Kunne ikke sette ut %s: %s'):format(rental.model, tostring(netId)))
        return false
    end
    local deadline, nextSet = GetGameTimer() + 10000, 0
    while trim(GetVehicleNumberPlateText(veh)):upper() ~= rental.plate do
        if not DoesEntityExist(veh) or GetGameTimer() > deadline then
            print(('[shift_bilutleie] Fikk ikke satt skiltet %s på %s'):format(rental.plate, rental.model))
            removeVehicle(rental, veh)
            return false
        end
        if GetGameTimer() >= nextSet then
            SetVehicleNumberPlateText(veh, rental.plate)
            nextSet = GetGameTimer() + 1000
        end
        Wait(100)
    end
    SetVehicleDoorsLocked(veh, 1)
    tagVehicle(rental, veh)
    MySQL.update('UPDATE player_vehicles SET in_garage = 0, state = 0 WHERE plate = ?', { rental.plate })
    if GetResourceState('shift_vehiclekeys') == 'started' then
        pcall(function() exports.shift_vehiclekeys:GiveKeys(src, veh, false, rental.label) end)
    end
    TriggerClientEvent('shift_bilutleie:spawned', src, netId, vec3(spot.x, spot.y, spot.z))
    return true
end

local function publicRental(rental)
    local present = rentalEntity(rental) ~= nil
    return {
        id = rental.id, model = rental.model, label = rental.label, plate = rental.plate,
        expiresIn = math.max(0, rental.expires_at - os.time()),
        deposit = rental.deposit,
        present = present,
        where = present and 'world' or garageStatus(rental) or 'missing'
    }
end

-- ---------------------------------------------------------------------------
-- Bilbilder: kun fra Vehicle Studio (jg-vehiclestudio). Uten bilde vises plassholder.
-- ---------------------------------------------------------------------------
local function studioImage(model)
    if GetResourceState('jg-vehiclestudio') ~= 'started' then return nil end
    local ok, url = pcall(function() return exports['jg-vehiclestudio']:getImage(model) end)
    if ok and type(url) == 'string' and url ~= '' then return url end
end

-- Bildeadressene huskes i 10 minutter, så hver åpning av tabletten slipper
-- et export-kall per bil.
local imageCache, imageCacheAt = {}, 0
local function imageFor(vehicle)
    if type(vehicle.image) == 'string' and vehicle.image ~= '' then return vehicle.image end
    local now = os.time()
    if now - imageCacheAt > 600 then imageCache, imageCacheAt = {}, now end
    local model = vehicle.model:lower()
    local cached = imageCache[model]
    if cached == nil then
        cached = studioImage(model) or false
        imageCache[model] = cached
    end
    return cached or nil
end

-- Bildene til ventebildet på tablettene (hentes én gang per spiller).
lib.callback.register('shift_bilutleie:images', function()
    local list = {}
    for _, vehicle in ipairs(Config.Vehicles) do list[vehicle.model] = imageFor(vehicle) end
    return list
end)

-- ---------------------------------------------------------------------------
-- Callbacks fra appen
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilutleie:getData', function(src)
    if not atRentalTablet(src) then return { ok = false, message = 'Du må stå ved utleietabletten.' } end
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return { ok = false } end
    local vehicles = {}
    for _, vehicle in ipairs(Config.Vehicles) do
        vehicles[#vehicles + 1] = {
            model = vehicle.model,
            label = vehicle.label or vehicle.model,
            price = vehicle.price,
            deposit = depositFor(vehicle),
            image = imageFor(vehicle)
        }
    end
    local mine = {}
    for _, rental in ipairs(activeFor(player.PlayerData.citizenid)) do mine[#mine + 1] = publicRental(rental) end
    local money = player.PlayerData.money or {}
    return {
        ok = true, brand = Config.Brand, brandSub = Config.BrandSub, text = Config.Text,
        priceFormat = Config.PriceFormat, maxDays = Config.MaxDays, vehicles = vehicles,
        balance = { bank = math.floor(money.bank or 0), cash = math.floor(money.cash or 0) },
        rentals = mine
    }
end)

lib.callback.register('shift_bilutleie:rent', function(src, model, days, payment)
    if busy[src] then return { ok = false, message = 'Vent litt …' } end
    if not atRentalTablet(src) then return { ok = false, message = 'Du må stå ved utleietabletten.' } end
    local player = exports.qbx_core:GetPlayer(src)
    local vehicle = findVehicle(model)
    days = math.floor(tonumber(days) or 0)
    if not player or not vehicle or days < 1 or days > Config.MaxDays then
        return { ok = false, message = 'Ugyldig bestilling.' }
    end
    if payment ~= 'bank' and payment ~= 'cash' then payment = 'bank' end

    local citizenid = player.PlayerData.citizenid
    if #activeFor(citizenid) >= (Config.MaxActiveRentals or 1) then
        return { ok = false, message = 'Du har allerede en leiebil. Lever den før du leier en ny.' }
    end

    local here = GetEntityCoords(GetPlayerPed(src))
    if not anySpotNear(here) then
        return { ok = false, message = 'Ingen parkeringsplasser er satt opp her ennå (/utleieplass).' }
    end
    local spot = freeSpot(here)
    if not spot then return { ok = false, message = 'Alle parkeringsplassene er opptatt. Prøv igjen om litt.' } end

    local price = math.floor(vehicle.price * days)
    local deposit = depositFor(vehicle)
    local total = price + deposit
    local balance = (player.PlayerData.money or {})[payment] or 0
    if balance < total then
        return { ok = false, message = ('Du har ikke nok %s (%s kr trengs).'):format(payment == 'bank' and 'på konto' or 'kontanter', total) }
    end

    busy[src] = true
    local plate = newPlate()
    if not plate or not player.Functions.RemoveMoney(payment, total, 'bilutleie') then
        busy[src] = nil
        return { ok = false, message = 'Betalingen gikk ikke gjennom.' }
    end

    local now = os.time()
    local rental = {
        citizenid = citizenid, model = vehicle.model, label = vehicle.label or vehicle.model, plate = plate,
        days = days, price = price, deposit = deposit, payment = payment,
        started_at = now, expires_at = now + days * (Config.DaySeconds or 86400), status = 'active'
    }
    rental.id = MySQL.insert.await(([[INSERT INTO `%s`
        (citizenid, model, label, plate, days, price, deposit, payment, started_at, expires_at, status)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')]]):format(RENTALS),
        { citizenid, rental.model, rental.label, plate, days, price, deposit, payment, rental.started_at, rental.expires_at })
    if not rental.id then
        player.Functions.AddMoney(payment, total, 'bilutleie-refusjon')
        busy[src] = nil
        return { ok = false, message = 'Noe gikk galt. Pengene er betalt tilbake.' }
    end
    rentals[rental.id] = rental
    EnsureGarageRow(rental)

    if not spawnRental(src, rental, spot) then
        player.Functions.AddMoney(payment, total, 'bilutleie-refusjon')
        endRental(rental, 'failed', total)
        busy[src] = nil
        return { ok = false, message = 'Bilen kunne ikke settes ut. Pengene er betalt tilbake.' }
    end
    busy[src] = nil
    syncActive(citizenid)
    return { ok = true, message = ('Bilen står på parkeringen (%s). Se GPS-en.'):format(plate) }
end)

-- Hent leiebilen igjen (forsvant ved restart o.l.).
lib.callback.register('shift_bilutleie:retrieve', function(src, id)
    if not atRentalTablet(src) then return { ok = false, message = 'Du må stå ved utleietabletten.' } end
    local player = exports.qbx_core:GetPlayer(src)
    local rental = rentals[tonumber(id) or -1]
    if not player or not rental or rental.citizenid ~= player.PlayerData.citizenid then return { ok = false } end
    if rentalEntity(rental) then return { ok = false, message = 'Bilen finnes allerede. Trykk «Vis på kart».' } end
    local where = garageStatus(rental)
    if where == 'garage' then return { ok = false, message = 'Bilen står i garasjen din. Hent den der.' } end
    if where == 'impound' then return { ok = false, message = 'Bilen er tauet inn. Hent den på tomten.' } end
    local spot = freeSpot(GetEntityCoords(GetPlayerPed(src)))
    if not spot then return { ok = false, message = 'Ingen ledig parkeringsplass her.' } end
    if not spawnRental(src, rental, spot) then return { ok = false, message = 'Bilen kunne ikke settes ut.' } end
    return { ok = true, message = 'Bilen står på parkeringen. Se GPS-en.' }
end)

-- Info til velkomstboksen (hentes fra serveren, så den alltid stemmer).
lib.callback.register('shift_bilutleie:info', function(src, id)
    local player = exports.qbx_core:GetPlayer(src)
    local rental = rentals[tonumber(id) or -1]
    if not player or not rental or rental.citizenid ~= player.PlayerData.citizenid then return nil end
    return {
        label = rental.label, plate = rental.plate, deposit = rental.deposit,
        expiresIn = math.max(0, rental.expires_at - os.time())
    }
end)

lib.callback.register('shift_bilutleie:locate', function(src, id)
    local player = exports.qbx_core:GetPlayer(src)
    local rental = rentals[tonumber(id) or -1]
    if not player or not rental or rental.citizenid ~= player.PlayerData.citizenid then return nil end
    local veh = rentalEntity(rental)
    return veh and GetEntityCoords(veh) or nil
end)

-- ---------------------------------------------------------------------------
-- Levering (ox_target på bilen, hvor som helst)
-- ---------------------------------------------------------------------------
lib.callback.register('shift_bilutleie:return', function(src, netId)
    local player = exports.qbx_core:GetPlayer(src)
    local veh = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not player or not veh or veh == 0 or not DoesEntityExist(veh) then return { ok = false } end
    local state = Entity(veh).state.bilutleie
    local rental = state and rentals[state.id]
    if not rental or rental.citizenid ~= player.PlayerData.citizenid then
        return { ok = false, message = 'Dette er ikke din leiebil.' }
    end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(veh)) > 6.0 then return { ok = false } end
    if occupied(veh) then return { ok = false, message = 'Alle må gå ut av bilen først.' } end

    -- Skader: depositumet reduseres etter hvor skadet bilen er (karosseri/motor).
    local refund
    if wrecked(veh) then
        refund = 0
    else
        local body = math.max(0.0, math.min(1000.0, GetVehicleBodyHealth(veh)))
        local engine = math.max(0.0, math.min(1000.0, GetVehicleEngineHealth(veh)))
        local condition = math.min(body, engine) / 1000.0
        refund = math.floor(rental.deposit * condition + 0.5)
        if condition >= 0.95 then refund = rental.deposit end
    end

    removeVehicle(rental, veh)
    if refund > 0 then player.Functions.AddMoney('bank', refund, 'bilutleie-depositum') end
    endRental(rental, 'returned', refund)
    if refund >= rental.deposit then
        return { ok = true, message = ('Leiebilen er levert. Depositumet (%s kr) er satt inn på kontoen.'):format(refund) }
    end
    return { ok = true, message = ('Leiebilen er levert. Du får %s av %s kr i depositum tilbake på grunn av skader.'):format(refund, rental.deposit) }
end)

-- Hentet ut av garasjen: merk bilen som leiebil igjen («Lever leiebil» osv.).
RegisterNetEvent('shift_bilutleie:tag', function(netId)
    local src = source
    local veh = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return end
    local rental = rentalByPlate(GetVehicleNumberPlateText(veh))
    local player = exports.qbx_core:GetPlayer(src)
    if not rental or not player or rental.citizenid ~= player.PlayerData.citizenid then return end
    tagVehicle(rental, veh)
end)

-- Depositum fra biler som ble levert automatisk fra garasjen mens spilleren
-- var logget ut, betales ut ved innlogging.
local function payPending(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    local rows = MySQL.query.await(('SELECT id, refund, plate FROM `%s` WHERE citizenid = ? AND paid = 0'):format(RENTALS), { player.PlayerData.citizenid }) or {}
    for _, row in ipairs(rows) do
        local claimed = MySQL.update.await(('UPDATE `%s` SET paid = 1 WHERE id = ? AND paid = 0'):format(RENTALS), { row.id })
        if claimed == 1 and row.refund > 0 then
            player.Functions.AddMoney('bank', row.refund, 'bilutleie-depositum')
            notify(src, ('Leiebilen (%s) ble levert fra garasjen mens du var borte. %s kr i depositum er satt inn.'):format(row.plate, row.refund), 'success')
        end
    end
end

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local src = type(player) == 'table' and player.PlayerData and player.PlayerData.source
    if src then SetTimeout(3000, function()
        payPending(src)
        syncActive(player.PlayerData.citizenid)
    end) end
end)

-- ---------------------------------------------------------------------------
-- Utløp, varsler og ødelagte biler (sjekkes hvert halve minutt)
-- ---------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(30000)
        local now = os.time()
        local byPlate = nil   -- bygges bare hvis en leie mangler bilen sin
        for _, rental in pairs(rentals) do
            local left = rental.expires_at - now
            local src = playerByCitizen(rental.citizenid)
            local veh = rental.entity and DoesEntityExist(rental.entity) and rental.entity or nil
            if not veh then
                byPlate = byPlate or vehiclesByPlate()
                veh = rentalEntity(rental, byPlate)
            end
            if veh then tagVehicle(rental, veh) end

            if veh and wrecked(veh) and not occupied(veh) then
                removeVehicle(rental, veh)
                endRental(rental, 'destroyed', 0)
                if src then notify(src, 'Leiebilen ble ødelagt. Depositumet er beholdt.', 'error') end
            elseif left <= 0 and not veh and garageStatus(rental) == 'garage' then
                -- Står i garasjen når tiden er ute: levert automatisk, depositumet
                -- tilbake (minus lagrede skader). Betales ut nå, eller ved innlogging.
                local _, row = garageStatus(rental)
                local refund = conditionRefund(rental.deposit, row and row.body, row and row.engine)
                local player = src and exports.qbx_core:GetPlayer(src)
                if player and refund > 0 then player.Functions.AddMoney('bank', refund, 'bilutleie-depositum') end
                endRental(rental, 'returned', refund, not player and refund > 0)
                if src then notify(src, ('Leietiden er ute. Leiebilen i garasjen er levert, og %s kr i depositum er satt inn.'):format(refund), 'success') end
            elseif left <= 0 then
                if veh and occupied(veh) then
                    if src and not (warned[rental.id] or {})[0] then
                        warned[rental.id] = warned[rental.id] or {}
                        warned[rental.id][0] = true
                        notify(src, 'Leietiden er ute. Parker leiebilen; den hentes når den står tom.', 'error')
                    end
                else
                    removeVehicle(rental, veh)
                    endRental(rental, 'expired', 0)
                    if src then notify(src, 'Leietiden er ute, og leiebilen er hentet. Depositumet er beholdt.', 'error') end
                end
            elseif src then
                for _, before in ipairs(Config.WarnBefore or {}) do
                    warned[rental.id] = warned[rental.id] or {}
                    if left <= before and not warned[rental.id][before] then
                        warned[rental.id][before] = true
                        notify(src, ('Leiebilen (%s) må leveres om %d minutter. Velg «Lever leiebil» på bilen.'):format(rental.plate, math.ceil(left / 60)), 'warning')
                        break
                    end
                end
            end
        end
    end
end)

-- ---------------------------------------------------------------------------
-- /utleieplass: parkeringsplassene der leiebilene settes ut (admin).
-- Kommandoen er begrenset: krever ACE «command.utleieplass» (group.admin har
-- vanligvis «command»).
-- ---------------------------------------------------------------------------
RegisterCommand('utleieplass', function(src, args)
    if src == 0 then return end
    local ped = GetPlayerPed(src)
    local sub = args[1]
    local pos = GetEntityCoords(ped)

    if sub == 'fjern' then
        local best, bestDist
        for i, spot in ipairs(spots) do
            local d = #(vec3(spot.x, spot.y, spot.z) - pos)
            if d < 4.0 and (not bestDist or d < bestDist) then best, bestDist = i, d end
        end
        if not best then return notify(src, 'Ingen parkeringsplass innen 4 m.', 'error') end
        MySQL.query(('DELETE FROM `%s` WHERE id = ?'):format(SPOTS), { spots[best].id })
        table.remove(spots, best)
        notify(src, 'Parkeringsplassen er fjernet.', 'success')
    elseif sub == 'vis' then
        TriggerClientEvent('shift_bilutleie:showSpots', src, spots)
    else
        local veh = GetVehiclePedIsIn(ped, false)
        local entity = veh ~= 0 and veh or ped
        local c, h = GetEntityCoords(entity), GetEntityHeading(entity)
        local id = MySQL.insert.await(('INSERT INTO `%s` (x, y, z, h) VALUES (?, ?, ?, ?)'):format(SPOTS), { c.x, c.y, c.z, h })
        spots[#spots + 1] = { id = id, x = c.x, y = c.y, z = c.z, h = h }
        notify(src, ('Parkeringsplass %d lagret%s.'):format(#spots, veh == 0 and ' (sitt i en bil for riktig retning)' or ''), 'success')
        TriggerClientEvent('shift_bilutleie:showSpots', src, spots)
    end
end, true)

-- Serverkonsoll: «bilutleiestatus» viser aktive leier og om de ligger i garasjelisten.
RegisterCommand('bilutleiestatus', function(src)
    if src ~= 0 then return end
    local count = 0
    for _, rental in pairs(rentals) do
        count = count + 1
        local where, row = garageStatus(rental)
        if not row then
            -- Prøv å legge den inn nå (feilen skrives ut i konsollen).
            EnsureGarageRow(rental)
            where, row = garageStatus(rental)
        end
        print(('[shift_bilutleie] #%d %s %s (%s): %s, %s, %d min igjen'):format(
            rental.id, rental.plate, rental.model, rental.citizenid,
            rentalEntity(rental) and 'i verden' or (where or 'ikke i verden'),
            row and 'i garasjelisten' or 'MANGLER i garasjelisten',
            math.floor((rental.expires_at - os.time()) / 60)))
        if row then
            print(('    player_vehicles: id=%s citizenid=%s vehicle=%s hash=%s state=%s in_garage=%s garage_id=%s impound=%s job=%s gang=%s'):format(
                tostring(row.id), tostring(row.citizenid), tostring(row.vehicle), tostring(row.hash), tostring(row.state),
                tostring(row.in_garage), tostring(row.garage_id), tostring(row.impound), tostring(row.job_vehicle), tostring(row.gang_vehicle)))
        else
            local raw = MySQL.query.await('SELECT id, plate, citizenid FROM player_vehicles WHERE plate LIKE ?', { '%' .. rental.plate .. '%' })
            print('    oppslag på skiltet: ' .. json.encode(raw or {}))
        end
    end
    if count == 0 then print('[shift_bilutleie] Ingen aktive leier.') end
end, true)
