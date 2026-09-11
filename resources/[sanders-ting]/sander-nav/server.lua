local QBCore = exports['qb-core']:GetCoreObject()
local cooldowns = {}
local VALID_STATUSES = { pending = true, under_review = true, approved = true, rejected = true }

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

    -- Status/notat-kolonner for behandling i shift_management
    MySQL.query([[
        ALTER TABLE job_applications
            ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'pending',
            ADD COLUMN IF NOT EXISTS notes TEXT NULL,
            ADD COLUMN IF NOT EXISTS reviewed_by VARCHAR(100) NULL,
            ADD COLUMN IF NOT EXISTS reviewed_at INT NULL
    ]])

    -- Tabellen ble opprinnelig importert fra en SQL-dump uten AUTO_INCREMENT/PRIMARY KEY
    -- på `id` ("Field 'id' doesn't have a default value" ved INSERT). CREATE TABLE IF NOT
    -- EXISTS er en no-op når tabellen alt fantes, så dette må rettes med en egen migrering.
    -- Sjekker faktisk skjema først, slik at vi ikke kjører ALTER (og logger feil) unødvendig
    -- ved hver ressursstart.
    local col = MySQL.single.await([[
        SELECT COLUMN_KEY, EXTRA FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'job_applications' AND COLUMN_NAME = 'id'
    ]])

    if col then
        if col.COLUMN_KEY ~= 'PRI' then
            MySQL.query.await('ALTER TABLE job_applications ADD PRIMARY KEY (id)')
        end

        if not (col.EXTRA or ''):find('auto_increment', 1, true) then
            MySQL.query('ALTER TABLE job_applications MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT')
        end
    end
end)

--- Sjekker at spilleren er boss for jobben søknaden gjelder
--- @param source number
--- @param job string
--- @return boolean
local function isJobBoss(source, job)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    if Player.PlayerData.job.name ~= job then return false end
    if GetResourceState('shift_management') == 'started' then
        return exports.shift_management:HasBossPermission(source, 'applications')
    end
    return Player.PlayerData.job.isboss == true
end

--- Henter spillerens faktiske LB-Phone-nummer (telefonen er item-basert her, IKKE det samme
--- som qbx_core sitt eget charinfo.phone-felt). Prøver den offisielle exporten først (håndterer
--- riktig telefon-item/metadata), faller tilbake til et direkte oppslag i phone_phones.
--- @param source number
--- @param citizenid string
--- @return string|nil
local function resolvePhoneNumber(source, citizenid)
    local ok, number = pcall(function()
        return exports['lb-phone']:GetEquippedPhoneNumber(source)
    end)
    if ok and number then return number end

    local row = MySQL.single.await('SELECT phone_number FROM phone_phones WHERE owner_id = ? ORDER BY last_seen DESC LIMIT 1', { citizenid })
    return row and row.phone_number or nil
end

QBCore.Functions.CreateCallback('jobApp:server:getPhoneNumber', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    cb(Player and resolvePhoneNumber(source, Player.PlayerData.citizenid) or nil)
end)

--- Sender en varsling til spillerens LB-Phone. Ingen effekt hvis spilleren er offline eller
--- lb-phone ikke kjører.
--- @param playerId number server-id (source)
--- @param title string
--- @param content string
local function sendPhoneNotification(playerId, title, content)
    if not playerId or GetResourceState('lb-phone') ~= 'started' then return end

    pcall(function()
        exports['lb-phone']:SendNotification(playerId, {
            title = title,
            content = content,
            sound = true,
        })
    end)
end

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

    -- Telefonnummeret skal alltid være spillerens eget LB-Phone-nummer, uansett hva klienten
    -- sendte inn (feltet er låst i UI-et, men serveren stoler aldri på klientverdier for dette).
    local phoneNumber = resolvePhoneNumber(src, cid)
    local okDecode, answers = pcall(json.decode, info or '[]')
    if okDecode and type(answers) == 'table' then
        for _, qa in ipairs(answers) do
            if qa.question == 'Telefonnummer' then
                qa.answer = phoneNumber or ''
            end
        end
        info = json.encode(answers)
    end

    -- 💾 Lagre til DB
    MySQL.insert('INSERT INTO job_applications (citizenid, job, name, info) VALUES (?, ?, ?, ?)', {
        cid, job, name, info
    })

    local data = Config.Workplaces[job]
    sendPhoneNotification(src, 'Jobbsøknad', ('Søknaden din hos %s er mottatt og venter på behandling.'):format(data and data.label or job))

    -- 📣 Webhook
    if data and data.webhook then
        local success, decoded = pcall(json.decode, info or '[]')
        if not success then
            print('[jobApp] FEIL: Kunne ikke dekode JSON for søknad')
            return
        end

        local fields = {}
        for _, qa in ipairs(decoded) do
            fields[#fields + 1] = {
                name = qa.question or 'Spørsmål',
                value = (qa.answer ~= nil and tostring(qa.answer) ~= '') and tostring(qa.answer) or 'Ingen svar'
            }
        end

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
            local success, decoded = pcall(json.decode, result[i].info or '[]')
            result[i].info = success and decoded or {}
        end
        cb(result)
    end)
end)

-- 📥 Hent søknader for én jobb (brukes av shift_management sitt boss-UI)
QBCore.Functions.CreateCallback('jobApp:server:getApplicationsForJob', function(source, cb, job)
    if not isJobBoss(source, job) then
        cb(nil)
        return
    end

    MySQL.query('SELECT * FROM job_applications WHERE job = ? ORDER BY id DESC', { job }, function(result)
        for i = 1, #result do
            local success, decoded = pcall(json.decode, result[i].info or '[]')
            result[i].info = success and decoded or {}
        end
        cb(result)
    end)
end)

-- ✅ Sett status på en søknad (pending/under_review/approved/rejected)
--- @param applicationId number
--- @param status string
--- @param reason string|nil Påkrevd begrunnelse ved avslag, lagres i notes-feltet
RegisterServerEvent('jobApp:server:setStatus', function(applicationId, status, reason)
    local src = source
    if not VALID_STATUSES[status] then return end

    if status == 'rejected' then
        reason = tostring(reason or ''):gsub('^%s+', ''):gsub('%s+$', '')
        if reason == '' then return end
    end

    MySQL.single('SELECT job, citizenid, status FROM job_applications WHERE id = ?', { applicationId }, function(row)
        if not row or not isJobBoss(src, row.job) then return end

        if row.status == 'approved' or row.status == 'rejected' then
            TriggerClientEvent('QBCore:Notify', src, 'Denne søknaden er allerede ferdigbehandlet og kan ikke endres.', 'error')
            return
        end

        local Player = QBCore.Functions.GetPlayer(src)
        local reviewer = Player and (Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname) or 'Ukjent'

        if status == 'rejected' then
            MySQL.update('UPDATE job_applications SET status = ?, notes = ?, reviewed_by = ?, reviewed_at = ? WHERE id = ?', {
                status, reason, reviewer, os.time(), applicationId
            })
        else
            MySQL.update('UPDATE job_applications SET status = ?, reviewed_by = ?, reviewed_at = ? WHERE id = ?', {
                status, reviewer, os.time(), applicationId
            })
        end

        if status ~= 'approved' and status ~= 'rejected' then return end

        local Applicant = QBCore.Functions.GetPlayerByCitizenId(row.citizenid)
        if not Applicant then return end

        local jobLabel = (Config.Workplaces[row.job] and Config.Workplaces[row.job].label) or row.job
        local message = status == 'approved'
            and ('Søknaden din hos %s er godkjent! Møt opp hos bedriften for intervju.'):format(jobLabel)
            or ('Søknaden din hos %s ble avslått. Begrunnelse: %s'):format(jobLabel, reason)

        sendPhoneNotification(Applicant.PlayerData.source, 'Jobbsøknad', message)
    end)
end)

-- 📝 Sett/oppdater notat på en søknad
RegisterServerEvent('jobApp:server:setNotes', function(applicationId, notes)
    local src = source

    MySQL.single('SELECT job FROM job_applications WHERE id = ?', { applicationId }, function(row)
        if not row or not isJobBoss(src, row.job) then return end

        MySQL.update('UPDATE job_applications SET notes = ? WHERE id = ?', {
            tostring(notes or ''):sub(1, 1000), applicationId
        })
    end)
end)
