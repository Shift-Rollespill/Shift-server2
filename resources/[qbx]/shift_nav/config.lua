Config = {}

Config.Webhook = {
    enabled = true,
    url = 'https://discord.com/api/webhooks/1384618567760089128/cxMUgzvnTGIE-y61NxY43euFnQrb_cfb8i7TSZ9mHFW0gdtghhAZ-v0flc34JMjc5TTE',
    name = 'NAV',
    color = 16777215
}

Config.PaycheckWithdraw = {
    enabled = false
}

Config.Tax = {
    enabled = true,

    -- Approximate Norwegian 2026 salary tax for gameplay use.
    salary = {
        freeCardLimit = 75000,
        ordinaryIncomeTax = 22.0,
        halfTaxMonth = 12,
        halfTaxMultiplier = 0.5,
        brackets = {
            { from = 75000, to = 150000, rate = 5.0 },
            { from = 150000, to = 300000, rate = 10.0 },
            { from = 300000, to = 600000, rate = 15.0 },
            { from = 600000, to = 1000000, rate = 22.0 },
            { from = 1000000, to = nil, rate = 30.0 },
        }
    },

    -- Omsetningsskatt brukt av shift_payment ved salg.
    revenue = {
        enabled = true,
        defaultRate = 10.0,
    },

    distribution = {
        enabled = true,
        accounts = {
            { job = 'police', label = 'Politiet', percent = 40, iban = 'tax_police' },
            { job = 'ambulance', label = 'Ambulansen', percent = 40, iban = 'tax_ambulance' },
            { job = 'unemployed', label = 'NAV', percent = 20, iban = 'tax_nav' },
        }
    },

    companies = {
        -- Per-company override examples:
        -- ['police'] = {
        --     salary = { enabled = true, ordinaryIncomeTax = 22.0 },
        --     revenue = { enabled = false, rate = 0.0 },
        -- },
        -- ['mechanic'] = {
        --     salary = { enabled = true },
        --     revenue = { enabled = false, rate = 0.0 },
        -- },
    }
}

-- Jobbsøknader (flyttet inn fra sander-nav).
Config.Nav = vector4(-1082.28, -247.6, 37.76, 208.64)

Config.Blip = {
    enabled = true,
    name = 'Jobbkontoret',
    sprite = 525,
    color = 60,
    scale = 0.6,
    shortRange = true,
}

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

-- Holdes i sync med Config.Companies.Services i resources/[lb]/lb-phone/config/config.lua —
-- kun jobber som faktisk finnes der skal kunne søkes på her.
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
        label = "Dynasty 8",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Ønsker du deg en jobb som eiendomsmegler slik at vi kan få et hus å bo i?"
    },
    pizzathis = {
        label = "PizzaThis",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du grandiosa?"
    },
    kebab = {
        label = "Amir Kebab",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å lage kebab og møte nye mennesker? Da er dette jobben for deg."
    },
    cardealer3 = {
        label = "Larry's",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du dyre biler? "
    },
    cardealer = {
        label = "PDM",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du biler? "
    },
    mechanic = {
        label = "Auto",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å mekke på biler?"
    },
    mechanic2 = {
        label = "Auto Repairs",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du å mekke på biler?"
    },
    lawyer = {
        label = "Paragrafen Advokatbyrå",
        webhook = "https://discord.com/api/webhooks/...",
        description = "Liker du og argumentere og vinne saker? Perfekt"
    },
}
