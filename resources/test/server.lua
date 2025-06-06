local storedReports = {}

RegisterServerEvent("police_lobby:submitReport", function(data)
    local src = source
    local time = os.date('%Y-%m-%d %H:%M:%S')
    local report = {
        time = time,
        playerName = data.name,
        phone = data.phone,
        reason = data.reason,
        timeplace = data.timeplace,
        location = data.location
    }

    table.insert(storedReports, report)

    if Config.Webhook then
        PerformHttpRequest(Config.Webhook, function() end, "POST", json.encode({
            username = "Politiet - Anmeldelse",
            embeds = {{
                title = "Ny anmeldelse",
                fields = {
                    { name = "Navn", value = data.name, inline = true },
                    { name = "Telefon", value = data.phone, inline = true },
                    { name = "Hva", value = data.reason },
                    { name = "Når/hvor", value = data.timeplace },
                    { name = "Lokasjon", value = data.location }
                },
                color = 3447003,
                footer = { text = report.time }
            }}
        }), { ["Content-Type"] = "application/json" })
    else
        print(("📝 %s: %s (%s) meldte om: %s @ %s"):format(
            report.time, data.name, data.phone, data.reason, data.timeplace
        ))
    end
end)

RegisterServerEvent("police_lobby:requestReports", function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local job = player.getGroup("job")
    local grade = player.getGroup("job_grade")

    local allowed = false
    local ranks = Config.BossRanks[job]
    if ranks then
        for _, allowedRank in ipairs(ranks) do
            if allowedRank == grade then
                allowed = true
                break
            end
        end
    end

    if not allowed then
        return TriggerClientEvent('ox_lib:notify', src, {
            type = 'error',
            title = 'Ingen tilgang',
            description = 'Du har ikke rang til å se anmeldelser.'
        })
    end

    local options = {}
    for i, report in ipairs(storedReports) do
        options[#options + 1] = {
            title = ("#%s | %s (%s)"):format(i, report.playerName, report.phone),
            description = ("[%s] %s\n%s"):format(report.location, report.reason, report.timeplace),
            icon = 'file'
        }
    end

    TriggerClientEvent('ox_lib:showContext', src, {
        id = 'police_reports_menu',
        title = 'Alle innsendte anmeldelser',
        options = options
    })
end)
