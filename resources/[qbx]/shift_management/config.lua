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
   
    realestate = {
        vector3(79.42, -265.73, 48.95 -1),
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
     lienlink = {
        vec3(1124.97, -1337.07, 35.46),
    },
    vanilla = {
        vec3(95.93, -1293.01, 29.07),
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
