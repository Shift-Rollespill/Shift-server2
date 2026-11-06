-- Shift friluft: jakt, metalldetektor på stranda og dykking etter skatter.
-- Alt selges til fast pris (ingen kvalitet) til jakthandleren inne i hver Jaktia.
-- Mål: ca. 3–5 000 kr i timen per aktivitet, litt under en vanlig jobb.
Config = {}

Config.Debug = false -- true = /friluft_bakke viser materialet under føttene (for å sjekke strandsonene)

---------------------------------------------------------------------------------------------------
-- Jakthandleren i Jaktia (ox_inventory-butikken «Ammunation» har samme rekkefølge)
---------------------------------------------------------------------------------------------------
Config.Seller = {
    model = 'cs_hunter',
    scenario = 'WORLD_HUMAN_STAND_IMPATIENT',
    range = 3.0, -- hvor nær man må stå for å selge (server)
    -- 1,6 m til siden for ekspeditøren i hver butikk. Juster her hvis han står i en vegg.
    locations = {
        vec4(21.626, -1105.121, 28.797, 160.449),     -- Pillbox Hill / Adam's Apple
        vec4(811.153, -2159.104, 28.618, 358.737),    -- Cypress Flats
        vec4(843.457, -1035.458, 27.194, 357.834),    -- La Mesa
        vec4(254.277, -49.761, 68.941, 66.560),       -- Hawick
        vec4(-663.140, -933.351, 20.829, 174.826),    -- Little Seoul
        vec4(-3173.953, 1087.665, 19.838, 247.250),   -- Chumash
        vec4(-332.208, 6084.302, 30.454, 226.932),    -- Paleto Bay
        vec4(1691.646, 3760.364, 33.705, 228.916),    -- Sandy Shores
        vec4(-1119.722, 2699.222, 17.554, 219.735),   -- Route 68
    },
}

-- Fast pris per stk. Bare disse kan selges til jakthandleren.
Config.SellPrices = {
    -- jakt
    pels_hjort = 220,
    pels_villsvin = 180,
    pels_coyote = 150,
    pels_puma = 450,
    pels_kanin = 60,
    viltkjott = 40,
    -- metalldetektor
    rusten_boks = 15,
    gammel_flaske = 20,
    strand_mynt = 80,
    strand_smykke = 150,
    strand_ring = 180,
    strand_klokke = 250,
    -- dykking
    sjo_gullmynt = 150,
    sjo_perle = 300,
    sjo_kompass = 450,
    sjo_smykkeskrin = 900,
    sjo_gullbarre = 2500,
}

Config.License = {
    price = 2500,     -- jaktkort, betales i jakthandleren
    name = 'hunting', -- metadata.licences.hunting (ox_inventory-butikken krever den for jaktrifla)
    item = 'jaktkort',
}

---------------------------------------------------------------------------------------------------
-- Jakt
---------------------------------------------------------------------------------------------------
Config.Hunting = {
    rifle = 'WEAPON_PRECISIONRIFLE', -- «Jaktrifle»: kan bare avfyres inne i jaktsonene
    knives = { 'WEAPON_KNIFE', 'WEAPON_SWITCHBLADE' }, -- trengs for å flå
    -- Våpen som gir et brukbart dyr. Påkjørt eller sprengt vilt gir ingenting.
    killWeapons = { 'WEAPON_PRECISIONRIFLE', 'WEAPON_KNIFE', 'WEAPON_SWITCHBLADE' },
    maxAlive = 3,            -- levende/døde dyr per spiller samtidig
    spawnSeconds = 75,       -- minst så lenge mellom hvert dyr (uten åte)
    spawnDistance = { 70, 120 },
    animalLifetime = 15 * 60, -- dyr som ikke blir flådd forsvinner
    harvestRange = 4.0,
    harvestMs = 10000,
    registerRange = 250.0,   -- et nytt dyr må ligge så nær jegeren (serveren sjekker)
    bait = { item = 'jakt_aate', distance = { 50, 70 }, cooldown = 30 },
    -- GTA-kartsoner (data/zones.lua). Dyr spawnes bare på bakken inne i sonen (ikke vann/vei).
    zones = {
        { name = 'Paleto-skogen', zone = 'PALFOR', blip = vec3(-729.0, 6051.3, 0.0) },
        { name = 'Chiliad-villmarka', zone = 'CMSW', blip = vec3(-716.1, 4908.6, 0.0) },
        { name = 'Tongva-åsene', zone = 'TONGVAH', blip = vec3(-1788.3, 1814.3, 0.0) },
    },
    -- chance = relativ sjanse for at dyret dukker opp. Åte dobler sjansen for de store.
    animals = {
        { model = 'a_c_deer',     label = 'Hjort',    chance = 40, big = true,  loot = { { 'pels_hjort', 1, 1 }, { 'viltkjott', 2, 3 } } },
        { model = 'a_c_boar',     label = 'Villsvin', chance = 25, big = true,  loot = { { 'pels_villsvin', 1, 1 }, { 'viltkjott', 2, 3 } } },
        { model = 'a_c_rabbit_01', label = 'Kanin',   chance = 20, big = false, loot = { { 'pels_kanin', 1, 1 }, { 'viltkjott', 1, 1 } } },
        { model = 'a_c_coyote',   label = 'Coyote',   chance = 12, big = false, loot = { { 'pels_coyote', 1, 1 } } },
        { model = 'a_c_mtlion',   label = 'Puma',     chance = 3,  big = true,  loot = { { 'pels_puma', 1, 1 }, { 'viltkjott', 2, 4 } }, hostile = true },
    },
}

---------------------------------------------------------------------------------------------------
-- Metalldetektor
---------------------------------------------------------------------------------------------------
Config.Detector = {
    weapon = 'WEAPON_METALDETECTOR',
    spade = 'spade',
    targetDistance = { 12, 35 }, -- hvor langt unna neste funn ligger
    digRange = 2.0,
    digMs = 7000,
    minSecondsBetweenDigs = 40, -- ca. 70 funn i timen i praksis, snitt ca. 60 kr per funn
    maxRerollsPerMinute = 8,     -- klienten ber om nytt punkt hvis det ikke passer (vei, vann, for høyt)
    -- GTA-kartsoner (data/zones.lua). maxZ holder funnene nede ved vannkanten, ikke oppe i byen.
    beaches = {
        { name = 'Vespucci Beach', zone = 'BEACH', maxZ = 8.0, blip = vec3(-1450.0, -1500.0, 0.0) },
        { name = 'Del Perro Beach', zone = 'DELBE', maxZ = 8.0, blip = vec3(-1780.0, -1000.0, 0.0) },
        { name = 'Chumash', zone = 'CHU', maxZ = 8.0, blip = vec3(-3200.0, 1150.0, 0.0) },
        { name = 'Paleto Bay', zone = 'PALETO', maxZ = 8.0, blip = vec3(-250.0, 6580.0, 0.0) },
        { name = 'Alamo-sjøen', zone = 'ALAMO', maxZ = 36.0, blip = vec3(1500.0, 4000.0, 0.0) },
    },
    -- Valgfri ekstra sjekk av bakkematerialet. Slå på når /friluft_bakke (Config.Debug) har vist
    -- at hashene under stemmer med det man står på i spillet.
    sandCheck = false,
    sandMaterials = { 'SAND_LOOSE', 'SAND_COMPACT', 'SAND_WET', 'SAND_TRACK', 'SAND_DRY_DEEP', 'SAND_WET_DEEP' },
    -- Gruppe trekkes først (vekt i %), så item i gruppen.
    loot = {
        { weight = 70, items = { { 'rusten_boks', 40, 1, 2 }, { 'gammel_flaske', 35, 1, 1 }, { 'metalscrap', 25, 1, 1 } } },
        { weight = 25, items = { { 'strand_mynt', 45, 1, 2 }, { 'strand_smykke', 25, 1, 1 }, { 'strand_ring', 20, 1, 1 }, { 'strand_klokke', 10, 1, 1 } } },
        { weight = 5,  items = { { 'lockpick', 45, 1, 1 }, { 'screwdriver', 25, 1, 1 }, { 'glass_cutter', 20, 1, 1 }, { 'hack_usb', 10, 1, 1 } } },
    },
}

---------------------------------------------------------------------------------------------------
-- Dykking: ett vrakfelt er aktivt om gangen og bytter plass.
-- Koordinatene er havbunnspunktene fra qb-diving (kjent fungerende).
---------------------------------------------------------------------------------------------------
Config.Diving = {
    chestModel = 'h4_prop_h4_chest_01a_uw',
    crowbar = 'WEAPON_CROWBAR',
    openRange = 4.0,
    openMs = 9000,
    rotateMinutes = 40,      -- feltet flyttes etter så lang tid
    emptyRotateMinutes = 10, -- ... eller så lenge etter at siste kiste er tømt
    spawnDistance = 150.0,   -- kistene lages lokalt når man er så nær
    blipRadius = 120.0,
    sites = {
        { name = 'Vraket ved Pacific Bluffs', center = vec3(-2838.8, -376.1, 3.55), chests = {
            vec3(-2849.25, -377.58, -40.23), vec3(-2838.43, -363.63, -39.45), vec3(-2887.04, -394.87, -40.91), vec3(-2808.99, -385.56, -39.32) } },
        { name = 'Vraket ved Banham Canyon', center = vec3(-3288.2, -67.58, 2.79), chests = {
            vec3(-3275.03, -38.58, -19.21), vec3(-3273.73, -76.0, -26.81), vec3(-3346.53, -50.4, -35.84) } },
        { name = 'Vraket ved Chumash', center = vec3(-3367.24, 1617.89, 1.39), chests = {
            vec3(-3388.01, 1635.88, -39.41), vec3(-3354.19, 1549.3, -38.21), vec3(-3326.04, 1636.43, -40.98) } },
        { name = 'Vraket ved Tataviam', center = vec3(3002.5, -1538.28, -27.36), chests = {
            vec3(2978.05, -1509.07, -24.96), vec3(3004.42, -1576.95, -29.36), vec3(2951.65, -1560.69, -28.36) } },
        { name = 'Vraket ved El Gordo', center = vec3(3421.58, 1975.68, 0.86), chests = {
            vec3(3421.69, 1976.54, -50.64), vec3(3424.07, 1957.46, -53.04), vec3(3434.65, 1993.73, -49.84), vec3(3415.42, 1965.25, -52.04) } },
        { name = 'Vraket ved Paleto-bukta', center = vec3(536.69, 7253.75, 1.69), chests = {
            vec3(542.31, 7245.37, -30.01), vec3(528.21, 7223.26, -29.51), vec3(510.36, 7254.97, -32.11), vec3(525.37, 7259.12, -30.51) } },
    },
    -- Hver kiste gir 2 trekninger fra tabellen (snitt ca. 800 kr).
    rolls = 2,
    loot = {
        { 'sjo_gullmynt', 40, 1, 3 },
        { 'sjo_perle', 25, 1, 1 },
        { 'sjo_kompass', 18, 1, 1 },
        { 'sjo_smykkeskrin', 14, 1, 1 },
        { 'sjo_gullbarre', 3, 1, 1 },
    },
}

---------------------------------------------------------------------------------------------------
-- Fiske: kast hvor som helst ut i vann. Havet (OCEANA = ute på sjøen) og ferskvann har egne arter.
-- Ca. 60 kast i timen, 80 % landes, snitt ca. 70 kr per fisk.
---------------------------------------------------------------------------------------------------
Config.Fishing = {
    rod = 'fiskestang',
    rodModel = 'prop_fishing_rod_01',
    -- fisken i armene etter landing, festet til karakterens rot: x = høyre, y = frem, z = opp
    carryOffset = vec3(-0.08, 0.42, 0.13),
    carryRot = vec3(0.0, 90.0, 90.0), -- y ruller fisken rundt lengdeaksen (x vipper hode/hale)
    -- Fast utseende per art: nummeret fra /fiskutseende (admin). Arter som mangler her får et tilfeldig utseende.
    -- Eksempel: fisk_sei = 2, fisk_flyndre = 5,
    looks = {
    },
    baits = {
        -- consume = brukes opp når fisken biter. lose = sjanse for å miste den når snøret ryker.
        mark = { item = 'fiske_mark', label = 'MARK', bite = { 8, 18 }, rarityBoost = 1, consume = true },
        sluk = { item = 'fiske_sluk', label = 'SLUK', bite = { 12, 24 }, rarityBoost = 2, lose = 0.15 },
    },
    noBaitBite = { 15, 35 }, -- sekunder til napp
    castRange = { 4.0, 25.0 },
    minReelSeconds = 5,          -- serveren godtar ikke landing raskere enn dette ...
    reelSecondsPerStrength = 10, -- ... pluss dette ganger fiskens styrke
    maxReelSeconds = 120,
    -- Sjeldenhet: vekt, og hvor mye agn flytter vekt oppover (per rarityBoost-steg)
    rarities = {
        { id = 'VANLIG', weight = 62, boost = -8 },
        { id = 'UVANLIG', weight = 28, boost = 5 },
        { id = 'SJELDEN', weight = 8.5, boost = 2.5 },
        { id = 'EPISK', weight = 1.5, boost = 0.5 },
    },
    -- strength 0–1 gjør sveivingen tyngre
    fish = {
        -- saltvann (fra land, brygger og strender)
        { item = 'fisk_flyndre', label = 'Flyndre', water = 'salt', rarity = 'VANLIG', kg = { 0.4, 2.0 }, cm = { 25, 45 }, strength = 0.2 },
        { item = 'fisk_makrell', label = 'Makrell', water = 'salt', rarity = 'VANLIG', kg = { 0.3, 1.0 }, cm = { 25, 40 }, strength = 0.3 },
        { item = 'fisk_sei', label = 'Sei', water = 'salt', rarity = 'VANLIG', kg = { 1.0, 4.0 }, cm = { 40, 70 }, strength = 0.35 },
        { item = 'fisk_torsk', label = 'Torsk', water = 'salt', rarity = 'UVANLIG', kg = { 2.0, 8.0 }, cm = { 50, 90 }, strength = 0.45 },
        { item = 'fisk_sjotunge', label = 'Sjøtunge', water = 'salt', rarity = 'UVANLIG', kg = { 0.3, 1.0 }, cm = { 25, 40 }, strength = 0.3 },
        { item = 'fisk_havabbor', label = 'Havabbor', water = 'salt', rarity = 'SJELDEN', kg = { 1.0, 5.0 }, cm = { 40, 70 }, strength = 0.6 },
        { item = 'fisk_kveite', label = 'Kveite', water = 'salt', rarity = 'EPISK', kg = { 10.0, 60.0 }, cm = { 100, 200 }, strength = 0.9 },
        -- havet (ute på sjøen, fra båt)
        { item = 'fisk_torsk', label = 'Torsk', water = 'hav', rarity = 'VANLIG', kg = { 2.0, 10.0 }, cm = { 50, 100 }, strength = 0.45 },
        { item = 'fisk_sei', label = 'Sei', water = 'hav', rarity = 'VANLIG', kg = { 2.0, 6.0 }, cm = { 50, 80 }, strength = 0.4 },
        { item = 'fisk_uer', label = 'Uer', water = 'hav', rarity = 'UVANLIG', kg = { 1.0, 4.0 }, cm = { 35, 60 }, strength = 0.5 },
        { item = 'fisk_breiflabb', label = 'Breiflabb', water = 'hav', rarity = 'SJELDEN', kg = { 5.0, 25.0 }, cm = { 60, 130 }, strength = 0.7 },
        { item = 'fisk_kveite', label = 'Kveite', water = 'hav', rarity = 'SJELDEN', kg = { 10.0, 80.0 }, cm = { 100, 220 }, strength = 0.85 },
        { item = 'fisk_tunfisk', label = 'Makrellstørje', water = 'hav', rarity = 'EPISK', kg = { 40.0, 200.0 }, cm = { 120, 260 }, strength = 1.0 },
        -- ferskvann (Alamo-sjøen, Lago Zancudo, elva, Land Act-demningen)
        { item = 'fisk_abbor', label = 'Abbor', water = 'fersk', rarity = 'VANLIG', kg = { 0.1, 1.0 }, cm = { 15, 35 }, strength = 0.2 },
        { item = 'fisk_mort', label = 'Mort', water = 'fersk', rarity = 'VANLIG', kg = { 0.1, 0.6 }, cm = { 15, 30 }, strength = 0.15 },
        { item = 'fisk_orret', label = 'Ørret', water = 'fersk', rarity = 'UVANLIG', kg = { 0.5, 3.0 }, cm = { 30, 60 }, strength = 0.45 },
        { item = 'fisk_gjedde', label = 'Gjedde', water = 'fersk', rarity = 'UVANLIG', kg = { 2.0, 10.0 }, cm = { 50, 110 }, strength = 0.55 },
        { item = 'fisk_roye', label = 'Røye', water = 'fersk', rarity = 'SJELDEN', kg = { 0.5, 3.0 }, cm = { 30, 60 }, strength = 0.6 },
        { item = 'fisk_laks', label = 'Laks', water = 'fersk', rarity = 'EPISK', kg = { 3.0, 15.0 }, cm = { 60, 110 }, strength = 0.85 },
    },
}

-- Fast pris per fisk (vekta er bare for moro skyld).
for item, price in pairs({
    fisk_flyndre = 40, fisk_makrell = 35, fisk_sei = 45, fisk_mort = 30, fisk_abbor = 35,
    fisk_torsk = 80, fisk_sjotunge = 85, fisk_uer = 85, fisk_orret = 80, fisk_gjedde = 90,
    fisk_havabbor = 170, fisk_breiflabb = 200, fisk_roye = 170,
    fisk_kveite = 450, fisk_laks = 450, fisk_tunfisk = 600,
}) do Config.SellPrices[item] = price end
