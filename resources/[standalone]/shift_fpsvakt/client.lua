-- FPS-vakt: passiv måling av FPS hos spillerne. Ingen UI, ingen tegning og ingen
-- løkke hvert bilde: én sjekk i sekundet (bildeteller-forskjell), og ett lite
-- sammendrag til serveren hvert 5. minutt. Samme kode på dev og prod.
local Agg = require 'shared.agg'

local SEND_MS = 300000
local CELL = 200.0
local ACTIVE_MS = 30000          -- teller bare når spilleren har beveget seg/kameraet de siste 30 s (ikke AFK/alt-tab)
local DROP_RATIO = 0.6           -- «fall» = under 60 % av spillerens egen normale FPS
local DROP_MAX_FPS = 45          -- ... og under 45 FPS
local BASELINE_MIN_SECS = 120    -- egen normal regnes først etter 2 min med data
local SPAWN_SECS = 90

local playerState = LocalPlayer.state

-- Spillerens egen normal: median av hele økta (histogram, billig).
local sessionHist, sessionSecs = {}, 0
local function baseline()
    if sessionSecs < BASELINE_MIN_SECS then return nil end
    return Agg.histPercentile(sessionHist, 0.5)
end

local function newBatch()
    return { hist = {}, total = Agg.newStat(), cells = {}, situations = {}, interiors = {}, drops = {} }
end
local batch = newBatch()

local function add(stat, fps, low, drop)
    stat.n = stat.n + 1
    stat.sum = stat.sum + fps
    if low then stat.low = stat.low + 1 end
    if drop then stat.drop = stat.drop + 1 end
end

local function situation(key, fps, low, drop)
    local s = batch.situations[key]
    if not s then s = Agg.newStat(); batch.situations[key] = s end
    add(s, fps, low, drop)
end

local zoneLabels = {}
local function zoneName(x, y, z)
    local code = GetNameOfZone(x, y, z)
    local label = zoneLabels[code]
    if not label then
        label = GetLabelText(code)
        if not label or label == 'NULL' then label = code end
        zoneLabels[code] = label
    end
    return label
end

local function nearbyPlayers(coords)
    local count = 0
    for _, id in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(id)
        if ped ~= 0 and #(GetEntityCoords(ped) - coords) < 150.0 then count = count + 1 end
    end
    return count
end

local function send()
    if batch.total.n > 0 then
        local w, h = GetActiveScreenResolution()
        batch.res = ('%dx%d'):format(w, h)
        TriggerServerEvent('shift_fpsvakt:sammendrag', batch)
    end
    batch = newBatch()
end

CreateThread(function()
    local lastFrames, lastAt = GetFrameCount(), GetGameTimer()
    local lastPos, lastHeading, activeAt = vec3(0, 0, 0), 0.0, 0
    local spawnAt, wasLoggedIn = nil, false
    local dropRun, dropInfo = 0, nil
    local nextSend = GetGameTimer() + SEND_MS
    local nextPlayersAt, playersNear = 0, 0

    while true do
        Wait(1000)
        local now = GetGameTimer()
        local frames = GetFrameCount()
        local fps = (frames - lastFrames) * 1000.0 / math.max(1, now - lastAt)
        lastFrames, lastAt = frames, now

        local loggedIn = playerState.isLoggedIn == true
        if loggedIn and not wasLoggedIn then spawnAt = now end
        wasLoggedIn = loggedIn

        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local heading = GetGameplayCamRelativeHeading() + GetEntityHeading(ped)
        if #(coords - lastPos) > 0.5 or math.abs(heading - lastHeading) > 2.0 then activeAt = now end
        lastPos, lastHeading = coords, heading

        -- Bare vanlig spill: innlogget, ikke pausemeny/lasting/svart skjerm, og ikke AFK.
        local valid = loggedIn and not IsPauseMenuActive() and IsScreenFadedIn()
            and not IsPlayerSwitchInProgress() and now - activeAt < ACTIVE_MS and fps > 0

        if valid then
            local bucket = math.min(Agg.MAX_BUCKET, math.floor(fps / Agg.BUCKET)) + 1
            sessionHist[bucket] = (sessionHist[bucket] or 0) + 1
            sessionSecs = sessionSecs + 1
            batch.hist[bucket] = (batch.hist[bucket] or 0) + 1

            local base = baseline()
            local low = fps < 30
            local drop = base ~= nil and fps < base * DROP_RATIO and fps < DROP_MAX_FPS

            add(batch.total, fps, low, drop)

            local cellKey = ('%d:%d'):format(math.floor(coords.x / CELL), math.floor(coords.y / CELL))
            local cell = batch.cells[cellKey]
            if not cell then
                cell = Agg.newStat(); cell.zone = zoneName(coords.x, coords.y, coords.z)
                batch.cells[cellKey] = cell
            end
            add(cell, fps, low, drop)

            local veh = GetVehiclePedIsIn(ped, false)
            local speed = veh ~= 0 and GetEntitySpeed(veh) * 3.6 or 0
            local interior = GetInteriorFromEntity(ped)
            local reqs = GetNumberOfStreamingRequests()
            local phone, inv = playerState.telefonOpen == true, playerState.invOpen == true
            if now >= nextPlayersAt then
                playersNear = nearbyPlayers(coords)
                nextPlayersAt = now + 10000
            end

            situation(veh ~= 0 and 'bil' or 'fots', fps, low, drop)
            if speed > 80 then situation('fart', fps, low, drop) end
            if phone then situation('telefon', fps, low, drop) end
            if inv then situation('inventar', fps, low, drop) end
            if spawnAt and now - spawnAt < SPAWN_SECS * 1000 then situation('spawn', fps, low, drop) end
            if reqs > 10 then situation('stromming', fps, low, drop) end
            if playersNear > 15 then situation('folk', fps, low, drop) end

            local interiorKey
            if interior ~= 0 then
                situation('interior', fps, low, drop)
                local pos, hash = GetInteriorLocationAndNamehash(interior)
                interiorKey = tostring(hash)
                local it = batch.interiors[interiorKey]
                if not it then
                    it = Agg.newStat(); it.x = math.floor(pos.x); it.y = math.floor(pos.y)
                    batch.interiors[interiorKey] = it
                end
                add(it, fps, low, drop)
            end

            -- Et fall som varer minst 2 s blir én hendelse med kontekst.
            if drop then
                dropRun = dropRun + 1
                if dropRun == 2 and #batch.drops < 10 then
                    dropInfo = {
                        fps = math.floor(fps), base = math.floor(base), secs = 2,
                        x = math.floor(coords.x), y = math.floor(coords.y), zone = cell.zone,
                        veh = veh ~= 0, speed = math.floor(speed), interior = interiorKey or '0',
                        reqs = reqs, phone = phone, inv = inv, players = playersNear,
                        spawn = spawnAt and math.floor((now - spawnAt) / 1000) or 0,
                    }
                    batch.drops[#batch.drops + 1] = dropInfo
                elseif dropRun > 2 and dropInfo then
                    dropInfo.secs = math.min(60, dropRun)
                    if fps < dropInfo.fps then dropInfo.fps = math.floor(fps) end
                end
            else
                dropRun, dropInfo = 0, nil
            end
        end

        if now >= nextSend then
            send()
            nextSend = now + SEND_MS
        end
    end
end)
