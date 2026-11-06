-- Metamfetamin, laget som NoPixel-klippet (YouTube CPp--u8JHkY), uten telt og kodevindu:
--   1. Sett ned klappbordet (item `meth_table`)
--   2. «Sett ut grytene» (item `meth_pots`, 3 sek): gryta og hele utstyret kommer på og rundt bordet
--   3. «Crude Botanical Extract»: hell extracten i gryta
--   4. «Rør i gryta» med en lang stokk til satsen er ferdig. Røyken uten gassmaske gir hoste og
--      til slutt kollaps. Står gryta for lenge uten røring, brenner det seg fast.
--   5. «Hell over på brettet» -> brettet kjøles -> «Knus brettet» -> `meth`
--   6. «Ta ned grytene» gir utstyret tilbake.
-- Extracten lages ved bordet av råvarene (tabletter, aceton, ammoniakk, litium).
-- Spillverdiene under er bare spillmekanikk, ikke ekte kjemi.
Config.Meth = {
    ---------------------------------------------------------------------------------------------
    -- Bordet og utstyret
    ---------------------------------------------------------------------------------------------
    tableItem = 'meth_table',
    tableModel = `prop_ven_market_table1`,  -- hvitt plastklappbord som i klippet
    potsItem = 'meth_pots',
    potModel = `prop_kitch_pot_huge`,       -- stor metallgryte midt på bordet
    trayModel = `bkr_prop_meth_tray_01a`,
    maxTablesPerPlayer = 1,
    placeDistance = 1.6,
    onlyOwnerCanPickup = true,

    -- Utstyret som kommer med «Sett ut grytene». table = på bordplata (andel av halv bredde/dybde
    -- fra midten), floor = på bakken (meter fra bordets høyre kortende / midtlinje), on = stablet
    -- oppå et annet utstyr i lista (indeks).
    kit = {
        { model = `bkr_prop_meth_ammonia`, table = vec2(-0.78, 0.25) },      -- hvit gallonkanne
        { model = `xm3_prop_xm3_jerrycan_bl`, table = vec2(-0.52, 0.3) },    -- blå jerrykanne
        { model = `bkr_prop_meth_acetone`, table = vec2(-0.62, -0.25) },     -- liten blikkboks
        { model = `bkr_prop_meth_hcacid`, table = vec2(0.55, 0.3) },         -- svart kanne
        { model = `bkr_prop_meth_toulene`, table = vec2(0.8, 0.12) },        -- sølvfarget løsemiddelkanne
        { model = `prop_barrel_01a`, floor = vec2(0.45, 0.25) },             -- tønne (6)
        { model = `prop_crate_11a`, on = 6 },                                -- melkekasse oppå tønna (7)
        { model = `gr_prop_bunker_deskfan_01a`, on = 7 },                    -- vifte oppå kassa
        { model = `prop_water_bottle`, floor = vec2(0.35, -0.55) },          -- glassballonger
        { model = `prop_water_bottle`, floor = vec2(0.75, -0.45) },
        { model = `bkr_prop_meth_sacid`, floor = vec2(0.2, -0.95) },         -- kanner på bakken
        { model = `bkr_prop_meth_ammonia`, floor = vec2(0.5, -0.9) },
    },
    tray = vec2(0.3, -0.5), -- brettet foran gryta

    ---------------------------------------------------------------------------------------------
    -- Extract (lages ved bordet når grytene står ute)
    ---------------------------------------------------------------------------------------------
    extractItem = 'crude_botanical_extract',
    extractRecipe = {
        { items = { 'pseudoefedrin' }, count = 3, label = 'forkjølelsestabletter' },
        { items = { 'acetone' }, count = 1, label = 'aceton' },
        { items = { 'ammonia' }, count = 2, label = 'ammoniakk' },
        { items = { 'lithium', 'lithium_dirty' }, count = 1, label = 'litium' }, -- ren først
    },
    extractMs = 10000,
    extractQuality = { clean = 100, dirty = 85 }, -- korrodert litium gir dårligere extract

    ---------------------------------------------------------------------------------------------
    -- Koking (røring)
    ---------------------------------------------------------------------------------------------
    pourMs = 5000,
    placePotsMs = 3000,
    cookSeconds = 45,          -- så lenge det må røres til sammen før satsen er ferdig
    stirMaxSeconds = 20,       -- én røre-runde (kan avbrytes og tas opp igjen)
    stirGrace = 20.0,          -- så lenge gryta tåler å stå uten røring ...
    burnPenaltyPerSecond = 0.6, -- ... før renheten synker
    overcookAfter = 60.0,      -- ferdig sats som står for lenge før du heller over
    overcookPenaltyPerSecond = 0.3,
    minPurity = 5,
    maxYield = 20,             -- gram ved 100 % renhet
    outputItem = 'meth',
    coolingSeconds = 30,
    smashHits = 5,
    textRange = 4.0,           -- hvor nær du må stå for å se teksten over gryta

    anims = {
        place = { dict = 'mp_common', clip = 'givetake1_a', ms = 1600 },
        -- Helle extracten: kanna i høyre hånd, Biker-labbens helle-animasjon (BBQ-bevegelse som reserve).
        pour = { dict = 'anim@amb@business@meth@meth_monitoring_cooking@cooking@', clip = 'chemical_pour_short_cooker', prop = `bkr_prop_meth_ammonia`, bone = 57005, pos = vec3(0.12, 0.0, -0.02), rot = vec3(-90.0, 0.0, 0.0) },
        pourFallback = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b' },
        -- Røre med lang trestokk i begge hender («Mop» i scully_emotemenu, moppen byttet med en stokk).
        stir = { dict = 'missfbi4prepp1', clip = 'idle', prop = `prop_pool_cue`, bone = 28422, pos = vec3(-0.02, -0.06, -0.2), rot = vec3(-13.377, 10.357, 17.968) },
        mix = { dict = 'amb@prop_human_bbq@male@idle_a', clip = 'idle_b', prop = `prop_fish_slice_01`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        carry = { dict = 'anim@heists@box_carry@', clip = 'idle', ms = 4000, bone = 60309, pos = vec3(0.138, -0.05, 0.23), rot = vec3(-50.0, 290.0, 0.0) }, -- som «Pot Plant»
        hammer = { scenario = 'WORLD_HUMAN_HAMMERING', ms = 2500 },
        cough = { dict = 'timetable@gardener@smoking_joint', clip = 'idle_cough' },
    },

    ---------------------------------------------------------------------------------------------
    -- Røyk, giftig damp, politi
    ---------------------------------------------------------------------------------------------
    smoke = { asset = 'core', name = 'ent_amb_smoke_general', scale = 0.6, color = { 0.55, 0.75, 1.0 } }, -- tynn blålig damp fra gryta («blue dye» i klippet)
    fumes = {
        range = 3.0,               -- så nær gryta tar du inn dampen
        perSecond = 1 / 60,        -- uten maske: fullt (1.0) etter ca. ett minutt
        coughAt = 0.4,             -- hoster og ristende skjerm
        collapseAt = 1.0,          -- faller om (ragdoll) ...
        collapseMs = 7000,         -- ... så lenge
        afterCollapse = 0.5,
        recoverPerSecond = 1 / 90,
        effect = 'DrugsMichaelAliensFight',
        masks = { 36, 38, 46, 107, 129, 130, 166, 175 }, -- maske-ID-er (komponent 1) som beskytter
    },
    police = {
        checkEverySeconds = 30,
        pedRadius = 120.0,       -- NPC-er så nær kan se røyken
        chancePerPed = 0.03,     -- per NPC per sjekk
        maxChance = 0.6,
        cooldownSeconds = 300,   -- én melding per bord så ofte
        offset = 40.0,
    },

    ---------------------------------------------------------------------------------------------
    -- Innsamling av råvarene
    ---------------------------------------------------------------------------------------------
    battery = {
        item = 'used_car_battery',
        wrecks = {
            [`prop_rub_carwreck_8`] = { chance = 0.5, cooldown = 240 },
            [`prop_rub_carwreck_9`] = { chance = 0.5, cooldown = 240 },
            [`prop_rub_carwreck_5`] = { chance = 0.4, cooldown = 240 },
            [`prop_rub_buswreck_06`] = { chance = 0.7, cooldown = 300 },
        },
        searchMs = 4000,
        cellSize = 15,          -- vrak innen samme rute på så mange meter deler pausen (hindrer å spamme med flyttet posisjon)
        playerCooldown = 30,    -- sekunder mellom to leteforsøk per spiller
        maxPerHour = 10,        -- funnede batterier per spiller per time
        cleanChance = 0.2,      -- ren litiumplate, ellers korrodert
        openMs = 5000,
    },
    tank = { item = 'ammonia', perRefill = 4, refillMinutes = 20, tapMs = 6000, model = `prop_gascyl_02a` },
    pickups = {
        acetone = { item = 'acetone', amount = { 1, 2 }, respawnMinutes = 15, model = `bkr_prop_meth_acetone`, label = 'Ta aceton', takeMs = 3000 },
        pills = { item = 'pseudoefedrin', amount = { 3, 5 }, respawnMinutes = 15, model = `ex_office_swag_pills2`, label = 'Ta tablettene', takeMs = 3000 },
    },

    -- Hvor alt er lagres i data/meth_steder.json (settes opp i spillet med /methoppsett).
    locationsFile = 'data/meth_steder.json',
}

-- Pakking: Pakk-knappen på tom pose pakker coke eller meth (velger selv hvis du har begge).
Config.MethPacking = {
    looseItem = 'meth',
    looseCountPerBag = 1,
    outputItem = 'meth_bag',
    outputCount = 1,
}
