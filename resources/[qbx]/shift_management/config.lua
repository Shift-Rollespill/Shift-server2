-- Zones for Menues
Config = Config or {}

Config.UseTarget = GetConvar('UseTarget', 'true') == 'true' -- Use qb-target interactions (don't change this, go to your server.cfg and add `setr UseTarget true` to use this and just that from true to false or the other way around)

Config.BossMenus = {
    police = {
        vector3(-602.6337890625, -616.71228027344, 37.543617248535), -- Ledelsen kontor Oslo
        vector3(-564.3408203125, -605.11169433594, 36.509037017822), -- Stasjonssjef kontor Oslo
        vector3(-552.66265869141, -613.35333251953, 36.610206604004), -- PHS kontor Oslo
        vector3(-561.03393554688, -605.06567382812, 36.031784057617), -- Avdelingsleder kontor Oslo
        vector3(1054.53, 2726.88, 38.47), -- Hønefoss

        
    },
    ambulance = {
        vector3(337.386, -587.198, 28.234), 
        vector3(-319.11, -571.65, 33.69)
    },
    mechanic = {
        vector3(543.01, -194.11, 54.48 ),
    },
    mechanic2 = {
        vector3(258.67, -1813.4, 31.23),
    },
    mechanic3 = {
         vector3(2531.98, 2640.16, 37.75),
         vector3(2543.13, 2579.38, 39.30 -1),
    },
    mechanic4 = {
         vector3(1165.6484375, 2649.9152832031, 37.729316711426)
    },
    
    realestate = {
        vector3(79.42, -265.73, 48.95 -1),
    },
    lawyer = {
        vector3(-580.58, -711.59, 116.94),
    },
    pizzathis = {
        vector3(-1514.25, -905.68, 10.05),
    },
    -- burgershot = {
    --     vector3(-1198.4, -898.53, 13.6),
    -- },

}

Config.Dashboard = {
    chartDays = 7, -- antall dager vist i innskudd/uttak-grafen på dashboardet
    transactionsPageSize = 10,
}

Config.DutyTracking = {
    enabled = true,
}

-- Delegerbare rettigheter. Ansatte uten sjefsgrad får ingen automatisk tilgang.
-- Sjefsgrader beholder vanlige faner hvis ingen individuell regel finnes.
-- Øverste sjefsgrad har alle rettigheter og kan delegere manage_access til lavere grader.
-- Politimesteren og assisterende politidirektør får delegering som standard.
-- En individuell tilgangsregel kan begrense dem. Øverste sjef beholder alltid tilgang.
Config.DefaultAccessDelegators = { police = { [12] = true, [13] = true } }

Config.BossSections = {
    'dashboard',
    'employees',
    'applications',
    'transactions',
    'vehicles',
    'accesscard',
    'settings',
    'manage_access', -- Egen rettighet til å delegere sjefsmenytilganger.
}

Config.SocietyPayment = 'bank' -- hvilken personlig konto Society Actions trekker fra / betaler til

-- Bedriftsøkonomi (server/sv_economy.lua). qbx_core betaler lønn hvert money.paycheckTimeout
-- minutt (config/server.lua) med beløpet fra gradens `payment` i shared/jobs.lua, og trekker
-- det fra bedriftskontoen her.
Config.Economy = {
    -- Offentlige etater: lønn trekkes fra egen konto (skatten fra shift_nav går inn der).
    -- Er kontoen tom, dekker staten lønna, så disse kan aldri gå konkurs.
    publicJobs = { police = true, ambulance = true, unemployed = true },

    -- Startkapital. Gis automatisk én gang når en bedrift får sin første konto, og brukes av
    -- /startkapital og /gjenapne. Jobber som ikke står her får `default`.
    startCapital = { -- forslaget + 40 % (2026-10-18)
        default = 210000,
        pizzathis = 210000,
        kebab = 210000,
        lawyer = 210000,
        realestate = 280000,
        bergning = 280000,
        mechanic = 350000,
        mechanic2 = 350000,
        cardealer = 1400000, -- må kunne importere biler (60 % av katalogpris)
        cardealer3 = 1400000,
    },

    -- Hard konkurs: klarer ikke bedriften lønna, får den `graceHours` timer (ekte tid) på seg
    -- til å ha nok penger på konto igjen. Ellers slås den konkurs: alle ansatte sies opp,
    -- ansettelser stoppes og en admin må gjenåpne den med /gjenapne.
    bankruptcy = {
        enabled = true,
        graceHours = 48,
        checkMinutes = 5, -- hvor ofte fristen sjekkes
    },
}

Config.GangMenus = {

    -- -- Politi gjenger
    -- potale = {
    --     vector3(359.52, -1590.96, 31.87 -1),
    --     vector3(356.56048583984, -1596.537109375, 31.040010452271),
    --     vector3(364.46047973633, -1587.2097167969, 31.036684036255),
    -- },

    -- kripos = {
    --     vector3(855.97, -1301.02, 29.13 -1),
    --     vector3(836.32067871094, -1289.3933105469, 28.284786224365),
    -- },
    -- honefoss = {
    --     vector3(1829.16, 3679.01, 38.63)
    -- },
    
    lostmc = {
        vector3(2453.06, 4977.94, 52.37 -1),
    },
}
