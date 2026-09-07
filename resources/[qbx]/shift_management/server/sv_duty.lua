if not Config.DutyTracking or not Config.DutyTracking.enabled then return end

local QBCore = exports['qb-core']:GetCoreObject()
local activeSessions = {} -- citizenid -> { job = string, start = number, source = number }

CreateThread(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS shift_management_duty_log (
            citizenid VARCHAR(50) NOT NULL,
            job VARCHAR(50) NOT NULL,
            work_date DATE NOT NULL,
            seconds INT NOT NULL DEFAULT 0,
            PRIMARY KEY (citizenid, job, work_date)
        )
    ]])
end)

--- Skriver [startTime, endTime) inn i shift_management_duty_log, splittet over midnatt om nødvendig.
local function flushRange(citizenid, jobname, startTime, endTime)
    if not startTime or not endTime or endTime <= startTime then return end

    local cursor = startTime
    while cursor < endTime do
        local t = os.date('*t', cursor)
        local nextMidnight = os.time({ year = t.year, month = t.month, day = t.day + 1, hour = 0, min = 0, sec = 0 })
        local segmentEnd = math.min(endTime, nextMidnight)
        local seconds = segmentEnd - cursor

        if seconds > 0 then
            MySQL.update('INSERT INTO shift_management_duty_log (citizenid, job, work_date, seconds) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE seconds = seconds + VALUES(seconds)', {
                citizenid, jobname, os.date('%Y-%m-%d', cursor), seconds
            })
        end

        cursor = segmentEnd
    end
end

local function endSession(citizenid)
    local session = activeSessions[citizenid]
    if not session then return end

    activeSessions[citizenid] = nil
    flushRange(citizenid, session.job, session.start, os.time())
end

AddEventHandler('QBCore:Server:SetDuty', function(src, onDuty)
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    local citizenid = Player.PlayerData.citizenid

    if onDuty then
        activeSessions[citizenid] = { job = Player.PlayerData.job.name, start = os.time(), source = src }
    else
        endSession(citizenid)
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    for citizenid, session in pairs(activeSessions) do
        if session.source == src then
            endSession(citizenid)
            break
        end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for citizenid in pairs(activeSessions) do
        endSession(citizenid)
    end
end)

QBCore.Functions.CreateCallback('shift_management:server:getDutyStats', function(source, cb, citizenid)
    local Player = QBCore.Functions.GetPlayer(source)
    citizenid = tostring(citizenid or '')

    if not Player or not Player.PlayerData.job.isboss or citizenid == '' then
        cb(nil)
        return
    end

    local session = activeSessions[citizenid]
    local liveSeconds = session and (os.time() - session.start) or 0

    local last14 = tonumber(MySQL.scalar.await(
        'SELECT COALESCE(SUM(seconds),0) FROM shift_management_duty_log WHERE citizenid = ? AND work_date >= DATE_SUB(CURDATE(), INTERVAL 14 DAY)',
        { citizenid }
    )) or 0

    local last30 = tonumber(MySQL.scalar.await(
        'SELECT COALESCE(SUM(seconds),0) FROM shift_management_duty_log WHERE citizenid = ? AND work_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)',
        { citizenid }
    )) or 0

    local totalAllTime = tonumber(MySQL.scalar.await(
        'SELECT COALESCE(SUM(seconds),0) FROM shift_management_duty_log WHERE citizenid = ?',
        { citizenid }
    )) or 0

    local rows = MySQL.query.await(
        'SELECT work_date, seconds FROM shift_management_duty_log WHERE citizenid = ? AND work_date >= DATE_SUB(CURDATE(), INTERVAL 371 DAY) ORDER BY work_date ASC',
        { citizenid }
    ) or {}

    local daily = {}
    for _, row in ipairs(rows) do
        daily[#daily + 1] = { date = row.work_date, seconds = tonumber(row.seconds) or 0 }
    end

    if liveSeconds > 0 then
        local today = os.date('%Y-%m-%d')
        local found = false
        for _, entry in ipairs(daily) do
            if entry.date == today then
                entry.seconds = entry.seconds + liveSeconds
                found = true
                break
            end
        end
        if not found then
            daily[#daily + 1] = { date = today, seconds = liveSeconds }
        end
    end

    cb({
        last14Days = last14 + liveSeconds,
        last30Days = last30 + liveSeconds,
        totalAllTime = totalAllTime + liveSeconds,
        onDutyNow = session ~= nil,
        daily = daily,
    })
end)

--- Gjennomsnittlig daglig on-duty-tid (siste 14 dager) på tvers av en liste ansatte.
QBCore.Functions.CreateCallback('shift_management:server:getDutyAverage', function(source, cb, citizenids)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player or not Player.PlayerData.job.isboss or type(citizenids) ~= 'table' or #citizenids == 0 then
        cb(0)
        return
    end

    local placeholders = {}
    for i = 1, #citizenids do placeholders[i] = '?' end

    local total = tonumber(MySQL.scalar.await(
        ('SELECT COALESCE(SUM(seconds),0) FROM shift_management_duty_log WHERE work_date >= DATE_SUB(CURDATE(), INTERVAL 14 DAY) AND citizenid IN (%s)'):format(table.concat(placeholders, ',')),
        citizenids
    )) or 0

    local avgSecondsPerDay = total / (#citizenids * 14)
    cb(avgSecondsPerDay)
end)
