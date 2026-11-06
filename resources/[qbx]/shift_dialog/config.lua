Config = {}

---------------------------------------------------------------------------
-- shift_dialog
-- Felles oppsett. Hver karakter (Nicklas osv.) ligger i characters/<id>.lua,
-- og replikkene deres i web/characters/<id>.js.
-- Ny karakter: kopier begge filene, gi dem et nytt id og endre innholdet.
---------------------------------------------------------------------------

Config.Characters = {}   -- fylles av filene i characters/

-- Visningsnavn på ingredienser i dialogen (resten hentes fra ox_inventory)
Config.IngredientLabels = {
    money = 'Kontanter',
    gunpowder = 'Krutt',
    usb_blo = 'USB-pinner',
    cable = 'Kabler',
}

---------------------------------------------------------------------------
-- Jobbene (felles for alle karakterer). Hver karakter velger hvilke jobber
-- han tilbyr i sin egen fil (jobs = { ... }).
---------------------------------------------------------------------------
Config.Job = {
    cooldown = 30 * 60,          -- sekunder fra man har hentet materialene til man får en ny jobb, uansett type (kortere med rykte, se Config.Reputation)
    cancelCooldown = 30 * 60,    -- sekunder hvis man avbryter
    propReuse = 30 * 60,         -- sekunder før samme punkt kan brukes igjen (alle spillere)

    vehicle = {
        model = 'burrito3',
        dirt = 12.0,             -- 0-15
    },

    perArea = 8,                 -- maks antall punkter i en jobb (en jobb = ett område)
    minPerArea = 4,              -- et område trenger minst så mange merkede punkter
    areaLink = 300.0,            -- punkter innen så mange meter fra hverandre henger sammen i ett område
    perBox = 4,                  -- hvor mange ting det er plass til i hver eske
    boxMaxWeight = 25000,        -- hvor tung en eske kan bli (gram). En kobberkveil veier 3000
    deliverRadius = 30.0,        -- hvor nær karakteren bilen må stå ved levering
    carryModel = 'prop_cs_cardbox_01',
    -- Punktene merkes i spillet med /jobbpunkt (lagres i data/spots.json)
}

-- Bonus for en ren jobb (ingen mislykkede minispill på hele jobben)
Config.CleanBonus = 0.03      -- +3 % materialer
Config.MaxBonus = 0.07        -- aldri mer enn 7 % ekstra totalt (rykte + ren jobb)

-- Rykte hos hver karakter. Øker med én for hver levering.
-- bonus = ekstra materialer, cooldown = minutter før neste jobb (alle typer).
Config.Reputation = {
    { name = 'Ukjent',     jobs = 0,  bonus = 0.00, cooldown = 30 },
    { name = 'Kjent',      jobs = 5,  bonus = 0.02, cooldown = 27 },
    { name = 'Pålitelig',  jobs = 15, bonus = 0.04, cooldown = 24 },
    { name = 'Høyre hånd', jobs = 30, bonus = 0.07, cooldown = 20 },
}

-- Esken som ligger i bagasjerommet når man får bilen (ox_inventory-container)
Config.BoxItem = 'job_box'

Config.JobTypes = {
    copper = {
        label = 'Kobberkabler',
        rawLabel = 'kabelkveiler',
        tool = 'cable_cutter',
        toolLabel = 'kabelkutter',
        workLabel = 'Kutt kobberkablene',
        jobItem = 'copper_coil',          -- det du får på hvert punkt og legger i en eske
        alert = { chance = 0.02, message = 'Person tukler med et strømskap' },   -- sjelden politivarsling per punkt (2 %)
        carryLabel = 'Legg kabelkveilen i en av eskene i bagasjerommet',
        blip = { sprite = 354, colour = 5, scale = 1.3 },   -- lyn
        markerColour = { 255, 210, 0 },
        -- Et tilfeldig minispill fra listen hver gang (name inni options = norsk tittel i vinduet)
        minigames = {
            { name = 'CutIt',       options = { name = 'Kutt kablene', numberOfStages = 1, timePerStage = 40 } },
            { name = 'Pathing',     options = { name = 'Koble ledningene', numberOfStages = 2, numberOfDots = 7, timeLimit = 12 } },
            { name = 'CircleZones', options = { name = 'Treff sonene', numberOfTargets = 3, rotationTime = 4 } },
            { name = 'SkillBar',    options = { name = 'Treff feltet', hitsRequired = 4, targetZoneSize = 9 } },
        },
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped' },
        output = { item = 'cable', min = 3, max = 4 },     -- per punkt
        processMinutes = 8,
    },

    fireworks = {
        label = 'Fyrverkeri',
        rawLabel = 'kasser med fyrverkeri',
        tool = 'lockpick',
        toolLabel = 'dirk',
        workLabel = 'Dirk opp containeren',
        jobItem = 'firework_crate',
        alert = { chance = 0.02, message = 'Person bryter opp en container' },   -- sjelden politivarsling per punkt (2 %)
        carryLabel = 'Legg fyrverkeriet i en av eskene i bagasjerommet',
        blip = { sprite = 478, colour = 1, scale = 1.0 },   -- kasse
        markerColour = { 230, 60, 60 },
        minigames = {
            { name = 'Lockpick', options = { name = 'Dirk opp låsen' } },
            { name = 'Locked',   options = { name = 'Knekk låsen', numberOfStages = 1, timeLimit = 40 } },
            { name = 'Unlocked', options = { name = 'Lås opp', numberOfStages = 2, timerPerStage = 40 } },
            { name = 'Masher',   options = { name = 'Bryt opp døra', requiredPresses = 18, timeLimit = 4 } },
        },
        anim = { dict = 'mp_arresting', clip = 'a_uncuff' },
        output = { item = 'gunpowder', min = 5, max = 7 },
        processMinutes = 10,
    },

    electronics = {
        label = 'Gammel elektronikk',
        rawLabel = 'kretskort',
        tool = 'screwdriver',
        toolLabel = 'skrutrekker',
        workLabel = 'Skru ut kretskortet',
        jobItem = 'circuit_board',
        alert = { chance = 0.02, message = 'Person skrur løs en telefonkiosk' },   -- sjelden politivarsling per punkt (2 %)
        areaLink = 1000.0,               -- få telefoner, så hele byen / hele Sandy Shores blir ett område hver
        carryLabel = 'Legg kretskortene i en av eskene i bagasjerommet',
        blip = { sprite = 521, colour = 3, scale = 1.0 },   -- datamaskin
        markerColour = { 80, 160, 255 },
        minigames = {
            { name = 'ElectricalBox',  options = { name = 'Sikringsskapet', numberOfStages = 2 } },
            { name = 'DataStream',     options = { name = 'Fang signalet', numberOfStages = 2, targetPacketCount = 3 } },
            { name = 'BreachProtocol', options = { name = 'Bryt koden', numberOfStages = 1, timeLimit = 60 } },
            { name = 'Keys',           options = { name = 'Tastekode', numberOfStages = 2, numberOfKeys = 10 } },
        },
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped' },
        output = { item = 'usb_blo', min = 1, max = 1 },
        processMinutes = 12,
    },
}

-- Kommandoord for /jobbpunkt
Config.JobAliases = { kobber = 'copper', fyrverkeri = 'fireworks', elektronikk = 'electronics' }

-- Stegene i jobb-oversikten. %s blir byttet ut med navnet på karakteren.
Config.Steps = {
    'Ta varebilen til %s',
    'Kjør til området på GPS-en',
    'Finn punktene og løs oppgaven',
    'Legg det i en eske i bagasjerommet',
    'Kjør full bil tilbake til %s',
    'Hent materialene når han er ferdig',
}
