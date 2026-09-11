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
        vector3(-327.9, -576.58, 32.61), 
        vector3(-319.11, -571.65, 33.69)
    },
    mechanic = {
        vector3(558.04, -198.11, 58.20),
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
    burgershot = {
        vector3(-1198.4, -898.53, 13.6),
    },
    vanilla = {
        vec3(95.93, -1293.01, 29.07),
    },
    raceauto = {
        vec3(125.39, -3014.75, 6.86),
    },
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

Config.GangMenus = {

    -- Politi gjenger
    potale = {
        vector3(359.52, -1590.96, 31.87 -1),
        vector3(356.56048583984, -1596.537109375, 31.040010452271),
        vector3(364.46047973633, -1587.2097167969, 31.036684036255),
    },

    kripos = {
        vector3(855.97, -1301.02, 29.13 -1),
        vector3(836.32067871094, -1289.3933105469, 28.284786224365),
    },
    honefoss = {
        vector3(1829.16, 3679.01, 38.63)
    },
    
    lostmc = {
        vector3(2453.06, 4977.94, 52.37 -1),
    },


    blackouts = {
        vector3(273.74, 2985.21, 46.37),
    },
    Jokers = {
        vector3(-253.95, 6153.07, 35.71),
    },

    tangen = {
        vector3(-1829.26, 439.46, 131.21),
    },
}
