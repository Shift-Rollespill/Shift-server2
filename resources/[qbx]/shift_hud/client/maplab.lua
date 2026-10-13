local config = require('configs.config')

-- Kartlab: tiltak mot at blips og GPS-linjen havner utenfor kartsirkelen.
--
-- Blips og ruten klippes av 'minimap'-komponentens rektangel, ikke av masken.
-- Rektanglet er bredere enn UI-sirkelen (stage-aspekt 191:136), sa de kan ligge i
-- sidefeltene. Tre uavhengige tiltak, alle AV som standard (config.mapClip),
-- som kan byttes live uten restart:
--
--   /kartlab klipp sirkel|bred     'minimap'-komponenten far en smalere rekt (klipper
--                                  blips OG GPS-linjen til sirkelen, men kartet og
--                                  blip-ikonene presses i bredden)
--   /kartlab bredde <1.0-1.4>      hvor smal den rekten er, x sirkelens bredde:
--                                  1.0 = kvadratisk (klipper best, presser mest),
--                                  1.4 = som originalen (ingen presse, ingen klipping).
--                                  Slar ogsa pa klipp sirkel. Prov f.eks. 1.2
--   /kartlab maske1g pa|av         bytt ogsa ut radarmask1g
--   /kartlab blip <meter>|av       skjul blips lenger unna enn dette pa minikartet
--                                  (de vises fortsatt pa pausekartet)
--   /kartlab kalibrer              legger ut blips nummerert 1-9 (n x 50 m) rundt deg;
--                                  hoyeste nummer som ligger INNE i sirkelen = kartets
--                                  radius, brukes til blip-radiusen over
--   /kartlab refresh               gjor pausekart-runden na (samme som ESC og ut igjen)
--   /kartlab nullstill             tilbake til config
--   /kartlab                       viser status
-- Valgene lagres pa din klient (KVP). Naar du vet hva som virker, sett det i
-- configs/config.lua (mapClip) sa gjelder det for alle.

local LAB_KEY = 'mapLab'
local BLIP_TYPE_WAYPOINT = 8
local MAX_BLIP_SPRITE = 900
-- SetBlipDisplay: 2/6/8/10 = hovedkart + minikart, 5/9 = bare minikart,
-- 3/4 = bare hovedkart, 0/1/7 = vises aldri. Klippingen rorer BARE blips som
-- faktisk vises pa minikartet: de skjules (3 = bare pausekartet, 0 for dem som
-- bare fantes pa minikartet) og far tilbake sin opprinnelige verdi.
local HIDE_AS = { [2] = 3, [6] = 3, [8] = 3, [10] = 3, [5] = 0, [9] = 0 }
local PASS_INTERVAL = 1500
local SPRITE_SCAN_INTERVAL = 10000

local defaults = type(config.mapClip) == 'table' and config.mapClip or {}
local blipRadius = tonumber(defaults.blipRadius) or 0.0
local tripEnabled = defaults.pauseTrip ~= false
local tripScheduled = false

local hidden = {}        -- blip -> { display = opprinnelig, hiddenAs = hva vi satte }
local activeSprites = {} -- sprite-ID-er som har blips (skannes sjeldnere enn blips selv)
local nextSpriteScan = 0
local calibration = {}   -- blip -> nummer
local clipThreadRunning = false

local function say(text)
    print(('[kartlab] %s'):format(text))
    if lib and lib.notify then
        lib.notify({ title = 'Kartlab', description = text, type = 'inform' })
    end
end

-- Blip-klipping ---------------------------------------------------------------

local function restoreHidden()
    for blip, info in pairs(hidden) do
        if DoesBlipExist(blip) and GetBlipInfoIdDisplay(blip) == info.hiddenAs then
            SetBlipDisplay(blip, info.display)
        end
    end
    hidden = {}
end

-- Alle 900 sprite-ID-er skannes bare hvert 10. sekund; mellom skannene gar
-- passene bare over de som faktisk har blips (vanligvis 20-60).
local function scanSprites()
    activeSprites = {}
    for sprite = 0, MAX_BLIP_SPRITE do
        if DoesBlipExist(GetFirstBlipInfoId(sprite)) then
            activeSprites[#activeSprites + 1] = sprite
        end
    end
end

local function clipPass()
    local ped = cache.ped
    local coords = GetEntityCoords(ped)
    local radiusSq = blipRadius * blipRadius
    local northBlip = GetNorthRadarBlip()
    local playerBlip = GetMainPlayerBlipId()

    local now = GetGameTimer()
    if now >= nextSpriteScan then
        nextSpriteScan = now + SPRITE_SCAN_INTERVAL
        scanSprites()
    end

    for i = 1, #activeSprites do
        local sprite = activeSprites[i]
        -- Veipunktet vises av shift_hud sin egen rute-merkelapp og beholdes.
        if sprite ~= BLIP_TYPE_WAYPOINT then
            local blip = GetFirstBlipInfoId(sprite)
            while DoesBlipExist(blip) do
                if blip ~= northBlip and blip ~= playerBlip and not calibration[blip]
                    and GetBlipInfoIdEntityIndex(blip) ~= ped then
                    local blipCoords = GetBlipCoords(blip)
                    local dx, dy = coords.x - blipCoords.x, coords.y - blipCoords.y
                    if dx * dx + dy * dy > radiusSq then
                        if not hidden[blip] then
                            local display = GetBlipInfoIdDisplay(blip)
                            local hiddenAs = HIDE_AS[display]
                            if hiddenAs then
                                hidden[blip] = { display = display, hiddenAs = hiddenAs }
                                SetBlipDisplay(blip, hiddenAs)
                            end
                        end
                    elseif hidden[blip] then
                        -- Bare hvis ingen andre har endret den i mellomtiden.
                        if GetBlipInfoIdDisplay(blip) == hidden[blip].hiddenAs then
                            SetBlipDisplay(blip, hidden[blip].display)
                        end
                        hidden[blip] = nil
                    end
                end
                blip = GetNextBlipInfoId(sprite)
            end
        end
    end

    for blip in pairs(hidden) do
        if not DoesBlipExist(blip) then hidden[blip] = nil end
    end
end

-- Traden finnes bare mens en radius er satt, og avslutter seg selv ellers.
local function ensureClipThread()
    if clipThreadRunning or blipRadius <= 0 then return end
    clipThreadRunning = true
    nextSpriteScan = 0
    CreateThread(function()
        while blipRadius > 0 do
            if not IsPauseMenuActive() then clipPass() end
            Wait(PASS_INTERVAL)
        end
        restoreHidden()
        clipThreadRunning = false
    end)
end

local function setBlipRadius(value)
    blipRadius = math.max(0.0, tonumber(value) or 0.0)
    if blipRadius > 0 then
        ensureClipThread()
    else
        restoreHidden()
    end
end

-- Kalibrering -----------------------------------------------------------------

local function toggleCalibration()
    if next(calibration) then
        for blip in pairs(calibration) do RemoveBlip(blip) end
        calibration = {}
        return false
    end

    local origin = GetEntityCoords(cache.ped)
    for n = 1, 9 do
        local angle = math.rad(n * 40.0)
        local distance = 50.0 * n
        local blip = AddBlipForCoord(origin.x + math.cos(angle) * distance,
            origin.y + math.sin(angle) * distance, origin.z)
        SetBlipSprite(blip, 1)
        SetBlipColour(blip, 5)
        SetBlipScale(blip, 0.9)
        SetBlipAsShortRange(blip, false)
        ShowNumberOnBlip(blip, n)
        calibration[blip] = n
    end
    return true
end

-- Lagring og kommandoer -------------------------------------------------------

local function loadSaved()
    local saved = LoadData and LoadData(LAB_KEY)
    return type(saved) == 'table' and saved or {}
end

local function save(changes)
    local saved = loadSaved()
    for key, value in pairs(changes) do saved[key] = value end
    SaveData(LAB_KEY, saved)
end

-- Pausekart-runden ------------------------------------------------------------
-- Kartet (maske, layout, kartfliser) blir ikke tatt i bruk riktig av GTA for pausemenyen
-- har vaert apnet og lukket en gang: da bygges minikartet pa nytt. Samme runde som nar du
-- selv trykker ESC og ut igjen, men automatisk, en gang per okt, og skjult bak en kort
-- fade. Kjorer forst nar HUD-en faktisk vises (etter spawn-cinematicen).
local TRIP_FADE_OUT_MS = 150
local TRIP_FADE_IN_MS = 350

local function pauseTrip()
    if IsPauseMenuActive() or GetPauseMenuState() ~= 0 then return false end

    -- Fade bare hvis skjermen ikke allerede er svart.
    local fade = not IsScreenFadedOut()
    if fade then
        DoScreenFadeOut(TRIP_FADE_OUT_MS)
        local deadline = GetGameTimer() + 1000
        while not IsScreenFadedOut() and GetGameTimer() < deadline do Wait(0) end
    end

    pcall(function() ActivateFrontendMenu(joaat('FE_MENU_VERSION_MP_PAUSE'), false, -1) end)
    local deadline = GetGameTimer() + 1500
    while not IsPauseMenuActive() and GetGameTimer() < deadline do Wait(0) end
    Wait(250) -- la menyen bygge seg ferdig, som nar du apner den selv

    -- Lukk igjen, og aldri la den bli staende.
    deadline = GetGameTimer() + 2500
    while (IsPauseMenuActive() or GetPauseMenuState() ~= 0) and GetGameTimer() < deadline do
        SetFrontendActive(false)
        Wait(100)
    end

    if fade then DoScreenFadeIn(TRIP_FADE_IN_MS) end
    return true
end

local function hudIsShowing()
    local ok, state = pcall(function() return exports.shift_hud:getHudState() end)
    return ok and type(state) == 'table' and state.isOpen and not state.spawnHidden
end

local function scheduleTrip()
    if tripScheduled or not tripEnabled then return end
    tripScheduled = true
    CreateThread(function()
        Wait(1200) -- visningsanimasjonen til kartet er ferdig
        local deadline = GetGameTimer() + 30000
        while GetGameTimer() < deadline and not (hudIsShowing() and not IsNuiFocused()) do
            Wait(250)
        end
        pauseTrip()
    end)
end

-- Layout-endring krever at GTA bygger kartteksturene pa nytt; samme korte
-- bigmap-blink som andre sirkelkart bruker. DrawMapFrame kjorer pa nytt etterpa.
local function refreshRadar(delay)
    CreateThread(function()
        if delay then Wait(delay) end
        if IsPauseMenuActive() then return end
        DisplayRadar(false)
        SetRadarBigmapEnabled(true, false)
        Wait(50)
        SetRadarBigmapEnabled(false, false)
        SetMapClip({})
    end)
end

local function applySaved()
    local saved = loadSaved()
    if saved.circleRect ~= nil or saved.mask1g ~= nil or saved.circleWidth ~= nil then
        SetMapClip({ circleRect = saved.circleRect, mask1g = saved.mask1g, circleWidth = saved.circleWidth })
    end
    if saved.blipRadius ~= nil then
        setBlipRadius(saved.blipRadius)
    else
        ensureClipThread()
    end

    -- Samme oppfriskning som /kartlab gjor etter en endring: GTA bygger kartteksturene
    -- pa nytt med ferdig layout. Venter til visningsanimasjonen er ferdig.
    if GetMapClip().circleRect then refreshRadar(1000) end

    -- Og selve pausekart-runden, en gang per okt.
    scheduleTrip()
end

AddEventHandler('shift_hud:client:minimapReady', applySaved)

local function status()
    local clip = GetMapClip()
    local hiddenCount = 0
    for _ in pairs(hidden) do hiddenCount = hiddenCount + 1 end
    say(('klipp=%s  bredde=%.2f  maske1g=%s  blip=%s  skjulte blips=%d'):format(
        clip.circleRect and 'sirkel' or 'bred', clip.circleWidth or 1.0,
        clip.mask1g and 'pa' or 'av',
        blipRadius > 0 and (math.floor(blipRadius) .. ' m') or 'av', hiddenCount))
end

RegisterCommand('kartlab', function(_, args)
    local what, value = args[1], args[2]

    if what == 'klipp' and (value == 'sirkel' or value == 'bred') then
        SetMapClip({ circleRect = value == 'sirkel' })
        save({ circleRect = value == 'sirkel' })
        refreshRadar()
    elseif what == 'bredde' and tonumber(value) then
        SetMapClip({ circleRect = true, circleWidth = tonumber(value) })
        save({ circleRect = true, circleWidth = GetMapClip().circleWidth })
        refreshRadar()
    elseif what == 'maske1g' and (value == 'pa' or value == 'av') then
        SetMapClip({ mask1g = value == 'pa' })
        save({ mask1g = value == 'pa' })
        refreshRadar()
    elseif what == 'blip' and value then
        local meters = value == 'av' and 0 or tonumber(value)
        if not meters then
            say('Bruk: /kartlab blip <meter>|av')
            return
        end
        setBlipRadius(meters)
        save({ blipRadius = blipRadius })
    elseif what == 'refresh' then
        CreateThread(pauseTrip)
        return
    elseif what == 'kalibrer' then
        say(toggleCalibration()
            and 'Blips 1-9 (n x 50 m) lagt ut. Hoyeste nummer INNE i sirkelen = radius. Kjor igjen for a fjerne.'
            or 'Kalibreringsblips fjernet.')
        return
    elseif what == 'nullstill' then
        SaveData(LAB_KEY, {})
        SetMapClip({ circleRect = defaults.circleRect == true, mask1g = defaults.mask1g == true,
            circleWidth = defaults.circleWidth })
        setBlipRadius(tonumber(defaults.blipRadius) or 0.0)
        refreshRadar()
    elseif what ~= nil then
        say('Bruk: /kartlab klipp sirkel|bred, bredde <1.0-1.4>, maske1g pa|av, blip <meter>|av, kalibrer, refresh, nullstill')
        return
    end

    status()
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    restoreHidden()
    for blip in pairs(calibration) do RemoveBlip(blip) end
end)
