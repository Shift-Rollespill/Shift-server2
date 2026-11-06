Config = Config or {}

-- Norsk oversettelse (Shift). Originalen på engelsk ligger i config.locales.en.txt.
Config.Locales = {
    shared = {
        allStagesCompleted = 'Alle runder fullført!',
        stage = 'Runde',
        completed = 'fullført!',
        failed = 'Runden feilet!',
    },
    aimIt = {
        instructions = 'Klikk på blinkene for å treffe dem!',
    },
    matchIt = {
        instructions = 'Roter sirkelen så fargene på brikkene som kommer inn treffer riktig felt!',
        controls = {
            rotate = 'Bruk A/D eller ← → for å rotere sirkelen',
        },
    },
    destroyLinks = {
        instructions = 'Trykk riktig piltast for å knuse blokkene nedenfra!',
    },
    electricalBox = {
        instructions = 'Slå sikringene av og på for å få strømmen tilbake!',
        sequenceLabel = 'REKKEFØLGE:',
        hiddenLabel = 'SKJULT',
        targetLabel = 'MÅL:',
        stepLabel = 'STEG:',
        currentLabel = 'STRØM:',
        offLabel = 'AV',
        onLabel = 'PÅ',
    },
    cutIt = {
        instructions = 'Flytt søkeverktøyet SAKTE for å finne de merkede kablene, og kutt dem med kutteren! Beveger du deg for fort, finner du ingenting.',
    },
    reach = {
        instructions = 'Dra sirkelen fra start (blå) til mål (blå) uten å treffe veggene. Du ser bare litt rundt deg!',
    },
    pairs = {
        instructions = 'Finn alle like par ved å snu kortene. Husk hvor de ligger!',
    },
    onTheDot = {
        instructions = 'Match fargen på ballene som faller med deflektorene. Trykk MELLOMROM for å flytte sideballene unna!',
    },
    stickIt = {
        instructions = 'Skyt nåler inn i sirkelen som roterer, uten å treffe de som allerede sitter der. Klikk for å skyte!',
    },
    sequence = {
        instructions = 'Finn rekkefølgen i rutenettet med piltastene eller WASD. Trykk Enter for å velge.',
        findSequenceLabel = 'Finn denne rekkefølgen:',
    },
    breachProtocol = {
        instructions = 'Finn mål-rekkefølgen i sikkerhetsmatrisen. Bytt annenhver gang mellom rad og kolonne.',
    },
    fingerprint = {
        instructions = 'Sett sammen fingeravtrykket ved å legge alle 5 delene riktig!',
    },
    pipePressure = {
        instructions = 'Klikk på rørene for å rotere dem. Koble strømmen fra start til slutt.',
        startLabel = 'START',
        endLabel = 'SLUTT',
        flowInProgress = 'Strømmen går ...',
    },
    pathing = {
        instructions = 'Gå alltid til det nærmeste punktet.',
    },
    aMess = {
        instructions = 'Sørg for at ingen av linjene krysser hverandre.',
    },
    getIt = {
        instructions = 'Bruk WASD eller piltastene for å styre slangen. Spis mat for å vokse og fullføre hver runde!',
    },
    dataStream = {
        instructions = 'Fang mål-pakkene mens de går gjennom nettverket. Klikk for å fange dem, og dekrypter når du blir bedt om det.',
        packetsRemaining = 'Mål igjen:',
        mirrorPairsLabel = 'Speilpar:',
        letterPositionsLabel = 'Bokstavplasser:',
        letterValuesLabel = 'Bokstavverdier:',
        morseCodeLabel = 'Morsekode:',
        hexToBinaryLabel = 'Heks til binær:',
        dot2x4SymbolsLabel = 'Punkt 2x4-symboler til binær:',
        shapeSideSymbolsLabel = 'Antall sider på figurene:',
        dominoVerticalSymbolsLabel = 'Dominobrikker til heks:',
        enterHex = 'Skriv heks ...',
        enterBinary = 'Skriv binær ...',
        enterDecryption = 'Skriv svaret ...',
        decryptButton = 'DEKRYPTER',
        decryptPattern = 'Dekrypter mønsteret',
    },
    echo = {
        instructions = 'Husk de fargede boksene, og svar på hvor mange du så av hver farge',
        memorizePhase = 'Husk rutenettet ...',
        questionPhase = 'Svar på spørsmålet:',
        howManyBoxes = 'Hvor mange {color} bokser var det?',
        answerKeys = 'Trykk 1, 2 eller 3 for å svare',
        getReadyMessage = 'Gjør deg klar til å huske ...',
        colors = {
            red = 'røde',
            green = 'grønne',
            blue = 'blå',
            yellow = 'gule',
        },
    },
    unlocked = {
        instructions = 'Roter én sirkel om gangen så fargene på prikkene treffer linjene. A/D = roter sirkelen, MELLOMROM = sjekk svaret.',
    },
    numbers = {
        instructions = 'Klikk tallene i stigende rekkefølge (1, 2, 3 osv.) så fort du kan!',
    },
    mines = {
        instructions = 'Husk hvor minene er, og finn alle når de forsvinner!',
    },
    math = {
        instructions = 'Regn ut begge uttrykkene i hodet og sammenlign: > (større), < (mindre) eller = (lik)',
        greater = 'Større (>)',
        less = 'Mindre (<)',
        equal = 'Lik (=)',
    },
    keys = {
        instructions = 'Trykk tastene i riktig rekkefølge, fra venstre mot høyre, rad for rad!',
    },
    breaker = {
        instructions = 'Trykk MELLOMROM eller ENTER for å skyte ut ballen. Bruk piltastene eller A/D for å flytte racketen',
        lives = 'Liv',
    },
    crackit = {
        instructions = 'Skriv inn tall for å knekke koden. Grønn = riktig plass, gul = feil plass, rød = finnes ikke i koden',
        crackButton = 'KNEKK',
        deleteButton = 'SLETT',
    },
    dash = {
        instructions = 'Bruk A/D eller piltastene for å bevege deg. Treff de grønne åpningene i linjene som faller!',
    },
    flappy = {
        instructions = 'Trykk MELLOMROM for å flakse! Kom deg gjennom rørene!',
        startMessage = 'Trykk MELLOMROM eller klikk for å starte!',
    },
    intime = {
        instructions = 'Trykk bokstav- eller talltastene for å knuse blokkene som faller. Knus alle for å komme videre!',
    },
    tothesky = {
        instructions = 'Bruk A/D eller piltastene for å gå til siden. Land på plattformene for å sprette høyere! Nå himmelen!',
    },
    towerofhanoi = {
        instructions = 'Flytt alle skivene til tårnet lengst til høyre. Én skive om gangen, og aldri en stor skive oppå en mindre.',
    },
    typix = {
        instructions = 'Gjett ordet på 5 bokstaver på 6 forsøk. Grønn = riktig plass, gul = feil plass, grå = ikke i ordet.',
        categoryLabel = 'Kategori',
        categories = {
            variety = 'Blandet',
            animals = 'Dyr',
            food = 'Mat',
            tech = 'Teknologi',
            cities = 'Byer',
            countries = 'Land',
            math = 'Matte',
            tools = 'Verktøy',
            nsfw = 'NSFW',
        },
    },
    sequencememory = {
        instructions = 'Se hvilke bokser som lyser opp, og klikk dem i samme rekkefølge. Hver runde legger til flere.',
    },

    -- IveSeenIt Game
    IveSeenIt = {
        instructions = 'Klikk «Sett» hvis du har sett ordet før i denne runden, eller «Ny» hvis det er første gang.',
        seenButton = 'SETT',
        newButton = 'NY',
    },

    -- Game20471
    Game20471 = {
        instructions = 'Bruk WASD eller piltastene for å skyve brikkene. Slå sammen like tall for å nå målet!',
        stageDescription = 'Slå sammen brikker til du når {target}!',
    },

    -- Locked Game
    locked = {
        instructions = 'Roter pilen for å finne riktig felt. Gå sakte nær målet for å kjenne låsen.',
    },

    -- Balance Game
    balance = {
        instructions = 'Bruk Q og E for å holde nålen i det grønne feltet. Havner den i det røde, har du tapt! Hold ut hele tiden for å vinne.',
        controls = {
            left = 'Q – skyv nålen til venstre',
            right = 'E – skyv nålen til høyre',
        },
        failed = 'FEILET!',
        success = 'KLART!',
    },

}
