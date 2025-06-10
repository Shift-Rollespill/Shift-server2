-- Zones for Menues
Config = Config or {}

Config.UseTarget = GetConvar('UseTarget', 'true') == 'true' -- Use qb-target interactions (don't change this, go to your server.cfg and add `setr UseTarget true` to use this and just that from true to false or the other way around)

Config.BossMenus = {
    police = {
        vector3(442.23, -972.69, 34.99),
        vector3(452.04, -998.41, 34.88),
        vector3(467.25, -1009.12, 34.88),
        vector3(459.23, -998.86, 34.91),
        vector3(461.86, -998.85, 34.88),
        vector3(433.11, -976.42, 39.28),
    },
    ambulance = {
        vector3(311.8, -562.62, 43.42), 
    },
    cardealer = {
        vector3(-1029.33, -1359.15, 10.26 -1),
    },
    mechanic = {
        vector3(-347.59, -133.35, 39.01),
    },
    mechanic2 = {
        vector3(960.97, -1570.91, 31.53 -1),
    },
    popsdiner = {
        vector3(2543.13, 2579.38, 39.30 -1),
        vector3(2523.94, 2639.58, 37.96),
    },
    realestate = {
        vector3(79.42, -265.73, 48.95 -1),
    },
    cardealer2 = {
        vector3(-800.11, -203.71, 37.05),
    },
    lawyer = {
        vector3(-580.58, -711.59, 116.94),
    },
    pizzathis = {
        vector3(797.17, -751.5, 31.1),
        vector3(49.97, 110.23, 96.42),
    },
    burgershot = {
        vector3(-1198.4, -898.53, 13.6),
    },
}

Config.GangMenus = {

    -- Politi gjenger
    potale = {
        vector3(359.52, -1590.96, 31.87 -1),
    },

    kripos = {
        vector3(855.97, -1301.02, 29.13 -1),
        vector3(439.99, -997.98, 39.39)
    },
    honefoss = {
        vector3(1829.16, 3679.01, 38.63)
    },
    
    lostmc = {
        vector3(2453.06, 4977.94, 52.37 -1),
    },

    crips = {
        vector3(0,0,0),
    },
    ballas = {
        vector3(0, 0, 0),
    },
    vagos = {
        vector3(0, 0, 0),
    },
    cartel = {
        vector3(0, 0, 0),
    },
}
