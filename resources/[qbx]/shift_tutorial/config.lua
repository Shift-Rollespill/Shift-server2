Config = {}

-- Skriv ut ekstra info i F8 (hvilke taster som ble funnet, stegbytter osv.).
Config.Debug = false

-- Hvem tutorialen gjelder for:
--   'character' = én gang per karakter (lagres i karakterens metadata)
--   'license'   = én gang per spiller, uansett hvor mange karakterer de lager
Config.Mode = 'character'

-- Navnet på metadata-feltet / KVP-nøkkelen som markerer at tutorialen er fullført.
Config.MetadataKey = 'tutorialDone'

-- Pause etter at spawn-introen i shift_multikarakter er ferdig før det første
-- kortet kommer (ms). shift_hud venter 500 ms før HUD-en glir inn, så 500 gjør
-- at kortet og HUD-en kommer samtidig.
Config.StartDelay = 500

-- GPS-markør som settes automatisk når tutorialen er ferdig. Av: spilleren
-- setter selv en markør på kartet om de vil (se kortet "Trenger du bil?").
-- Eksempel: { coords = vec3(-899.4, -2335.2, 6.7), notify = 'GPS satt.' }
Config.FinishWaypoint = false

-- Kan spilleren hoppe over tutorialen med BACKSPACE?
Config.AllowSkip = false

-- Kommando for å se tutorialen på nytt (til testing). false = av.
-- Sett f.eks. 'tutorial' for å få /tutorial tilbake.
Config.ReplayCommand = false

-- Admin-kommando som nullstiller tutorialen for en spiller (vises neste gang de logger inn).
-- Bruk: /resettutorial [id]
Config.ResetCommand = 'resettutorial'
Config.ResetPermission = 'group.admin'

-- Tasten som åpner kartet i navigasjonssteget (kun i tutorialen).
-- Ikke M, den åpner telefonen (shift_telefon). P er GTA sin vanlige karttast.
Config.MapKey = 'P'

-- Telefonen. shift_telefon brukes hvis den kjører, ellers lb-phone.
-- Har spilleren ikke telefon-gjenstanden, hoppes telefonstegene over
-- (ellers ville tutorialen stått fast fordi telefonen ikke kan åpnes).
Config.PhoneItem = 'phone'

-- Hvor spillerens HUD (shift_hud) står, brukes til å ramme den inn i steg 2.
-- Tallene er hentet fra shift_hud/web/src/components/Vehicle/main.tsx og
-- PlayerRing/main.tsx: left 1vw, bottom 1vh + 2.2vh marg, ringer på 4.2vh.
Config.Highlights = {
    hud = { left = 'calc(1vw - 0.9vh)', bottom = '2.3vh', width = '22.5vh', height = '6vh' },
    -- 'minimap' regnes ut automatisk fra samme formel som shift_hud bruker, og
    -- rammer inn både kartet og gatenavnene under det.
}

-- Intro-film før tutorialen: svarte filmstriper, kameraet glir sakte gjennom
-- noen steder i byen med en kort tekstlinje nederst, og "SHIFT ROLLESPILL"
-- toner inn midt i bildet. Ekte spillkameraer, ingen videofil (intro.lua).
--
-- Hvert skudd: kameraet glir med jevn fart (`speed` m/s, ellers Speed under)
-- fra `from` mot `to` og ser fra `lookFrom` mot `lookTo` (eller hele tiden mot
-- `look`). Klippet varer `duration` ms og kuttes da, selv om kameraet ikke har
-- nådd `to`. `fov` = zoom (lavere = mer innzoomet). `text` vises nederst,
-- `title` vises stort midt i bildet etter TitleDelayMs (eller `titleDelay`).
-- `clockTime = { 21, 0 }` gir et eget klokkeslett på ett klipp (f.eks. kveld).
Config.Intro = {
    Enabled = true,
    OnReplay = true,        -- spill introen også ved /tutorial (om ReplayCommand er på)
    Skippable = false,      -- true = BACKSPACE hopper over introen
    FadeMs = 700,           -- overtoning til/fra svart mellom skuddene
    BlackMs = 800,          -- hvor lenge skjermen står helt svart mellom to klipp
    PrerollMs = 900,        -- kameraet glir så lenge i svart før bildet toner inn (ingen stillstand)
    Speed = 5.0,            -- kamerafart i meter per sekund (per skudd: speed = ...)
    TitleDelayMs = 2500,

    -- Musikk under introen. Legg fila i shift_tutorial/web/ (mp3, ogg, wav
    -- eller m4a). Den toner inn når filmen starter og ut på siste klipp.
    -- Mangler fila, spilles introen bare uten musikk. false = ingen musikk.
    Music = {
        file = 'intro.mp3',
        volume = 0.35,     -- 0.0 - 1.0
        fadeInMs = 2500,
        fadeOutMs = 2500,

        -- Droppet i låta: "SHIFT ROLLESPILL" toner inn akkurat her (ms fra
        -- låta starter). Klippet før blir automatisk så langt at
        -- tittelklippet starter titleLeadMs før droppet. false = av.
        dropAtMs = 18000,
        titleLeadMs = 2500,
    },    -- hvor lenge etter klippet starter "SHIFT ROLLESPILL" toner inn
    LoadTimeout = 3000,     -- maks ventetid på at et område laster inn (ms)

    -- Soloppgang og klart vær, BARE for spilleren som ser introen (Renewed_
    -- Weathersync pauser synken for den ene klienten). Serverens vær og tid
    -- kommer tilbake med en gang introen er ferdig. false = ikke endre.
    ClockTime = { 6, 40 },
    Weather = 'EXTRASUNNY',

    -- Kameraet glir rolig fra `from` til `to` mens det ser mot `look` (eller
    -- fra `lookFrom` til `lookTo`), med myk start og stopp og litt innzoom.
    -- `text` vises nederst, `title` vises stort midt i bildet.
    --
    Shots = {
        {   -- Skudd 1 (innspilt i spillet)
            from = vec3(-1317.5, -1511.3, 9.5),
            to = vec3(-1349.5, -1405.6, 11.5),
            lookFrom = vec3(-1349.5, -1395.7, 11.0),
            lookTo = vec3(-1386.5, -1291.4, 11.7),
            fov = 50.0,
            duration = 6500,
            text = 'Velkommen til en by full av muligheter',
        },
        {   -- Klipp 2 (nord på kartet), kveld. Klipp 1 og 2 deler tida fram
            -- til droppet likt, så duration her og på klipp 1 overstyres.
            from = vec3(-407.0, 4431.0, 74.6),
            to = vec3(-639.2, 4423.7, 61.7),
            lookFrom = vec3(-526.2, 4428.3, 60.6),
            lookTo = vec3(-759.0, 4420.2, 57.8),
            fov = 50.0,
            speed = 9.0,
            clockTime = { 21, 0 },  -- kveld på dette klippet
            duration = 6000,
            text = 'Din historie starter her',
        },
        {   -- "SHIFT ROLLESPILL" midt i bildet
            from = vec3(1679.0, 70.1, 305.7),
            to = vec3(1156.5, -134.9, 285.1),
            lookFrom = vec3(1567.1, 27.2, 301.2),
            lookTo = vec3(1045.0, -179.0, 281.1),
            fov = 50.0,
            speed = 18.0,   -- høyt oppe i lufta: mer fart trengs for å føles som fremdrift
            duration = 10000,
            title = 'Shift Rollespill',
        },
        {   -- Skudd 3
            from = vec3(592.0, -886.4, 18.3),
            to = vec3(590.9, -1084.6, 20.7),
            lookFrom = vec3(586.3, -1006.2, 20.2),
            lookTo = vec3(590.8, -1204.6, 21.4),
            fov = 50.0,
            duration = 8000,
            text = 'Med jobber, butikker og folk å bli kjent med',
        },
        {   -- Skudd 4
            from = vec3(113.9, -1949.7, 23.6),
            to = vec3(79.9, -1918.3, 22.8),
            lookFrom = vec3(82.8, -1834.1, 16.2),
            lookTo = vec3(80.8, -1798.5, 29.2),
            fov = 50.0,
            duration = 8000,
            text = 'Og nye steder å utforske',
        },
    },
}

-- Tastene som vises i tutorialen. Hver linje finner tasten automatisk fra det
-- spilleren faktisk har bundet i FiveM-innstillingene, og faller tilbake på
-- `key` hvis ingenting blir funnet (samme oppslag som shift_vehiclehints).
--   control  = innebygd GTA-kontroll (tall-ID)
--   commands = kommandonavn med key mapping (prøves i rekkefølge)
Config.Keys = {
    inventory = { commands = { '+inv' }, key = 'TAB' },            -- ox_inventory
    phone     = { commands = { '+shift_telefon', 'phone', '+phone' }, key = 'M' }, -- shift_telefon (Config.OpenKey), ev. lb-phone
    cursor    = { commands = { '+telefon_fokus' }, key = 'ALT' },  -- shift_telefon: peker av/på
}

-- Stegene, i rekkefølge. Tekst kan inneholde {inventory}, {phone} og {cursor},
-- som byttes ut med tasten spilleren faktisk bruker.
--
-- type:
--   'info'      = les og trykk MELLOMROM (eller klikk) for å gå videre
--   'map'       = som 'info', men med en ekstra knapp som åpner kartet
--   'openInv'   = venter til spilleren åpner inventaret
--   'inInv'     = vises mens inventaret er åpent, MELLOMROM for neste
--   'closeInv'  = venter til spilleren lukker inventaret
--   'openPhone' = venter til spilleren åpner telefonen
--   'inPhone'   = venter til spilleren lukker telefonen igjen
--   'finish'    = siste steg, knappen åpner innstillingene
--
-- position: 'center', 'bottom', 'left', 'right', 'map' (rett til venstre for minimapet)
--           eller 'inventory' (mindre panel i det tomme feltet midt i inventaret)
-- highlight: 'hud' eller 'minimap' (rammer inn den delen av skjermen)
Config.Steps = {
    {
        type = 'info',
        title = 'Velkommen til Shift Rollespill',
        text = 'Fint å ha deg her! På et par minutter viser vi deg det viktigste du trenger for å komme i gang i byen.',
        position = 'center',
    },
    {
        type = 'info',
        title = 'Slik har du det',
        text = 'Nede til venstre ser du hvordan karakteren din har det. Hold øye med sult og tørst, og spis og drikk før det blir kritisk. Er du skadet, finn et sykehus eller ring etter hjelp.',
        position = 'bottom',
        highlight = 'hud',
    },
    {
        type = 'map',
        title = 'Finn veien',
        text = 'Minikartet viser hvor du er og hvilken gate du står i. Åpne det store kartet for å finne butikker, jobber og steder å utforske.',
        position = 'map',
        highlight = 'minimap',
    },
    {
        type = 'openInv',
        title = 'Lommene dine',
        text = 'Alt du bærer på ligger i lommene. Åpne dem nå, så tar vi en rask titt.',
        button = 'for å åpne lommene',
        position = 'center',
    },
    {
        type = 'inInv',
        title = 'Hotbar og lommer',
        text = 'Til venstre ser du lommene dine. De fem plassene i hotbaren øverst kan brukes direkte med tastene 1-5, uten å åpne inventaret.',
        position = 'inventory',
    },
    {
        type = 'inInv',
        title = 'Ryggsekk',
        text = 'Lommene har begrenset plass. Med en ryggsekk kan du bære mer, og noen sekker har egne fordeler.',
        position = 'inventory',
    },
    {
        type = 'inInv',
        title = 'Bakken rundt deg',
        text = 'Feltet til høyre viser det som ligger på bakken eller i en container du står ved. Dra ting mellom feltene for å plukke opp eller legge fra deg.',
        position = 'inventory',
    },
    {
        type = 'closeInv',
        title = 'Godt jobbet',
        text = 'Lukk inventaret for å gå videre.',
        button = 'for å lukke inventaret',
        key = 'ESC',
        position = 'inventory',
    },
    {
        type = 'openPhone',
        title = 'Telefonen',
        text = 'Telefonen er din viktigste kontakt med resten av byen: samtaler, meldinger, banken, Torget og mye mer. Ta den fram nå.',
        button = 'for å åpne telefonen',
        position = 'center',
    },
    {
        type = 'inPhone',
        title = 'Utforsk telefonen',
        text = 'Ta en titt rundt i appene. Trykk {cursor} for å skru musepekeren av og på. Lukk telefonen når du er ferdig.',
        button = 'for å lukke telefonen',
        position = 'left',
    },
    {
        -- Escalera Rent-A-Car (shift_bilutleie). Ingen markør settes for deg;
        -- spilleren åpner kartet og setter en selv om de vil leie bil.
        -- (Legg til waypoint = vec3(x, y, z) her om du vil sette en automatisk.)
        type = 'map',
        title = 'Trenger du bil?',
        text = 'Escalera Rent-A-Car ligger rett ved flyplassen, like ved der du kom inn. Vil du leie en bil, åpne kartet, finn Escalera og sett en markør dit.',
        position = 'map',
        highlight = 'minimap',
    },
    {
        type = 'finish',
        title = 'Klar for byen!',
        text = 'En siste ting: sjekk at riktig mikrofon og høyttaler er valgt under Stemmechat i innstillingene. Der kan du også justere grafikk og annet. Lykke til!',
        button = 'Åpne innstillinger',
        key = 'ESC',
        position = 'center',
    },
}
