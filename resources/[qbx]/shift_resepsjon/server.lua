local QBCore = exports['qb-core']:GetCoreObject()

function table.contains(tbl, val)
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end


AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS police_reports (
            id INT AUTO_INCREMENT PRIMARY KEY,
            player_name VARCHAR(100),
            phone VARCHAR(20),
            reason TEXT,
            timeplace TEXT,
            location VARCHAR(50),
            time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])

    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS police_interviews (
            id INT AUTO_INCREMENT PRIMARY KEY,
            scheduled_date VARCHAR(10) NOT NULL,
            scheduled_time TIME NOT NULL,
            location VARCHAR(50),
            created_by VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

RegisterServerEvent("police_lobby:submitReport", function(data)
    print("[police_lobby] Mottok anmeldelse:", json.encode(data))
    exports.oxmysql:insert([[
        INSERT INTO police_reports (player_name, phone, reason, timeplace, location)
        VALUES (?, ?, ?, ?, ?)
    ]], {
        data.name, data.phone, data.reason, data.timeplace, data.location
    })
end)

RegisterServerEvent("police_lobby:requestReports", function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or Player.PlayerData.job.name ~= "police" then return end

    exports.oxmysql:execute('SELECT * FROM police_reports ORDER BY time DESC LIMIT 25', {}, function(reports)
        local contextOptions = {}

        for _, r in ipairs(reports) do
            contextOptions[#contextOptions + 1] = {
                title = ("%s (%s)"):format(r.player_name, os.date('%H:%M', os.time())),
                description = ("Sted: %s\nTid: %s"):format(r.location, r.timeplace),
                icon = "file",
                args = { reportId = r.id }
            }
        end

        TriggerClientEvent("police_lobby:client:showReportList", src, contextOptions)
    end)
end)

RegisterServerEvent("police_lobby:getReportDetails", function(reportId)
    local src = source
    exports.oxmysql:execute('SELECT * FROM police_reports WHERE id = ?', { reportId }, function(result)
        if result and result[1] then
            local r = result[1]
            TriggerClientEvent("police_lobby:client:showReportDetails", src, {
                id = r.id,
                title = r.player_name,
                phone = r.phone,
                timeplace = r.timeplace,
                location = r.location,
                reason = r.reason,
                submitted_at = os.date('%d.%m %H:%M', os.time())
            })
        end
    end)
end)

RegisterServerEvent("police_lobby:deleteReport", function(id)
    exports.oxmysql:execute('DELETE FROM police_reports WHERE id = ?', { id })
end)

-- ✅ INTERVJU
RegisterServerEvent("police_lobby:addInterview", function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then
        print("[addInterview] ❌ Fant ikke spiller.")
        return
    end

    print("[addInterview] 📩 Mottatt data:", json.encode(data))

    local name = Player.PlayerData.charinfo and (Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname) or "Ukjent"

    if not data.date or not data.time or not data.location then
        print("[addInterview] ❌ Manglende data!")
        return
    end

    exports.oxmysql:insert([[
        INSERT INTO police_interviews (scheduled_date, scheduled_time, location, created_by)
        VALUES (?, ?, ?, ?)
    ]], {
        data.date,
        data.time,
        data.location,
        name
    }, function(id)
        print(("[addInterview] ✅ Intervju ID %s lagt til (%s %s %s)"):format(id, data.date, data.time, data.location))
    end)
end)

RegisterServerEvent("police_lobby:getInterviews", function()
    local src = source

    exports.oxmysql:execute([[
        SELECT id, scheduled_date, scheduled_time, location, created_by
        FROM police_interviews
        ORDER BY id DESC
    ]], {}, function(result)
        local options = {}

        for _, row in ipairs(result) do
            local formatted = ("%s %s"):format(row.scheduled_date, row.scheduled_time)
            options[#options + 1] = {
                title = formatted,
                description = "Sted: " .. (row.location or "ukjent"),
                icon = "calendar",
            }
        end

        TriggerClientEvent("police_lobby:client:showInterviews", src, options)
    end)
end)

-- === Kjøp av lisens: Førerkort / ID-kort / Våpenlisens ===
RegisterServerEvent('police_lobby:buyLicense', function(itemType, paymentMethod)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local itemLabels = Config.LicenseLabels
    local prices = Config.LicensePrices
    local allowedMethods = Config.AllowedPaymentMethods

    if not itemLabels[itemType] or not prices[itemType] then
        print("[buyLicense] ❌ Ugyldig lisens forespurt:", itemType)
        return
    end

    if not paymentMethod or not table.contains(allowedMethods, paymentMethod) then
        print("[buyLicense] ❌ Ugyldig betalingsmetode:", paymentMethod)
        return
    end

    -- 🔎 Har spilleren allerede lisensen?
    local count = exports.ox_inventory:Search(src, 'count', itemType)
    if count > 0 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Lisenser",
            description = ("Du har allerede %s."):format(itemLabels[itemType]),
            type = "error"
        })
        return
    end

    local price = prices[itemType]
    local currentBalance = Player.Functions.GetMoney(paymentMethod)

    if currentBalance < price then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Lisenser",
            description = ("Du har ikke nok penger (%s kr kreves)."):format(price, paymentMethod),
            type = "error"
        })
        return
    end

    -- 💰 Trekk penger og legg til lisens
    Player.Functions.RemoveMoney(paymentMethod, price, "license-purchase")
    exports.ox_inventory:AddItem(src, itemType, 1)

    TriggerClientEvent('ox_lib:notify', src, {
        title = "Lisenser",
        description = ("Du kjøpte %s for %s kr."):format(itemLabels[itemType], price, paymentMethod),
        type = "success"
    })
end)

