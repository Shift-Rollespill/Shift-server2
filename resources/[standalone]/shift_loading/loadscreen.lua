-- ─────────────────────────────────────────────────────────────
-- Fremdriften i baren
--
-- Å telle ressurser alene fungerte ikke: shift_loading ensures inne
-- i [standalone], altså etter [ox] og [qbx]. Rundt 70 av ~170
-- ressurser er allerede oppe når denne fila kjører, og resten
-- starter i løpet av et par sekunder. Tellingen var derfor ferdig
-- lenge før spilleren var det -- baren sto nesten full mens det
-- meste av ventetiden gjensto.
--
-- Den virkelige ventetiden ligger ETTER at alle ressurser er oppe:
-- sesjonsstart, serverkall for karakterdata og streaming av
-- ped-modeller. Baren er derfor delt i faser, og den lange stille
-- strekningen dekkes av et tidsdrevet kryp som bremser ned mot
-- taket sitt i stedet for å stå stille.
--
--   0.00 - 0.35   ressurser starter på klienten
--   0.35 - 0.95   stille venting, dekket av krypet
--   0.78 - 0.98   karaktervalget bygges (signaler fra shift_multikarakter)
--   1.00          ferdig
-- ─────────────────────────────────────────────────────────────
local PHASE_RESOURCES  = 0.35
local PHASE_CHARSEL_LO = 0.78
local PHASE_CHARSEL_HI = 0.98

-- Krypet lukker en liten andel av avstanden opp til taket for hvert
-- steg. Fordi andelen regnes av det som er IGJEN, bremser det ned jo
-- nærmere det kommer: det er alltid i bevegelse, men kommer aldri
-- fram av seg selv.
--
-- Raten er satt lav med vilje. Et høyere tall og et lavere tak ga en
-- bar som nådde taket sitt og så sto bom stille resten av ventetiden,
-- og en frossen bar ser like ødelagt ut som en som blir ferdig for
-- tidlig. Med disse verdiene står den på 51 % etter 30 s, 64 % etter
-- ett minutt og 80 % etter to -- alltid synlig i bevegelse.
local CREEP_TICK = 100     -- ms mellom hvert steg
local CREEP_RATE = 0.0012  -- andel av gjenstående avstand per steg
local CREEP_CAP  = 0.95    -- krypet passerer aldri dette

local progress = 0.0
local lastPushed = -1
local loadscreenActive = true

local function push()
    SendLoadingScreenMessage(json.encode({
        eventName = 'loadProgress',
        loadFraction = progress
    }))
end

-- Eneste vei inn til baren. Går aldri bakover, så et sent eller
-- omstokket signal kan ikke få den til å hoppe tilbake.
local function setProgress(v)
    if not loadscreenActive then return end
    if v < 0.0 then v = 0.0 elseif v > 1.0 then v = 1.0 end
    if v <= progress then return end
    progress = v

    -- NUI-en viser hele prosent, så meldinger som ikke endrer tallet
    -- gir ingenting. Uten dette ville krypet sendt 10 i sekundet.
    local shown = math.floor(progress * 100 + 0.5)
    if shown ~= lastPushed then
        lastPushed = shown
        push()
    end
end

-- ── Ressursfasen ──
local totalResources = nil
local startedResources = 0
local baselineStarted = 0
local seenResources = {}

local function pushResourceProgress()
    if not totalResources then return end
    local remaining = totalResources - baselineStarted
    if remaining <= 0 then
        setProgress(PHASE_RESOURCES)
        return
    end
    setProgress(((startedResources - baselineStarted) / remaining) * PHASE_RESOURCES)
end

local function markStarted(name)
    if seenResources[name] then return end
    seenResources[name] = true
    startedResources = startedResources + 1
    pushResourceProgress()
end

-- Ressurslista leses lokalt og ikke via serveren: klienten har den
-- allerede fra tilkoblingen, og en TriggerServerEvent så tidlig
-- (før nettkanalen er oppe) var det som ga "SendNetPacket called
-- from multiple threads!" ved innlogging.
CreateThread(function()
    local resources = {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if name and name ~= '' then
            resources[#resources + 1] = name
        end
    end
    totalResources = #resources

    -- De som allerede var oppe registreres, men gir ikke fremdrift:
    -- de var ferdige før vi begynte å måle, og det å telle dem med
    -- var nettopp det som fylte baren med én gang. Nøkkelen på navn
    -- hindrer samtidig at en ressurs som er midt i oppstarten blir
    -- talt både her og i onClientResourceStart rett etterpå.
    for _, name in ipairs(resources) do
        if not seenResources[name] and GetResourceState(name) == 'started' then
            seenResources[name] = true
            startedResources = startedResources + 1
        end
    end
    baselineStarted = startedResources

    pushResourceProgress()
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    markStarted(resourceName)
end)

-- GTAs egen streaming av peds/kjøretøy/teksturer. Den er lik på
-- hver server og blir ferdig nesten umiddelbart her, så den deler
-- ressursfasen med tellingen over i stedet for å eie hele baren.
AddEventHandler('loadProgress', function(percent)
    if type(percent) ~= 'number' then return end
    setProgress(percent * PHASE_RESOURCES)
end)

-- ── Krypet ──
-- Dekker strekningen der ingenting melder fra: etter at ressursene
-- er oppe og fram til karaktervalget begynner å bygges.
CreateThread(function()
    while loadscreenActive do
        Wait(CREEP_TICK)
        if progress < CREEP_CAP then
            setProgress(progress + (CREEP_CAP - progress) * CREEP_RATE)
        end
    end
end)

-- ── Karaktervalget ──
-- shift_multikarakter sender absolutte verdier mellom ca. 0.92 og
-- 0.98. De tallene stammer fra da ressurstellingen eide alt opp til
-- 0.92, og ville nå nesten ikke flyttet baren. De leses derfor som
-- stegmarkører og skaleres om til toppfasen, slik at den delen av
-- baren faktisk har strekning å bevege seg på.
local CHARSEL_IN_LO = 0.92
local CHARSEL_IN_HI = 0.98

AddEventHandler('shift_loading:charSelectProgress', function(fraction)
    if type(fraction) ~= 'number' then return end
    local t = (fraction - CHARSEL_IN_LO) / (CHARSEL_IN_HI - CHARSEL_IN_LO)
    if t < 0.0 then t = 0.0 elseif t > 1.0 then t = 1.0 end
    setProgress(PHASE_CHARSEL_LO + t * (PHASE_CHARSEL_HI - PHASE_CHARSEL_LO))
end)

-- Det egentlige "ferdig"-signalet på denne serveren: karaktervalget
-- er bygget og skal vises. playerSpawned kommer først mye senere --
-- når en karakter faktisk er valgt og spawnet -- så å vente på den
-- alene lot baren stå stille gjennom hele byggingen.
-- shift_multikarakter kaller ShutdownLoadingScreenNui() selv rett
-- etter dette, så her fylles bare baren.
AddEventHandler('shift_loading:charSelectReady', function()
    if not loadscreenActive then return end
    setProgress(1.0)
    loadscreenActive = false
end)

AddEventHandler('playerSpawned', function()
    if not loadscreenActive then return end
    setProgress(1.0)
    loadscreenActive = false
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
end)

-- NUI-en (html/index.html) poster hit når spilleren endrer volum
-- eller spor. Videresendes til serveren slik at valget overlever
-- forbi denne tilkoblingen -- se server.lua for hvorfor det er
-- server-side Kvp på lisens, og ikke localStorage i NUI-en.
RegisterNUICallback('shift_loading:saveAudioState', function(data, cb)
    if type(data) == 'table' then
        TriggerServerEvent('shift_loading:saveAudioState', data)
    end
    cb('ok')
end)
