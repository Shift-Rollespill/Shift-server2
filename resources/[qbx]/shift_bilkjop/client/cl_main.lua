---@type table
QBCore = exports['qb-core']:GetCoreObject()

-- Bilkjøpet er en app i FruitOS (shift_fruitos). Hvilke maskiner som har appen,
-- og for hvilken forhandler, står i maskinoppsettene i shift_fruitos/config.lua
-- ({ id = 'bilkjop', params = { dealer = 'politi' } }). Serveren sjekker at
-- kjøperen sitter ved en slik maskin.

local activeDealer = nil   -- { dealerKey } mens appen er åpen

local function getDealerConfig(dealerKey)
    for _, dealer in ipairs(Config.Dealers or {}) do
        if dealer.key == dealerKey then return dealer end
    end
end

local lastOpen = nil

local function sendApp(action, payload)
    if GetResourceState("shift_fruitos") ~= "started" then return end
    if action == "open" then lastOpen = payload end
    exports["shift_fruitos"]:SendAppMessage("bilkjop", { action = action, payload = payload })
end

-- Noen kom bort til maskinen (speiling): send bilkjøpet slik eieren ser det.
AddEventHandler("shift_fruitos:mirrorJoin", function()
    if lastOpen and GetResourceState("shift_fruitos") == "started" then
        exports["shift_fruitos"]:SendAppMessage("bilkjop", { action = "open", payload = lastOpen }, true)
    end
end)

-- ---------------------------------------------------------------------------
-- Data til appen
-- ---------------------------------------------------------------------------
local function getGradeLevel(groupData)
    if not groupData or not groupData.grade then return 0 end
    if type(groupData.grade) == "table" then
        return groupData.grade.level or groupData.grade.grade or 0
    end
    return groupData.grade or 0
end

local function getPlayerRank(player, groupType)
    if groupType == "gang" then return getGradeLevel(player.gang) end
    return getGradeLevel(player.job)
end

local function getRoleName(player, groupType)
    local group = groupType == "gang" and player.gang or player.job
    if group and type(group.grade) == "table" then
        return group.grade.name or group.grade.label or group.label or (getGradeLevel(group) == 0 and "PHS student" or ("Grad " .. getGradeLevel(group)))
    end
    local grade = getGradeLevel(group)
    if grade == 0 then return "PHS student" end
    return group and (group.label or group.name) or "Ukjent rolle"
end

local function getCharacterName(player)
    local charinfo = player and player.charinfo
    if not charinfo then return "Ukjent karakter" end
    local firstName = charinfo.firstname or charinfo.firstName or ""
    local lastName = charinfo.lastname or charinfo.lastName or ""
    local fullName = (firstName .. " " .. lastName):gsub("^%s+", ""):gsub("%s+$", "")
    return fullName ~= "" and fullName or "Ukjent karakter"
end

local function hasGroupAccess(player, group, groupType)
    if group == false then return true end
    if not player then return false end
    if groupType == "gang" then return player.gang and player.gang.name == group end
    return player.job and player.job.name == group
end

local function getDealerName(dealerKey)
    local dealer = getDealerConfig(dealerKey)
    return dealer and dealer.name or "Bilforhandler"
end

-- Bilde-URL-ene slås opp på serveren (shift_bilkjop:getAccessContext ->
-- vehicleImages) fra uz_AutoShot sin bildeindeks. Mangler et bilde, viser
-- appen en plassholder.
local function getVehicleImage(model, vehicleImages)
    local configured = Config.VehicleImages and Config.VehicleImages[model]
    if configured == false then return nil end
    if type(configured) == "string" and configured ~= "" then return configured end
    if vehicleImages then
        local url = vehicleImages[string.lower(model)]
        if type(url) == "string" and url ~= "" then return url end
    end
    return nil
end

local function getBalance(player)
    if player and player.money then return player.money[Config.PaymentMethod] or 0 end
    return 0
end

local function buildVehiclePayload(data, access, dealerLabel, vehicleAccess, vehicleImages)
    local vehicles = {}
    local categoriesByPermission = {}

    for _, vehicle in ipairs(data.vehicles or {}) do
        local permissionKey = vehicle.perms
        local categoryConfig = permissionKey and Config.AccessCategories[permissionKey]
        local rank = categoryConfig and categoryConfig.rank or vehicle.rank or 999
        local hasAccess = permissionKey and access and access[permissionKey] == true
        hasAccess = hasAccess or (vehicleAccess and vehicleAccess[vehicle.vehicle] == true)

        if hasAccess then
            local category = categoriesByPermission[permissionKey or rank]
            if not category then
                category = {
                    rank = rank,
                    key = permissionKey or ("department_" .. rank),
                    title = (categoryConfig and categoryConfig.label) or dealerLabel,
                    count = 0,
                    locked = false,
                    mode = vehicle.mode or (categoryConfig and categoryConfig.mode) or "buy"
                }
                categoriesByPermission[permissionKey or rank] = category
            end
            category.count = category.count + 1

            vehicles[#vehicles + 1] = {
                vehicle = vehicle.vehicle,
                label = vehicle.label,
                price = vehicle.price,
                rank = rank,
                perms = permissionKey,
                type = vehicle.type,
                image = vehicle.image or getVehicleImage(vehicle.vehicle, vehicleImages),
                locked = false,
                mode = category.mode
            }
        end
    end

    local categories = {}
    for _, category in pairs(categoriesByPermission) do categories[#categories + 1] = category end
    table.sort(categories, function(a, b) return a.rank < b.rank end)
    table.sort(vehicles, function(a, b)
        if a.rank == b.rank then return a.label < b.label end
        return a.rank < b.rank
    end)

    return vehicles, categories
end

-- Feil vises som varsel og i F8. Appen får beskjed så den slutter å spørre på
-- nytt (den viser bare «Vent litt …»).
local function sendError(message)
    print(("[shift_bilkjop] Bilkjøpet ble ikke åpnet: %s"):format(message))
    QBCore.Functions.Notify(message, "error")
    sendApp("error", { message = message })
end

local requestId = 0

-- Henter tilgang og kjøretøy fra serveren og sender dem til appen.
local function openDealer(dealerKey)
    local player = QBCore.Functions.GetPlayerData()
    local data = Config.Vehicles[dealerKey]
    if not data then
        sendError(("Ukjent forhandler «%s»."):format(tostring(dealerKey)))
        return
    end

    -- Svarer ikke serveren, spør appen selv på nytt etter litt (bare logg her).
    requestId = requestId + 1
    local thisRequest = requestId
    local answered = false
    SetTimeout(8000, function()
        if not answered and thisRequest == requestId then
            print("[shift_bilkjop] Serveren svarte ikke på getAccessContext innen 8 s.")
        end
    end)

    QBCore.Functions.TriggerCallback("shift_bilkjop:getAccessContext", function(accessContext)
        answered = true
        if thisRequest ~= requestId then return end
        if not accessContext then
            sendError("Serveren fant ikke karakteren din. Prøv igjen om litt.")
            return
        end
        if accessContext.error then
            sendError("Serveren fikk en feil: " .. tostring(accessContext.error))
            return
        end
        local departmentAccess = accessContext.departments or {}

        if not hasGroupAccess(player, data.group, data.groupType) and not (data.groupType == "gang" and departmentAccess[data.group]) then
            sendError("Du har ikke tilgang til denne forhandleren.")
            return
        end

        local vehicles, categories = buildVehiclePayload(data, accessContext.access, getDealerName(dealerKey), accessContext.vehicleAccess, accessContext.vehicleImages)
        activeDealer = { dealerKey = dealerKey }

        sendApp("open", {
            dealerName = getDealerName(dealerKey),
            group = data.group or "public",
            groupType = data.groupType or "public",
            grade = getPlayerRank(player, data.groupType),
            roleName = getRoleName(player, data.groupType),
            characterName = getCharacterName(player),
            citizenid = player.citizenid or "",
            balance = getBalance(player),
            paymentMethod = Config.PaymentMethod,
            garage = data.garage,
            vehicles = vehicles,
            categories = categories,
            access = accessContext.access,
            vehicleAccess = accessContext.vehicleAccess or {},
            accessRecords = accessContext.records,
            isAdmin = accessContext.isAdmin,
            isFullAdmin = accessContext.isFullAdmin,
            adminDepartments = accessContext.adminDepartments or {},
            departmentGroups = accessContext.departmentGroups or {},
            adminVehicles = accessContext.adminVehicles or {},
            accessCategories = Config.AccessCategories,
            activeRentals = accessContext.activeRentals or {},
            rentalHistory = accessContext.rentalHistory or {},
            loans = accessContext.loans or {},
            fleet = accessContext.fleet
        })
    end, dealerKey)
end

-- ---------------------------------------------------------------------------
-- NUI-kall fra appen
-- ---------------------------------------------------------------------------
RegisterNUICallback("ready", function(data, cb)
    cb({ ok = true })
    if not data or data.fruitos ~= true then return end
    -- Bare eieren av økten henter data; tilskuere får skjermen speilet.
    local session = GetResourceState("shift_fruitos") == "started" and exports["shift_fruitos"]:GetActiveSession()
    if not session then
        print("[shift_bilkjop] ready uten aktiv FruitOS-økt (ignorert).")
        return
    end
    if not session.owner then return end
    local dealer = getDealerConfig(data.dealer)
    if not dealer then
        sendError(("Maskinen har ingen gyldig forhandler (dealer = «%s»). Sjekk maskinoppsettet i shift_fruitos/config.lua."):format(tostring(data.dealer)))
        return
    end
    openDealer(dealer.key)
end)

RegisterNUICallback("purchase", function(data, cb)
    if not activeDealer or not data or not data.vehicle then
        cb({ ok = false })
        return
    end
    TriggerServerEvent("custom:attemptPurchase", activeDealer.dealerKey, data.vehicle)
    cb({ ok = true })
end)

RegisterNUICallback("buyFleet", function(data, cb)
    if not activeDealer or not data or not data.vehicle then
        cb({ ok = false })
        return
    end
    TriggerServerEvent("shift_bilkjop:buyFleet", activeDealer.dealerKey, data.vehicle)
    cb({ ok = true })
end)

RegisterNUICallback("borrow", function(data, cb)
    if not activeDealer or not data or not data.vehicle then
        cb({ ok = false })
        return
    end
    TriggerServerEvent("shift_bilkjop:borrow", activeDealer.dealerKey, data.vehicle)
    cb({ ok = true })
end)

RegisterNUICallback("saveAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:savePlayerAccess", data.target, data.categories)
    cb({ ok = true })
end)

RegisterNUICallback("saveDepartmentAdmins", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveDepartmentAdmins", data.target, data.departments)
    cb({ ok = true })
end)

RegisterNUICallback("saveDepartmentAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveDepartmentAccess", data.target, data.departments)
    cb({ ok = true })
end)

RegisterNUICallback("saveVehicleAccess", function(data, cb)
    TriggerServerEvent("shift_bilkjop:saveVehicleAccess", data.target, data.vehicles)
    cb({ ok = true })
end)

RegisterNUICallback("searchPlayers", function(data, cb)
    QBCore.Functions.TriggerCallback("shift_bilkjop:searchPlayers", function(results)
        cb(results or {})
    end, data and data.query or "")
end)

RegisterNUICallback("endRental", function(data, cb)
    QBCore.Functions.TriggerCallback("shift_bilkjop:endRental", function(result)
        cb(result or { ok = false })
    end, data and data.id or 0)
end)

-- ---------------------------------------------------------------------------
-- Hendelser fra serveren
-- ---------------------------------------------------------------------------
RegisterNetEvent("shift_bilkjop:notify", function(message, notifyType)
    QBCore.Functions.Notify(message, notifyType or "primary")
end)

RegisterNetEvent("shift_bilkjop:purchaseResult", function(success, message)
    sendApp("toast", {
        success = success == true,
        message = message or (success and "Takk for kjøpet." or "Noe gikk galt.")
    })
    -- Oppdaterer saldo, leieavtaler osv. etter et kjøp.
    if success and activeDealer then
        local dealerKey = activeDealer.dealerKey
        CreateThread(function()
            Wait(250)
            if activeDealer and activeDealer.dealerKey == dealerKey then openDealer(dealerKey) end
        end)
    end
end)

RegisterNetEvent("shift_bilkjop:phoneNotify", function(message)
    local phone = GetResourceState("shift_telefon") == "started" and "shift_telefon" or GetResourceState("lb-phone") == "started" and "lb-phone"
    if not phone then return end
    exports[phone]:SendNotification({ app = "Wallet", title = "PFT", content = message })
end)

-- Automatiske kjøretøybilder: serveren sender listen over modeller som mangler
-- bilde i uz_AutoShot, og uz_AutoShot fotograferer dem i sitt private studio.
RegisterNetEvent("shift_bilkjop:capturePhotos", function(models)
    if type(models) ~= "table" or #models == 0 then return end

    local resource = (Config.VehicleImageProvider and Config.VehicleImageProvider.resource) or "uz_AutoShot"
    if GetResourceState(resource) ~= "started" then
        QBCore.Functions.Notify(("%s kjører ikke, kan ikke ta bilder."):format(resource), "error")
        return
    end

    local ok, started = pcall(function()
        return exports[resource]:captureVehicleModels(models)
    end)
    if ok and started then
        QBCore.Functions.Notify(("Fotograferer %d kjøretøy for bilkjøpet. Ikke rør noe til studioet lukkes."):format(#models), "primary", 8000)
    else
        QBCore.Functions.Notify("Fotostudioet er opptatt eller kunne ikke starte. Prøv igjen om litt.", "error")
    end
end)

AddEventHandler("uz_autoshot:client:vehicleBatchDone", function(cancelled, count)
    if cancelled then
        QBCore.Functions.Notify("Kjøretøyfotograferingen ble avbrutt.", "error")
    else
        QBCore.Functions.Notify(("Ferdig: %d kjøretøybilder lagret. De vises i bilkjøpet når opplastingen er ferdig."):format(count or 0), "success", 8000)
    end
end)

-- ---------------------------------------------------------------------------
-- FruitOS-app
-- ---------------------------------------------------------------------------
local function registerFruitOSApp()
    if GetResourceState("shift_fruitos") ~= "started" then return end
    local resource = GetCurrentResourceName()
    exports["shift_fruitos"]:RegisterApp({
        id = "bilkjop",
        label = "Bilkjøp",
        icon = "car",
        color = { "#27d3e6", "#008ea3" },
        url = ("nui://%s/html/index.html?resource=%s"):format(resource, resource),
        width = 980,
        height = 520,
        -- Innloggingen for de som ikke jobber her får bilkjøpets farger (html/style.css).
        login = {
            background = "#080c12", surface = "#0c1119", field = "#121924", line = "#262b33",
            accent = "#00b4c8", accentText = "#041014", text = "#ffffff", muted = "rgba(255, 255, 255, .58)"
        }
    })
end

AddEventHandler("shift_fruitos:ready", registerFruitOSApp)
CreateThread(function()
    Wait(1000)
    registerFruitOSApp()
end)

local function endDealer() activeDealer = nil end
AddEventHandler("shift_fruitos:appClosed", function(appId)
    if appId == "bilkjop" then endDealer() end
end)
AddEventHandler("shift_fruitos:closed", endDealer)
