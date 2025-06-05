local QBCore = exports['qb-core']:GetCoreObject()
local cooldowns = {}

-- 🗄️ Opprett tabell i databasen
MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS job_applications (
            id INT AUTO_INCREMENT PRIMARY KEY,
            citizenid VARCHAR(50),
            job VARCHAR(50),
            name VARCHAR(100),
            info TEXT,
            submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]])
end)

-- 📤 Spilleren sender søknad
RegisterServerEvent('jobApp:apply', function(job, info)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local cid = Player.PlayerData.citizenid
    local char = Player.PlayerData.charinfo
    local name = ("%s %s"):format(char.firstname, char.lastname)

    -- ⏳ Cooldown-sjekk
    if Config.ApplicationSettings.Cooldown.enabled then
        if cooldowns[cid] and GetGameTimer() < cooldowns[cid] then
            TriggerClientEvent('ox_lib:notify', src, {
                description = 'Vent litt før du søker igjen.',
                type = 'error'
            })
            return
        end
        cooldowns[cid] = GetGameTimer() + Config.ApplicationSettings.Cooldown.time
    end

    -- 💾 Lagre til DB
    MySQL.insert('INSERT INTO job_applications (citizenid, job, name, info) VALUES (?, ?, ?, ?)', {
        cid, job, name, info
    })

    -- 📣 Webhook
    local data = Config.Workplaces[job]
    if data and data.webhook then
        local success, decoded = pcall(json.decode, info or '{}')
        if not success then
            print('[jobApp] FEIL: Kunne ikke dekode JSON for søknad')
            return
        end

        local fields = {
            { name = '📞 Telefon', value = decoded[1] or 'Ukjent', inline = true },
            { name = '🚘 Førerkort', value = decoded[2] or 'Ukjent', inline = true },
            { name = '🧠 Hvorfor jobben?', value = decoded[3] or 'Ingen svar' },
            { name = '📋 Erfaring', value = decoded[4] or 'Ingen svar' },
            { name = '📝 Søknad', value = decoded[5] or 'Tom søknad' }
        }

        PerformHttpRequest(data.webhook, function() end, 'POST', json.encode({
            embeds = {{
                title = 'Ny søknad - ' .. data.label,
                color = 65280,
                fields = fields,
                footer = { text = 'Sendt via søknadssystemet' },
                timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
            }}
        }), { ['Content-Type'] = 'application/json' })
    end
end)

-- 🗑️ Slett en søknad
RegisterServerEvent('jobApp:deleteApplication', function(id)
    MySQL.update('DELETE FROM job_applications WHERE id = ?', { id })
end)

-- 📥 Hent alle søknader
QBCore.Functions.CreateCallback('jobApp:getApplications', function(source, cb)
    MySQL.query('SELECT * FROM job_applications', {}, function(result)
        for i = 1, #result do
            local success, decoded = pcall(json.decode, result[i].info or '{}')
            result[i].info = success and decoded or {}
        end
        cb(result)
    end)
end)
