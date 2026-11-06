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
--   /kartlab refresh               apner og lukker pausekartet na (samme som ESC og ut igjen)
--   /kartlab oppstart <steg> pa|av slar av/pa et oppstartssteg (puls, fliser, refresh, alt)
--                                  for a finne hva som gjor kartet gratt; restart shift_hud etterpa
--   /kartlab test <metode>         prov en usynlig mate a laste kartet pa nytt (grått kart
--                                  etter innlogging): flis, stort, prolog, golf, tommeny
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
-- Bare manuelt med /kartlab refresh: apner og lukker pausekartet (bak en kort fade),
-- samme som nar du selv trykker ESC og ut igjen. Den kjorer IKKE automatisk lenger;
-- svart skjerm + ESC-kartet ved innlogging var uonsket.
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

-- Usynlige alternativer til pausekart-runden (testes med /kartlab test) ------
-- Kartet blir gratt nar kartfilmen (minimap_main_map.gfx) startet for kartflisene
-- fra shift_kart var klare; den laster dem bare nar den starter. Hver metode under
-- prover a fa GTA til a starte kartet pa nytt uten a vise pausemenyen.
local TILE_DICTS = {
    'minimap_0_0', 'minimap_0_1', 'minimap_1_0', 'minimap_1_1', 'minimap_2_0', 'minimap_2_1',
    'minimap_sea_0_0', 'minimap_sea_0_1', 'minimap_sea_1_0', 'minimap_sea_1_1',
    'minimap_sea_2_0', 'minimap_sea_2_1', 'minimap_lod_128',
}

local function loadTiles()
    for i = 1, #TILE_DICTS do RequestStreamedTextureDict(TILE_DICTS[i], false) end
    local deadline = GetGameTimer() + 5000
    local missing
    repeat
        missing = 0
        for i = 1, #TILE_DICTS do
            if not HasStreamedTextureDictLoaded(TILE_DICTS[i]) then missing = missing + 1 end
        end
        if missing > 0 then Wait(50) end
    until missing == 0 or GetGameTimer() > deadline
    return missing
end

local reloadMethods = {
    -- Bare sorg for at flisene er lastet (ingen omstart av kartet).
    flis = function() end,
    -- Stort kart et sekund med radaren faktisk synlig (oppstarten skjuler den).
    stort = function()
        DisplayRadar(true)
        SetBigmapActive(true, false)
        Wait(1000)
        SetBigmapActive(false, false)
    end,
    -- Bytt til prolog-kartet (North Yankton) og tilbake: GTA bytter kartfliser.
    prolog = function()
        SetMinimapInPrologue(true)
        Wait(500)
        SetMinimapInPrologue(false)
    end,
    -- Golfbane-kartet og tilbake.
    golf = function()
        SetMinimapGolfCourse(1)
        Wait(500)
        SetMinimapGolfCourseOff()
    end,
    -- En tom frontend-meny (ingen pausemeny eller kart vises) som lukkes igjen.
    tommeny = function()
        pcall(function() ActivateFrontendMenu(joaat('FE_MENU_VERSION_EMPTY_NO_BACKGROUND'), false, -1) end)
        local deadline = GetGameTimer() + 1500
        while not IsPauseMenuActive() and GetGameTimer() < deadline do Wait(0) end
        Wait(250)
        deadline = GetGameTimer() + 2500
        while (IsPauseMenuActive() or GetPauseMenuState() ~= 0) and GetGameTimer() < deadline do
            SetFrontendActive(false)
            Wait(100)
        end
    end,
}

local function testReload(method)
    local run = reloadMethods[method]
    if not run then
        say('Bruk: /kartlab test flis|stort|prolog|golf|tommeny')
        return
    end
    CreateThread(function()
        local missing = loadTiles()
        run()
        SetMapClip({}) -- legg ut HUD-kartet pa nytt etterpa
        say(('test %s ferdig (%d kartflis-filer manglet). Er kartet fortsatt gratt?'):format(method, missing))
    end)
end

-- Oppstartssteg som kan slas av for a finne hva som gjor kartet gratt -------
-- Kartet vises riktig rett etter restart av shift_hud og blir sa gratt, sa ett av
-- disse stegene er mistenkt. /kartlab oppstart <steg|alt> av, sa restart shift_hud.
--   puls    stort kart av/pa ett bilde i WarmupMinimapAfterSpawn (utils.lua)
--   fliser  shift_hud ber selv om kartflisene (utils.lua)
--   refresh bigmap-blinket 1 s etter at kartet er klart (applySaved under)
local STARTUP_STEPS = { 'puls', 'fliser', 'refresh' }

-- Lagrede /kartlab-verdier (KVP) gjelder bare med config.debug = true. For ble de
-- lest for alle spillere, sa en som en gang hadde testet f.eks. /kartlab bredde 1.0
-- fikk et sammenpresset kart for alltid, og kartet sa ulikt ut fra spiller til spiller.
local LAB_ENABLED = config.debug == true

function GetMapStartupSkip()
    if not LAB_ENABLED then return {} end
    local skip = loadSaved().skip
    return type(skip) == 'table' and skip or {}
end

local function setStartupStep(step, on)
    local skip = GetMapStartupSkip()
    if step == 'alt' then
        for i = 1, #STARTUP_STEPS do skip[STARTUP_STEPS[i]] = not on or nil end
    else
        skip[step] = not on or nil
    end
    save({ skip = skip })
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
    if not LAB_ENABLED then
        -- Rydd bort gamle testverdier og bruk bare config.
        if next(loadSaved()) then SaveData(LAB_KEY, {}) end
        ensureClipThread()
        if GetMapClip().circleRect then refreshRadar(1000) end
        return
    end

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
    if GetMapClip().circleRect and not GetMapStartupSkip().refresh then refreshRadar(1000) end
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
    if not LAB_ENABLED then
        say('Kartlab er av. Sett debug = true i configs/config.lua for a teste.')
        return
    end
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
    elseif what == 'test' then
        testReload(value)
        return
    elseif what == 'oppstart' then
        local step = args[2]
        local valid = step == 'alt' or step == 'puls' or step == 'fliser' or step == 'refresh'
        if not valid or (args[3] ~= 'pa' and args[3] ~= 'av') then
            say('Bruk: /kartlab oppstart puls|fliser|refresh|alt pa|av  (sa: restart shift_hud)')
            return
        end
        setStartupStep(step, args[3] == 'pa')
        local off = {}
        for i = 1, #STARTUP_STEPS do
            if GetMapStartupSkip()[STARTUP_STEPS[i]] then off[#off + 1] = STARTUP_STEPS[i] end
        end
        say(('Av ved oppstart: %s. Restart shift_hud og se om kartet blir gratt.'):format(
            #off > 0 and table.concat(off, ', ') or 'ingen'))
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
        say('Bruk: /kartlab klipp sirkel|bred, bredde <1.0-1.4>, maske1g pa|av, blip <meter>|av, kalibrer, refresh, test <metode>, oppstart <steg> pa|av, nullstill')
        return
    end

    status()
end, false)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    restoreHidden()
    for blip in pairs(calibration) do RemoveBlip(blip) end
end)
