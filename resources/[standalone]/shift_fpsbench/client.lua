-- Faste målepunkter: by, politi, sykehus, palmer/trær (der shift_extratrees bytter
-- vegetasjon), strand og landsbygd. Samme punkt, retning, vær og klokke hver gang,
-- så to kjøringer kan sammenlignes direkte.
local POINTS = {
    { name = 'Legion',      x = 215.8,   y = -810.1, z = 30.7, h = 160.0 },
    { name = 'MRPD',        x = 425.1,   y = -979.5, z = 30.7, h = 90.0 },
    { name = 'Pillbox',     x = 298.6,   y = -584.5, z = 43.3, h = 70.0 },
    { name = 'Rockford',    x = -720.0,  y = -160.0, z = 37.0, h = 120.0 },
    { name = 'MirrorPark',  x = 1110.0,  y = -640.0, z = 57.0, h = 180.0 },
    { name = 'Vespucci',    x = -1300.0, y = -1390.0, z = 4.5, h = 290.0 },
    { name = 'Paleto',      x = -150.0,  y = 6300.0, z = 31.4, h = 45.0 },
    { name = 'Skog',        x = -570.0,  y = 5300.0, z = 70.0, h = 250.0 },
}

local SETTLE_MS = 8000   -- la strømming bli ferdig før måling
local SAMPLE_MS = 10000  -- måletid per punkt
local running = false

local function groundZ(x, y, fallback)
    for _ = 1, 20 do
        local ok, z = GetGroundZFor_3dCoord(x, y, 1000.0, false)
        if ok then return z end
        Wait(100)
    end
    return fallback
end

local function measure()
    local times, total, maxFt = {}, 0.0, 0.0
    local start = GetGameTimer()
    while GetGameTimer() - start < SAMPLE_MS do
        SetGameplayCamRelativeHeading(0.0)
        SetGameplayCamRelativePitch(0.0, 1.0)
        local ft = GetFrameTime()
        times[#times + 1] = ft
        total = total + ft
        if ft > maxFt then maxFt = ft end
        Wait(0)
    end
    table.sort(times)
    local n = #times
    -- 1%-lav = FPS ved 99-persentilen av frametid
    local p99 = times[math.max(1, math.ceil(n * 0.99))]
    return {
        avg = n / math.max(total, 0.001),
        low1 = 1.0 / math.max(p99, 0.0001),
        maxMs = maxFt * 1000.0,
        frames = n,
    }
end

RegisterNetEvent('shift_fpsbench:start', function(label)
    if GetInvokingResource() then return end
    if running then
        lib.notify({ type = 'error', description = 'FPS-måling kjører allerede' })
        return
    end
    running = true

    local ped = cache.ped
    local back = GetEntityCoords(ped)
    local backH = GetEntityHeading(ped)
    local state = LocalPlayer.state
    local hadSync = state.syncWeather

    lib.notify({ type = 'inform', duration = 8000,
        description = ('FPS-måling "%s" starter: %d steder, ca. %d s. Ikke rør mus/tastatur.')
            :format(label, #POINTS, math.floor(#POINTS * (SETTLE_MS + SAMPLE_MS + 1500) / 1000)) })

    -- Fast vær og klokke, ellers måler vi været i stedet for serveren.
    state.playerWeather = 'EXTRASUNNY'
    state.syncWeather = false
    Wait(300)
    NetworkOverrideClockTime(13, 0, 0)

    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)

    local rows = {}
    for i, p in ipairs(POINTS) do
        DoScreenFadeOut(300)
        Wait(350)
        RequestCollisionAtCoord(p.x, p.y, p.z)
        SetEntityCoordsNoOffset(ped, p.x, p.y, p.z, false, false, false)
        local z = groundZ(p.x, p.y, p.z)
        SetEntityCoordsNoOffset(ped, p.x, p.y, z, false, false, false)
        SetEntityHeading(ped, p.h)
        NetworkOverrideClockTime(13, 0, 0)
        DoScreenFadeIn(300)
        Wait(SETTLE_MS)
        local r = measure()
        r.name = p.name
        rows[#rows + 1] = r
        print(('[fpsbench] %d/%d %-12s snitt %.1f fps, 1%%-lav %.1f fps'):format(i, #POINTS, p.name, r.avg, r.low1))
    end

    DoScreenFadeOut(300)
    Wait(350)
    SetEntityCoordsNoOffset(ped, back.x, back.y, back.z, false, false, false)
    SetEntityHeading(ped, backH)
    FreezeEntityPosition(ped, false)
    SetEntityInvincible(ped, false)
    state.syncWeather = hadSync ~= false
    DoScreenFadeIn(300)

    local w, h = GetActiveScreenResolution()
    TriggerServerEvent('shift_fpsbench:result', label, rows, { resolution = ('%dx%d'):format(w, h) })
    lib.notify({ type = 'success', duration = 8000, description = ('FPS-måling "%s" ferdig. Resultat i F8 og serverloggen.'):format(label) })
    running = false
end)

-- Spawn-måling: FPS per sekund de første SPAWN_S sekundene etter innlogging (etter
-- multikarakter). Serveren tar bare imot fra spillere med command.fpsbench.
local SPAWN_S = 90
local spawnRecording = false

AddStateBagChangeHandler('isLoggedIn', ('player:%s'):format(cache.serverId), function(_, _, value)
    if not value or spawnRecording then return end
    spawnRecording = true
    CreateThread(function()
        local secs = {}
        for s = 1, SPAWN_S do
            local frames, total, maxFt = 0, 0.0, 0.0
            local start = GetGameTimer()
            while GetGameTimer() - start < 1000 do
                local ft = GetFrameTime()
                frames, total = frames + 1, total + ft
                if ft > maxFt then maxFt = ft end
                Wait(0)
            end
            secs[s] = { fps = frames / math.max(total, 0.001), maxMs = maxFt * 1000.0 }
        end
        local w, h = GetActiveScreenResolution()
        TriggerServerEvent('shift_fpsbench:spawn', secs, { resolution = ('%dx%d'):format(w, h) })
        spawnRecording = false
    end)
end)
