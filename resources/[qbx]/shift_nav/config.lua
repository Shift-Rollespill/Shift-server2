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

    -- Ready for future company-income taxation. Not used by payroll yet.
    revenue = {
        enabled = false,
        defaultRate = 0.0,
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
