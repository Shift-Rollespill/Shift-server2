Config = {}

-- Navnet som vises i FruitOS, appen og varslene.
Config.Name = 'Svartverkstedet'
Config.Place = 'Lillestrøm'

-- Steder der bilene leveres og hogges (Steder i appen). Bilens midtpunkt må
-- være innenfor radius (meter). Flere steder kan legges til.
Config.Locations = {
    {
        label = 'Bilhoggeriet',
        area = 'Lillestrøm',
        coords = vec3(2049.717, 3187.053, 45.082),
        heading = 303.97,
        radius = 15.0,
        note = 'Kjør bilen hit og skru av delene med skrallenøkkelen. Til slutt hogges bilen.'
    }
}

-- Skrallenøkkelen: brukes fra sekken og holdes i hånden. Bare da vises
-- markørene på delene man kan ta av (den brukes ikke opp).
-- placement = { x, y, z, rotX, rotY, rotZ } i høyre hånd (bein 57005).
Config.Tool = {
    item = 'ratchet_wrench',
    model = 'prop_tool_adjspanner',
    bone = 57005,
    placement = { 0.12, 0.03, -0.02, -90.0, 0.0, 0.0 }
}

-- Markørene på delene: vises bare innen distance meter fra delen, eller når
-- man ser rett på den (siktelinjen går innen aim meter fra punktet).
Config.Markers = { distance = 0.8, aim = 0.3 }

-- /e mechanic-emotene (scully_emotemenu) som brukes for de ulike delene.
Config.Emotes = {
    mechanic  = { dict = 'mini@repair', anim = 'fixing_a_ped' },
    mechanic2 = { dict = 'mini@repair', anim = 'fixing_a_player' },
    mechanic3 = { dict = 'amb@world_human_vehicle_mechanic@male@base', anim = 'base' },
    mechanic4 = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', anim = 'machinic_loop_mechandplayer' },
    mechanic5 = { dict = 'amb@prop_human_movie_bulb@idle_a', anim = 'idle_b' }
}

-- Når bilen er hogd: søk gjennom restene (ved skiltet bak) etter skrap. Bare
-- den som hogg bilen kan gjøre det; så forsvinner bilen. Ikke søkt etter
-- expireMinutes: bilen fjernes likevel.
Config.Scrap = {
    verb = 'Søk gjennom restene etter skrap',
    emote = 'mechanic',
    time = 7000,
    expireMinutes = 10,
    -- Så mange ulike materialer (min, maks) trekkes per søk. weight = hvor
    -- ofte materialet kommer opp i forhold til de andre, amount = { min, maks }.
    rolls = { 2, 4 },
    items = {
        { item = 'metalscrap', weight = 30, amount = { 4, 9 } },
        { item = 'steel',      weight = 20, amount = { 1, 3 } },
        { item = 'iron',       weight = 18, amount = { 1, 3 } },
        { item = 'plastic',    weight = 18, amount = { 1, 4 } },
        { item = 'aluminum',   weight = 14, amount = { 1, 3 } },
        { item = 'rubber',     weight = 14, amount = { 1, 3 } },
        { item = 'glass',      weight = 12, amount = { 1, 2 } },
        { item = 'copper',     weight = 8,  amount = { 1, 2 } }
    },
    -- Sjeldne funn: hver sjekkes for seg, chance = prosent per søk.
    -- broken_phone: skal senere kunne fikses og brukes til å bestille airdrop.
    rare = {
        { item = 'broken_phone', chance = 2, amount = 1 }
    }
}

-- Utbetaling i kontanter eller bank.
Config.MoneyType = 'cash'

-- Oppdrag (som «Parts manifest»): hver spiller har et fast antall aktive
-- oppdrag. Hvert oppdrag: samle et antall deler (fra hvilken som helst NPC-bil
-- på hoggeriet) og hogg én bestemt bil fra trafikken. Delene leveres litt og
-- litt («Lever deler»); når alt er levert hentes belønningen.
Config.Orders = {
    active = 4,            -- aktive oppdrag per spiller
    expireHours = 24,      -- et oppdrag som ikke er fullført forsvinner etter dette
    refillMinutes = 10,    -- et hentet oppdrag byttes med et nytt etter dette
    -- Deler oppdragene kan be om, og hvor mange (min, maks) på nivå 1.
    -- Antallet øker med nivået (scale per nivå).
    collect = {
        wheel = { 4, 8 }, door = { 2, 4 }, hood = { 1, 3 }, trunk = { 1, 3 },
        battery = { 2, 4 }, catalytic = { 2, 4 }, exhaust = { 2, 4 }, radiator = { 2, 4 }
    },
    collectTypes = { 2, 3 },  -- hvor mange ulike deler per oppdrag
    scale = 0.15,             -- +15 % flere deler per nivå
    chopValue = 3500,         -- verdien av å hogge bilen (nivå 1-bil, før nivå-ganger)
    chopXp = 30,
    cashShare = 0.6,          -- andel av verdien som betales i kontanter
    materialShare = 0.5       -- andel av verdien som betales i materialer
}

-- Deler. value = kroner per stk på nivå 1 (ganges med nivå), xp per stk,
-- time = hvor lenge det tar (ms), emote = Config.Emotes. Motoren er siste steg:
-- da hogges bilen (ingen del). Bare deler oppdragene trenger kan tas av, og
-- motoren bare på bilen et oppdrag vil ha hogd.
Config.Parts = {
    wheel     = { label = 'Hjul',        collect = 'Samle hjul',          item = 'chop_wheel',     value = 900,  xp = 8,  time = 8000,  emote = 'mechanic4', verb = 'Skru av hjul' },
    door      = { label = 'Dør',         collect = 'Samle bildører',      item = 'chop_door',      value = 1100, xp = 10, time = 10000, emote = 'mechanic',  verb = 'Skru av dør' },
    hood      = { label = 'Panser',      collect = 'Samle pansere',       item = 'chop_hood',      value = 1300, xp = 10, time = 9000,  emote = 'mechanic5', verb = 'Skru av panser' },
    trunk     = { label = 'Bagasjelokk', collect = 'Samle bagasjelokk',   item = 'chop_trunk',     value = 1100, xp = 10, time = 9000,  emote = 'mechanic5', verb = 'Skru av bagasjelokk' },
    battery   = { label = 'Batteri',     collect = 'Samle bilbatterier',  item = 'chop_battery',   value = 800,  xp = 6,  time = 6000,  emote = 'mechanic2', verb = 'Ta ut batteri' },
    catalytic = { label = 'Katalysator', collect = 'Samle katalysatorer', item = 'chop_catalytic', value = 2600, xp = 18, time = 12000, emote = 'mechanic3', verb = 'Skru av katalysator' },
    exhaust   = { label = 'Eksosrør',    collect = 'Samle eksosrør',      item = 'chop_exhaust',   value = 900,  xp = 8,  time = 9000,  emote = 'mechanic3', verb = 'Skru av eksos' },
    radiator  = { label = 'Radiator',    collect = 'Samle radiatorer',    item = 'chop_radiator',  value = 1000, xp = 8,  time = 8000,  emote = 'mechanic2', verb = 'Ta ut radiator' },
    engine    = { label = 'Motor',       value = 0, xp = 0, time = 20000, emote = 'mechanic2', verb = 'Hogg bilen' }
}
Config.PartOrder = { 'wheel', 'door', 'hood', 'trunk', 'battery', 'catalytic', 'exhaust', 'radiator', 'engine' }

-- Nivåer. Man går opp automatisk med XP fra hentede oppdrag. mult = hvor mye
-- oppdragene er verdt, bonus = % ekstra kontanter. På høyere nivå kommer det
-- sjeldnere biler i oppdragene (se Config.TrafficResource under).
Config.Levels = {
    { xp = 0,    mult = 1.0, bonus = 0 },
    { xp = 500,  mult = 1.3, bonus = 2 },
    { xp = 1200, mult = 1.6, bonus = 4 },
    { xp = 2000, mult = 2.1, bonus = 6 },
    { xp = 3200, mult = 2.8, bonus = 8 }
}

-- Andel (%) av bilene fra eget nivå. Resten fordeles likt på alle nivåene
-- under, så også en på nivå 5 kan få nivå 1-biler.
Config.OwnLevelShare = 55

-- Materialer som kan være betaling (ox_inventory-items) og omtrentlig verdi per stk.
Config.Materials = {
    steel = { label = 'STÅL', value = 60 },
    aluminum = { label = 'ALUMINIUM', value = 70 },
    copper = { label = 'KOBBER', value = 90 },
    iron = { label = 'JERN', value = 50 },
    metalscrap = { label = 'METALLSKRAP', value = 40 },
    plastic = { label = 'PLAST', value = 35 },
    rubber = { label = 'GUMMI', value = 45 },
    glass = { label = 'GLASS', value = 40 }
}

-- Bilene hentes fra trafikken i shift_traffic_addons, så oppdragene er biler
-- man faktisk finner ute. Nivået regnes ut av hvor ofte bilen spawner:
-- popcycle.dat (hvor mye hver trafikkgruppe brukes i hver sone og tid på døgnet)
-- og popgroups.ymt (hvilke biler som er i gruppene, og hvor mange ganger).
-- De bilene det spawner flest av er nivå 1, de det spawner minst av nivå 5.
-- Samme bil står aldri i to aktive oppdrag samtidig.
Config.TrafficResource = 'shift_traffic_addons'

-- Trafikkgruppene som teller (i tillegg til tilleggsbilenes egen gruppe).
-- Spesialgrupper som VEH_RARE (Adder, Zentorno …), motorvei, nyttekjøretøy,
-- Nord-Yankton og Cayo Perico er ikke med: der ser man bilene nesten aldri.
Config.TrafficGroups = { 'VEH_POOR', 'VEH_MID', 'VEH_RICH', 'VEH_LARGE_CITY', 'VEH_COUNTRYSIDE_ONROAD', 'VEH_COUNTRYSIDE_OFFROAD' }

-- Biler som spawner sjeldnere enn denne andelen av en vanlig bil (medianen)
-- tas ikke med, så alle oppdrag er biler det går an å finne.
Config.MinSpawn = 0.25

-- Bilklasser (qbx_core) som tas med fra GTA-trafikken, og typen som vises.
-- Tilleggsbilene (config.json «models») er alltid med. Lastebiler, busser,
-- arbeidsbiler, motorsykler og utrykning er ikke med.
Config.Classes = {
    compacts = { type = 'KOMPAKT' },
    vans = { type = 'VAREBIL' },
    sedans = { type = 'SEDAN' },
    suvs = { type = 'SUV' },
    offroad = { type = 'TERRENG' },
    sportsclassics = { type = 'KLASSIKER' },
    muscle = { type = 'MUSKEL' },
    coupes = { type = 'COUPÉ' },
    sports = { type = 'SPORT' },
    super = { type = 'SUPER' }
}

-- Biler som aldri skal være oppdrag: spesialbiler i trafikkgruppene, og biler
-- uten dører (oppdragene krever alltid to dører).
Config.ExcludeModels = {
    bus = true, coach = true, mule = true, taco = true, boxville2 = true, camper = true,
    burrito = true, marshall = true, dloader = true, patriot3 = true, guardian = true,
    stretch = true, squaddie = true,
    blazer = true, verus = true, winky = true, outlaw = true, bfinjection = true
}

-- Navn og type som vises (valgfritt). Uten label brukes navnet fra qbx_core.
-- level = 1–5 overstyrer nivået som regnes ut fra trafikken (valgfritt).
Config.Vehicles = {
    -- Tilleggsbiler (qbx_core har ikke riktige navn på disse)
    panto        = { label = 'Benefactor Panto',           type = 'KOMPAKT' },
    gbissimetro  = { label = 'Weeny Issi Metro',           type = 'KOMPAKT' },
    glendale     = { label = 'Benefactor Glendale',        type = 'SEDAN' },
    imperial     = { label = 'Benefactor Imperial',        type = 'SEDAN' },
    imperialpas  = { label = 'Benefactor Imperial',        type = 'SEDAN' },
    asteropers   = { label = 'Karin Asterope RS',          type = 'SEDAN' },
    bison3       = { label = 'Bravado Bison',              type = 'PICKUP' },
    nspeedo      = { label = 'Vapid Speedo',               type = 'VAREBIL' },
    tfjoggerps2  = { label = 'Benefactor Jogger',          type = 'STASJONSVOGN' },
    gbesperta    = { label = 'Bravado Rumpo Esperta',      type = 'VAREBIL' },
    streiter2    = { label = 'Benefactor Streiter',        type = 'SUV' },
    nscout       = { label = 'Vapid Scout',                type = 'SUV' },
    gbbisonhf    = { label = 'Bravado Bison HF',           type = 'PICKUP' },
    baller2      = { label = 'Gallivanter Baller',         type = 'SUV' },
    schafter2    = { label = 'Benefactor Schafter',        type = 'SEDAN' },
    hela         = { label = 'Vulcar Hela',                type = 'SUV' },
    hela2        = { label = 'Vulcar Hela',                type = 'SUV' },
    odyssey      = { label = 'BF Odyssey',                 type = 'SEDAN' },
    sultan2      = { label = 'Karin Sultan Classic',       type = 'SEDAN' },
    sultan       = { label = 'Karin Sultan',               type = 'SPORT' },
    gauntlet4    = { label = 'Bravado Gauntlet Hellfire',  type = 'MUSKEL' },
    rhinehart    = { label = 'Übermacht Rhinehart',        type = 'SEDAN' },
    gbargento7f  = { label = 'Obey Argento 7F',            type = 'SEDAN' },
    gbargento7fs = { label = 'Obey Argento 7F Sportback',  type = 'SEDAN' },
    gbargento2f  = { label = 'Obey Argento 2F',            type = 'COUPÉ' },
    gbechelon    = { label = 'BF Echelon',                 type = 'SEDAN' },
    gbechelons   = { label = 'BF Echelon Sportback',       type = 'SEDAN' },
    rebla        = { label = 'Übermacht Rebla GTS',        type = 'SUV' },
    astron       = { label = 'Pfister Astron',             type = 'SUV' },
    iwagen       = { label = 'Obey I-Wagen',               type = 'SUV' },
    gbesurfer    = { label = 'BF e-Surfer',                type = 'KOMPAKT' },
    cinquemila   = { label = 'Lampadati Cinquemila',       type = 'SEDAN' },
    seraph10     = { label = 'Übermacht Seraph',           type = 'SEDAN' },
    d7cyp        = { label = 'Übermacht Seraph S',         type = 'SEDAN' },
    sentinel5    = { label = 'Übermacht Sentinel',         type = 'COUPÉ' },
    dubsta22     = { label = 'Benefactor Dubsta',          type = 'SUV' },
    gberotiq     = { label = 'Bollokan E-Rotiq',           type = 'SUV' },
    gbirisz      = { label = 'Bollokan Iris Z',            type = 'SUV' },
    elegant      = { label = 'Willard Elegant',            type = 'SEDAN' },
    schwartzerc  = { label = 'Benefactor Schwartzer',      type = 'COUPÉ' },
    sentinelsg4  = { label = 'Übermacht Sentinel SG4',     type = 'COUPÉ' },
    comet6       = { label = 'Pfister Comet S2',           type = 'SPORT' },
    jugular      = { label = 'Ocelot Jugular',             type = 'SPORT' },
    callista     = { label = 'Pfister Callista',           type = 'SPORT' },
    raidenz      = { label = 'Coil Raiden Z',              type = 'SPORT' },
    gbneonct     = { label = 'Pfister Neon Cross Turismo', type = 'SPORT' },
    d7club8      = { label = 'BF Club 8S',                 type = 'SPORT' },
    taranis      = { label = 'Coil Taranis',               type = 'SPORT' },
    niner        = { label = 'Obey 9R',                    type = 'SPORT' },
    gbstarlight  = { label = 'Vulcar Starlight',           type = 'SPORT' },

    -- GTA-biler der navnet eller typen fra qbx_core ikke passer
    sentinel = { label = 'Übermacht Sentinel' },
    sentinel2 = { label = 'Übermacht Sentinel XS' },
    entityxf = { label = 'Överflöd Entity XF' },
    bobcatxl = { type = 'PICKUP' }, sadler = { type = 'PICKUP' }, bison = { type = 'PICKUP' },
    blista2 = { type = 'KOMPAKT' }, issi8 = { type = 'KOMPAKT' }, futo = { type = 'SPORT' },
    buffalo = { type = 'SEDAN' }, voltic = { type = 'SPORT' }
}


-- Er punktet innenfor et av stedene? Gir stedet (og nummeret) eller nil.
function LocationAt(coords)
    for i, loc in ipairs(Config.Locations) do
        if #(coords - loc.coords) <= loc.radius then return loc, i end
    end
    return nil
end
