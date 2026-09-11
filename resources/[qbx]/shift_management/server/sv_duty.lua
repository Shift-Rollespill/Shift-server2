if not Config.DutyTracking or not Config.DutyTracking.enabled then return end
local QBCore = exports['qb-core']:GetCoreObject()
local sessions, pending = {}, {}
local ready = promise.new()

local function splitRange(startTime, endTime)
    local ranges = {}
    while startTime < endTime do
        local t = os.date('*t', startTime)
        local midnight = os.time({year=t.year, month=t.month, day=t.day+1, hour=0, min=0, sec=0})
        local finish = math.min(midnight, endTime)
        ranges[#ranges+1] = { date=os.date('%Y-%m-%d', startTime), seconds=finish-startTime }
        startTime = finish
    end
    return ranges
end

-- Reserver tidsintervallet før databasekallet gir fra seg kontrollen.
-- Dermed kan vaktbytte, statistikk og periodisk lagring ikke telle samme tid to ganger.
local function checkpoint(cid, finish)
    local session = sessions[cid]
    if not session or finish <= session.start then return end
    for _, range in ipairs(splitRange(session.start, finish)) do
        pending[#pending+1] = { query='INSERT INTO shift_management_duty_log (citizenid, job, work_date, seconds) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE seconds = seconds + VALUES(seconds)', values={cid, session.job, range.date, range.seconds} }
    end
    session.start = finish
end

local writing
local function persist()
    Citizen.Await(ready)
    while writing do Citizen.Await(writing) end
    if #pending == 0 then return true end
    local batch = pending
    pending = {}
    local done = promise.new()
    writing = done
    local ok, success = pcall(MySQL.transaction.await, batch)
    if not ok or not success then
        for _, entry in ipairs(batch) do pending[#pending+1] = entry end
        print('^1[shift_management]^7 Arbeidstid kunne ikke lagres. Prøver igjen ved neste lagring.')
    end
    writing = nil
    done:resolve(true)
    return ok and success
end

local function finishSource(src)
    for cid, session in pairs(sessions) do
        if session.source == src then
            checkpoint(cid, os.time())
            sessions[cid] = nil
        end
    end
end

local function reconcile(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then finishSource(src) return end
    local data = player.PlayerData
    local cid, job = data.citizenid, data.job
    local old = sessions[cid]
    if old and (old.source ~= src or old.job ~= job.name or not job.onduty) then
        checkpoint(cid, os.time())
        sessions[cid] = nil
    end
    if job.onduty and job.name ~= 'unemployed' and not sessions[cid] then
        sessions[cid] = {job=job.name, start=os.time(), source=src}
    end
end

-- Ansettelsesdato lagres separat fra timeloggen, også før første vakt.
function RecordDutyEmploymentStart(cid, job)
    Citizen.Await(ready)
    MySQL.update.await([[INSERT INTO shift_management_employment (citizenid, job, started_on, start_source)
        VALUES (?, ?, ?, 'hired') ON DUPLICATE KEY UPDATE started_on = VALUES(started_on), start_source = 'hired']],
        {cid, job, os.date('%Y-%m-%d')})
end

local function employmentStart(cid, job, firstDutyDate)
    Citizen.Await(ready)
    local row = MySQL.single.await("SELECT DATE_FORMAT(started_on, '%Y-%m-%d') AS date, start_source FROM shift_management_employment WHERE citizenid = ? AND job = ?", {cid, job})
    if row then return row.date, row.start_source end
    local date = firstDutyDate or os.date('%Y-%m-%d')
    local origin = firstDutyDate and 'first_duty' or 'observed'
    MySQL.update.await('INSERT IGNORE INTO shift_management_employment (citizenid, job, started_on, start_source) VALUES (?, ?, ?, ?)', {cid, job, date, origin})
    -- Les tilbake slik at samtidig ansettelse alltid vinner over historikkens reserveverdi.
    row = MySQL.single.await("SELECT DATE_FORMAT(started_on, '%Y-%m-%d') AS date, start_source FROM shift_management_employment WHERE citizenid = ? AND job = ?", {cid, job})
    return row and row.date or date, row and row.start_source or origin
end

MySQL.ready(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_management_duty_log (
            citizenid VARCHAR(50) NOT NULL, job VARCHAR(50) NOT NULL,
            work_date DATE NOT NULL, seconds INT NOT NULL DEFAULT 0,
            PRIMARY KEY (citizenid, job, work_date)
        )
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS shift_management_employment (
            citizenid VARCHAR(50) NOT NULL, job VARCHAR(50) NOT NULL,
            started_on DATE NOT NULL, start_source VARCHAR(16) NOT NULL,
            PRIMARY KEY (citizenid, job)
        )
    ]])
    ready:resolve(true)
    for _, src in pairs(QBCore.Functions.GetPlayers()) do reconcile(src) end
end)

AddEventHandler('QBCore:Server:SetDuty', function(src) reconcile(src) end)
AddEventHandler('QBCore:Server:OnJobUpdate', function(src) reconcile(src) end)
AddEventHandler('QBCore:Server:OnPlayerLoaded', function(player)
    local src = type(player) == 'table' and player.PlayerData.source or source
    if src and src > 0 then reconcile(src) end
end)
AddEventHandler('QBCore:Server:OnPlayerUnload', function(src) finishSource(src) persist() end)
AddEventHandler('playerDropped', function() finishSource(source) persist() end)
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for cid in pairs(sessions) do checkpoint(cid, os.time()) end
    persist()
end)
CreateThread(function()
    Citizen.Await(ready)
    while true do
        Wait(30000)
        for _, src in pairs(QBCore.Functions.GetPlayers()) do reconcile(src) end
        for cid in pairs(sessions) do checkpoint(cid, os.time()) end
        persist()
    end
end)

local function dateAgo(days)
    local t = os.date('*t')
    return os.date('%Y-%m-%d', os.time({year=t.year, month=t.month, day=t.day-days, hour=12}))
end

QBCore.Functions.CreateCallback('shift_management:server:getDutyStats', function(source, cb, cid)
    local actor = QBCore.Functions.GetPlayer(source)
    if not HasBossPermission(actor, 'employees') or type(cid) ~= 'string' then cb(nil) return end
    local target = QBCore.Functions.GetPlayerByCitizenId(cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(cid)
    local job = actor.PlayerData.job.name
    if not target or target.PlayerData.job.name ~= job then cb(nil) return end
    checkpoint(cid, os.time())
    if not persist() then cb(nil) return end
    local rows = MySQL.query.await("SELECT DATE_FORMAT(work_date, '%Y-%m-%d') AS date, seconds FROM shift_management_duty_log WHERE citizenid = ? AND job = ? ORDER BY work_date", {cid, job}) or {}
    local startedOn, startSource = employmentStart(cid, job, rows[1] and rows[1].date)
    local result = {daily={}, weeks={}, today=0, thisWeek=0, last14Days=0, last30Days=0, totalAllTime=0, onDutyNow=sessions[cid] ~= nil and sessions[cid].job == job}
    result.employmentStart = startedOn
    result.employmentStartSource = startSource
    result.currentDate = os.date('%Y-%m-%d')
    local today, cutoff14, cutoff30 = dateAgo(0), dateAgo(13), dateAgo(29)
    local monday = dateAgo((os.date('*t').wday + 5) % 7)
    local weeks = {}
    for _, row in ipairs(rows) do
        local seconds = tonumber(row.seconds) or 0
        result.totalAllTime = result.totalAllTime + seconds
        if row.date <= today then
            if row.date >= cutoff14 then result.last14Days = result.last14Days + seconds end
            if row.date >= cutoff30 then result.last30Days = result.last30Days + seconds end
            if row.date >= monday then result.thisWeek = result.thisWeek + seconds end
            if row.date == today then result.today = result.today + seconds end
        end
        if row.date >= startedOn then
            result.daily[#result.daily+1] = {date=row.date, seconds=seconds}
            local y,m,d = row.date:match('(%d+)-(%d+)-(%d+)')
            local stamp = os.time({year=tonumber(y), month=tonumber(m), day=tonumber(d), hour=12})
            local t = os.date('*t', stamp)
            local week = os.date('%Y-%m-%d', os.time({year=t.year, month=t.month, day=t.day-(t.wday+5)%7, hour=12}))
            weeks[week] = (weeks[week] or 0) + seconds
        end
    end
    for week, seconds in pairs(weeks) do result.weeks[#result.weeks+1] = {date=week, seconds=seconds} end
    table.sort(result.weeks, function(a,b) return a.date > b.date end)
    cb(result)
end)

QBCore.Functions.CreateCallback('shift_management:server:getDutyAverage', function(source, cb, citizenids)
    local actor = QBCore.Functions.GetPlayer(source)
    if not HasBossPermission(actor, 'dashboard') or type(citizenids) ~= 'table' or #citizenids == 0 or #citizenids > 1000 then cb(0) return end
    local job = actor.PlayerData.job.name
    local ids, seen, placeholders = {}, {}, {}
    for _, cid in ipairs(citizenids) do
        if type(cid) == 'string' and not seen[cid] then
            local target = QBCore.Functions.GetPlayerByCitizenId(cid) or QBCore.Functions.GetOfflinePlayerByCitizenId(cid)
            if target and target.PlayerData.job.name == job then
                seen[cid] = true
                ids[#ids+1] = cid
                placeholders[#placeholders+1] = '?'
                checkpoint(cid, os.time())
            end
        end
    end
    local count = #ids
    if count == 0 or not persist() then cb(0) return end
    ids[#ids+1], ids[#ids+2], ids[#ids+3] = job, dateAgo(13), dateAgo(0)
    local total = tonumber(MySQL.scalar.await(('SELECT COALESCE(SUM(seconds),0) FROM shift_management_duty_log WHERE citizenid IN (%s) AND job = ? AND work_date BETWEEN ? AND ?'):format(table.concat(placeholders, ',')), ids)) or 0
    cb(total / (count * 14))
end)
