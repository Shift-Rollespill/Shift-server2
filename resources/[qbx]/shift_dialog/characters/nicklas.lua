-- Nicklas ved Nitelvasjøen. Replikkene hans i dialogen ligger i web/characters/nicklas.js.

Config.Characters.nicklas = {
    name = 'Nicklas',
    place = 'Nitelvasjøen',
    model = 'a_m_m_hillbilly_02',
    coords = vec4(26.554, 3662.866, 40.441, 333.136),
    anim = { dict = 'timetable@ron@ig_5_p3', clip = 'ig_5_p3_base' }, -- samme som /e sitchair
    zOffset = 0.0,                      -- juster hvis han sitter for høyt/lavt
    targetLabel = 'Snakk med Nicklas',
    blip = { sprite = 280, colour = 2, scale = 1.0 }, -- kartikon når du skal tilbake til ham
    platePrefix = 'NICK',               -- skiltet på varebilen hans

    -- Jobbene han tilbyr (fra Config.JobTypes), i den rekkefølgen
    jobs = { 'copper', 'fireworks', 'electronics' },

    -- Hva han sier når han forklarer jobben
    jobPitches = {
        copper = 'Strømskapene rundt omkring er fulle av kobber, og ingen sjekker dem. Finn skapene i området jeg gir deg, kutt de riktige kablene og kjør dem hit. Kutter du feil kabel, så er det ditt problem, ikke mitt.',
        fireworks = 'Noen gjemmer fyrverkeri i containerne på havna. Dirk opp låsene, ta med kassene og kjør dem hit. Og ikke røyk i bilen min mens du kjører fyrverkeri.',
        electronics = 'Telefonkioskene er det ingen som bruker lenger, men kretskortene inni er gull verdt. Skru dem opp, koble ut kortene og kjør dem hit. Jeg lodder dem om til USB-pinner. Prøv å ikke elektrokutere deg selv, papirarbeidet er et helvete.',
    },

    -- Det han lager. ingredients: item = antall ('money' = kontanter)
    -- jobs: hvilke jobber han foreslår hvis man mangler materialer
    recipes = {
        {
            item = 'glass_cutter',
            label = 'Glasskutter',
            phrase = 'glasskuttere',      -- slik han sier det midt i en setning
            pitch = 'Glasskutter. Skjærer et pent hull i en monter uten en lyd. Mer elegant enn å slå med et balltre, ikke at du ville forstått forskjellen.',
            ingredients = { money = 250000 },
            count = 1,
            jobs = {},
        },
        {
            item = 'hack_usb',
            label = 'Hacking-USB',
            phrase = 'hacking-USB-er',
            pitch = 'Hacking-USB. Plugg den inn, vent litt, og låste systemer er ikke så låste lenger. Selv du klarer å plugge inn en USB. Tror jeg.',
            ingredients = { usb_blo = 20, money = 285000 },
            count = 1,
            jobs = { 'electronics' },
        },
        {
            item = 'c4_bomb',
            label = 'C4-bombe',
            phrase = 'C4',
            pitch = 'C4. For dører som ikke vil åpne seg. Jeg setter den sammen, du holder fingrene unna. Jeg liker deg ikke nok til å plukke dem opp igjen.',
            ingredients = { cable = 100, gunpowder = 150 },
            count = 1,
            jobs = { 'copper', 'fireworks' },
        },
        {
            item = 'thermite',
            label = 'Termitt',
            phrase = 'termitt',
            pitch = 'Termitt. Metallpulveret fra fyrverkeriet blandet riktig, og den brenner seg gjennom en dørlås som om den var smør. Hold avstand når den tenner. Øyenbryn vokser sakte ut igjen.',
            ingredients = { gunpowder = 60, money = 15000 },
            count = 1,
            jobs = { 'fireworks' },
        },
    },

    -- Svar fra serveren (feil og avslag) med hans stemme
    lines = {
        tooFar = { 'Du er for langt unna.', 'Kom hit, jeg roper ikke.', 'Kom nærmere. Jeg biter ikke. Som regel.' },
        busy = { 'Du er jo allerede i gang med en jobb for meg.', 'Én jobb om gangen. Bli ferdig med den du har.' },
        cooldown = {   -- én velges tilfeldig
            'Nei. Leverandøren min har ikke ringt tilbake. Kom igjen om %d min.',
            'Jeg har vondt i ryggen, og det er din skyld. Kom tilbake om %d min.',
            'Hunden min har spist nøkkelen til lageret. Prøv igjen om %d min.',
        },
        stillWorking = { 'Jeg lager fortsatt dine ting fra forrige runde. Kom tilbake om %d min.', 'Ett lass om gangen. Det forrige er ikke ferdig ennå. %d min.' },
        collectFirst = { 'Hent tingene dine først. Så snakker vi om ny jobb.', 'Jeg er ikke et lager. Ta med deg det som er ferdig først.' },
        needTool = 'Du trenger en %s til den jobben. Jernia selger det.',
        noWork = { 'Jeg har ikke noe sånt til deg akkurat nå. Kom tilbake senere.', 'Tomt. Alt er plukket. Prøv igjen senere.' },
        notDone = { 'Du er ikke ferdig. Det mangler %d.', 'Det mangler %d. Kan du ikke telle?', '%d igjen. Kom tilbake når jobben er gjort.' },
        vanMissing = { 'Hvor er bilen min?', 'Og bilen? Du har vel ikke mistet bilen min?' },
        driveCloser = { 'Kjør bilen nærmere, så jeg får tømt den.', 'Jeg bærer ikke esker over hele tomta. Kjør bilen hit.' },
        messy = {
            'Hva er dette for et rot? Jeg ba deg legge %s i eskene, og eskene i bagasjerommet. Jeg liker å ha styr på tingene mine. Ordne det, så snakkes vi.',
            'Løst i bilen? Seriøst? %s skal i eskene. Ordne det.',
            'Nei, nei, nei. Jeg sa esker. Legg %s i eskene og kom tilbake.',
        },
        missing = { 'Jeg teller %d av %d i eskene i bagasjerommet. Hvor er resten?', '%d av %d. Har du solgt resten på veien, eller?' },
        noCraft = 'Det lager jeg ikke.',
        slowDown = 'Rolig. Én ting om gangen.',
        cantAfford = 'Du har ikke det som trengs.',
        noRoom = 'Du har ikke plass til den. Rydd i lommene først.',
    },
}
