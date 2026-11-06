Config = {}

Config.Debug = false
Config.DebugAllowEveryone = false
Config.AdminAce = 'admin'
Config.AdminPermissions = { 'god', 'admin' }
Config.DebugSeconds = false

-- Config.Mode:
--   'npc'     = fullt system: kontakt-NPCer, telefon-dialog, markerte sedler leveres til en plug,
--               og en bærbar vaskemaskin (item) spilleren selv plasserer ut (se Config.PortableWasher).
--   'machine' = enkel modus: ingen NPC/telefon/kontaktsystem. I stedet faste vaskemaskiner (prop)
--               på definerte lokasjoner som brukes direkte med ox_target (se Config.FixedWashers).
Config.Mode = 'machine' -- Trello: vaskemaskinene i vaskeriet (1137, -990)

Config.Items = {
    dirty = 'black_money',
    clean = 'money',
}

Config.CleanReward = {
    type = 'item', -- item, cash, bank
    item = Config.Items.clean,
}

Config.Database = {
    autoCreateTables = true,
}

Config.Webhook = {
    enabled = false,
    url = '',
}

Config.Phone = {
    enabled = true,
    resource = 'lb-phone',
    fallbackNotify = false,
    systemNumber = '47912345',
    senders = {
        'Unknown',
        'Cleaner',
        'M',
        'No Caller ID',
        'Fixer',
    },
    messages = {
        -- Første SMS-kontakt sendt til spillerens telefonapp
        npc_greeting = {
            'Hei. Hva trenger du hjelp med?',
            'Snakk. Hva er det du trenger?',
            'Hva kan jeg gjøre for deg?',
        },
        -- Tekst som vises i NUI-dialogen etter spilleren velger "vaske penger"
        npc_dialog_response = {
            'Greit. Sjekk telefonen — svar meg der.',
            'Ayt. Har sendt deg en melding. Svar der.',
            'Kjørt. Se på telefonen din og skriv hva du trenger.',
        },
        -- Svar hvis spilleren skriver noe som ikke matcher "vask"
        wrong_reply = {
            'Skjønte ikke. Skriv hva du trenger hjelp med.',
            'Hmm. Fortell meg hva du egentlig er ute etter.',
            'Prøv igjen. Hva er det du vil?',
        },
        contact_started = {
            'Jeg kjenner noen. Området er markert. Ikke spør to ganger.',
            'Du får ett spor. Finn personen, så tar dere resten derfra.',
        },
        wash_started = {
            'Pakken er mottatt. Ikke kontakt meg igjen før du hører noe.',
            'Jeg har det du leverte. Vent på beskjed.',
        },
        delayed = {
            'Det tar lenger tid enn planlagt. Hold deg unna området litt til.',
            'Noe kom i veien. Du får beskjed når det er klart.',
        },
        moved = {
            'Planen er endret. Se etter nytt område.',
            'Ikke dra til forrige sted. Jeg har flyttet det.',
        },
        police_tip = {
            'Noen snakker for mye. Hold lav profil.',
            'Jeg liker ikke det jeg hører. Ikke bli sett.',
        },
        stash_ready = {
            'Det du venter på ligger et sted i området jeg markerte. Ikke bruk for lang tid.',
            'Pakken er lagt ut. Let i området, ikke ring meg.',
        },
        stash_robbed = {
            'Noen kom før deg. Det er borte.',
            'Du var for treg. Pakken finnes ikke lenger.',
        },
        completed = {
            'Ferdig. Vi snakkes ikke om dette igjen.',
            'Alt er ryddet. Hold deg unna en stund.',
        },
        scam = {
            'Du stolte på feil person.',
            'Denne avtalen eksisterer ikke lenger.',
        },
    },
    contactReplies = {
        request = {
            match = {
                'vask',
                'vaske',
                'hvitvaske',
                'hvitvasking',
                'launder',
                'cash',
                'penger',
            },
            responses = {
                'Greit. Jeg sender deg en lokasjon — finn personen der og avtal resten.',
                'Ayt. Marker er sendt. Finn adressen og snakk lavt.',
                'Kjørt. Området er markert på kartet ditt. Gå dit.',
            },
        },
        money_received = {
            'Jeg har fått pengene, setter i gang prosessen. Sender deg melding når det er klart.',
            'Pakken er mottatt. Nå går den i prosessen.',
        },
        ready = {
            'Det du venter på er gjemt i {hint}. Ikke bruk for lang tid.',
            'Dead drop klar — sjekk {hint}. Hent det før noen andre gjør det.',
        },
        burned = {
            'Kontakten er brent. Du må finne en ny plug.',
            'Nummeret er dødt. Finn en ny kontakt.',
        },
    },
}

Config.Dispatch = {
    enabled = true,
    code = '10-90',
    codeName = 'moneywash',
    message = 'Mistenkelig aktivitet',
    description = 'Mulig hvitvasking observert',
    jobs = { 'leo' },
    sprite = 500,
    color = 5,
    scale = 0.9,
    length = 3,
    alertTime = 10,
    sound = false,
    flash = false,
}

Config.PoliceTracking = {
    enabled = true,
    canTraceNumber = true,
    burnContactOnTrace = true,
    rotateStarters = true,
    traceChance = 45,
}


Config.Heat = {
    decayEveryMinutes = 60,
    decayAmount = 3,
    max = 100,
    amountDivisor = 20000,
    repeatPenalty = 6,
    scamPenalty = 14,
    policePenalty = 8,
}

Config.Reputation = {
    start = 0,
    max = 100,
    gainDivisor = 35000,
    minGain = 1,
    maxGain = 5,
    scamLoss = 8,
    robbedLoss = 5,
    policeLoss = 3,
}

Config.Risk = {
    amountDivisor = 25000,
    heatMultiplier = 0.45,
    reputationReduction = 0.25,
    max = 95,
}

Config.Stash = {
    robberyEnabled = true,
    despawnMinutes = 30,
    interactionDistance = 2.0,
    slots = 5,
    maxWeight = 500000,
}

Config.StarterNPCs = {
    {
        coords = vec4(707.88, -966.78, 30.41, 177.2),
        model = 'g_m_m_chicold_01',
        scenario = 'WORLD_HUMAN_SMOKING',
        number = '41234567',
        name = 'Ukjent',
    },
    {
        coords = vec4(-1156.676, -1520.416, 10.632, 45.376),
        model = 'g_m_m_armgoon_01',
        scenario = 'WORLD_HUMAN_LEANING',
        number = '92345678',
        name = 'M',
    },
    -- {
    --     coords = vec4(121.76, -1929.14, 20.67, 320.0),
    --     model = 'g_m_y_mexgoon_02',
    --     scenario = 'WORLD_HUMAN_STAND_MOBILE',
    --     number = '41112233',
    --     name = 'Fixer',
    -- },
    -- {
    --     coords = vec4(-313.45, -1523.72, 27.55, 140.0),
    --     model = 'g_m_y_salvagoon_02',
    --     scenario = 'WORLD_HUMAN_SMOKING',
    --     number = '99887766',
    --     name = 'Cleaner',
    -- },
    {
        coords = vec4(725.346, -933.267, 24.555, 309.216),
        model = 'g_m_y_lost_01',
        scenario = 'WORLD_HUMAN_STAND_MOBILE',
        number = '47654321',
        name = 'No Caller ID',
    },
    {
        coords = vec4(-107.318, -2692.594, 6.006, 82.079),
        model = 'g_m_y_mexgoon_03',
        scenario = 'WORLD_HUMAN_SMOKING',
        number = '91234500',
        name = 'Ukjent',
    },
}

Config.Contact = {
    escapePoints = {
        vec4(738.98, -1088.22, 22.17, 180.0),
        vec4(-1184.33, -1490.52, 4.38, 120.0),
        vec4(1542.22, 6338.18, 23.92, 90.0),
        vec4(2530.48, 2582.61, 37.94, 40.0),
    },
}

Config.WasherLocations = {
    vec4(-439.071, -2182.863, 10.326, 31.874),
    vec4(96.196, 3758.861, 39.54, 311.471),
    vec4(1698.381, 4857.973, 42.008, 284.378),
    vec4(-2195.911, 4243.047, 47.974, 29.582),
    vec4(-1271.855, -861.715, 12.619, 24.54),
    vec4(-1608.184, -1074.389, 13.018, 24.647),
    vec4(-561.825, 311.094, 84.426, 21.284),
    vec4(1990.137, 3792.945, 32.18, 318.415),
    vec4(-370.007, 6057.311, 31.5, 336.002),
    vec4(852.694, 2855.935, 57.676, 117.244),
}

Config.StashLocations = {
    vec3(1035.0036621094, -769.78283691406,  57.004444122314), -- søppelkasse med parkeringsplass ved østensjø
    vec3(1127.0235595703, -739.9521484375,   55.889553070068), -- en søppelkasse i østensjø
    vec3(1178.083984375,  -425.66400146484,  66.215850830078), -- en Daily Rag boks ved the banjo string
    --vec3(1132.400390625,  -315.84521484375,  66.08373260498),
    vec3(818.63330078125, -123.4474029541,   79.233383178711), -- en grønn søppelkasse bak en laundromat
    vec3(811.88500976562, -287.94482421875,  65.46223449707), -- en lite søppelkasse i fargen blå
    vec3(-1433.8807373047, -603.48394775391, 29.725196838379), -- en gul post kasse 
    vec3(-1650.5427246094, -1112.8421630859, 13.797443389893), -- oppi en verktøyskasse
}

Config.StashLocationHints = {
    'en søppelkasse ved parkeringsplassen i øst',
    'en søppelkasse i det østlige området',
    'et Daily Rag-stativ ved The Banjo String',
    'en grønn søppelkasse bak et vaskeri',
    'en liten blå søppelkasse',
    'en gul postkasse',
    'oppi en verktøykasse',
}

Config.Washers = {
    street = {
        label = 'Street Washer',
        model = 'g_m_y_mexgoon_03',
        tax = { min = 25, max = 30 },
        waitMinutes = { min = 15, max = 25 },
        maxAmount = 50000,
        baseRisk = 38,
        policeChance = 22,
        scamChance = 16,
        eventChance = 18,
        radius = 150.0,
        weight = 55,
        repRequired = 0,
    },
    hidden = {
        label = 'Hidden Washer',
        model = 'g_m_m_chigoon_02',
        tax = { min = 18, max = 22 },
        waitMinutes = { min = 35, max = 45 },
        maxAmount = 150000,
        baseRisk = 22,
        policeChance = 12,
        scamChance = 8,
        eventChance = 12,
        radius = 100.0,
        weight = 35,
        repRequired = 0,
    },
    premium = {
        label = 'Premium Washer',
        model = 'g_m_m_chemwork_01',
        tax = { min = 10, max = 15 },
        waitMinutes = { min = 50, max = 70 },
        maxAmount = 500000,
        baseRisk = 10,
        policeChance = 5,
        scamChance = 3,
        eventChance = 8,
        radius = 65.0,
        weight = 10,
        repRequired = 60,
    },
}

-- Brukes kun når Config.Mode = 'npc'
Config.PortableWasher = {
    enabled = true,
    item = 'portable_washer',
    propModel = 'prop_washer_01',
    maxAmount = 35000,
    washMinutes = { min = 8, max = 14 },
    lossChance = 12,
    lossPercent = { min = 5, max = 15 },
    interactionDistance = 2.0,
}

-- Brukes kun når Config.Mode = 'machine'. Faste, ikke-flyttbare vaskemaskiner som spawnes
-- automatisk på hver lokasjon under. Ingen NPC, telefon eller item er involvert — spilleren
-- går bort til maskinen og bruker ox_target direkte.
-- propModel = false: maskinene finnes allerede i MLO-et (vaskeriet i mlo-ext2), så det
-- spawnes ingen prop. Hver lokasjon blir en ox_target-sone der spilleren står foran maskinen.
Config.FixedWashers = {
    propModel = false,
    zoneRadius = 0.8,
    maxAmount = 50000,
    washMinutes = { min = 10, max = 18 },
    lossChance = 8,
    lossPercent = { min = 5, max = 15 },
    interactionDistance = 2.0,
    locations = {
        vec4(1137.99, -989.82, 46.11, 0.0),
        vec4(1138.19, -991.27, 46.11, 0.0),
        vec4(1140.33, -991.71, 46.11, 0.0),
        vec4(1140.09, -990.18, 46.11, 0.0),
        vec4(1136.27, -992.08, 46.11, 0.0),
        vec4(1136.11, -990.92, 46.11, 0.0),
        vec4(1135.93, -989.62, 46.11, 0.0),
        vec4(1135.77, -988.09, 46.11, 0.0),
    },
}

Config.RandomEvents = {
    delayed = { enabled = true, weight = 28, extraMinutes = { min = 5, max = 14 } },
    move_stash = { enabled = true, weight = 24 },
    police_tip = { enabled = true, weight = 22 },
    shorten_timer = { enabled = true, weight = 14, minutes = { min = 8, max = 16 } },
    scam = { enabled = true, weight = 12 },
}
