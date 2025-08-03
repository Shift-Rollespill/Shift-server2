local QBCore = exports['qb-core']:GetCoreObject()
local MySQL = exports.oxmysql

-- Hjelpefunksjon
function table.contains(tbl, val)
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end

-- Opprett nødvendige tabeller ved ressursstart
AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    MySQL:execute([[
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

    MySQL:execute([[
        CREATE TABLE IF NOT EXISTS police_interviews (
            id INT AUTO_INCREMENT PRIMARY KEY,
            scheduled_date DATE NOT NULL,
            scheduled_time TIME NOT NULL,
            location VARCHAR(50),
            created_by VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])

    -- Slett gamle intervjuer
    MySQL:execute([[
        DELETE FROM police_interviews
        WHERE CONCAT(scheduled_date, ' ', scheduled_time) < NOW()
    ]])
end)

-- Innsending av anmeldelse
RegisterServerEvent("police_lobby:submitReport", function(data)
    print("[police_lobby] Mottok anmeldelse:", json.encode(data))
    MySQL:insert([[
        INSERT INTO police_reports (player_name, phone, reason, timeplace, location)
        VALUES (?, ?, ?, ?, ?)
    ]], {
        data.name, data.phone, data.reason, data.timeplace, data.location
    })
end)

-- Hent siste rapporter
RegisterServerEvent("police_lobby:requestReports", function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or Player.PlayerData.job.name ~= "police" then return end

    MySQL:execute('SELECT * FROM police_reports ORDER BY time DESC LIMIT 25', {}, function(reports)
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
    MySQL:execute('SELECT * FROM police_reports WHERE id = ?', { reportId }, function(result)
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
    MySQL:execute('DELETE FROM police_reports WHERE id = ?', { id })
end)

-- INTERVJU
RegisterServerEvent("police_lobby:addInterview", function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    print("[addInterview] 📩 Mottatt data:", json.encode(data))

    if not data.date or not data.time or not data.location then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Intervju",
            description = "Dato, tid eller sted mangler.",
            type = "error"
        })
        return
    end

    local day, month = data.date:match("^(%d%d)%.(%d%d)$")
    local hour, min = data.time:match("^(%d%d?):(%d%d)$")

    if not day or not month or not hour or not min then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Intervju",
            description = "Feil format. Bruk DD.MM for dato og HH:MM for tid.",
            type = "error"
        })
        return
    end

    local year = os.date("*t").year
    local timestamp = os.time({
        year = year,
        month = tonumber(month),
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = 0
    })

    if timestamp < os.time() then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Ugyldig dato",
            description = "Du kan ikke velge en dato eller tid som har passert.",
            type = "error"
        })
        return
    end

    local name = Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname
    local formattedDate = string.format("%04d-%02d-%02d", year, tonumber(month), tonumber(day))

    MySQL:insert([[
        INSERT INTO police_interviews (scheduled_date, scheduled_time, location, created_by)
        VALUES (?, ?, ?, ?)
    ]], {
        formattedDate, data.time, data.location, name
    }, function(id)
        print(("[addInterview] ✅ Intervju ID %s lagt til (%s %s %s)"):format(id, formattedDate, data.time, data.location))
    end)
end)

RegisterServerEvent("police_lobby:getInterviews", function()
    local src = source

    -- Slett gamle først
    MySQL:execute([[
        DELETE FROM police_interviews
        WHERE CONCAT(scheduled_date, ' ', scheduled_time) < NOW()
    ]])

    -- Hent oppdaterte
    MySQL:execute([[
        SELECT scheduled_date, scheduled_time, location
        FROM police_interviews
        ORDER BY scheduled_date ASC, scheduled_time ASC
    ]], {}, function(rows)
        local interviews = {}

        for _, row in ipairs(rows) do
            local y, m, d = row.scheduled_date:match("(%d+)-(%d+)-(%d+)")
            local formattedDate = (y and m and d) and string.format("%02d.%02d", tonumber(d), tonumber(m)) or "Ukjent"

            local hh, mm = row.scheduled_time:match("^(%d+):(%d+)")
            local formattedTime = (hh and mm) and string.format("%02d:%02d", tonumber(hh), tonumber(mm)) or "Ukjent"

            table.insert(interviews, {
                date = formattedDate,
                time = formattedTime,
                location = row.location or "Ukjent"
            })
        end

        TriggerClientEvent("police_lobby:client:showInterviews", src, interviews)
    end)
end)

RegisterNetEvent("police_lobby:deleteInterview", function(id)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or Player.PlayerData.job.name ~= Config.BossAccess.job then return end

    MySQL:execute("DELETE FROM police_interviews WHERE id = ?", { id })
end)

-- Kjøp av lisens
RegisterServerEvent('police_lobby:buyLicense', function(itemType, paymentMethod)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local itemLabels = Config.LicenseLabels
    local prices = Config.LicensePrices
    local allowedMethods = Config.AllowedPaymentMethods

    if not itemLabels[itemType] or not prices[itemType] then return end
    if not paymentMethod or not table.contains(allowedMethods, paymentMethod) then return end

    local result = exports.ox_inventory:Search(src, 'count', itemType)
    local count = type(result) == "table" and result.count or tonumber(result) or 0


    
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
            description = ("Du har ikke nok penger (%s kr kreves)."):format(price),
            type = "error"
        })
        return
    end

    Player.Functions.RemoveMoney(paymentMethod, price, "license-purchase")
    exports.ox_inventory:AddItem(src, itemType, 1)

    TriggerClientEvent('ox_lib:notify', src, {
        title = "Lisenser",
        description = ("Du kjøpte %s for %s kr."):format(itemLabels[itemType], price),
        type = "success"
    })
end)