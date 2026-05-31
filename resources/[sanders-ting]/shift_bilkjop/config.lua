Config = {}

Config.Dealers = {
    {
        model = "",
        coords = vec4(-577.07800292969, -609.85900878906, 27.38503074646, 184.81),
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
}


Config.Vehicles = {
    ["politi"] = {
        group = "police",
        groupType = "job",
        vehicles = {
-- Rank 0 (Politihøgskulen)
{ vehicle = "vsodysseyw3", label = "Odyssey PHS", price = 500, rank = 0, type = "SUV" },
{ vehicle = "vsrhinehart", label = "Rhinehart PHS", price = 500, rank = 0, type = "Stasjonsvogn" },
{ vehicle = "helapol", label = "Hela PHS", price = 500, rank = 0, type = "SUV" },

-- Rank 1
{ vehicle = "vsodysseys", label = "Odyssey Sivil", price = 30000, rank = 1 },      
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
}

Config.PaymentMethod = "bank"
Config.AllowDuiCalibration = true

Config.Interface = {
    mode = "world_dui", -- "camera", "nui", "dui", "world_dui" eller "prop_dui"
    duiWidth = 1280,
    duiHeight = 720,
    screen = {
        x = 0.518,
        y = 0.592,
        width = 0.44,
        height = 0.43
    },
    worldScreen = {
        corners = {
            vec3(-577.1690673828125, -609.700927734375, 27.61692428588867),
            vec3(-576.8987426757813, -609.8701782226563, 27.6226692199707),
            vec3(-576.923095703125, -609.914794921875, 27.43321990966797),
            vec3(-577.1978759765625, -609.7420654296875, 27.42979049682617)
        }
    },
    camera = {
        coords = vec3(-577.328, -610.229, 27.61),
        target = vec3(-577.07800292969, -609.85900878906, 27.78),
        offset = vec3(0.56, -0.9, 0.4),
        heading = 328.16,
        pitch = -6.0,
        roll = 0.0,
        fov = 42.0,
        transition = 900
    },
    propDui = {
        enabled = false,
        model = "hei_prop_hei_monitor_overlay",
        coords = vec4(-577.07800292969, -609.85900878906, 27.72, 184.81),
        textureDict = "hei_prop_hei_monitor_overlay",
        textureName = "hei_prop_hei_monitor_overlay"
    }
}

-- Legg egne kjøretøybilder i html/assets/vehicles og pek modellnavnet hit.
-- Eksempel:
-- Config.VehicleImages = {
--     vsodysseyw3 = "assets/vehicles/vsodysseyw3.png",
--     vsdrafter = "assets/vehicles/vsdrafter.webp",
-- }
Config.VehicleImages = {}

Config.AdminMinGrade = 4 -- Politimester/admin for kjøretøytilganger

Config.DepartmentAdminGroups = {
    up = { label = "UP / Utrykningspolitiet" },
    ueh = { label = "UEH" },
    bt = { label = "BT" },
    honefoss = { label = "Hønefoss" }
}

Config.AccessCategories = {
    phs = { label = "Politihøgskulen", rank = 0, defaultForGrade0 = true, mode = "rent" },
    ordenspatrulje = { label = "Ordenspatruljen", rank = 1, default = true, mode = "buy" },
    sivil = { label = "Sivil", rank = 2, mode = "buy" },
    innsatsleder = { label = "Innsatsleder", rank = 3, mode = "buy" },
    ueh = { label = "UEH", rank = 5, mode = "buy" }
}
