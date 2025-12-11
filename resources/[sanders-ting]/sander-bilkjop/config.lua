Config = {}

Config.Dealers = {
    {
        model = "prop_laptop_01a",
        coords = vec4(-579.28, -608.99, 27.38, 184.81),
        name = "Politiets forhandler",
        group = "police",
        groupType = "job",
        spawnType = "prop",
        spawnCoords = vec4(-556.54, -614.65, 26.33, 272.18),
        key = "politi"
    },
    { -- UP
        model = "",
        coords = vec4(-579.28, -608.99, 27.38, 184.81),
        name = "SU Forhandler",
        group = "up",
        groupType = "gang",
        spawnType = "none",
        spawnCoords = vector4(426.84, -989.65, 25.68, 243.68),
        key = "up"
    },
    { -- BT
        model = "",
        coords = vector4(447.89, -975.3, 26.1, 176.72),
        name = "BT Forhandler",
        group = "bt",
        groupType = "gang",
        spawnType = "none",
        spawnCoords = vector4(420.04, -997.67, 22.33, 93.34),
        key = "bt"
    },
    { -- UEH
        model = "prop_laptop_01a",
        coords = vector4(463.3, -973.12, 26.17, 4.4),
        name = "UEH Forhandler",
        group = "ueh",
        groupType = "gang",
        spawnType = "prop",
        spawnCoords = vector4(420.05, -993.95, 22.33, 90.49),
        key = "ueh"
    },
    { -- Hønefoss
        model = "s_m_y_cop_01",
        coords = vector4(1812.89, 3671.06, 33.4, 310.66),
        name = "Hønefoss PD forhandler",
        group = "honefoss",
        groupType = "gang",
        spawnType = "ped",
        spawnCoords = vector4(1836.4, 3682.17, 33.94, 29.68),
        key = "honefoss"
    },
    {
        model = "s_m_m_doctor_01",
        coords = vector4(333.15, -585.07, 27.87, 65.44),
        name = "Helse forhandeler",
        group = "ambulance",
        groupType = "job",
        spawnType = "ped",
        spawnCoords = vector4(343.28, -576.31, 28.74, 65.15),
        key = "helse" 
    },
        { -- Lienlink
        model = "mp_m_weapwork_01",
        coords = vec4(1134.96, -1306.72, 33.96, 135.04),
        name = "LienLink forhandler",
        group = "lienlink",
        groupType = "job",
        spawnType = "ped",
        spawnCoords = vector4(1143.6, -1287.37, 34.62, 180.83),
        key = "LienLink"
    },
}


Config.Vehicles = {
    ["politi"] = {
        group = "police",
        groupType = "job",
        vehicles = {
-- Rank 0 (Alle)
{ vehicle = "vsodysseyw3", label = "Odyssey W3", price = 4000, rank = 0 },        
{ vehicle = "vsimperial", label = "Benefactor Imperial", price = 3500, rank = 0 },

-- Rank 1
{ vehicle = "vsodysseys", label = "Odyssey Sivil", price = 4500, rank = 1 },      
{ vehicle = "vsrhinehart", label = "Übermacht Rhinehart", price = 6500, rank = 1 },
{ vehicle = "vsrhineharts", label = "Übermacht Rhinehart Sivil", price = 7000, rank = 1 }, 
{ vehicle = "shfscout1", label = "Scout", price = 8000, rank = 1 },
{ vehicle = "gstkmb1pol", label = "Bolvo V90", price = 8000, rank = 1 },

-- Rank 2
{ vehicle = "vsstreiter", label = "Streiter", price = 9000, rank = 2 },
{ vehicle = "vsstreiters", label = "Streiter Sivil", price = 10000, rank = 2 },
{ vehicle = "vsrebla", label = "Rebla", price = 10000, rank = 2 },
{ vehicle = "vsreblas", label = "Rebla Sivil", price = 12000, rank = 2 },

-- Rank 3
{ vehicle = "vsdrafter", label = "Drafter", price = 16000, rank = 3 },
{ vehicle = "vsdrafters", label = "Drafter Sivil", price = 18000, rank = 3 },

-- Rank 4
{ vehicle = "vsxls", label = "Xls", price = 13000, rank = 4 },

-- Rank 5
{ vehicle = "vseveron", label = "Everon", price = 20000, rank = 5 },
{ vehicle = "vsgauntlets", label = "Gauntlet Sivil", price = 22000, rank = 5 },

        }
    },
    ["helse"] = {
        group = "ambulance",
        groupType = "job",
        vehicles = {
-- Rank 0 (Tilgjengelig for alle i helsepersonell)
{ vehicle = "casmbu", label = "Castigator ambulanse", price = 10000, rank = 0 },           -- Stor utrykningsbil, men priset lavere grunnet offentlig drift
{ vehicle = "vsimperialh", label = "Benefactor Imperial Ambulanse", price = 3000, rank = 0 }, -- Kompakt og rimelig – grei hverdagsambulanse

-- Rank 1
{ vehicle = "vsreblah", label = "Übermacht Rebla legevakt", price = 6000, rank = 1 },       -- SUV-type, moderat pris
{ vehicle = "vsrhineharth", label = "Übermacht Rhinehart akuttbil", price = 7000, rank = 1 }, -- Litt mer kapasitet, fortsatt rimelig

-- Rank 2
{ vehicle = "vsxlsh", label = "XLS Innsatsleder", price = 9000, rank = 2 },                 -- Mer autoritet og kapasitet, men holdes lavt
{ vehicle = "vsiwagen", label = "Iwagen Akuttbil", price = 10000, rank = 2 },              -- Moderne og robust, balansert pris

        }
    },
    ["honefoss"] = {
        group = "honefoss",
        groupType = "gang",
        vehicles = {
            { vehicle = "vsclub", label = "Club", price = 15000, rank = 0 },
            { vehicle = "vsfagaloa", label = "Fagaloa", price = 15000, rank = 0 },
            { vehicle = "vsnebula", label = "Nebula", price = 15000, rank = 0 },
            { vehicle = "vsnebula2", label = "Nebula2", price = 15000, rank = 0 },
            { vehicle = "vsnebulawag", label = "Nebulawag", price = 15000, rank = 0 },
            { vehicle = "vsnebulawag2", label = "Nebulawag2", price = 15000, rank = 0 },
            { vehicle = "vsuranus", label = "Uranus", price = 15000, rank = 0 },
            { vehicle = "vsvors", label = "Vorschlaghammer", price = 15000, rank = 0 },
            { vehicle = "vsweevil", label = "Weevil", price = 15000, rank = 0 },
        }
    },
    ["up"] = {
        group = "up",
        groupType = "gang",
        vehicles = {
            { vehicle = "pbbgtsj", label = "Pbbgtsj", price = 45000, rank = 0 },
            { vehicle = "pdvjv", label = "Pdvjv", price = 55000, rank = 0 },
            { vehicle = "pvccjv", label = "Pvccjv", price = 75000, rank = 0 },
            { vehicle = "pvcjv", label = "Pvcjv", price = 45000, rank = 0 },
            { vehicle = "pvdtrt", label = "Pvdtrt", price = 45000, rank = 0 },
            { vehicle = "spbgjv", label = "Spbgjv", price = 65000, rank = 0 },
            { vehicle = "spnsbjv", label = "Spnsbjv", price = 55000, rank = 0 },            
        }
    },
    ["bt"] = {
        group = "bt",
        groupType = "gang",
        vehicles = {
            { vehicle = "vsinsurgent", label = "Insurgent BT", price = 75000, rank = 3 },
            { vehicle = "vsdubsta", label = "Dubsta sivil", price = 55000, rank = 0 },
            { vehicle = "vsgranger", label = "Granger ", price = 45000, rank = 1 },
            { vehicle = "vsxlss", label = "Sivil XLS", price = 65000, rank = 4 }, 
            { vehicle = "vsscouts", label = "Scout sivil", price = 45000, rank = 0 },  
            { vehicle = "vsdelta", label = "XLS Beredskap bt", price = 105000, rank = 3 },        
        }
    },
    ["ueh"] = {
        group = "ueh",
        groupType = "gang",
        vehicles = {
            { vehicle = "vsscouts", label = "Scout sivil", price = 45000, rank = 0 },
            { vehicle = "vsdubsta", label = "Dubsta sivil", price = 55000, rank = 0 },
            { vehicle = "vsgranger", label = "Granger", price = 75000, rank = 1 },
            { vehicle = "vsxlss", label = "Sivil XLS", price = 65000, rank = 4 }, 
                      
        }
    },
        ["lienlink"] = {
        group = "lienlink",
        groupType = "job",
        vehicles = {
            { vehicle = "gbvoyagerb", label = "LienLink trailer", price = 35000, rank = 0 },
            { vehicle = "Gbesperta", label = "LienLink Transit", price = 15000, rank = 0 },


        }
    },
}

Config.PaymentMethod = "bank"