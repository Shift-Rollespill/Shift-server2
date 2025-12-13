local QBCore = exports['qb-core']:GetCoreObject()
local MySQL = exports.oxmysql

-- Funksjon som sjekker om en verdi finnes i en tabell
function tableContains(tbl, value)
    for _, v in ipairs(tbl) do
        if v == value then
            return true
        end
    end
    return false
end


-- 🧩 Automatisk database-integrasjon ved ressursstart
AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end

    print("^3[police_lobby]^7 Sjekker og oppretter nødvendige tabeller...")

    -- Opprett tabell for anmeldelser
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
    ]], {}, function(result)
        -- Håndter eventuelle resultater etter tabellen er opprettet
        print("^2[police_lobby]^7 Anmeldelses-tabellen er opprettet.")
    end)

    -- Opprett tabell for intervjuer
    MySQL:execute([[
        CREATE TABLE IF NOT EXISTS police_interviews (
            id INT AUTO_INCREMENT PRIMARY KEY,
            scheduled_date DATE NOT NULL,
            scheduled_time TIME NOT NULL,
            location VARCHAR(50),
            created_by VARCHAR(100),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]], {}, function(result)
        print("^2[police_lobby]^7 Intervjutabellen er opprettet.")
    end)

    -- Sjekk og legg til end_time-kolonnen hvis den mangler
    MySQL:scalar("SHOW COLUMNS FROM police_interviews LIKE 'end_time'", {}, function(exists)
        if not exists then
            print("^3[police_lobby]^7 Legger til manglende kolonne 'end_time' i police_interviews...")
            MySQL:execute("ALTER TABLE police_interviews ADD COLUMN end_time TIME AFTER scheduled_time;", {}, function(result)
                print("^2[police_lobby]^7 Kolonnen 'end_time' er lagt til.")
            end)
        else
            print("^2[police_lobby]^7 Kolonnen 'end_time' finnes allerede.")
        end
    end)


    
    -- Fjern gamle intervjuer
    MySQL:execute([[
        DELETE FROM police_interviews
        WHERE CONCAT(scheduled_date, ' ', scheduled_time) < NOW()
    ]], {}, function(result)
        print("^2[police_lobby]^7 Gamle intervjuer er fjernet.")
    end)

    print("^2[police_lobby]^7 Databasesjekk fullført.")
end)

-- Innsending av anmeldelse
RegisterServerEvent("police_lobby:submitReport", function(data)
    print("[police_lobby] Mottok anmeldelse:", json.encode(data))

    -- Før innsetting, sørg for at ingen verdier er null
    local player_name = data.name or "Ukjent"
    local phone = data.phone or "Ukjent"
    local reason = data.reason or "Ukjent"
    local timeplace = data.timeplace or "Ukjent"
    local location = data.location or "Ukjent"

    -- Sett inn i databasen
    MySQL:insert([[
        INSERT INTO police_reports (player_name, phone, reason, timeplace, location)
        VALUES (?, ?, ?, ?, ?)
    ]], { player_name, phone, reason, timeplace, location })
end)


-- Hent siste rapporter
RegisterServerEvent("police_lobby:requestReports", function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player or Player.PlayerData.job.name ~= "police" then return end

    MySQL:execute('SELECT * FROM police_reports ORDER BY time DESC LIMIT 25', {}, function(reports)
        local contextOptions = {}

        for _, r in ipairs(reports or {}) do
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

-- INTERVJU - Legg til nytt
RegisterServerEvent("police_lobby:addInterview", function(data)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    if not data.date or not data.start_time or not data.end_time or not data.location then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Intervju",
            description = "Dato, starttid, sluttid eller sted mangler.",
            type = "error"
        })
        return
    end

    local timestamp = math.floor(data.date / 1000)
    local formattedDate = os.date("%Y-%m-%d", timestamp)
    local name = ("%s %s"):format(
        Player.PlayerData.charinfo.firstname or "Ukjent",
        Player.PlayerData.charinfo.lastname or ""
    )

    MySQL:insert([[
        INSERT INTO police_interviews (scheduled_date, scheduled_time, end_time, location, created_by)
        VALUES (?, ?, ?, ?, ?)
    ]], { formattedDate, data.start_time, data.end_time, data.location, name }, function(id)
        print(("[addInterview] ✅ Intervju ID %s lagt til (%s %s-%s %s)"):format(
            id, formattedDate, data.start_time, data.end_time, data.location))
    end)
end)

-- INTERVJU - Hent liste
RegisterServerEvent("police_lobby:getInterviews", function()
    local src = source

    MySQL:execute([[ 
        SELECT id, scheduled_date, scheduled_time, end_time, location
        FROM police_interviews
        ORDER BY scheduled_date ASC, scheduled_time ASC
    ]], {}, function(rows)
        local interviews = {}

        for _, row in ipairs(rows or {}) do
            local dateStr = tostring(row.scheduled_date or "")
            local y, m, d = dateStr:match("(%d+)-(%d+)-(%d+)")
            local formattedDate = (y and m and d) and string.format("%02d.%02d", tonumber(d), tonumber(m)) or "Ukjent"

table.insert(interviews, {
    id = row.id, -- 👈 LEGG TIL DENNE!
    date = formattedDate,
    time = ("%s - %s"):format(row.scheduled_time or "?", row.end_time or "?"),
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

    local interviewId = tonumber(id)
    if not interviewId then
        print("^1[police_lobby]^7 Feil: Intervju-ID var ikke et tall.")
        return
    end

    print("[police_lobby] Mottok slett forespørsel med id:", interviewId)

    MySQL:execute("DELETE FROM police_interviews WHERE id = ?", { interviewId }, function(affected)
        if affected and affected.affectedRows and affected.affectedRows > 0 then
            print(("🗑️ Slettet intervju med ID %s av %s"):format(interviewId, Player.PlayerData.charinfo.firstname))
        else
            print(("⚠️ Fant ikke intervju med ID %s for sletting."):format(interviewId))
        end

        -- 🔁 Send ny liste tilbake til klienten etter sletting
        TriggerClientEvent("police_lobby:forceReloadInterviews", src)
    end)
end)


RegisterServerEvent('police_lobby:buyLicense', function(itemType, paymentMethod)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local itemLabels = Config.LicenseLabels
    local prices = Config.LicensePrices
    local allowedMethods = Config.AllowedPaymentMethods or { "cash", "bank" }

    if not itemLabels[itemType] or not prices[itemType] then return end
    if not paymentMethod or not tableContains(allowedMethods, paymentMethod) then return end

    local citizenid = Player.PlayerData.citizenid
    local metadata = Player.PlayerData.metadata.licences or {}

if itemType == "weaponlicense" then
    if not (metadata.weapon or metadata.weaponlicense) then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Lisenser",
            description = "Du mangler våpenlisens i systemet.",
            type = "error"
        })
        return
    end
end

-- Sjekk advokatbevillgning
if itemType == "lawyerpass" then
    if not (metadata.lawyer or metadata.lawyerpass) then
        TriggerClientEvent('ox_lib:notify', src, {
            title = "Lisenser",
            description = "Du mangler advokatbevillgning i systemet.",
            type = "error"
        })
        return
    end
end


    -- 📘 Hent lisensstatus fra DB (eller lag standardrad)
-- 📘 Hent lisensstatus fra spillerens metadata (direkte fra memory)
local licences = Player.PlayerData.metadata.licences or {}

-- Allerede kjøpt?
if licences[itemType] == true then
    TriggerClientEvent('ox_lib:notify', src, {
        title = "Lisenser",
        description = ("Du har allerede %s."):format(itemLabels[itemType]),
        type = "error"
    })
    TriggerClientEvent("police_lobby:client:receiveLicenses", src, metadata)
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

        -- 💰 Kjøp og gi lisens
        Player.Functions.RemoveMoney(paymentMethod, price, "license-purchase")
        exports.ox_inventory:AddItem(src, itemType, 1)

-- Oppdater metadata direkte (lagres automatisk i players-tabellen)
local licences = Player.PlayerData.metadata.licences or {}
licences[itemType] = true

Player.Functions.SetMetaData("licences", licences)

TriggerClientEvent('ox_lib:notify', src, {
    title = "Lisenser",
    description = ("Du kjøpte %s for %s kr."):format(itemLabels[itemType], price),
    type = "success"
})

TriggerClientEvent("police_lobby:client:receiveLicenses", src, metadata)

    end)



RegisterNetEvent("police_lobby:getPlayerLicenses", function()
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    -- Henter lisensene fra spillerens metadata
local metadata = Player.PlayerData.metadata.licences or Player.PlayerData.metadata or {}

print(("[DEBUG] %s sine lisenser: %s"):format(
    Player.PlayerData.charinfo.firstname,
    json.encode(metadata)
))

    -- Sender resultatet tilbake til klienten
    TriggerClientEvent("police_lobby:client:receiveLicenses", src, metadata)
end)

AddEventHandler('QBCore:Server:PlayerLoaded', function(Player)
    local citizenid = Player.PlayerData.citizenid
    local metadataLicences = Player.PlayerData.metadata.licences or {}

    local jsonStr = json.encode(metadataLicences)

    exports.oxmysql:execute(
        "UPDATE player_licenses SET licences = ? WHERE citizenid = ?",
        { jsonStr, citizenid },
        function(affectedRows)
            print(("[DEBUG] Oppdatert %s rader for %s"):format(affectedRows, citizenid))
        end
    )
end)



