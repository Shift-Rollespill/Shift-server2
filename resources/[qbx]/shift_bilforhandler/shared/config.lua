Config = {}

Config.Debug = false

-- Appen i FruitOS. Maskinoppsettene «pdm» og «route68» i shift_fruitos/config.lua
-- har appen med params.dealer = jobb-ID.
Config.AppId = 'bilforhandler'

-- Må den ansatte være på vakt for å bruke appen?
Config.RequireDuty = false

-- Grad som regnes som sjef (i tillegg til isboss i qbx_core).
Config.BossGrade = 3

-- ---------------------------------------------------------------------------
-- Priser (alt er faste katalogpriser)
-- ---------------------------------------------------------------------------
Config.ImportPercent = 60      -- innkjøp fra fabrikken = 60 % av katalogpris
Config.UsedPercent = 65        -- brukte biler (fra innbytte) selges for 65 % av katalogpris
Config.TradeInPercent = 50     -- innbytte: opptil 50 % av katalogpris ...
Config.TradeInMinPercent = 10  -- ... ganger tilstanden, men aldri under 10 %
Config.CommissionPercent = 4   -- selgeren får 4 % av salgsprisen

-- ---------------------------------------------------------------------------
-- Import med lastebil og henger
-- ---------------------------------------------------------------------------
-- Bestill -> lastebilen står ved butikken -> kjør til havna, der står hengeren
-- ferdig lastet -> rygg inn til den (kobles på) -> kjør tilbake og rygg hengeren
-- inn på parkeringsfeltet (grått på bakken, grønt når den står riktig) -> E:
-- bilene går på lager og oppdraget er ferdig.
-- Lastebilen og bilene får samme skilt (IMP + ordrenummer), så den som bestilte
-- har én nøkkel som virker på alt. Nøkkelen tas bort når oppdraget er over.
Config.Import = {
    truck = 'gbvoyager',
    -- tr2 er den TOMME biltransporten. tr4 (som mt_dealerships brukte) har fire
    -- biler innebygd i modellen, så de bestilte bilene ville ikke synes riktig.
    trailer = 'tr2',
    maxCars = 6,
    minutes = 30,             -- frist fra bestilling til siste bil er kjørt inn på lager
    abandonSeconds = 120,     -- ingen ansatte innen abandonRadius så lenge = lasset er tapt
    abandonRadius = 60.0,
    clearRadius = 7.0,        -- lastebilplassen (og hengerplassen) må være fri for kjøretøy så langt ut
    spawnDistance = 200.0,    -- hengeren med bilene settes ut når lastebilen er så nær havna
    hookDistance = 12.0,      -- lastebilen kobles på hengeren når den rygger så nær
    minEngine = 50.0,         -- motorhelse under dette = lastebilen er ødelagt
    blip = { sprite = 477, color = 5, scale = 0.85 },
}

-- Parkeringen ved butikken (som i Euro Truck Simulator): feltet på bakken er grått
-- og blir grønt når hengeren står riktig; da trykker man E. Feltets retning er den
-- veien hengeren skal peke når den står parkert, så man må rygge inn.
-- Sett feltet med /forparkering (stå parkert slik du vil ha det, med hengeren på).
Config.Parking = {
    position = 0.6,           -- hvor langt midten av hengeren kan være fra midten av feltet (m)
    heading = 5.0,            -- hvor skjev hengeren kan stå (grader)
    maxSpeed = 0.3,           -- må stå stille (m/s)
    showDistance = 70.0,      -- feltet tegnes så nær
    margin = 0.8,             -- feltet er så mye større enn hengeren (m, i begge retninger)
}

-- De seks plassene på hengeren. Bilene er låst til plassen sin; har plassen et
-- bein (bone = 'boot' o.l.), følger bilen den delen av hengeren.
--   offset = punktet på dekket der midten av bilen står (i forhold til beinet,
--            eller hengeren uten bein). pitch = helning i grader (+ = nesa opp).
--   uten offset regnes plassen ut fra hengerens størrelse (y/z = andeler).
-- Kalibrer i spillet med /forhenger og lim inn det som kopieres.
Config.TrailerSlots = {
    { offset = vec3(0.000, 4.848, 0.459), pitch = 0.0 }, -- 1
    { offset = vec3(0.000, 0.163, 0.709), pitch = -4.0 }, -- 2
    { offset = vec3(0.000, -4.623, 0.659), pitch = 5.0 }, -- 3
    { offset = vec3(0.000, 4.848, 2.526), pitch = 2.5 }, -- 4
    { offset = vec3(0.000, 0.328, 2.633), pitch = -6.0 }, -- 5
    { offset = vec3(0.000, -4.799, 2.815), pitch = 0.0 }, -- 6
}

-- ---------------------------------------------------------------------------
-- Salg og prøvekjøring
-- ---------------------------------------------------------------------------
Config.SaleDistance = 6.0   -- kunden må stå så nær selgeren (m)
Config.OfferSeconds = 30    -- så lenge kunden har på seg å svare
Config.TestDrive = {
    seconds = 90,
    ownBucket = true,        -- prøvekjøringen skjer i en egen dimensjon
}

-- ---------------------------------------------------------------------------
-- Katalogskjermer (DUI på skjermteksturen til propene i butikkene)
-- ---------------------------------------------------------------------------
Config.Kiosk = {
    loadDistance = 30.0,     -- DUI lages når man er så nær en skjerm, fjernes ved +10 m
    spawnDistance = 80.0,    -- erstatningspropene settes ut så nær
    useDistance = 1.8,       -- ox_target «Se katalog»
    idleSeconds = 7,         -- bytter bil så ofte når ingen bruker skjermen
    fov = 40.0,              -- kameraet når man blar (skjermen fyller bildet)
    margin = 1.12,           -- litt luft rundt skjermen
    cursorSensitivity = 0.085, -- bare hvis spillet ikke rapporterer musepekeren
}

-- Katalogskjermene er egne props i shift_props (kopier av PC-skjerm 3 med hver sin
-- teksturordbok), så katalogen bare vises på dem og aldri på noe annet i bygget.
-- /forskjerm erstatt skjuler en prop (via FruitOS sin /fjernprop-liste) og setter
-- forhandlerens katalogskjerm inn på samme sted.
-- «Se katalog» zoomer inn på skjermen; den brukes som en tablet med musa (klikk,
-- scroll) eller piltastene.
-- screen = skjermflaten målt i modellen (midtpunkt, bredde/høyde i meter, helning
-- bakover i grader). Skjermen vender mot −Y.
local KioskScreen = { center = vec3(-0.002, -0.065, 0.312), width = 0.472, height = 0.316, tilt = 5.0 }
Config.KioskProps = {
    -- PDM (cfx-fm-pdm-ph). MLO-ens egen fm_lsc_car_monitor_prop kan ikke brukes: den
    -- er kryptert, og skjermteksturen (fm_logo_lsc_02) er også logoene i hele bygget.
    shift_monitor_pdm_kat = {
        model = 'shift_monitor_pdm_kat', txd = 'shift_monitor_pdm_kat', txn = 'prop_life_screen_01',
        width = 1536, height = 1028, uv = { 0.0, 0.0, 1.0, 1.0 }, screen = KioskScreen,
    },
    -- Route 68 Auto Sales (Kiiya).
    shift_monitor_li_kat = {
        model = 'shift_monitor_li_kat', txd = 'shift_monitor_li_kat', txn = 'prop_life_screen_01',
        width = 1536, height = 1028, uv = { 0.0, 0.0, 1.0, 1.0 }, screen = KioskScreen,
    },
}
-- Gamle skjermer i databasen med en prop som ikke finnes lenger, flyttes hit.
Config.KioskRename = { fm_lsc_car_monitor_prop = 'shift_monitor_pdm_kat' }

-- Når verktøyene (/forskjerm, /forshowroom, /forhenger, /forkoord) skal kreve
-- admin (ACE command.forhandler). false mens det testes (brukerens ønske).
Config.RequireAdmin = false

-- ---------------------------------------------------------------------------
-- Bilder
-- ---------------------------------------------------------------------------
-- GTA-biler: docs.fivem.net. Tilleggsbiler: uz_AutoShot (/forhandlerfoto).
Config.ImageUrl = 'https://docs.fivem.net/vehicles/%s.webp'

-- Admin (plassering av katalogskjermer, kalibrering, foto). ACE: command.forhandler
Config.AdminAce = 'command.forhandler'
