Config = {}

Config.Nav = vector4(-1082.28, -247.6, 37.76, 208.64)

Config.ApplicationSettings = {
    Cooldown = {
        enabled = true,
        time = 1000 -- 1 sek for test, sett høyere i prod
    },
    Questions = {
        {
            type = 'input',
            label = 'Telefonnummer',
            required = true,
        },
        {
            type = 'input',
            label = 'Førerkort',
            required = true
        },
        {
            type = 'textarea',
            label = 'Hvorfor vil du ha denne jobben?',
            required = true
        },
        {
            type = 'input',
            label = 'Har du erfaring?',
            required = true
        },
        {
            type = 'textarea',
            label = 'Skriv søknaden din',
            required = true
        },
    }
}

Config.Workplaces = {
    police = {
        label = "Politiet",
        webhook = "https://discord.com/api/webhooks/...",
        description = "For deg som ønsker spening i verdagen!"
    },
    ambulance = {
        label = "Helse Sør-Øst",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Helsefag tilbyr spenning og muligheten til og redde liv."
    },
    realestate = {
        label = "Dynast 8",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Ønsker du deg en jobb som eiendomsmegler slik at vi kan få et hus å bo i?"
    },
    catcafe = {
        label = "UwU Kafé",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du katter og å lage mat? Da er denne jobben for deg."
    },
    kebab = {
        label = "Alhabis Kebab",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Kebab er god det."
    },
    burgershot = {
        label = "Burger shot",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du burger så godt at du ønsker og være på andre siden? Da er dette en fin job for deg."
    },
    pizzathis = {
        label = "Pizza This",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du grandiosa?"
    },
    bahama = {
        label = "Bahamas Mamas",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Ønsker du å få betalt for og riste på rumpen? Samtidig som du kan lage mat, er dette det beste stedet for deg!"
    },
    vanilla = {
        label = "Vanilla Unicorn",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Ønsker du å få betalt for og riste på rumpen? Samtidig som du kan lage mat, er dette det beste stedet for deg!"
    },
    taxi = {
        label = "Oslo Taxi",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du og kjøre bil svart, men ikke ønsker det noe mer? Da er dette perfekt for deg!"
    },
    cardealer2 = {
        label = "Luxury Auto",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du dyre biler? "
    },
    cardealer = {
        label = "PDM",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du biler? "
    },
    outlawmotor = {
        label = "Outlaw Motors",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Perfekt for deg som liker 2 julinger, eller 3 da.."
    },
    popsdiner = {
        label = "Rex auto /Dinner",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å mekke på biler samtidig som du kan lage deg noe burgre på jobb?"
    },
    mechanic = {
        label = "Auto Exotic",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å mekke på biler?"
    },
    mechanic2 = {
        label = "Pitstop Garage",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å mekke på biler?"
    },
    lawyer = {
        label = "EPEX Advokat",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du og argumentere og vinne saker? Perfekt"
    },
}
