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
        model = "",
        coords = vector4(1044.35, 2726.82, 38.45, 85.95),
        name = "Hønefoss PD forhandler",
        group = "honefoss",
        groupType = "gang",
        spawnType = "none",
        spawnCoords = vector4(1052.36, 2737.12, 37.67, 357.92),
        key = "honefoss"
    },
    {
        model = "s_m_m_doctor_01",
        coords = vector4(-293.42, -588.69, 26.78, 4.42),
        name = "Helse forhandeler",
        group = "ambulance",
        groupType = "job",
        spawnType = "ped",
        spawnCoords = vector4(-307.71, -565.31, 27.63, 97.06),
        key = "helse" 
    },
        { -- Lienlink
        model = "cs_paper",
        coords = vector4(1134.96, -1306.72, 33.96, 135.04),
        name = "LienLink forhandler",
        group = "lienlink",
        groupType = "job",
        spawnType = "ped",
        spawnCoords = vector4(1143.6, -1287.37, 34.62, 180.83),
        key = "lienlink"
    },
}


Config.Vehicles = {
    ["politi"] = {
        group = "police",
        groupType = "job",
        vehicles = {
-- Rank 0 (Alle)
{ vehicle = "vsodysseyw3", label = "Odyssey W3", price = 25000, rank = 0 },        
{ vehicle = "vsimperial", label = "Benefactor Imperial", price = 20000, rank = 0 },

-- Rank 1
{ vehicle = "vsodysseys", label = "Odyssey Sivil", price = 30000, rank = 1 },      
{ vehicle = "vsrhinehart", label = "Übermacht Rhinehart", price = 15000, rank = 1 },
{ vehicle = "vsrhineharts", label = "Übermacht Rhinehart Sivil", price = 20000, rank = 1 }, 
{ vehicle = "shfscout1", label = "Scout", price = 30000, rank = 1 },
{ vehicle = "gstkmb1pol", label = "Vulcar", price = 30000, rank = 1 },

-- Rank 2
{ vehicle = "vsstreiter", label = "Streiter", price = 25000, rank = 2 },
{ vehicle = "vsstreiters", label = "Streiter Sivil", price = 30000, rank = 2 },
{ vehicle = "vsrebla", label = "Rebla", price = 30000, rank = 2 },
{ vehicle = "vsreblas", label = "Rebla Sivil", price = 33000, rank = 2 },

-- Rank 3
{ vehicle = "vsdrafter", label = "Drafter", price = 35000, rank = 3 },
{ vehicle = "vsdrafters", label = "Drafter Sivil", price = 40000, rank = 3 },

-- Rank 4
{ vehicle = "vsxls", label = "Xls Innsatsleder", price = 25000, rank = 4 },

-- Rank 5
{ vehicle = "vseveron", label = "Everon", price = 30000, rank = 5 },
{ vehicle = "vsgauntlets", label = "Gauntlet Sivil", price = 65000, rank = 5 },

        }
    },
    ["helse"] = {
        group = "ambulance",
        groupType = "job",
        vehicles = {
-- Rank 0 (Tilgjengelig for alle i helsepersonell)
{ vehicle = "casmbu", label = "Castigator ambulanse", price = 73000, rank = 0 },           -- Stor utrykningsbil, men priset lavere grunnet offentlig drift
{ vehicle = "vsimperialh", label = "Benefactor Imperial Ambulanse", price = 40000, rank = 0 }, -- Kompakt og rimelig – grei hverdagsambulanse

-- Rank 1
{ vehicle = "vsreblah", label = "Übermacht Rebla legevakt", price = 25000, rank = 1 },       -- SUV-type, moderat pris
{ vehicle = "vsrhineharth", label = "Übermacht Rhinehart akuttbil", price = 25000, rank = 1 }, -- Litt mer kapasitet, fortsatt rimelig

-- Rank 2
{ vehicle = "vsxlsh", label = "XLS Innsatsleder", price = 45000, rank = 2 },                 -- Mer autoritet og kapasitet, men holdes lavt
{ vehicle = "vsiwagen", label = "Iwagen Akuttbil", price = 30000, rank = 2 },              -- Moderne og robust, balansert pris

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
            { vehicle = "vsinsurgent", label = "Insurgent BT", price = 95000, rank = 3 },
            { vehicle = "vsdubsta", label = "Dubsta sivil", price = 55000, rank = 0 },
            { vehicle = "vsgranger", label = "Granger ", price = 45000, rank = 1 },
            { vehicle = "vsxlss", label = "Sivil XLS", price = 65000, rank = 4 }, 
            { vehicle = "vsscouts", label = "Scout sivil", price = 45000, rank = 0 },  
            { vehicle = "vsdelta", label = "XLS Beredskap bt", price = 125000, rank = 3 },        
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
            { vehicle = "gbvoyagerb2", label = "LienLink trailer 2", price = 25000, rank = 0 },
            { vehicle = "Gbesperta", label = "LienLink Transit", price = 15000, rank = 0 },

        }
    },
}

Config.PaymentMethod = "bank"