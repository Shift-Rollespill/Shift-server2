local QBCore = exports['qb-core']:GetCoreObject()
local accessFile = "access.json"
local accessStore = {}
local rentalsTable = "shift_bilkjop_rentals"

-- ---------------------------------------------------------------------------
-- Kjøretøybilder (uz_AutoShot)
-- uz_AutoShot lagrer bilder i shots/vehicles/<modell>.png og laster dem opp til
-- FiveManage; image-index.json peker "vehicles/<modell>.png" -> CDN-URL.
-- ---------------------------------------------------------------------------
local photoIndexCache = nil
local photoIndexLoadedAt = 0

local function photoResource()
    return (Config.VehicleImageProvider and Config.VehicleImageProvider.resource) or "uz_AutoShot"
end

local function getPhotoIndex()
    if photoIndexCache and os.time() - photoIndexLoadedAt < 60 then return photoIndexCache end
    local raw = LoadResourceFile(photoResource(), "image-index.json")
    local ok, data = pcall(json.decode, raw or "{}")
    photoIndexCache = ok and type(data) == "table" and data or {}
    photoIndexLoadedAt = os.time()
    return photoIndexCache
end

local function allDealerModels()
    local models, seen = {}, {}
    for _, laptop in pairs(Config.Laptops or {}) do
        for _, vehicle in ipairs(laptop.vehicles or {}) do
            local model = type(vehicle.vehicle) == "string" and vehicle.vehicle:lower()
            if model and not seen[model] then
                seen[model] = true
                models[#models + 1] = model
            end
        end
    end
    table.sort(models)
    return models
end

local function getVehicleImages()
    local images = {}
    if Config.VehicleImageProvider and Config.VehicleImageProvider.enabled == false then return images end
    local index = getPhotoIndex()
    for _, model in ipairs(allDealerModels()) do
        local url = index["vehicles/" .. model .. ".png"] or index["vehicles/" .. model .. ".webp"] or index["vehicles/" .. model .. ".jpg"]
        if type(url) == "string" and url ~= "" then images[model] = url end
    end
    return images
end

-- Et bilde regnes som tatt når det finnes i indeksen, eller ligger på disk og
-- venter på opplasting (da skal det ikke fotograferes på nytt).
local function getMissingPhotoModels()
    local index = getPhotoIndex()
    local missing = {}
    for _, model in ipairs(allDealerModels()) do
        local key = "vehicles/" .. model .. ".png"
        if not index[key] and not (Config.VehicleImages and Config.VehicleImages[model]) then
            local file = LoadResourceFile(photoResource(), "shots/" .. key)
            if not file or #file <= 32 then missing[#missing + 1] = model end
        end
    end
    return missing
end

local function canTakePhotos(src)
    return src and src > 0 and IsPlayerAceAllowed(tostring(src), "command.bilkjopfoto")
end

local function startPhotoCapture(src, models)
    if #models == 0 then
        TriggerClientEvent("shift_bilkjop:notify", src, "Alle kjøretøy i bilkjøpet har allerede bilde.", "success")
        return
    end
    TriggerClientEvent("shift_bilkjop:capturePhotos", src, models)
end

local function remindAboutMissingPhotos(src)
    local auto = Config.AutoPhotos or {}
    if auto.enabled == false or GetResourceState(photoResource()) ~= "started" or not canTakePhotos(src) then return end
    local missing = getMissingPhotoModels()
    if #missing == 0 then return end
    if auto.autoStart then
        startPhotoCapture(src, missing)
    else
        TriggerClientEvent("shift_bilkjop:notify", src, ("%d kjøretøy i bilkjøpet mangler bilde. Skriv /bilkjopfoto for å fotografere dem automatisk."):format(#missing), "primary")
    end
end

RegisterCommand("bilkjopfoto", function(src, args)
    if src == 0 then
        local missing = getMissingPhotoModels()
        print(("[shift_bilkjop] %d kjøretøy mangler bilde: %s"):format(#missing, table.concat(missing, ", ")))
        return
    end
    if GetResourceState(photoResource()) ~= "started" then
        TriggerClientEvent("shift_bilkjop:notify", src, photoResource() .. " kjører ikke.", "error")
        return
    end
    -- /bilkjopfoto        -> bare manglende bilder
    -- /bilkjopfoto alle   -> ta alle på nytt
    -- /bilkjopfoto modell -> én bestemt modell
    local arg = args[1] and args[1]:lower()
    local models
    if arg == "alle" then
        models = allDealerModels()
    elseif arg then
        models = { arg }
    else
        models = getMissingPhotoModels()
    end
    startPhotoCapture(src, models)
end, true)

AddEventHandler("QBCore:Server:OnPlayerLoaded", function()
    local src = source
    SetTimeout(20000, function() remindAboutMissingPhotos(src) end)
end)

AddEventHandler("onResourceStart", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    SetTimeout(5000, function()
        if GetResourceState(photoResource()) ~= "started" then return end
        local missing = getMissingPhotoModels()
        if #missing > 0 then
            print(("[shift_bilkjop] %d kjøretøy mangler bilde. En admin kan kjøre /bilkjopfoto i spillet."):format(#missing))
        end
        for _, playerId in ipairs(GetPlayers()) do remindAboutMissingPhotos(tonumber(playerId)) end
    end)
end)

local function loadAccessStore()
    local raw = LoadResourceFile(GetCurrentResourceName(), accessFile)
    if raw and raw ~= "" then
        accessStore = json.decode(raw) or {}
    end
end

local function saveAccessStore()
    SaveResourceFile(GetCurrentResourceName(), accessFile, json.encode(accessStore), -1)
end

local function migrateAccessStore()
    local changed = false

    for _, record in pairs(accessStore) do
        if record.categories and record.categories.ueh ~= nil and record.categories.spesial == nil then
            record.categories.spesial = record.categories.ueh
            record.categories.ueh = nil
            changed = true
        end
    end

    if changed then
        saveAccessStore()
    end
end

loadAccessStore()
migrateAccessStore()

CreateThread(function()
    exports.oxmysql:execute(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `citizenid` VARCHAR(64) NOT NULL,
            `dealer` VARCHAR(64) NOT NULL,
            `vehicle` VARCHAR(64) NOT NULL,
            `label` VARCHAR(128) NOT NULL,
            `type` VARCHAR(64) DEFAULT NULL,
            `plate` VARCHAR(16) NOT NULL,
            `price` INT NOT NULL DEFAULT 0,
            `started_at` INT NOT NULL,
            `ended_at` INT DEFAULT NULL,
            `last_charge` INT NOT NULL,
            `status` VARCHAR(24) NOT NULL DEFAULT 'active',
            PRIMARY KEY (`id`),
            KEY `idx_citizenid_status` (`citizenid`, `status`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]):format(rentalsTable))
end)

local function notify(src, message, notifyType)
    TriggerClientEvent("shift_bilkjop:notify", src, message, notifyType or "primary")
end

local function purchaseResult(src, success, message)
    TriggerClientEvent("shift_bilkjop:purchaseResult", src, success == true, message)
end

local function societyName(dealer, playerData)
    if dealer.society then return dealer.society end
    if dealer.groupType == "gang" and playerData and playerData.job then
        return playerData.job.name
    end
    return dealer.group
end

local function addSocietyMoney(dealer, amount, playerData)
    local society = societyName(dealer, playerData)
    if not society or society == false or amount <= 0 then return end

    local ok, result = pcall(function()
        return exports["qb-banking"]:AddMoney(society, amount)
    end)

    if not ok or result == false then
        print(("[shift_bilkjop] Kunne ikke legge %s kr til society '%s'."):format(amount, society))
    end
end

local function addPhonePayment(src, citizenid, amount, title, content)
    if GetResourceState("lb-phone") ~= "started" then return end

    local function addTransaction(row)
        if row and row.phone_number then
            exports.oxmysql:insert("INSERT INTO phone_wallet_transactions (phone_number, amount, company) VALUES (?, ?, ?)", {
                row.phone_number,
                -amount,
                title
            })
            TriggerClientEvent("phone:wallet:addTransaction", src, {
                amount = -amount,
                company = title,
                timestamp = os.time()
            })
        end

        TriggerClientEvent("shift_bilkjop:phoneNotify", src, content)
    end

    exports.oxmysql:single("SELECT phone_number FROM phone_last_phone WHERE id = ? LIMIT 1", {
        citizenid
    }, function(row)
        if row and row.phone_number then
            addTransaction(row)
            return
        end

        exports.oxmysql:single("SELECT phone_number FROM phone_phones WHERE owner_id = ? ORDER BY last_seen DESC LIMIT 1", {
            citizenid
        }, addTransaction)
    end)
end

local function generateNorwegianPlate()
    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local plate = ""

    if math.random(1, 10) > 8 then
        local elbilPrefixes = { "EL", "EK", "EV", "EB", "EC", "ED" }
        plate = elbilPrefixes[math.random(1, #elbilPrefixes)]
    else
        for _ = 1, 2 do
            local randomIndex = math.random(1, #letters)
            plate = plate .. letters:sub(randomIndex, randomIndex)
        end
    end

    plate = plate .. " " .. string.format("%05d", math.random(0, 99999))
    return plate
end

local function getGradeLevel(groupData)
    if not groupData or not groupData.grade then return 0 end

    if type(groupData.grade) == "table" then
        return groupData.grade.level or groupData.grade.grade or 0
    end

    return groupData.grade or 0
end

local function hasGroupAccess(playerData, group, groupType)
    if group == false then return true end
    if not playerData then return false end

    if groupType == "gang" then
        if playerData.gang and playerData.gang.name == group then return true end
        local stored = accessStore[playerData.citizenid]
        return stored and stored.departments and stored.departments[group] == true
    end

    return playerData.job and playerData.job.name == group
end

local function getPlayerRank(playerData, groupType)
    if groupType == "gang" then
        return getGradeLevel(playerData.gang)
    end

    return getGradeLevel(playerData.job)
end

local function isAccessAdmin(playerData)
    if not playerData or not playerData.job or playerData.job.name ~= 'police' then return false end
    if GetResourceState('shift_management') == 'started' then
        return exports.shift_management:HasBossPermission(playerData.source, 'vehicles')
    end
    return getGradeLevel(playerData.job) >= (Config.AdminMinGrade or 4)
end

local function canEditAccessTarget(actor, cid)
    local target = exports.qbx_core:GetPlayerByCitizenId(cid) or exports.qbx_core:GetOfflinePlayer(cid)
    return target and cid ~= actor.citizenid and target.PlayerData.job.name == actor.job.name
        and getGradeLevel(target.PlayerData.job) < getGradeLevel(actor.job)
end

local function isDepartmentAdmin(playerData)
    if not playerData or not playerData.citizenid then return false end
    if GetResourceState('shift_management') == 'started' and not exports.shift_management:HasBossPermission(playerData.source, 'vehicles') then return false end
    local stored = accessStore[playerData.citizenid]
    return stored and stored.departmentAdmins and next(stored.departmentAdmins) ~= nil
end

local function getAdminDepartments(playerData)
    if isAccessAdmin(playerData) then
        local departments = {}
        for key in pairs(Config.DepartmentAdminGroups or {}) do
            departments[key] = true
        end
        return departments
    end

    local stored = playerData and accessStore[playerData.citizenid]
    return stored and stored.departmentAdmins or {}
end

local function getDefaultAccess(playerData)
    local grade = getGradeLevel(playerData.job)
    local access = {}

    for key, permission in pairs(Config.Permissions or {}) do
        if permission.default == true
            or (permission.exactGrade ~= nil and grade == permission.exactGrade)
            or (permission.minGrade ~= nil and grade >= permission.minGrade) then
            access[key] = true
        end
    end

    return access
end

local function getEffectiveAccess(playerData)
    local stored = accessStore[playerData.citizenid]
    local access = getDefaultAccess(playerData)

    if stored and stored.categories then
        for key, value in pairs(stored.categories) do
            local permission = Config.Permissions and Config.Permissions[key]
            if permission and permission.assignable == true then
                access[key] = value == true
            end
        end
    end

    return access
end

local function getVehicleAccess(playerData)
    local stored = playerData and accessStore[playerData.citizenid]
    return stored and stored.vehicles or {}
end

local function hasVehicleAccess(playerData, vehicleModel)
    return getVehicleAccess(playerData)[vehicleModel] == true
end

local function getAdminVehicles()
    local vehicles = {}
    local dealer = Config.Vehicles.politi

    for _, vehicle in ipairs(dealer and dealer.vehicles or {}) do
        if vehicle.perms ~= "phs" then
            vehicles[#vehicles + 1] = {
                vehicle = vehicle.vehicle,
                label = vehicle.label
            }
        end
    end

    table.sort(vehicles, function(left, right)
        return left.label < right.label
    end)

    return vehicles
end

local function canUsePermission(permissionKey, playerData)
    local access = getEffectiveAccess(playerData)
    return permissionKey and access[permissionKey] == true
end

local function getVehicleConfig(dealerKey, vehicleModel)
    local dealer = Config.Vehicles[dealerKey]
    if not dealer then return nil, nil end

    for _, vehicle in ipairs(dealer.vehicles or {}) do
        if vehicle.vehicle == vehicleModel then
            return dealer, vehicle
        end
    end

    return dealer, nil
end

local function getRentalRows(citizenid, cb)
    exports.oxmysql:query(("SELECT * FROM `%s` WHERE citizenid = ? ORDER BY started_at DESC LIMIT 50"):format(rentalsTable), {
        citizenid
    }, function(rows)
        local active = {}
        local history = {}

        for _, row in ipairs(rows or {}) do
            local item = {
                id = row.id,
                dealer = row.dealer,
                vehicle = row.vehicle,
                label = row.label,
                type = row.type or "Tjenestekjøretøy",
                plate = row.plate,
                price = row.price,
                startedAt = row.started_at,
                endedAt = row.ended_at,
                status = row.status
            }

            if row.status == "active" then
                active[#active + 1] = item
            else
                history[#history + 1] = item
            end
        end

        cb(active, history)
    end)
end

local function getRentalSnapshot(playerData, cb)
    getRentalRows(playerData.citizenid, function(active, history)
        cb({
            activeRentals = active,
            rentalHistory = history
        })
    end)
end

-- shift_garages (jg-advancedgarages) leser garage_id og in_garage, ikke Qbox sine
-- garage/state. Uten dem får bilen databasens standard 'Legion Square'.
local function addVehicleToGarage(playerData, vehicleModel, vehicleHash, plate, garage, cb)
    exports.oxmysql:insert([[
        INSERT INTO player_vehicles (id, license, citizenid, vehicle, hash, mods, plate, state, garage, garage_id, in_garage)
        SELECT COALESCE(MAX(id), 0) + 1,
            (SELECT license FROM players WHERE citizenid = ? LIMIT 1),
            ?, ?, ?, ?, ?, ?, ?, ?, ?
        FROM player_vehicles
    ]], {
        playerData.citizenid,
        playerData.citizenid,
        vehicleModel,
        vehicleHash,
        "{}",
        plate,
        1,
        garage,
        garage,
        1
    }, function(id)
        cb(id ~= nil)
    end)
end

local function removeVehicleFromGarage(citizenid, plate, cb)
    exports.oxmysql:update("DELETE FROM player_vehicles WHERE citizenid = ? AND plate = ? LIMIT 1", {
        citizenid,
        plate
    }, function()
        if cb then cb() end
    end)
end

local function processRentalCharges(Player, cb)
    cb = cb or function() end
    local playerData = Player.PlayerData
    local now = os.time()

    exports.oxmysql:query(("SELECT id, dealer, vehicle, label, price, plate, last_charge FROM `%s` WHERE citizenid = ? AND status = 'active'"):format(rentalsTable), {
        playerData.citizenid
    }, function(rows)
        rows = rows or {}
        local index = 1

        local function nextRental()
            local row = rows[index]
            index = index + 1

            if not row then
                cb()
                return
            end

            local lastCharge = tonumber(row.last_charge or now) or now
            local days = math.floor((now - lastCharge) / 86400)
            if days <= 0 then
                nextRental()
                return
            end

            local amount = days * tonumber(row.price or 0)
            local money = (Player.PlayerData.money and Player.PlayerData.money[Config.PaymentMethod]) or 0

            if money >= amount and Player.Functions.RemoveMoney(Config.PaymentMethod, amount) then
                local dealer = Config.Vehicles[row.dealer] or {}
                local _, rentalVehicle = getVehicleConfig(row.dealer, row.vehicle)
                addSocietyMoney(dealer, amount, playerData)
                addPhonePayment(
                    Player.PlayerData.source,
                    playerData.citizenid,
                    amount,
                    "PFT",
                    rentalVehicle and rentalVehicle.perms == "phs"
                        and ("Du betalte %s kr for leie av kjøretøy hos Politihøgskolen"):format(amount)
                        or ("Du betalte %s kr for leie fra PFT"):format(amount)
                )
                exports.oxmysql:update(("UPDATE `%s` SET last_charge = ? WHERE id = ?"):format(rentalsTable), {
                    lastCharge + (days * 86400),
                    row.id
                }, nextRental)
            else
                exports.oxmysql:update(("UPDATE `%s` SET status = 'ended', ended_at = ? WHERE id = ?"):format(rentalsTable), {
                    now,
                    row.id
                }, function()
                    removeVehicleFromGarage(playerData.citizenid, row.plate, nextRental)
                end)
            end
        end

        nextRental()
    end)
end

CreateThread(function()
    while true do
        Wait(600000)

        for _, Player in pairs(QBCore.Functions.GetQBPlayers()) do
            processRentalCharges(Player)
        end
    end
end)

---@param dealerKey string
---@param vehicleModel string
-- Bilkjøpet er en app i FruitOS: kjøperen må sitte ved en maskin som har
-- bilkjøp-appen for denne forhandleren.
local function atDealerMachine(src, dealerKey)
    if GetResourceState("shift_fruitos") ~= "started" then return false end
    local ok, _, _, params = exports["shift_fruitos"]:PlayerHasApp(src, "bilkjop")
    return ok == true and (not params or not params.dealer or params.dealer == dealerKey)
end

RegisterNetEvent("custom:attemptPurchase", function(dealerKey, vehicleModel)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player then return end

    if not atDealerMachine(src, dealerKey) then
        purchaseResult(src, false, "Kjøp gjøres fra en PC med bilkjøp.")
        return
    end

    local playerData = Player.PlayerData
    local dealer, vehicle = getVehicleConfig(dealerKey, vehicleModel)

    if not dealer or not vehicle then
        notify(src, "Ugyldig kjoretoyvalg.", "error")
        purchaseResult(src, false, "Ugyldig kjøretøyvalg.")
        return
    end

    if not hasGroupAccess(playerData, dealer.group, dealer.groupType) then
        notify(src, "Du har ikke tilgang til denne forhandleren.", "error")
        purchaseResult(src, false, "Du har ikke tilgang til denne forhandleren.")
        return
    end

    local permissionKey = vehicle.perms
    local permission = Config.Permissions and Config.Permissions[permissionKey] or {}
    local purchaseMode = vehicle.mode or permission.mode or "buy"
    if not canUsePermission(permissionKey, playerData) and not (permissionKey ~= "phs" and hasVehicleAccess(playerData, vehicle.vehicle)) then
        if permissionKey == "phs" then
            notify(src, "Politihogskulen-kjoretoy er kun tilgjengelig for grad 0.", "error")
        else
            notify(src, "Du har ikke tilgang til dette kjoretoyet.", "error")
        end
        purchaseResult(src, false, "Du har ikke tilgang til dette kjøretøyet.")
        return
    end

    local money = (playerData.money and playerData.money[Config.PaymentMethod]) or 0
    if money < vehicle.price then
        notify(src, ("Du har ikke nok penger! (%s kr)"):format(money), "error")
        purchaseResult(src, false, "Du har ikke nok penger.")
        return
    end

    if not Player.Functions.RemoveMoney(Config.PaymentMethod, vehicle.price) then
        notify(src, "Betalingsfeil!", "error")
        purchaseResult(src, false, "Betalingen kunne ikke gjennomføres.")
        return
    end

    local plate = generateNorwegianPlate()
    local vehicleHash = joaat and joaat(vehicle.vehicle) or GetHashKey(vehicle.vehicle)

    if purchaseMode == "rent" then
        local now = os.time()
        exports.oxmysql:insert(("INSERT INTO `%s` (citizenid, dealer, vehicle, label, type, plate, price, started_at, last_charge, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(rentalsTable), {
            playerData.citizenid,
            dealerKey,
            vehicle.vehicle,
            vehicle.label,
            vehicle.type or "Tjenestekjøretøy",
            plate,
            vehicle.price,
            now,
            now,
            "active"
        }, function(id)
            if id then
                addVehicleToGarage(playerData, vehicle.vehicle, vehicleHash, plate, dealer.garage, function(added)
                    if added then
                        addSocietyMoney(dealer, vehicle.price, playerData)
                        addPhonePayment(
                            src,
                            playerData.citizenid,
                            vehicle.price,
                            "PFT",
                            permissionKey == "phs"
                                and ("Du betalte %s kr for leie av kjøretøy hos Politihøgskolen"):format(vehicle.price)
                                or ("Du betalte %s kr for leie fra PFT"):format(vehicle.price)
                        )
                        notify(src, ("Du leide en %s med skilt %s for %s kr!"):format(vehicle.label, plate, vehicle.price), "success")
                        purchaseResult(src, true, "Takk for kjøpet.")
                    else
                        exports.oxmysql:update(("DELETE FROM `%s` WHERE id = ?"):format(rentalsTable), { id })
                        Player.Functions.AddMoney(Config.PaymentMethod, vehicle.price)
                        notify(src, "Feil ved lagring av leiebil i garasje.", "error")
                        purchaseResult(src, false, "Leiebilen kunne ikke lagres i garasjen.")
                    end
                end)
            else
                Player.Functions.AddMoney(Config.PaymentMethod, vehicle.price)
                notify(src, "Feil ved lagring av leieavtale.", "error")
                purchaseResult(src, false, "Leieavtalen kunne ikke lagres.")
            end
        end)
        return
    end

    addVehicleToGarage(playerData, vehicle.vehicle, vehicleHash, plate, dealer.garage, function(added)
        if added then
            addSocietyMoney(dealer, vehicle.price, playerData)
            addPhonePayment(src, playerData.citizenid, vehicle.price, "PFT", ("Du betalte %s kr for kjøretøyet fra PFT"):format(vehicle.price))
            notify(src, ("Du kjopte en %s med skilt %s for %s kr!"):format(vehicle.label, plate, vehicle.price), "success")
            purchaseResult(src, true, "Takk for kjøpet.")
        else
            Player.Functions.AddMoney(Config.PaymentMethod, vehicle.price)
            notify(src, "Feil ved lagring av kjoretoy!", "error")
            purchaseResult(src, false, "Kjøretøyet kunne ikke lagres i garasjen.")
        end
    end)
end)

-- Read-only liste over kategorier en admin kan dele ut (brukes av shift_management sitt kjøretøy-adminpanel)
QBCore.Functions.CreateCallback("shift_bilkjop:getAssignableCategories", function(source, cb)
    local Player = exports.qbx_core:GetPlayer(source)
    if not Player or (not isAccessAdmin(Player.PlayerData) and not isDepartmentAdmin(Player.PlayerData)) then
        cb({})
        return
    end

    local categories = {}
    for key, permission in pairs(Config.Permissions or {}) do
        if permission.assignable == true then
            categories[#categories + 1] = { key = key, label = permission.label, order = permission.order or 999 }
        end
    end

    table.sort(categories, function(left, right) return left.order < right.order end)
    cb(categories)
end)

QBCore.Functions.CreateCallback("shift_bilkjop:getAccessContext", function(source, cb)
    local Player = exports.qbx_core:GetPlayer(source)
    if not Player then
        cb(nil)
        return
    end

    local fullAdmin = isAccessAdmin(Player.PlayerData)
    local admin = fullAdmin or isDepartmentAdmin(Player.PlayerData)

    processRentalCharges(Player, function()
        getRentalSnapshot(Player.PlayerData, function(rentals)
            cb({
                access = getEffectiveAccess(Player.PlayerData),
                vehicleAccess = getVehicleAccess(Player.PlayerData),
                isAdmin = admin,
                isFullAdmin = fullAdmin,
                adminDepartments = getAdminDepartments(Player.PlayerData),
                departments = (accessStore[Player.PlayerData.citizenid] and accessStore[Player.PlayerData.citizenid].departments) or {},
                departmentGroups = Config.DepartmentAdminGroups or {},
                adminVehicles = fullAdmin and getAdminVehicles() or {},
                records = fullAdmin and accessStore or {},
                activeRentals = rentals.activeRentals,
                rentalHistory = rentals.rentalHistory,
                vehicleImages = getVehicleImages()
            })
        end)
    end)
end)

QBCore.Functions.CreateCallback("shift_bilkjop:searchPlayers", function(source, cb, query)
    local Player = exports.qbx_core:GetPlayer(source)
    if not Player or (not isAccessAdmin(Player.PlayerData) and not isDepartmentAdmin(Player.PlayerData)) then
        cb({})
        return
    end

    query = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #query < 2 then
        cb({})
        return
    end

    -- Bare ansatte i etaten(e) admin faktisk administrerer skal kunne velges her - IKKE hvilken
    -- som helst sivil borger. qbx_core lagrer job som en JSON-blob i players.job (bekreftet mot
    -- faktisk data: {"name":"police",...}), så vi matcher på den eksakte JSON-frasen
    -- "name":"<etat>" istedenfor en enkel kolonneverdi.
    local allowedDepartments = getAdminDepartments(Player.PlayerData)
    local jobFilters = {}
    for key in pairs(allowedDepartments) do
        jobFilters[#jobFilters + 1] = key
    end

    if #jobFilters == 0 then
        cb({})
        return
    end

    local jobConditions = {}
    local params = {}

    for _, jobKey in ipairs(jobFilters) do
        jobConditions[#jobConditions + 1] = "job LIKE ?"
        params[#params + 1] = '%"name":"' .. jobKey .. '"%'
    end

    local search = "%" .. query .. "%"
    params[#params + 1] = search
    params[#params + 1] = search

    local sql = ("SELECT citizenid, charinfo FROM players WHERE (%s) AND (citizenid LIKE ? OR charinfo LIKE ?) LIMIT 8")
        :format(table.concat(jobConditions, " OR "))

    exports.oxmysql:query(sql, params, function(rows)
        local results = {}

        for _, row in ipairs(rows or {}) do
            local charinfo = {}
            if row.charinfo and row.charinfo ~= "" then
                local ok, decoded = pcall(json.decode, row.charinfo)
                charinfo = ok and decoded or {}
            end

            local name = ((charinfo.firstname or "") .. " " .. (charinfo.lastname or "")):gsub("^%s+", ""):gsub("%s+$", "")
            results[#results + 1] = {
                citizenid = row.citizenid,
                name = name ~= "" and name or row.citizenid
            }
        end

        cb(results)
    end)
end)

QBCore.Functions.CreateCallback("shift_bilkjop:endRental", function(source, cb, rentalId)
    local Player = exports.qbx_core:GetPlayer(source)
    if not Player then
        cb({ ok = false })
        return
    end

    local now = os.time()
    rentalId = tonumber(rentalId) or 0

    exports.oxmysql:single(("SELECT id, plate FROM `%s` WHERE id = ? AND citizenid = ? AND status = 'active' LIMIT 1"):format(rentalsTable), {
        rentalId,
        Player.PlayerData.citizenid
    }, function(rental)
        if not rental then
            getRentalSnapshot(Player.PlayerData, function(rentals)
                cb({
                    ok = false,
                    activeRentals = rentals.activeRentals,
                    rentalHistory = rentals.rentalHistory
                })
            end)
            return
        end

        exports.oxmysql:update(("UPDATE `%s` SET status = 'ended', ended_at = ? WHERE id = ? AND citizenid = ? AND status = 'active'"):format(rentalsTable), {
            now,
            rentalId,
            Player.PlayerData.citizenid
        }, function(changed)
            removeVehicleFromGarage(Player.PlayerData.citizenid, rental.plate, function()
                getRentalSnapshot(Player.PlayerData, function(rentals)
                    cb({
                        ok = changed and changed > 0,
                        activeRentals = rentals.activeRentals,
                        rentalHistory = rentals.rentalHistory
                    })
                end)
            end)
        end)
    end)
end)

RegisterNetEvent("shift_bilkjop:savePlayerAccess", function(target, categories)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or not isAccessAdmin(Player.PlayerData) then
        notify(src, "Du har ikke tilgang til administrasjon.", "error")
        return
    end

    if type(categories) ~= "table" then return end
    local citizenid = tostring(target or ""):match("%(([^%)]+)%)") or tostring(target or "")
    citizenid = citizenid:gsub("%s+", "")
    local targetSource = tonumber(citizenid)
    if targetSource then
        local TargetPlayer = exports.qbx_core:GetPlayer(targetSource)
        if TargetPlayer then
            citizenid = TargetPlayer.PlayerData.citizenid
        end
    end

    if citizenid == "" then
        notify(src, "Ugyldig spiller-ID eller citizenid.", "error")
        return
    end

    categories = categories or {}
    for key in pairs(categories) do
        local permission = Config.Permissions and Config.Permissions[key]
        if not permission or permission.assignable ~= true then
            categories[key] = nil
        end
    end

    if not canEditAccessTarget(Player.PlayerData, citizenid) then
        notify(src, 'Du kan bare endre lavere rangerte ansatte i egen jobb.', 'error')
        return
    end

    accessStore[citizenid] = accessStore[citizenid] or {}
    accessStore[citizenid].categories = categories
    accessStore[citizenid].updatedBy = Player.PlayerData.citizenid
    accessStore[citizenid].updatedAt = os.time()
    saveAccessStore()
    notify(src, "Tilganger oppdatert.", "success")
end)

RegisterNetEvent("shift_bilkjop:saveVehicleAccess", function(target, vehicles)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or not isAccessAdmin(Player.PlayerData) then
        notify(src, "Du har ikke tilgang til administrasjon.", "error")
        return
    end

    if type(vehicles) ~= "table" then return end
    local citizenid = tostring(target or ""):match("%(([^%)]+)%)") or tostring(target or "")
    citizenid = citizenid:gsub("%s+", "")

    if citizenid == "" then
        notify(src, "Ugyldig spiller.", "error")
        return
    end

    local allowed = {}
    for _, vehicle in ipairs(getAdminVehicles()) do
        allowed[vehicle.vehicle] = true
    end

    if not canEditAccessTarget(Player.PlayerData, citizenid) then
        notify(src, 'Du kan bare endre lavere rangerte ansatte i egen jobb.', 'error')
        return
    end

    accessStore[citizenid] = accessStore[citizenid] or {}
    accessStore[citizenid].vehicles = {}

    for vehicleModel, value in pairs(vehicles or {}) do
        if value == true and allowed[vehicleModel] then
            accessStore[citizenid].vehicles[vehicleModel] = true
        end
    end

    accessStore[citizenid].updatedBy = Player.PlayerData.citizenid
    accessStore[citizenid].updatedAt = os.time()
    saveAccessStore()
    notify(src, "Kjøretøytilganger oppdatert.", "success")
end)

RegisterNetEvent("shift_bilkjop:saveDepartmentAdmins", function(target, departments)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or not isAccessAdmin(Player.PlayerData) then
        notify(src, "Du har ikke tilgang til administrasjon.", "error")
        return
    end

    if type(departments) ~= "table" then return end
    local citizenid = tostring(target or ""):match("%(([^%)]+)%)") or tostring(target or "")
    citizenid = citizenid:gsub("%s+", "")

    if citizenid == "" then
        notify(src, "Ugyldig spiller.", "error")
        return
    end

    if not canEditAccessTarget(Player.PlayerData, citizenid) then
        notify(src, 'Du kan bare endre lavere rangerte ansatte i egen jobb.', 'error')
        return
    end

    accessStore[citizenid] = accessStore[citizenid] or {}
    accessStore[citizenid].departmentAdmins = {}

    for key, value in pairs(departments or {}) do
        if value == true and Config.DepartmentAdminGroups and Config.DepartmentAdminGroups[key] then
            accessStore[citizenid].departmentAdmins[key] = true
        end
    end

    accessStore[citizenid].updatedBy = Player.PlayerData.citizenid
    accessStore[citizenid].updatedAt = os.time()
    saveAccessStore()
    notify(src, "Administrerende personell oppdatert.", "success")
end)

RegisterNetEvent("shift_bilkjop:saveDepartmentAccess", function(target, departments)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    if not Player or (not isAccessAdmin(Player.PlayerData) and not isDepartmentAdmin(Player.PlayerData)) then
        notify(src, "Du har ikke tilgang til administrasjon.", "error")
        return
    end

    local allowed = getAdminDepartments(Player.PlayerData)
    if type(departments) ~= "table" then return end
    local citizenid = tostring(target or ""):match("%(([^%)]+)%)") or tostring(target or "")
    citizenid = citizenid:gsub("%s+", "")

    if citizenid == "" then
        notify(src, "Ugyldig spiller.", "error")
        return
    end

    if not canEditAccessTarget(Player.PlayerData, citizenid) then
        notify(src, 'Du kan bare endre lavere rangerte ansatte i egen jobb.', 'error')
        return
    end

    accessStore[citizenid] = accessStore[citizenid] or {}
    accessStore[citizenid].departments = accessStore[citizenid].departments or {}

    for key, value in pairs(departments or {}) do
        if allowed[key] and Config.DepartmentAdminGroups and Config.DepartmentAdminGroups[key] then
            accessStore[citizenid].departments[key] = value == true
        end
    end

    accessStore[citizenid].updatedBy = Player.PlayerData.citizenid
    accessStore[citizenid].updatedAt = os.time()
    saveAccessStore()
    notify(src, "Avdelingstilganger oppdatert.", "success")
end)
