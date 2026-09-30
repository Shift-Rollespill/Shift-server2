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
Config.Import = {
    truck = 'packer',
    -- tr2 er den TOMME biltransporten. tr4 (som mt_dealerships brukte) har fire
    -- biler innebygd i modellen, så de bestilte bilene ville ikke synes riktig.
    trailer = 'tr2',
    maxCars = 6,
    minutes = 30,             -- frist fra bestilling til siste bil er lastet av
    abandonSeconds = 120,     -- ingen ansatte innen abandonRadius så lenge = lasset er tapt
    abandonRadius = 60.0,
    pickupRadius = 14.0,      -- hvor nær hentestedet lastebilen må stå
    deliveryRadius = 16.0,    -- leveringssonen ved butikken (henger)
    storeRadius = 5.0,        -- lagersonen (kjør bilen inn her)
    minEngine = 50.0,         -- motorhelse under dette = lastebilen er ødelagt
    plate = 'IMPORT',
    blip = { sprite = 477, color = 5, scale = 0.8 },
}

-- Plassene på hengeren (tr2). y og z er andeler av hengerens lengde og høyde
-- (y > 0 = mot lastebilen). Juster i spillet med /forhenger (skriver ut offset),
-- og lim inn offset = vec3(x, y, z) for å overstyre andelene.
Config.TrailerSlots = {
    { y = 0.30, z = 0.60, pitch = -3.0 }, -- øvre dekk, fremst
    { y = 0.02, z = 0.63, pitch = 5.0 },
    { y = -0.27, z = 0.55, pitch = 10.0 }, -- øvre dekk, bakerst
    { y = 0.27, z = 0.17, pitch = 0.0 },  -- nedre dekk, fremst
    { y = -0.01, z = 0.15, pitch = 0.0 },
    { y = -0.30, z = 0.11, pitch = 3.0 },  -- nedre dekk, bakerst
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
    useDistance = 1.8,       -- ox_target «Se katalog»
    cameraDistance = 0.95,   -- kameraet foran skjermen
    idleSeconds = 7,         -- bytter bil så ofte når ingen bruker skjermen
}

-- Skjermteksturen per prop. Teksturen deles av alle kopier av propen (hos den
-- enkelte spilleren), så alle skjermene av samme modell viser det samme.
-- uv = utsnittet av teksturen som ligger på skjermen { u1, v1, u2, v2 }.
-- Ukjent/feil? Bruk /forskjerm tekstur <txd> <txn> i spillet for å teste.
Config.KioskProps = {
    fm_lsc_car_monitor_prop = { txd = 'fm_lsc_textures', txn = 'mh_v_csr_brochures_d', width = 1024, height = 1024, uv = { 0.0, 0.0, 1.0, 1.0 } },
    kiiya_dealer_prop_infostand = { txd = 'kiiya_deal_extratxd', txn = 't_details', width = 1024, height = 1024, uv = { 0.0, 0.0, 1.0, 1.0 } },
}

-- ---------------------------------------------------------------------------
-- Bilder
-- ---------------------------------------------------------------------------
-- GTA-biler: docs.fivem.net. Tilleggsbiler: uz_AutoShot (/forhandlerfoto).
Config.ImageUrl = 'https://docs.fivem.net/vehicles/%s.webp'

-- Admin (plassering av katalogskjermer, kalibrering, foto). ACE: command.forhandler
Config.AdminAce = 'command.forhandler'
