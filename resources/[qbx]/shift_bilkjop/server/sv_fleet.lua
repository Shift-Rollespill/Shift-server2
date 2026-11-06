-- Felles tjenestebiler (flåten) og garasjen på ansattparkeringene.
-- Sjefen kjøper biler til etaten i bilkjøp-appen. I garasjen kan alle på vakt med tilgang ta ut
-- en ledig bil; den er da «ute» for alle andre til den parkeres igjen. Egne biler (leie, lån og
-- kjøpte) som står i samme garasje vises under «Mine» og tas ut/parkeres her i stedet for i jg.
local fleetTable = "shift_bilkjop_fleet"
local outVehicles = {} -- [fleetId] = entity

CreateThread(function()
    exports.oxmysql:execute(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `dealer` VARCHAR(64) NOT NULL,
            `vehicle` VARCHAR(64) NOT NULL,
            `label` VARCHAR(128) NOT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `props` LONGTEXT DEFAULT NULL,
            `fuel` FLOAT NOT NULL DEFAULT 100,
            `engine` FLOAT NOT NULL DEFAULT 1000,
            `body` FLOAT NOT NULL DEFAULT 1000,
            `status` VARCHAR(16) NOT NULL DEFAULT 'inne',
            `taken_by` VARCHAR(64) DEFAULT NULL,
            `taken_name` VARCHAR(128) DEFAULT NULL,
            `taken_at` INT DEFAULT NULL,
            `bought_by` VARCHAR(128) DEFAULT NULL,
            `bought_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `idx_dealer` (`dealer`),
            UNIQUE KEY `uq_plate` (`plate`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]]):format(fleetTable))
end)

-- ---------------------------------------------------------------------------
-- Hjelpere
-- ---------------------------------------------------------------------------
local function trim(value) return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")) end

local function fullName(Player)
    local c = Player.PlayerData.charinfo or {}
    return trim((c.firstname or "") .. " " .. (c.lastname or ""))
end

-- «Kari Nordmann» -> «K. Nordmann», som på kortet.
local function shortName(name)
    local first, last = tostring(name or ""):match("^(%S+)%s+(.+)$")
    if not first then return name end
    return first:sub(1, 1) .. ". " .. last
end

local function percent(value, max)
    return math.max(0, math.min(100, math.floor((tonumber(value) or max) / max * 100 + 0.5)))
end

local function fleetPrice(dealerKey, vehicle)
    if vehicle.fleetPrice then return vehicle.fleetPrice end
    local permission = Config.Permissions[vehicle.perms] or {}
    local mode = vehicle.mode or permission.mode or "buy"
    return mode == "rent" and vehicle.price * (Config.FleetRentMultiplier or 20) or vehicle.price
end

-- Etaten (forhandlernøkkelen) spilleren hører til, ut fra jobben.
local function dealerFor(playerData)
    for key, laptop in pairs(Config.Laptops) do
        if Config.Fleet[key] and laptop.job == playerData.job.name then return key end
    end
end

local function isFleetBoss(src, playerData, dealerKey)
    local laptop = Config.Laptops[dealerKey]
    if not laptop or playerData.job.name ~= laptop.job then return false end
    if GetResourceState("shift_management") == "started" then
        local ok, allowed = pcall(function() return exports.shift_management:HasBossPermission(src, "vehicles") end)
        if ok and allowed then return true end
    end
    return playerData.job.isboss == true or Bilkjop.getGradeLevel(playerData.job) >= (Config.AdminMinGrade or 4)
end

local function mayDrive(playerData, vehicle)
    return Bilkjop.canUsePermission(vehicle.perms, playerData) or Bilkjop.hasVehicleAccess(playerData, vehicle.vehicle)
end

-- Spiller på vakt i etaten som eier garasjen. Gir Player, dealerKey og fleet-oppsettet.
local function garageMember(src)
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end
    local job = Player.PlayerData.job
    if not job or not job.onduty then return end
    local dealerKey = dealerFor(Player.PlayerData)
    if not dealerKey then return end
    return Player, dealerKey, Config.Fleet[dealerKey]
end

-- Nærmeste garasjepunkt innenfor maxDistance.
local function nearestPoint(src, fleet, maxDistance)
    local pos = GetEntityCoords(GetPlayerPed(src))
    local best, bestDistance
    for index, point in ipairs(fleet.points) do
        local distance = #(pos - point.coords)
        if distance <= maxDistance and (not bestDistance or distance < bestDistance) then
            best, bestDistance = index, distance
        end
    end
    return best and fleet.points[best] or nil
end

local function freeSpawn(point)
    local vehicles = GetAllVehicles()
    for _, spawn in ipairs(point.spawns) do
        local free = true
        for i = 1, #vehicles do
            if #(GetEntityCoords(vehicles[i]) - vec3(spawn.x, spawn.y, spawn.z)) < 3.0 then
                free = false
                break
            end
        end
        if free then return spawn end
    end
end

local function decodeProps(raw)
    if type(raw) ~= "string" or raw == "" then return {} end
    local ok, props = pcall(json.decode, raw)
    return ok and type(props) == "table" and props or {}
end

-- Lager bilen ved spawnpunktet, gir nøkkel og sier fra til klienten om drivstoff/skade.
local function spawnFor(src, model, label, plate, spawn, props, condition, fleetId)
    props = props or {}
    props.plate = plate
    local ok, netId, veh = pcall(qbx.spawnVehicle, { model = model, spawnSource = spawn, props = props })
    if not ok or not veh or not DoesEntityExist(veh) then
        print(("[shift_bilkjop] Kunne ikke lage %s (%s): %s"):format(model, plate, tostring(netId)))
        return nil
    end
    if fleetId then Entity(veh).state:set("shiftFleet", fleetId, true) end
    pcall(function() exports.shift_vehiclekeys:GiveKeys(src, veh, true, label) end)
    TriggerClientEvent("shift_bilkjop:garage:spawned", src, netId, condition)
    return veh
end

-- ---------------------------------------------------------------------------
-- Bilkjøp-appen: sjefen ser antall i flåten og kan kjøpe flere.
-- ---------------------------------------------------------------------------
Bilkjop.getFleetContext = function(src, dealerKey, cb)
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or not Config.Fleet[dealerKey] or not Config.Vehicles[dealerKey] then return cb(nil) end

    exports.oxmysql:query(("SELECT vehicle, COUNT(*) AS n FROM `%s` WHERE dealer = ? GROUP BY vehicle"):format(fleetTable), { dealerKey }, function(rows)
        local counts, prices = {}, {}
        for _, row in ipairs(rows or {}) do counts[row.vehicle] = tonumber(row.n) or 0 end
        for _, vehicle in ipairs(Config.Vehicles[dealerKey].vehicles) do
            if vehicle.perms ~= "phs" then prices[vehicle.vehicle] = fleetPrice(dealerKey, vehicle) end
        end

        local boss = isFleetBoss(src, Player.PlayerData, dealerKey)
        local balance
        if boss then
            local society = Bilkjop.societyName(Config.Vehicles[dealerKey], Player.PlayerData)
            local okBalance, value = pcall(function() return exports["qb-banking"]:GetAccountBalance(society) end)
            balance = okBalance and tonumber(value) or nil
        end
        cb({ label = Config.Fleet[dealerKey].label, counts = counts, prices = prices, boss = boss, balance = balance })
    end)
end

local buying = {}
RegisterNetEvent("shift_bilkjop:buyFleet", function(dealerKey, vehicleModel)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or type(dealerKey) ~= "string" or type(vehicleModel) ~= "string" then return end
    if not Bilkjop.atDealerMachine(src, dealerKey) then return Bilkjop.purchaseResult(src, false, "Kjøp gjøres fra en PC med bilkjøp.") end

    local dealer, vehicle = Bilkjop.getVehicleConfig(dealerKey, vehicleModel)
    if not dealer or not vehicle or vehicle.perms == "phs" or not Config.Fleet[dealerKey] then
        return Bilkjop.purchaseResult(src, false, "Denne bilen kan ikke kjøpes til flåten.")
    end
    if not isFleetBoss(src, Player.PlayerData, dealerKey) then
        return Bilkjop.purchaseResult(src, false, "Bare sjefen kan kjøpe biler til flåten.")
    end
    if buying[src] then return end
    buying[src] = true

    local price = fleetPrice(dealerKey, vehicle)
    local society = Bilkjop.societyName(dealer, Player.PlayerData)
    local okBalance, balance = pcall(function() return exports["qb-banking"]:GetAccountBalance(society) end)
    if not okBalance or (tonumber(balance) or 0) < price then
        buying[src] = nil
        return Bilkjop.purchaseResult(src, false, "Etaten har ikke nok penger på kontoen.")
    end

    local okRemove, removed = pcall(function() return exports["qb-banking"]:RemoveMoney(society, price, ("Flåtebil: %s"):format(vehicle.label)) end)
    if not okRemove or removed == false then
        buying[src] = nil
        return Bilkjop.purchaseResult(src, false, "Betalingen fra etatens konto feilet.")
    end

    local function insert(tries)
        local plate = Bilkjop.generatePlate()
        exports.oxmysql:scalar("SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1", { plate }, function(taken)
            if taken and tries > 0 then return insert(tries - 1) end
            exports.oxmysql:insert(("INSERT INTO `%s` (dealer, vehicle, label, plate, bought_by, bought_at) VALUES (?, ?, ?, ?, ?, ?)"):format(fleetTable), {
                dealerKey, vehicle.vehicle, vehicle.label, plate, fullName(Player), os.time()
            }, function(id)
                if not id and tries > 0 then return insert(tries - 1) end
                buying[src] = nil
                if not id then
                    pcall(function() exports["qb-banking"]:AddMoney(society, price, "Flåtebil: refusjon") end)
                    return Bilkjop.purchaseResult(src, false, "Bilen kunne ikke lagres i flåten.")
                end
                Bilkjop.notify(src, ("%s (%s) er lagt til i flåten."):format(vehicle.label, plate), "success")
                Bilkjop.purchaseResult(src, true, ("%s er kjøpt til flåten."):format(vehicle.label))
            end)
        end)
    end
    insert(3)
end)

-- ---------------------------------------------------------------------------
-- Garasjen
-- ---------------------------------------------------------------------------
lib.callback.register("shift_bilkjop:garage:list", function(src)
    local Player, dealerKey, fleet = garageMember(src)
    if not Player then return { error = "Bare ansatte på vakt kan bruke garasjen." } end
    local playerData = Player.PlayerData
    local citizenid = playerData.citizenid
    local images = Bilkjop.getVehicleImages()
    local list = {}

    local fleetRows = MySQL.query.await(("SELECT id, vehicle, label, plate, fuel, engine, body, status, taken_by, taken_name, taken_at FROM `%s` WHERE dealer = ? ORDER BY label, id"):format(fleetTable), { dealerKey }) or {}
    for _, row in ipairs(fleetRows) do
        local _, vehicle = Bilkjop.getVehicleConfig(dealerKey, row.vehicle)
        list[#list + 1] = {
            kind = "fleet", id = row.id, vehicle = row.vehicle, label = row.label, plate = row.plate,
            status = row.status, takenBy = row.taken_name and shortName(row.taken_name) or nil, mine = row.taken_by == citizenid,
            takenAt = row.taken_at, allowed = vehicle ~= nil and mayDrive(playerData, vehicle),
            fuel = percent(row.fuel, 100), engine = percent(row.engine, 1000), body = percent(row.body, 1000),
            image = images[row.vehicle]
        }
    end

    local tags = {}
    for _, row in ipairs(MySQL.query.await("SELECT plate FROM shift_bilkjop_rentals WHERE citizenid = ? AND status = 'active'", { citizenid }) or {}) do tags[row.plate] = "Leie" end
    for _, row in ipairs(MySQL.query.await("SELECT plate FROM shift_bilkjop_loans WHERE citizenid = ? AND status = 'active'", { citizenid }) or {}) do tags[row.plate] = "Lån" end

    local own = MySQL.query.await("SELECT id, vehicle, plate, in_garage, fuel, engine, body FROM player_vehicles WHERE citizenid = ? AND garage_id = ?", { citizenid, fleet.garage }) or {}
    for _, row in ipairs(own) do
        local _, vehicle = Bilkjop.getVehicleConfig(dealerKey, row.vehicle)
        list[#list + 1] = {
            kind = "own", id = row.id, vehicle = row.vehicle, label = vehicle and vehicle.label or row.vehicle, plate = row.plate,
            status = tonumber(row.in_garage) == 1 and "inne" or "ute", tag = tags[row.plate] or "Eid", mine = true, allowed = true,
            fuel = percent(row.fuel, 100), engine = percent(row.engine, 1000), body = percent(row.body, 1000),
            image = images[row.vehicle]
        }
    end

    return { label = fleet.label, subtitle = fleet.subtitle, vehicles = list }
end)

local busy = {}
lib.callback.register("shift_bilkjop:garage:takeOut", function(src, kind, id)
    local Player, dealerKey, fleet = garageMember(src)
    if not Player then return false, "Bare ansatte på vakt kan bruke garasjen." end
    id = tonumber(id)
    if not id or (kind ~= "fleet" and kind ~= "own") then return false, "Ugyldig kjøretøy." end
    local point = nearestPoint(src, fleet, (Config.FleetOpenDistance or 2.5) + 3.0)
    if not point then return false, "Du står for langt unna garasjen." end
    if busy[src] then return false, "Vent litt." end
    busy[src] = true

    local spawn = freeSpawn(point)
    if not spawn then busy[src] = nil return false, "Alle parkeringsplassene er opptatt." end

    local citizenid = Player.PlayerData.citizenid
    if kind == "fleet" then
        local row = MySQL.single.await(("SELECT * FROM `%s` WHERE id = ? AND dealer = ?"):format(fleetTable), { id, dealerKey })
        local vehicle
        if row then vehicle = select(2, Bilkjop.getVehicleConfig(dealerKey, row.vehicle)) end
        if not row or not vehicle then busy[src] = nil return false, "Fant ikke bilen." end
        if not mayDrive(Player.PlayerData, vehicle) then busy[src] = nil return false, "Du har ikke tilgang til denne bilen." end

        -- Atomisk: bare én kan ta ut samme bil.
        local changed = MySQL.update.await(("UPDATE `%s` SET status = 'ute', taken_by = ?, taken_name = ?, taken_at = ? WHERE id = ? AND status = 'inne'"):format(fleetTable), {
            citizenid, fullName(Player), os.time(), id
        })
        if (tonumber(changed) or 0) == 0 then busy[src] = nil return false, "Noen har akkurat tatt ut denne bilen." end

        local veh = spawnFor(src, row.vehicle, row.label, row.plate, spawn, decodeProps(row.props), { fuel = row.fuel, engine = row.engine, body = row.body }, row.id)
        busy[src] = nil
        if not veh then
            MySQL.update.await(("UPDATE `%s` SET status = 'inne', taken_by = NULL, taken_name = NULL, taken_at = NULL WHERE id = ?"):format(fleetTable), { id })
            return false, "Bilen kunne ikke hentes ut."
        end
        outVehicles[row.id] = veh
        return true, ("%s (%s) står klar."):format(row.label, row.plate)
    end

    local row = MySQL.single.await("SELECT id, vehicle, plate, mods, fuel, engine, body FROM player_vehicles WHERE id = ? AND citizenid = ? AND garage_id = ? AND in_garage = 1", { id, citizenid, fleet.garage })
    if not row then busy[src] = nil return false, "Bilen står ikke i garasjen." end
    local changed = MySQL.update.await("UPDATE player_vehicles SET in_garage = 0 WHERE id = ? AND in_garage = 1", { id })
    if (tonumber(changed) or 0) == 0 then busy[src] = nil return false, "Bilen står ikke i garasjen." end

    local _, vehicle = Bilkjop.getVehicleConfig(dealerKey, row.vehicle)
    local veh = spawnFor(src, row.vehicle, vehicle and vehicle.label, row.plate, spawn, decodeProps(row.mods), { fuel = row.fuel, engine = row.engine, body = row.body })
    busy[src] = nil
    if not veh then
        MySQL.update.await("UPDATE player_vehicles SET in_garage = 1 WHERE id = ?", { id })
        return false, "Bilen kunne ikke hentes ut."
    end
    return true, ("%s (%s) står klar."):format(vehicle and vehicle.label or row.vehicle, row.plate)
end)

-- Parker: flåtebil -> inne igjen, egen bil -> i garasjen (som jg gjorde her før).
local function num(value, min, max, default)
    value = tonumber(value)
    if not value or value ~= value then return default end
    return math.max(min, math.min(max, value))
end

lib.callback.register("shift_bilkjop:garage:park", function(src, netId, data)
    local Player, dealerKey, fleet = garageMember(src)
    if not Player then return false, "Bare ansatte på vakt kan parkere her." end
    data = type(data) == "table" and data or {}
    local veh = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    local ped = GetPlayerPed(src)
    if not veh or veh == 0 or not DoesEntityExist(veh) or GetVehiclePedIsIn(ped, false) ~= veh or GetPedInVehicleSeat(veh, -1) ~= ped then
        return false, "Du må sitte bak rattet."
    end
    if not nearestPoint(src, fleet, (Config.FleetParkDistance or 14.0) + 2.0) then return false, "Du er for langt unna garasjen." end

    local fuel = num(data.fuel, 0, 100, 100)
    local engine = num(data.engine, 0, 1000, 1000)
    local body = num(data.body, 0, 1000, 1000)
    local props = type(data.props) == "table" and json.encode(data.props) or nil
    if props and #props > 30000 then props = nil end
    local plate = trim(GetVehicleNumberPlateText(veh))

    local fleetId = tonumber(Entity(veh).state.shiftFleet)
    if fleetId then
        local changed = MySQL.update.await(("UPDATE `%s` SET status = 'inne', taken_by = NULL, taken_name = NULL, taken_at = NULL, fuel = ?, engine = ?, body = ?, props = COALESCE(?, props) WHERE id = ? AND dealer = ?"):format(fleetTable), {
            fuel, engine, body, props, fleetId, dealerKey
        })
        if (tonumber(changed) or 0) == 0 then return false, "Denne tjenestebilen hører til en annen garasje." end
        outVehicles[fleetId] = nil
    else
        local row = MySQL.single.await("SELECT id FROM player_vehicles WHERE plate = ? AND citizenid = ? LIMIT 1", { plate, Player.PlayerData.citizenid })
        if not row then return false, "Her kan du bare parkere egne biler og tjenestebiler." end
        MySQL.update.await("UPDATE player_vehicles SET in_garage = 1, garage_id = ?, garage = ?, fuel = ?, engine = ?, body = ?, mods = COALESCE(?, mods) WHERE id = ?", {
            fleet.garage, fleet.garage, fuel, engine, body, props, row.id
        })
    end

    pcall(function() exports.shift_vehiclekeys:RemoveKeysByPlate(src, plate, true) end)
    DeleteEntity(veh)
    if not fleetId then Bilkjop.sweepLoans(plate) end
    return true, "Kjøretøyet er parkert."
end)

-- ---------------------------------------------------------------------------
-- Biler som er borte (ødelagt, slettet eller serveren har restartet) går inn igjen.
-- ---------------------------------------------------------------------------
local function returnLostVehicles()
    local rows = MySQL.query.await(("SELECT id FROM `%s` WHERE status = 'ute'"):format(fleetTable)) or {}
    if #rows == 0 then return end

    -- Etter en restart av ressursen finnes bilene kanskje fortsatt: knytt dem til igjen.
    local alive = {}
    for _, veh in ipairs(GetAllVehicles()) do
        local id = tonumber(Entity(veh).state.shiftFleet)
        if id then alive[id] = veh end
    end

    for _, row in ipairs(rows) do
        local veh = outVehicles[row.id] or alive[row.id]
        if veh and DoesEntityExist(veh) and GetVehicleEngineHealth(veh) > -3999.0 then
            outVehicles[row.id] = veh
        else
            outVehicles[row.id] = nil
            MySQL.update.await(("UPDATE `%s` SET status = 'inne', taken_by = NULL, taken_name = NULL, taken_at = NULL WHERE id = ? AND status = 'ute'"):format(fleetTable), { row.id })
        end
    end
end

CreateThread(function()
    Wait(3000)
    while true do
        local ok, err = pcall(returnLostVehicles)
        if not ok then print("[shift_bilkjop] Flåtesjekk feilet: " .. tostring(err)) end
        Wait(30000)
    end
end)
