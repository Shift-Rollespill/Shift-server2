-- Intro-film før tutorialen (som NoPixel): smale filmstriper, kameraet glir
-- rolig rett fram mot noen steder i byen med en kort tekstlinje nederst, og
-- til slutt kommer Shift-logoen over skylinen. Ekte spillkameraer, ingen
-- videofil. Steder, tekster og tider står i Config.Intro i config.lua.
--
-- Vær og tid: soloppgang og klart vær settes BARE hos denne spilleren, via
-- Renewed_Weathersync sin egen per-spiller-bryter (LocalPlayer.state.syncWeather).
-- Andre spillere merker ingenting, og serverens vær kommer tilbake etterpå.

local running = false
local skipped = false
local shotClock = nil -- klokkeslett for klippet som vises nå (shot.clockTime)

local function fadeOut(ms)
    DoScreenFadeOut(ms)
    local deadline = GetGameTimer() + ms + 1500
    while not IsScreenFadedOut() and GetGameTimer() < deadline do Wait(0) end
end

local function fadeIn(ms)
    DoScreenFadeIn(ms)
    local deadline = GetGameTimer() + ms + 1500
    while not IsScreenFadedIn() and GetGameTimer() < deadline do Wait(0) end
end

--- Laster inn området mens skjermen er svart, så ingenting popper inn.
local function loadArea(pos)
    SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)
    RequestCollisionAtCoord(pos.x, pos.y, pos.z)
    NewLoadSceneStartSphere(pos.x, pos.y, pos.z, 250.0, 0)

    local deadline = GetGameTimer() + (Config.Intro.LoadTimeout or 3000)
    while not IsNewLoadSceneLoaded() and GetGameTimer() < deadline do Wait(0) end
    NewLoadSceneStop()
end

local function lerp(a, b, t) return a + (b - a) * t end

local function lerpVec(a, b, t)
    return vector3(lerp(a.x, b.x, t), lerp(a.y, b.y, t), lerp(a.z, b.z, t))
end

--- Myk start og myk stopp (som en kamerakran), ingen rykk.
local function ease(t)
    return -(math.cos(math.pi * t) - 1) / 2
end

--- Kamerarotasjon som ser fra `pos` mot `target`.
local function lookRotation(pos, target)
    local d = target - pos
    local pitch = math.deg(math.atan(d.z, math.sqrt(d.x * d.x + d.y * d.y)))
    local yaw = -math.deg(math.atan(d.x, d.y))
    return pitch, yaw
end

--- Skjuler hele shift_hud: ringene (setSpawnHidden) og minimapet/kompasset
--- (hudOff, som minimapet følger).
local function setHudHidden(hidden)
    if GetResourceState('shift_hud') ~= 'started' then return end
    pcall(function() exports.shift_hud:setSpawnHidden(hidden) end)
    pcall(function()
        if hidden then exports.shift_hud:hudOff() else exports.shift_hud:hudOn() end
    end)
end

--- Lokalt vær og tid for denne spilleren alene.
local paused = false

local function weatherSyncRunning()
    return GetResourceState('Renewed_Weathersync') == 'started'
end

local function localWeather(on)
    local cfg = Config.Intro
    local state = LocalPlayer.state

    if on then
        if weatherSyncRunning() then
            -- Renewed_Weathersync slutter å synke vær og tid for OSS (bare
            -- denne klienten, ikke replikert) og holder playerWeather.
            paused = true
            state:set('playerWeather', cfg.Weather or 'EXTRASUNNY', false)
            state:set('syncWeather', false, false)
        end
        ClearOverrideWeather()
        SetRainLevel(0.0)
        if cfg.Weather then SetWeatherTypeNowPersist(cfg.Weather) end
        return
    end

    ClearWeatherTypePersist()
    if paused then
        paused = false
        -- Tilbake til serverens vær og klokke: Renewed setter begge på nytt
        -- når syncWeather blir true igjen.
        state:set('syncWeather', true, false)
    else
        NetworkClearClockTimeOverride()
    end
end

--- Kjører ett skudd: kameraet glir med jevn, rolig fart fra `from` mot `to`
--- (som en kamerakran som allerede er i bevegelse, ingen start fra
--- stillstand) og ser mot `look` / fra `lookFrom` mot `lookTo`. Farten styres
--- av `speed` (meter per sekund). Klippet slutter når `duration` er ute, selv
--- om kameraet ikke har nådd `to` ennå. Retning og zoom følger hvor langt
--- kameraet faktisk har kommet, så alt beveger seg like rolig.
local function runShot(cam, shot)
    local cfg = Config.Intro
    local lookFrom = shot.lookFrom or shot.look
    local lookTo = shot.lookTo or shot.look
    local fovFrom = shot.fov or 50.0
    local fovTo = shot.fovTo or (fovFrom - 4.0) -- litt innzoom over hele strekningen
    local total = #(shot.to - shot.from)
    local speed = shot.speed or cfg.Speed or 4.0
    local start = GetGameTimer()

    while not skipped do
        local elapsed = (GetGameTimer() - start) / 1000.0
        local t = total > 0.01 and math.min(elapsed * speed / total, 1.0) or 1.0

        local pos = lerpVec(shot.from, shot.to, t)
        local target = lerpVec(lookFrom, lookTo, t)
        local pitch, yaw = lookRotation(pos, target)

        SetCamCoord(cam, pos.x, pos.y, pos.z)
        SetCamRot(cam, pitch, shot.roll or 0.0, yaw, 2)
        SetCamFov(cam, lerp(fovFrom, fovTo, t))
        SetFocusPosAndVel(pos.x, pos.y, pos.z, 0.0, 0.0, 0.0)

        -- Stopper når klippet er ferdig (introen setter shot._done).
        if shot._done then break end
        Wait(0)
    end
end

--- Spiller introen. Blokkerer til den er ferdig (eller hoppet over).
--- opts.handoff = true: brukes når shift_multikarakter spiller introen for en
--- ny karakter rett før gåturen fra flyplassen. Da blir skjermen stående
--- svart og spilleren låst etterpå, så multikarakter kan ta over sømløst.
function PlayIntro(opts)
    opts = opts or {}
    local cfg = Config.Intro
    if running or not cfg or not cfg.Enabled or #(cfg.Shots or {}) == 0 then return end

    running, skipped = true, false

    local playerId = PlayerId()
    local ped = PlayerPedId()
    local fade = cfg.FadeMs or 600

    -- Svart skjerm først, så HUD-en ikke rekker å vises.
    fadeOut(fade)
    setHudHidden(true)
    DisplayRadar(false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetPlayerControl(playerId, false, 0)
    localWeather(true)

    -- Klokka for klippet som vises nå (shot.clockTime), ellers ClockTime.
    shotClock = nil

    -- Hvert bilde: blokker input, skjul GTA-HUD, og hold klokka på soloppgang.
    CreateThread(function()
        while running do
            DisableAllControlActions(0)
            HideHudAndRadarThisFrame()
            local clock = shotClock or cfg.ClockTime
            if clock then
                NetworkOverrideClockTime(clock[1] or 6, clock[2] or 30, 0)
            end
            if cfg.Weather then
                SetWeatherTypeNowPersist(cfg.Weather)
            end
            if cfg.Skippable and IsDisabledControlJustReleased(0, 194) then -- BACKSPACE
                skipped = true
            end
            Wait(0)
        end
    end)

    SendNUIMessage({ action = 'cine', state = 'open', skippable = cfg.Skippable == true, music = cfg.Music or false })

    -- Musikkens klokke: låta starter nå, så GetGameTimer() - musicT0 er hvor
    -- langt ut i låta vi er. Brukes til å treffe droppet med tittelen.
    local musicT0 = GetGameTimer()
    local dropAt = cfg.Music and cfg.Music.dropAtMs or nil
    local titleIndex
    for n = 1, #cfg.Shots do
        if cfg.Shots[n].title then titleIndex = n break end
    end

    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)

    for i = 1, #cfg.Shots do
        if skipped then break end
        local shot = cfg.Shots[i]

        -- Skjermen er svart her. Hold den svart en liten stund mellom klippene
        -- (minst BlackMs), mens neste område laster inn.
        local blackUntil = GetGameTimer() + (i > 1 and (cfg.BlackMs or 700) or 0)
        loadArea(shot.from)

        -- Første bilde av skuddet på plass før vi toner inn.
        local pitch, yaw = lookRotation(shot.from, shot.lookFrom or shot.look)
        SetCamCoord(cam, shot.from.x, shot.from.y, shot.from.z)
        SetCamRot(cam, pitch, shot.roll or 0.0, yaw, 2)
        SetCamFov(cam, shot.fov or 50.0)
        SetCamActive(cam, true)
        RenderScriptCams(true, false, 0, true, true)

        -- Klokka for dette klippet (kveld, morgen osv.).
        shotClock = shot.clockTime

        -- Kameraet begynner å gli allerede mens skjermen er svart, så det er i
        -- full fart når bildet toner inn (ingen start fra stillstand).
        local shotDone = false
        shot._done = false
        CreateThread(function()
            runShot(cam, shot)
            shotDone = true
        end)

        -- Litt helt svart mellom klippene, og minst PrerollMs med kameraet
        -- i bevegelse før vi toner inn.
        local rollUntil = GetGameTimer() + (cfg.PrerollMs or 600)
        while (GetGameTimer() < blackUntil or GetGameTimer() < rollUntil) and not skipped do Wait(0) end

        SendNUIMessage({ action = 'cine', state = 'shot', text = shot.text })
        local shotStart = GetGameTimer()

        -- Siste klipp: musikken toner rolig ut over hele klippet.
        if i == #cfg.Shots then
            SendNUIMessage({ action = 'cine', state = 'musicOut', ms = shot.duration + fade })
        end

        -- Stor tittel ("SHIFT ROLLESPILL"): på droppet i musikken hvis det er
        -- satt (Music.dropAtMs), ellers litt ut i klippet.
        local titleAt
        if shot.title then
            if dropAt and i == titleIndex then
                titleAt = math.max(shotStart + 600, musicT0 + dropAt)
            else
                titleAt = shotStart + (shot.titleDelay or cfg.TitleDelayMs or 2500)
            end
        end
        if shot.title then
            CreateThread(function()
                local showAt = titleAt
                while GetGameTimer() < showAt and not shot._done and not skipped do Wait(0) end
                if not shot._done and not skipped then
                    SendNUIMessage({ action = 'cine', state = 'title', title = shot.title })
                end
            end)
        end

        fadeIn(fade)

        -- Ton ut mot slutten av skuddet, mens kameraet fortsatt glir.
        local fadeAt = shotStart + math.max(0, shot.duration - fade)

        -- Klippene før tittelklippet deler tida fram til droppet likt, så
        -- tittelklippet starter titleLeadMs før droppet, uansett lastetid.
        -- Regnes ut på nytt for hvert klipp, så forsinkelser fordeles jevnt.
        if dropAt and titleIndex and i < titleIndex then
            local lead = cfg.Music.titleLeadMs or 2500
            local perCut = fade + math.max(cfg.BlackMs or 700, cfg.PrerollMs or 600) + 600 -- ut + svart + lasting
            local left = titleIndex - i -- klipp igjen før tittelen, dette inkludert
            local target = musicT0 + dropAt - lead
            local visible = (target - shotStart - left * perCut) / left
            fadeAt = shotStart + math.max(3000, visible)
        end

        -- Tittelklippet står minst 5 sekunder etter at tittelen har kommet.
        if titleAt then
            fadeAt = math.max(fadeAt, titleAt + 5000)
        end
        while GetGameTimer() < fadeAt and not skipped do Wait(0) end

        SendNUIMessage({ action = 'cine', state = 'clear' })
        -- Hoppet over: musikken toner ut med en gang.
        if skipped then
            SendNUIMessage({ action = 'cine', state = 'musicOut' })
        end
        fadeOut(skipped and 250 or fade)
        shot._done = true

        local deadline = GetGameTimer() + 2000
        while not shotDone and GetGameTimer() < deadline do Wait(0) end
    end

    -- Tilbake til spilleren.
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    ClearFocus()

    SendNUIMessage({ action = 'cine', state = 'close' })

    running = false -- stopper klokke-/værtråden
    Wait(0)
    localWeather(false)

    ped = PlayerPedId()
    SetEntityInvincible(ped, false)

    -- Overlevering til shift_multikarakter: la skjermen være svart og
    -- spilleren låst; multikarakter viser gåturen og så HUD-en selv.
    if opts.handoff then return end

    FreezeEntityPosition(ped, false)
    SetPlayerControl(playerId, true, 0)
    DisplayRadar(true)
    setHudHidden(false)

    fadeIn(fade)
end

-- Satt når introen allerede er spilt i spawn-flyten (ny karakter), så
-- tutorialen ikke spiller den en gang til etterpå.
IntroPlayedForSpawn = false

-- shift_multikarakter ber om introen for en ny karakter mens skjermen er
-- svart, og venter på 'shift_tutorial:client:spawnIntroDone' før gåturen.
AddEventHandler('shift_tutorial:client:playSpawnIntro', function()
    CreateThread(function()
        local ok, should = pcall(lib.callback.await, 'shift_tutorial:server:shouldShow', false)
        if ok and should and Config.Intro and Config.Intro.Enabled then
            local played, err = pcall(PlayIntro, { handoff = true })
            if not played then
                print(('[shift_tutorial] intro-filmen feilet: %s'):format(err))
                RenderScriptCams(false, false, 0, true, true)
                ClearFocus()
            end
            IntroPlayedForSpawn = true
        end
        TriggerEvent('shift_tutorial:client:spawnIntroDone')
    end)
end)

function IntroRunning()
    return running
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or not running then return end
    running = false
    RenderScriptCams(false, false, 0, true, true)
    ClearFocus()
    localWeather(false)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityInvincible(ped, false)
    SetPlayerControl(PlayerId(), true, 0)
    setHudHidden(false)
    DoScreenFadeIn(0)
end)
