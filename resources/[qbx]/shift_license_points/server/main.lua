--[[
    Leser rader lb-tablet MDT allerede skriver til databasen når en betjent booker noen
    (lbtablet_mdt_reports_involved_charges / lbtablet_mdt_reports_involved), siden selve
    MDT-koden er escrow-beskyttet og ikke kan hookes direkte.

    For hver ny forelegg-linje som peker på et lbtablet_mdt_catalog_items-charge med
    license_points eller revokes_license satt (se sql/install.sql), legges det til prikker
    med en utløpsdato, eller førerkortet inndras umiddelbart for grove forseelser.
]]

local QBX = exports['qb-core']:GetCoreObject()

---@param citizenid string
---@return table?
local function GetOnlinePlayer(citizenid)
    return QBX.Functions.GetPlayerByCitizenId(citizenid)
end

---@param citizenid string
---@return table?
local function GetOfflineMetadata(citizenid)
    local encoded = MySQL.scalar.await('SELECT metadata FROM players WHERE citizenid = ?', { citizenid })

    if not encoded then
        return nil
    end

    return json.decode(encoded)
end

---@param citizenid string
---@return table
local function GetLicences(citizenid)
    local player = GetOnlinePlayer(citizenid)

    if player then
        return player.PlayerData.metadata.licences or {}
    end

    local metadata = GetOfflineMetadata(citizenid)

    return (metadata and metadata.licences) or {}
end

---@param citizenid string
---@param license string
---@param points number
local function SetPlayerLicensePoints(citizenid, license, points)
    local metadataKey = license .. '_points'
    local player = GetOnlinePlayer(citizenid)

    if player then
        player.Functions.SetMetaData(metadataKey, points)
        return true
    end

    local metadata = GetOfflineMetadata(citizenid)

    if not metadata then
        return false
    end

    metadata[metadataKey] = points

    return MySQL.update.await('UPDATE players SET metadata = ? WHERE citizenid = ?', { json.encode(metadata), citizenid }) > 0
end

---@param citizenid string
---@param license string
local function RevokeLicense(citizenid, license)
    local player = GetOnlinePlayer(citizenid)

    if player then
        player.PlayerData.metadata.licences = player.PlayerData.metadata.licences or {}
        player.PlayerData.metadata.licences[license] = false
        player.Functions.SetMetaData('licences', player.PlayerData.metadata.licences)

        if Config.NotifyPlayer then
            lib.notify(player.PlayerData.source, {
                title = 'Førerkort inndratt',
                description = 'Du har mistet førerretten på grunn av en alvorlig trafikkforseelse eller for mange prikker.',
                type = 'error',
                duration = 8000,
            })
        end

        return true
    end

    local metadata = GetOfflineMetadata(citizenid)

    if not metadata then
        return false
    end

    metadata.licences = metadata.licences or {}
    metadata.licences[license] = false

    return MySQL.update.await('UPDATE players SET metadata = ? WHERE citizenid = ?', { json.encode(metadata), citizenid }) > 0
end

---Regner ut hvor mange gyldige (ikke-utløpte) prikker `citizenid` har for `license`,
---oppdaterer metadata slik at MDT-en viser riktig tall, og inndrar førerkortet
---automatisk dersom grensen er nådd.
---@param citizenid string
---@param license string
---@return number total
local function RecalculatePoints(citizenid, license)
    local total = tonumber(MySQL.scalar.await(
        'SELECT COALESCE(SUM(points), 0) FROM shift_license_points WHERE citizenid = ? AND license = ? AND expires_at > NOW()',
        { citizenid, license }
    )) or 0

    SetPlayerLicensePoints(citizenid, license, total)

    local pointsLimit = Config.MaxLicensePoints[license]

    if pointsLimit and total >= pointsLimit then
        local licences = GetLicences(citizenid)

        if licences[license] then
            RevokeLicense(citizenid, license)
            print(('[shift_license_points] %s mistet lisensen "%s" etter å ha nådd %s/%s prikker'):format(citizenid, license, total, pointsLimit))
        end
    end

    return total
end

---Ser etter nye MDT-forelegg som gir prikker eller inndrar førerkortet direkte,
---og behandler hver forelegg-linje kun én gang (sporet i shift_license_points_processed).
local function PollForNewCharges()
    local rows = MySQL.query.await([[
        SELECT
            c.report_id,
            c.involved,
            c.charge_id,
            c.charges,
            ci.license_points,
            ci.revokes_license
        FROM lbtablet_mdt_reports_involved_charges c
        INNER JOIN lbtablet_mdt_reports_involved i
            ON i.id = c.involved_id
        INNER JOIN lbtablet_mdt_catalog_items ci
            ON ci.id = c.charge_id
        LEFT JOIN shift_license_points_processed p
            ON p.report_id = c.report_id AND p.involved = c.involved AND p.charge_id = c.charge_id
        WHERE
            i.profile_type = 'player'
            AND p.report_id IS NULL
            AND (ci.license_points IS NOT NULL OR ci.revokes_license IS NOT NULL)
    ]])

    if not rows or #rows == 0 then
        return
    end

    for i = 1, #rows do
        local row = rows[i]
        local citizenid = row.involved
        local license = row.revokes_license or 'forerkort'

        MySQL.insert.await(
            'INSERT IGNORE INTO shift_license_points_processed (report_id, involved, charge_id) VALUES (?, ?, ?)',
            { row.report_id, row.involved, row.charge_id }
        )

        if row.revokes_license then
            RevokeLicense(citizenid, row.revokes_license)
        end

        if row.license_points then
            local pointsToAdd = row.license_points * (row.charges or 1)

            MySQL.insert.await(
                'INSERT INTO shift_license_points (citizenid, license, points, report_id, charge_id, expires_at) VALUES (?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL ? DAY))',
                { citizenid, license, pointsToAdd, row.report_id, row.charge_id, Config.PointsExpiryDays }
            )

            local total = RecalculatePoints(citizenid, license)

            if Config.NotifyPlayer then
                local player = GetOnlinePlayer(citizenid)

                if player then
                    lib.notify(player.PlayerData.source, {
                        title = 'Prikk på førerkortet',
                        description = ('Du fikk %s prikk(er) for en trafikkforseelse. Du har nå %s/%s prikker.'):format(
                            pointsToAdd, total, Config.MaxLicensePoints[license] or '?'
                        ),
                        type = 'warning',
                        duration = 6000,
                    })
                end
            end
        end
    end
end

---Går gjennom alle spillere med registrerte prikker og regner ut på nytt,
---slik at utløpte prikker faller bort selv om spilleren er offline eller ikke får nye forelegg.
local function RecalculateAllPlayers()
    local rows = MySQL.query.await('SELECT DISTINCT citizenid, license FROM shift_license_points')

    if not rows then
        return
    end

    for i = 1, #rows do
        RecalculatePoints(rows[i].citizenid, rows[i].license)
    end
end

CreateThread(function()
    while true do
        Wait(Config.PollIntervalMs)
        PollForNewCharges()
    end
end)

CreateThread(function()
    while true do
        Wait(Config.RecalculateIntervalMs)
        RecalculateAllPlayers()
    end
end)
