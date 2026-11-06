Config = {}

Config.Debug = false
Config.ZoneType = "ox_lib" -- options: "ox_lib" or "polyzone"
-- If using "polyzone" , you need this: https://github.com/mkafrin/PolyZone and also you need to edit fxmanifest.lua by given tutorial in there

-- Doorlock system for ONLY EstScripts robbery scripts (Beta Testing phase).

Config.UsedMapScripts = {
    -- Set the map name to true for which map you use our scripts for.
    --- Pacific Bank Robberies
    MoloPacific = false, -- Molo Pacific Bank Robbery
    GabzPacific = false, -- Gabz Pacific Bank Robbery
    DefaultPacific = false, -- Default Pacific Bank Robbery / Euro S. Pacific Bank Robbery
    K4MB1Pacific = false, -- K4MB1 Pacific Bank Robbery
    -- Fleeca Bank Robberies
    DefaultFleeca = false, -- Default Fleeca V2 Robbery 
    K4MB1Fleeca = false, -- K4MB1 Fleeca Bank Robbery
    FMFleeca = false, -- FM Fleeca Bank Robbery
    KingmapsFleeca = false, -- Kingmaps Fleeca Bank Robbery
    LumiFleeca = false, -- Lumi Assets Fleeca Bank Robbery
    TstudioFleeca = false, -- Tstudio Fleeca Bank Robbery
    WxMapsFleeca = false, -- WxMaps Fleeca Bank Robbery
    KivoFleeca = false, -- Kivo Fleeca Bank Robbery 
    -- Paleto Bank Robberies
    DefaultPaleto = false, -- Default Paleto Bank Robbery
    Gabzpaleto = false, -- Gabz Paleto Bank Robbery
    K4MB1Paleto = false, -- K4MB1 Paleto Bank Robbery
    -- Store Robberies
    Default247 = false, -- Default 24 / 7 shop robberies
    FMShops = false, -- FM Shops Robbery
    FMLtds = false, -- FM LTDs Robbery
    Gabz247 = false, -- Gabz Shops Robbery
    MXCLiquor = false, -- MXC Liquor Store robbery
    -- Casino Robberies
    MoloCasino = false, -- Molo Casino Robbery
    K4MB1Casino = false, -- K4MB1 Casino Robbery
    -- Vangelico / Jewelry Robberies
    DefaultVangelico = false, -- Default Vangelico Robbery
    K4MB1Jewelry = false, -- K4MB1 Vangelico Robbery
    K4MB1Xgems = false, -- K4MB1 X Gems Robbery
    FMJewelry = false, -- FM Jewelry Robbery
    PFVangelico = false, -- PF Vangelico Robbery
    RFCJewels = false, -- RFC Jewels Robbery
    MXCVangelico = false, -- MXC Vangelico Robbery
    NPOSmalljewels = false, -- NPO Small Jewelry
    -- Bobcat Robberies:
    K4MB1Bobcat = false, -- K4MB1 Bobcat Robbery
    GabzBobcat = false, -- Gabz Bobcat Robbery
    -- Other Misc
    MerryweatherHQHeist = false, -- (SLTH_Warehouse map) -- Merryweather HQ Heist
    KiiyaRoute68 = false, -- Kiiya Route 68 Bank Robbery
    MXCBranches = false, -- MXC Branches Robbery
    Roxwood = false, -- Roxwood bank 1 (Enable both if using roxwood map) -- Roxwood Bank Robbery
    Roxwood2 = false, --- Roxwood bank 2 (Enable both if using roxwood map) -- Roxwood Bank Robbery
    MoloAmmunation = false, -- Molo Ammunations Robbery
    K4MB1ArtGallery = false, -- K4MB1 Art Gallery Robbery
    K4MB1MazeBank = false, -- K4MB1 Maze Bank Robbery
    K4MB1UnderGround = false -- K4MB1 Underground Heist.
}

-- [DO NOT FORGET TO EDIT FXMANIFEST.LUA BY YOUR POLYZONE SCRIPT]

Config.Doors = {
    -- ✦•······················•PACIFIC BANK ROBBERIES•······················•✦
    --- Molo Pacific Bank Robbery
    [1] = {
        -- SliderR1
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(271.353, 227.780, 105.282),
        Heading = nil,
        Locked = true
    },
    [2] = {
        -- SliderL1
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(269.431, 226.969, 105.280),
        Heading = nil,
        Locked = true
    },
    [3] = {
        -- SliderR2
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(276.219, 235.985, 105.289),
        Heading = nil,
        Locked = true
    },
    [4] = {
        -- SliderL2
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(277.031, 234.061, 105.289),
        Heading = nil,
        Locked = true
    },
    [5] = {
        -- SliderR3
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(265.973, 235.090, 105.295),
        Heading = nil,
        Locked = true
    },
    [6] = {
        -- SliderL3
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(267.895, 235.900, 105.295),
        Heading = nil,
        Locked = true
    },
    [7] = {
        -- SliderR4
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(261.297, 227.389, 105.295),
        Heading = nil,
        Locked = true
    },
    [8] = {
        -- SliderL4
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(260.486, 229.311, 105.295),
        Heading = nil,
        Locked = true
    },
    [9] = {
        -- doortostairs
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1956494919,
        Coordinates = vector3(301.206, 225.232, 113.109),
        Heading = 292.63,
        Locked = true
    },
    [10] = {
        -- ManagerDR
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 110411286,
        Coordinates = vector3(303.437, 239.393, 117.058),
        Heading = 292.42,
        Locked = true
    },
    [11] = {
        -- ManagerDL
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 110411286,
        Coordinates = vector3(298.815, 250.225, 117.058),
        Heading = 292.49,
        Locked = true
    },
    [12] = {
        -- CellD
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1690019057,
        Coordinates = vector3(276.460, 234.655, 98.619),
        Heading = 296.45,
        Locked = true
    },
    [13] = {
        -- CellD1
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1690019057,
        Coordinates = vector3(268.548, 236.842, 98.612),
        Heading = 203.74,
        Locked = true
    },
    [14] = {
        -- CellD2
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1690019057,
        Coordinates = vector3(252.978, 229.933, 98.612),
        Heading = 203.74,
        Locked = true
    },
    [15] = {
        -- CellDR1
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1690019057,
        Coordinates = vector3(272.024, 228.488, 98.612),
        Heading = 203.81,
        Locked = true
    },
    [16] = {
        -- CellDR2
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1690019057,
        Coordinates = vector3(256.985, 221.819, 98.612),
        Heading = 203.81,
        Locked = true
    },
    [17] = {
        -- VSliderR
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(248.194, 224.061, 97.474),
        Heading = nil,
        Locked = true
    },
    [18] = {
        -- VSliderL
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1995884903,
        Coordinates = vector3(249.043, 222.160, 97.464),
        Heading = nil,
        Locked = true
    },
    [19] = {
        -- SecRoomD
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 1070783264,
        Coordinates = vector3(245.756, 226.851, 98.580),
        Heading = 24.036,
        Locked = true
    },
    [20] = {
        -- SecRoomDDR
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = -433772602,
        Coordinates = vector3(240.236, 236.806, 98.543),
        Heading = 24.11,
        Locked = true
    },
    [21] = {
        -- SecRoomDDL
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = -433772602,
        Coordinates = vector3(238.220, 235.906, 98.543),
        Heading = 203.68,
        Locked = true
    },
    [22] = {
        -- VaultD
        Map = "MoloPacific",
        Zone = "Pacific Bank",
        Model = 961976194,
        Coordinates = vector3(236.471, 217.048, 97.761),
        Heading = 115.74,
        OpenHeading = 335.20,
        Locked = true
    },
    --- ### Gabz Pacific Bank ###
    [23] = {
        -- MainDoor
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 267980221,
        Coordinates = vector3(272.790, 206.480, 106.382),
        Heading = 340.0,
        Locked = true
    },
    [24] = {
        -- Cashier1
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = -2121568016,
        Coordinates = vector3(251.520, 215.713, 106.370),
        Heading = 250.0,
        Locked = true
    },
    [25] = {
        -- Cashier2
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = -2121568016,
        Coordinates = vector3(267.370, 213.408, 106.370),
        Heading = 250.0,
        Locked = true
    },
    [26] = {
        -- Cashier3
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = -2121568016,
        Coordinates = vector3(270.231, 221.267, 106.370),
        Heading = 70.0,
        Locked = true
    },
    [27] = {
        -- Cashier4
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = -2121568016,
        Coordinates = vector3(256.607, 229.690, 106.370),
        Heading = 70.0,
        Locked = true
    },
    [28] = {
        -- StairsDoor
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 267980221,
        Coordinates = vector3(277.595, 223.542, 106.380),
        Heading = 160.0,
        Locked = true
    },
    [29] = {
        -- Stairs2Door
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 267980221,
        Coordinates = vector3(277.595, 223.542, 110.279),
        Heading = 160.0,
        Locked = true
    },
    [30] = {
        -- Cell1
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(270.103, 212.923, 97.318),
        Heading = 340.0,
        Locked = true
    },
    [31] = {
        -- Cell2
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(272.642, 219.899, 97.318),
        Heading = 340.0,
        Locked = true
    },
    [32] = {
        -- Cell3
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(250.564, 233.399, 97.318),
        Heading = 340.0,
        Locked = true
    },
    [33] = {
        -- Cell4
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(244.558, 216.897, 97.318),
        Heading = 340.0,
        Locked = true
    },
    [34] = {
        -- VaultDoor
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 961976194,
        Coordinates = vector3(234.986, 228.070, 97.722),
        Heading = 70.0,
        OpenHeading = 312.55,
        Locked = true
    },
    [35] = {
        -- Cell5
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(225.646, 228.887, 97.324),
        Heading = 160.0,
        Locked = true
    },
    [36] = {
        -- Cell6
        Map = "GabzPacific",
        Zone = "Pacific Bank",
        Model = 409280169,
        Coordinates = vector3(229.891, 227.342, 97.324),
        Heading = 340.0,
        Locked = true
    },
    -- ## Pacific Bank Default ## --
    [37] = {
        -- Main Cell Door
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = -222270721,
        Coordinates = vector3(256.8658, 219.8884, 106.2864),
        Heading = 340.16,
        Locked = true
    },
    [38] = {
        -- Secondary Cell Door
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = 746855201,
        Coordinates = vector3(261.3782, 222.0296, 106.2832),
        Heading = 250.0,
        Locked = true
    },
    [39] = {
        -- Office Door
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = 964838196,
        Coordinates = vector3(261.8415, 214.6150, 110.2830),
        Heading = 69.92,
        Locked = true
    },
    [40] = {
        -- Vault Door
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = 961976194,
        Coordinates = vector3(254.0408, 225.1475, 101.8757),
        Heading = 160.20,
        Locked = true
    },
    [41] = {
        -- Vault Inner Cell Gate
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = -1508355822,
        Coordinates = vector3(252.7211, 221.2046, 101.6835),
        Heading = 160.0,
        Locked = true
    },
    [42] = {
        -- Vault Inner Cell Gate 2
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = -1508355822,
        Coordinates = vector3(261.1218, 215.3547, 101.6835),
        Heading = -110.339,
        Locked = true
    },
    [43] = {
        -- Frozen Door
        Map = "DefaultPacific",
        Zone = "Pacific Bank",
        Model = 1956494919,
        Coordinates = vector3(236.877, 227.470, 106.286),
        Heading = 339.92,
        Locked = true
    },
    -- K4MB1 Pacific Bank Extended Robbery --
    [44] = {
        --- Pacific Main Door
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 4072696575,
        Coordinates = vector3(256.8658, 219.8884, 106.2864),
        Heading = 340.16,
        Locked = true
    },
    [45] = {
        --- Pacific Security Door
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 746855201,
        Coordinates = vector3(261.3782, 222.0296, 106.2832),
        Heading = 250.0,
        Locked = true
    },
    [46] = {
        --- Pacific Office Door
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 964838196,
        Coordinates = vector3(261.8415, 214.6150, 110.2830),
        Heading = 69.92,
        Locked = true
    },
    [47] = {
        --- Pacific Vault Door
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 961976194,
        Coordinates = vector3(254.0408, 225.1475, 101.8757),
        Heading = 160.20,
        OpenHeading = 43.74,
        Locked = true
    },
    [48] = {
        --- Inner Cell 1
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1508355822,
        Coordinates = vector3(252.7211, 221.2046, 101.6835),
        Heading = 160.85,
        Locked = true
    },
    [49] = {
        --- Inner Cell 2
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1508355822,
        Coordinates = vector3(261.1218, 215.3547, 101.6835),
        Heading = -110.339,
        Locked = true
    },
    [50] = {
        --- Unopenable Door
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 1956494919,
        Coordinates = vector3(236.877, 227.470, 106.286),
        Heading = 339.92,
        Locked = true
    },
    [51] = {
        --- Slide Door Extended
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 615294389,
        Coordinates = vector3(256.80935668945, 228.9709777832, 100.68993377686),
        Heading = nil,
        Locked = true
    },
    [52] = {
        --- Vault Door Extended
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1520917551,
        Coordinates = vector3(258.28771972656, 240.02798461914, 102.24013519287),
        Heading = 160.0,
        OpenHeading = 260.0,
        Locked = true
    },
    [53] = {
        --- Small Vault Extended
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = 1008631277,
        Coordinates = vector3(263.74087524414, 257.7770690918, 101.87050628662),
        Heading = 340.0,
        OpenHeading = 110.0,
        Locked = true
    },
    [54] = {
        --- Left Gate 1
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(255.65814208984, 246.11117553711, 101.91716003418),
        Heading = 340.14,
        Locked = true
    },
    [55] = {
        --- Left Gate 2
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(257.64892578125, 251.64573669434, 101.91716003418),
        Heading = 340.14,
        Locked = true
    },
    [56] = {
        --- Left Gate 3
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(259.66213989258, 257.17327880859, 101.91716003418),
        Heading = 340.14,
        Locked = true
    },
    [57] = {
        --- Right Gate 1
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(260.89099121094, 244.21781921387, 101.91716003418),
        Heading = 340.14,
        Locked = true
    },
    [58] = {
        --- Right Gate 2
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(262.8971862793, 249.74754333496, 101.91716003418),
        Heading = 340.14,
        Locked = true
    },
    [59] = {
        --- Right Gate 3
        Map = "K4MB1Pacific",
        Zone = "Pacific Bank",
        Model = -1735710,
        Coordinates = vector3(263.74087524414, 257.7770690918, 101.87050628662),
        Heading = 340.14,
        Locked = true
    },
    -- ✦•······················•FLEECA BANK ROBBERIES•······················•✦
    --- ### FM FLEECA ROBBERY ### ---
    [60] = {
        -- LegionVault
        Map = "FMFleeca",
        Zone = "Legion Fleeca Bank",
        Model = -219621528,
        Coordinates = vector3(146.918, -1050.379, 29.670),
        Heading = 159.82,
        OpenHeading = 49.76,
        Locked = true
    },
    [61] = {
        -- LegionSlider
        Map = "FMFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 159592337,
        Coordinates = vector3(150.057, -1045.233, 28.441),
        Heading = nil,
        Locked = true
    },
    [62] = {
        -- HawickVault
        Map = "FMFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -219621528,
        Coordinates = vector3(311.252, -288.746, 54.467),
        Heading = 159.86,
        OpenHeading = 51.06,
        Locked = true
    },
    [63] = {
        -- HawickSlider
        Map = "FMFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 159592337,
        Coordinates = vector3(314.388, -283.600, 53.238),
        Heading = nil,
        Locked = true
    },
    [64] = {
        -- Hawick2Vault
        Map = "FMFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -219621528,
        Coordinates = vector3(-353.738, -59.606, 49.338),
        Heading = 160.85,
        OpenHeading = 63.92,
        Locked = true
    },
    [65] = {
        -- Hawick2Slider
        Map = "FMFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 159592337,
        Coordinates = vector3(-350.689, -54.407, 48.113),
        Heading = nil,
        Locked = true
    },
    [66] = {
        -- DelPerroVault
        Map = "FMFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = -219621528,
        Coordinates = vector3(-1207.616, -339.472, 38.083),
        Heading = 206.86,
        OpenHeading = 105.94,
        Locked = true
    },
    [67] = {
        -- DelPerroSlider
        Map = "FMFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 159592337,
        Coordinates = vector3(-1209.238, -333.667, 36.858),
        Heading = nil,
        Locked = true
    },
    [68] = {
        -- GreatOceanVault
        Map = "FMFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -219621528,
        Coordinates = vector3(-2952.481, 483.112, 16.000),
        Heading = 267.84,
        OpenHeading = 164.67,
        Locked = true
    },
    [69] = {
        -- GreatOceanSlider
        Map = "FMFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 159592337,
        Coordinates = vector3(-2958.344, 484.495, 14.773),
        Heading = nil,
        Locked = true
    },
    [70] = {
        -- SandyVault
        Map = "FMFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -219621528,
        Coordinates = vector3(1174.510, 2716.890, 38.390),
        Heading = 0.0,
        OpenHeading = 252.62,
        Locked = true
    },
    [71] = {
        -- SandySlider
        Map = "FMFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 159592337,
        Coordinates = vector3(1173.336, 2710.979, 37.163),
        Heading = nil,
        Locked = true
    },
    -- ## DEFAULT FLEECA ## --
    [72] = {
        -- Legion Vault
        Map = "DefaultFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(148.0054, -1044.361, 29.62645),
        Heading = 249.846,
        OpenHeading = 143.73,
        Locked = true
    },
    [73] = {
        -- Legion Cell
        Map = "DefaultFleeca",
        Zone = "Legion Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(150.2913, -1047.629, 29.6663),
        Heading = 159.846,
        Locked = true
    },
    [74] = {
        -- Hawick Vault
        Map = "DefaultFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 2121050683,
        Coordinates = vector3(312.3368, -282.7271, 54.42316),
        Heading = 249.865,
        OpenHeading = 142.59,
        Locked = true
    },
    [75] = {
        -- Hawick Cell
        Map = "DefaultFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -1591004109,
        Coordinates = vector3(314.6239, -285.9945, 54.46301),
        Heading = 159.865,
        Locked = true
    },
    [76] = {
        -- Hawick2 Vault
        Map = "DefaultFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 2121050683,
        Coordinates = vector3(-352.7577, -53.56987, 49.29495),
        Heading = 250.859,
        OpenHeading = 145.17,
        Locked = true
    },
    [77] = {
        -- Hawick2 Cell
        Map = "DefaultFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -1591004109,
        Coordinates = vector3(-350.4144, -56.79705, 49.3348),
        Heading = 160.859,
        Locked = true
    },
    [78] = {
        -- Del Perro Vault
        Map = "DefaultFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(-1211.278, -334.5731, 38.03941),
        Heading = 296.863,
        OpenHeading = 193.52,
        Locked = true
    },
    [79] = {
        -- Del Perro Cell
        Map = "DefaultFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(-1207.328, -335.1289, 38.07925),
        Heading = 206.863,
        Locked = true
    },
    [80] = {
        -- Great Ocean Hwy Vault
        Map = "DefaultFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(-2958.534, 482.2494, 15.95546),
        Heading = 357.542,
        OpenHeading = 256.636,
        Locked = true
    },
    [81] = {
        -- Great Ocean Hwy Vault (Exception for default)
        Map = "DefaultFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -63539571,
        Coordinates = vector3(-2958.534, 482.2494, 15.95546),
        Heading = 357.542,
        OpenHeading = 256.636,
        Locked = true
    },
    [82] = {
        -- Great Ocean Hwy Cell
        Map = "DefaultFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(-2956.174, 485.4231, 16.0072),
        Heading = 267.541,
        Locked = true
    },
    [83] = {
        -- Sandy Vault
        Map = "DefaultFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(1175.563, 2710.866, 38.34641),
        Heading = 89.99,
        OpenHeading = 345.195,
        Locked = true
    },
    [84] = {
        -- Sandy Cell
        Map = "DefaultFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(1172.291, 2713.146, 38.38625),
        Heading = 0.0,
        Locked = true
    },
    -- ## K4MB1 Fleeca Robberies --
    ---- Legion
    [85] = {
        --- Legion Door
        Map = "K4MB1Fleeca",
        Zone = "Legion Fleeca Bank",
        Model = -2075524880,
        Coordinates = vector3(144.0451, -1044.244, 29.51741),
        Heading = 249.846,
        Locked = true
    },
    [86] = {
        --- Legion Vault
        Map = "K4MB1Fleeca",
        Zone = "Legion Fleeca Bank",
        Model = 839234948,
        Coordinates = vector3(148.0054, -1044.361, 29.62645),
        Heading = 249.846,
        OpenHeading = 143.73,
        Locked = true
    },
    [87] = {
        --- Legion Cell
        Map = "K4MB1Fleeca",
        Zone = "Legion Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(150.2913, -1047.629, 29.6663),
        Heading = 159.846,
        Locked = true
    },
    ---- Hawick
    [88] = {
        --- Hawick Door
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -2075524880,
        Coordinates = vector3(308.3764, -282.6115, 54.31412),
        Heading = 249.865,
        Locked = true
    },
    [89] = {
        --- Hawick Vault
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 839234948,
        Coordinates = vector3(312.3368, -282.7271, 54.42316),
        Heading = 249.865,
        OpenHeading = 142.59,
        Locked = true
    },
    [90] = {
        --- Hawick Cell
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -1591004109,
        Coordinates = vector3(314.6239, -285.9945, 54.46301),
        Heading = 159.865,
        Locked = true
    },
    ---- Hawick 2
    [91] = {
        --- Hawick 2 Door
        Map = "K4MB1Fleeca",
        Model = -2075524880,
        Coordinates = vector3(-356.7195, -53.52301, 49.1859),
        Heading = 250.859,
        Locked = true
    },
    [92] = {
        --- Hawick 2 Vault
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 839234948,
        Coordinates = vector3(-352.7577, -53.56987, 49.29495),
        Heading = 250.859,
        OpenHeading = 145.17,
        Locked = true
    },
    [93] = {
        --- Hawick 2 Cell
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -1591004109,
        Coordinates = vector3(-350.4144, -56.79705, 49.3348),
        Heading = 160.859,
        Locked = true
    },
    ---- Del Perro BLVD
    [94] = {
        --- Del Perro Door
        Map = "K4MB1Fleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -2075524880,
        Coordinates = vector3(-1214.063, -337.3906, 37.93037),
        Heading = 296.863,
        Locked = true
    },
    [95] = {
        --- Del Perro Vault
        Map = "K4MB1Fleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 839234948,
        Coordinates = vector3(-1211.278, -334.5731, 38.03941),
        Heading = 296.863,
        OpenHeading = 193.52,
        Locked = true
    },
    [96] = {
        --- Del Perro Cell
        Map = "K4MB1Fleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(-1207.328, -335.1289, 38.07925),
        Heading = 206.863,
        Locked = true
    },
    ---- Great Ocean Hwy Fleeca
    [97] = {
        --- Great Ocean Hwy Door
        Map = "K4MB1Fleeca",
        Model = -2075524880,
        Coordinates = vector3(-2957.442, 478.4409, 15.84641),
        Heading = 357.542,
        Locked = true
    },
    [98] = {
        --- Great Ocean Hwy Vault
        Map = "K4MB1Fleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 839234948,
        Coordinates = vector3(-2958.534, 482.2494, 15.95546),
        Heading = 357.542,
        OpenHeading = 256.636,
        Locked = true
    },
    [99] = {
        --- Great Ocean Hwy Cell
        Map = "K4MB1Fleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(-2956.116, 485.4206, 15.9953),
        Heading = 267.542,
        Locked = true
    },
    ---- Sandy Fleeca
    [100] = {
        --- Sandy Door
        Map = "K4MB1Fleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -2075524880,
        Coordinates = vector3(1179.321, 2712.121, 38.23737),
        Heading = 90.0,
        Locked = true
    },
    [101] = {
        --- Sandy Vault
        Map = "K4MB1Fleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 839234948,
        Coordinates = vector3(1175.563, 2710.866, 38.34641),
        Heading = 89.99,
        OpenHeading = 345.195,
        Locked = true
    },
    [102] = {
        --- Sandy Cell
        Map = "K4MB1Fleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -1591004109,
        Coordinates = vector3(1172.291, 2713.146, 38.38625),
        Heading = 0.0,
        Locked = true
    },
    -- Kingmaps Fleeca Bank Robbery ---
    [103] = {
        --- Legion Office
        Map = "KingmapsFleeca",
        Zone = "Legion Fleeca Bank",
        Model = -1512383424,
        Coordinates = vector3(145.016, -1043.651, 29.533),
        Heading = 69.60,
        Locked = true
    },
    [104] = {
        --- Legion Slider Right
        Map = "KingmapsFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(144.536, -1046.386, 28.364),
        Heading = nil,
        Locked = true
    },
    [105] = {
        --- Legion Slider Left
        Map = "KingmapsFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(146.229, -1047.009, 28.364),
        Heading = nil,
        Locked = true
    },
    [106] = {
        --- Legion Vault
        Map = "KingmapsFleeca",
        Zone = "Legion Fleeca Bank",
        Model = -1329913507,
        Coordinates = vector3(145.666, -1049.672, 29.596),
        Heading = 69.84,
        OpenHeading = 201.56,
        Locked = true
    },
    [107] = {
        --- Hawick Office
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -1512383424,
        Coordinates = vector3(309.3467, -282.0189, 54.32968),
        Heading = 69.83,
        Locked = true
    },
    [108] = {
        --- Hawick Slider Right
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 1989922726,
        Coordinates = vector3(308.868, -284.753, 53.161),
        Heading = nil,
        Locked = true
    },
    [109] = {
        --- Hawick Slider Left
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 1989922726,
        Coordinates = vector3(310.562, -285.374, 53.161),
        Heading = nil,
        Locked = true
    },
    [110] = {
        --- Hawick Vault
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = -1329913507,
        Coordinates = vector3(309.999, -288.039, 54.393),
        Heading = 69.86,
        OpenHeading = 186.97,
        Locked = true
    },
    [111] = {
        --- Hawick2 Office
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -1512383424,
        Coordinates = vector3(-355.760, -52.914, 49.201),
        Heading = 70.70,
        Locked = true
    },
    [112] = {
        --- Hawick2 Slider Right
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 1989922726,
        Coordinates = vector3(-356.191, -55.656, 48.034),
        Heading = nil,
        Locked = true
    },
    [113] = {
        --- Hawick2 Slider Left
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 1989922726,
        Coordinates = vector3(-354.486, -56.247, 48.034),
        Heading = nil,
        Locked = true
    },
    [114] = {
        --- Hawick2 Vault
        Map = "KingmapsFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = -1329913507,
        Coordinates = vector3(-355.003, -58.922, 49.265),
        Heading = 70.85,
        OpenHeading = 193.36,
        Locked = true
    },
    [115] = {
        --- DelPerro Office
        Map = "KingmapsFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = -1512383424,
        Coordinates = vector3(-1213.835, -336.277, 37.946),
        Heading = 117.02,
        Locked = true
    },
    [116] = {
        --- DelPerro Slider Right
        Map = "KingmapsFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(-1212.162, -338.491, 36.777),
        Heading = nil,
        Locked = true
    },
    [117] = {
        --- DelPerro Slider Left
        Map = "KingmapsFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(-1210.552, -337.677, 36.777),
        Heading = nil,
        Locked = true
    },
    [118] = {
        --- DelPerro Vault
        Map = "KingmapsFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = -1329913507,
        Coordinates = vector3(-1208.987, -339.906, 38.009),
        Heading = 116.77,
        OpenHeading = 236.30,
        Locked = true
    },
    [119] = {
        --- Great Ocean Office
        Map = "KingmapsFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1512383424,
        Coordinates = vector3(-2958.302, 479.186, 15.862),
        Heading = 177.54,
        Locked = true
    },
    [120] = {
        --- Great Ocean Slider Right
        Map = "KingmapsFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(-2955.551, 479.562, 14.696),
        Heading = nil,
        Locked = true
    },
    [121] = {
        --- Great Ocean Slider Left
        Map = "KingmapsFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(-2955.474, 481.360, 14.696),
        Heading = nil,
        Locked = true
    },
    [122] = {
        --- Great Ocean Vault
        Map = "KingmapsFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1329913507,
        Coordinates = vector3(-2952.764, 481.635, 15.925),
        Heading = 177.54,
        OpenHeading = 306.30,
        Locked = true
    },
    [123] = {
        --- Sandy Office
        Map = "KingmapsFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -1512383424,
        Coordinates = vector3(1178.614, 2711.23, 38.2529),
        Heading = 268.413,
        Locked = true
    },
    [124] = {
        --- Sandy Slider Right
        Map = "KingmapsFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(1178.120, 2713.962, 37.087),
        Heading = nil,
        Locked = true
    },
    [125] = {
        --- Sandy Slider Left
        Map = "KingmapsFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 1989922726,
        Coordinates = vector3(1176.320, 2713.962, 37.087),
        Heading = nil,
        Locked = true
    },
    [126] = {
        --- Sandy Vault
        Map = "KingmapsFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = -1329913507,
        Coordinates = vector3(1175.929, 2716.658, 38.316),
        Heading = 270.0,
        OpenHeading = 306.30,
        Locked = true
    },
    -- ## Lumi Assets Fleeca Robbery --
    [127] = {
        --- Legion Office
        Map = "LumiFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(143.882, -1043.336, 29.527),
        Heading = 250.15,
        Locked = true
    },
    [128] = {
        --- Legion Door
        Map = "LumiFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(142.889, -1046.083, 29.527),
        Heading = 249.99,
        Locked = true
    },
    [129] = {
        --- Legion Vault
        Map = "LumiFleeca",
        Zone = "Legion Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(145.666, -1049.672, 29.596),
        Heading = 160.15,
        OpenHeading = 45.52,
        Locked = true
    },
    [130] = {
        --- Hawick Office
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 1353462120,
        Coordinates = vector3(308.187, -281.657, 54.320),
        Heading = 249.86,
        Locked = true
    },
    [131] = {
        --- Hawick Door
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 1353462120,
        Coordinates = vector3(307.180, -284.399, 54.320),
        Heading = 249.86,
        Locked = true
    },
    [132] = {
        --- Hawick Vault
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 1",
        Model = 2121050683,
        Coordinates = vector3(309.874, -286.216, 54.331),
        Heading = 159.86,
        OpenHeading = 37.58,
        Locked = true
    },
    [133] = {
        --- Hawick2 Office
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 1353462120,
        Coordinates = vector3(-356.914, -52.595, 49.187),
        Heading = 251.0,
        Locked = true
    },
    [134] = {
        --- Hawick2 Door
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 1353462120,
        Coordinates = vector3(-357.867, -55.356, 49.187),
        Heading = 251.0,
        Locked = true
    },
    [135] = {
        --- Hawick2 Vault
        Map = "LumiFleeca",
        Zone = "Hawick Fleeca Bank 2",
        Model = 2121050683,
        Coordinates = vector3(-355.003, -58.922, 49.265),
        Heading = 161.0,
        OpenHeading = 50.38,
        Locked = true
    },
    [136] = {
        --- DelPerro Office
        Map = "LumiFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(-1214.851, -336.872, 37.931),
        Heading = 297.13,
        Locked = true
    },
    [137] = {
        --- DelPerro Door
        Map = "LumiFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(-1213.520, -339.472, 37.931),
        Heading = 297.13,
        Locked = true
    },
    [138] = {
        --- DelPerro Vault
        Map = "LumiFleeca",
        Zone = "Del Perro Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(-1210.357, -338.727, 37.943),
        Heading = 207.13,
        OpenHeading = 90.56,
        Locked = true
    },
    [139] = {
        --- Great Ocean Office
        Map = "LumiFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(-2958.299, 477.970, 15.847),
        Heading = 357.54,
        Locked = true
    },
    [140] = {
        --- Great Ocean Door
        Map = "LumiFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(-2955.380, 477.844, 15.847),
        Heading = 357.49,
        Locked = true
    },
    [141] = {
        --- Great Ocean Vault
        Map = "LumiFleeca",
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(-2954.467, 480.962, 15.859),
        Heading = 267.54,
        OpenHeading = 151.57,
        Locked = true
    },
    [142] = {
        --- Sandy Office
        Map = "LumiFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(1179.823, 2711.270, 38.318),
        Heading = 89.84,
        Locked = true
    },
    [143] = {
        --- Sandy Door
        Map = "LumiFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 1353462120,
        Coordinates = vector3(1179.825, 2714.191, 38.318),
        Heading = 89.82,
        Locked = true
    },
    [144] = {
        --- Sandy Vault
        Map = "LumiFleeca",
        Zone = "Sandy Fleeca Bank",
        Model = 2121050683,
        Coordinates = vector3(1176.670, 2714.970, 38.330),
        Heading = 0.0,
        OpenHeading = 244.72,
        Locked = true
    },
    -- ## Tstudio Fleeca Robbery --
    -- legion fleeca
    [145] = {
        Map = "TstudioFleeca", -- RVaultCoords
        Zone = "Legion Fleeca Bank",
        Model = 1701326175,
        Coordinates = vector3(144.956, -1047.446, 28.366),
        Heading = nil,
        Locked = true
    },
    [146] = {
        Map = "TstudioFleeca", -- LVaultCoords
        Zone = "Legion Fleeca Bank",
        Model = 1531484448,
        Coordinates = vector3(146.753, -1048.108, 28.366),
        Heading = nil,
        Locked = true
    },
    [147] = {
        Map = "TstudioFleeca", -- LdoorCoords
        Zone = "Legion Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(151.248, -1045.921, 29.518),
        Heading = 69.93,
        Locked = true
    },
    [148] = {
        Map = "TstudioFleeca", -- Ldoor2Coords
        Zone = "Legion Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(148.7863, -1046.03, 29.51793),
        Heading = 159.99,
        Locked = true
    },
    [149] = {
        Map = "TstudioFleeca", -- LCdoorCoords
        Zone = "Legion Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(143.219, -1048.978, 28.364),
        Heading = nil,
        Locked = true
    },
    [150] = {
        Map = "TstudioFleeca", -- LC2doorCoords
        Zone = "Legion Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(147.087, -1050.397, 28.364),
        Heading = nil,
        Locked = true
    },
    -- hawick fleeca
    [151] = {
        Map = "TstudioFleeca", -- HRVaultCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = 1701326175,
        Coordinates = vector3(309.288, -285.815, 53.163),
        Heading = nil,
        Locked = true
    },
    [152] = {
        Map = "TstudioFleeca", -- HLVaultCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = 1531484448,
        Coordinates = vector3(311.086, -286.474, 53.161),
        Heading = nil,
        Locked = true
    },
    [153] = {
        Map = "TstudioFleeca", -- HdoorCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = 1138019403,
        Coordinates = vector3(315.5799, -284.2866, 54.31464),
        Heading = 69.80,
        Locked = true
    },
    [154] = {
        Map = "TstudioFleeca", -- Hdoor2Coords
        Zone = "Hawick Fleeca Bank 1",
        Model = 1138019403,
        Coordinates = vector3(313.1182, -284.396, 54.31464),
        Heading = 159.86,
        Locked = true
    },
    [155] = {
        Map = "TstudioFleeca", -- HCdoorCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = -1869718918,
        Coordinates = vector3(307.552, -287.3478, 53.1646),
        Heading = nil,
        Locked = true
    },
    [156] = {
        Map = "TstudioFleeca", -- HC2doorCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = -1869718918,
        Coordinates = vector3(311.4202, -288.766, 53.16464),
        Heading = nil,
        Locked = true
    },
    -- hawick 2
    [157] = {
        Map = "TstudioFleeca", -- H2RVaultCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = 1701326175,
        Coordinates = vector3(-355.752, -56.710, 48.033),
        Heading = nil,
        Locked = true
    },
    [158] = {
        Map = "TstudioFleeca", -- H2LVaultCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = 1531484448,
        Coordinates = vector3(-353.945, -57.337, 48.037),
        Heading = nil,
        Locked = true
    },
    [159] = {
        Map = "TstudioFleeca", -- H2doorCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = 1138019403,
        Coordinates = vector3(-349.4881, -55.07287, 49.1864),
        Heading = 70.85,
        Locked = true
    },
    [160] = {
        Map = "TstudioFleeca", -- H2door2Coords
        Zone = "Hawick Fleeca Bank 2",
        Model = 1138019403,
        Coordinates = vector3(-351.9474, -55.2249, 49.18643),
        Heading = 160.85,
        Locked = true
    },
    [161] = {
        Map = "TstudioFleeca", -- H2CdoorCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = -1869718918,
        Coordinates = vector3(-357.4617, -58.2729, 48.03643),
        Heading = nil,
        Locked = true
    },
    [162] = {
        Map = "TstudioFleeca", -- H2C2doorCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = -1869718918,
        Coordinates = vector3(-353.5694, -59.62376, 48.03643),
        Heading = nil,
        Locked = true
    },
    -- del perro blvrd
    [163] = {
        Map = "TstudioFleeca", -- DpdRVaultCoords
        Zone = "Del Perro Fleeca Bank",
        Model = 1701326175,
        Coordinates = vector3(-1211.083, -338.894, 36.781),
        Heading = nil,
        Locked = true
    },
    [164] = {
        Map = "TstudioFleeca", -- DpdLVaultCoords
        Zone = "Del Perro Fleeca Bank",
        Model = 1531484448,
        Coordinates = vector3(-1209.379, -338.025, 36.778),
        Heading = nil,
        Locked = true
    },
    [165] = {
        Map = "TstudioFleeca", -- DpddoorCoords
        Zone = "Del Perro Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(-1207.925, -333.2439, 37.93089),
        Heading = 116.95,
        Locked = true
    },
    [166] = {
        Map = "TstudioFleeca", -- Dpddoor2Coords
        Zone = "Del Perro Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(-1209.519, -335.1226, 37.93089),
        Heading = 207.03,
        Locked = true
    },
    [167] = {
        Map = "TstudioFleeca", -- DpdCdoorCoords
        Zone = "Del Perro Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(-1211.145, -341.210, 36.777),
        Heading = nil,
        Locked = true
    },
    [168] = {
        Map = "TstudioFleeca", -- DpdC2doorCoords
        Zone = "Del Perro Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(-1207.472, -339.338, 36.777),
        Heading = nil,
        Locked = true
    },
    -- great ocean hwy
    [169] = {
        Map = "TstudioFleeca", -- GohRVaultCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1701326175,
        Coordinates = vector3(-2954.667, 480.284, 14.697),
        Heading = nil,
        Locked = true
    },
    [170] = {
        Map = "TstudioFleeca", -- GohLVaultCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1531484448,
        Coordinates = vector3(-2954.586, 482.197, 14.694),
        Heading = nil,
        Locked = true
    },
    [171] = {
        Map = "TstudioFleeca", -- GohdoorCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(-2958.034, 485.8129, 15.8469),
        Heading = 177.40,
        Locked = true
    },
    [172] = {
        Map = "TstudioFleeca", -- Gohdoor2Coords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(-2957.182, 483.5007, 15.8469),
        Heading = 267.60,
        Locked = true
    },
    [173] = {
        Map = "TstudioFleeca", -- GohCdoorCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(-2952.679, 479.094, 14.697),
        Heading = nil,
        Locked = true
    },
    [174] = {
        Map = "TstudioFleeca", -- GohC2doorCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(-2952.505, 483.210, 14.693),
        Heading = nil,
        Locked = true
    },
    -- sandy fleeca
    [175] = {
        Map = "TstudioFleeca", -- SRVaultCoords
        Zone = "Sandy Fleeca Bank",
        Model = 1701326175,
        Coordinates = vector3(1177.36, 2714.814, 37.08811),
        Heading = nil,
        Locked = true
    },
    [176] = {
        Map = "TstudioFleeca", -- SLVaultCoords
        Zone = "Sandy Fleeca Bank",
        Model = 1531484448,
        Coordinates = vector3(1175.448, 2714.814, 37.08533),
        Heading = nil,
        Locked = true
    },
    [177] = {
        Map = "TstudioFleeca", -- SdoorCoords
        Zone = "Sandy Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(1171.981, 2711.214, 38.23789),
        Heading = 270.0,
        Locked = true
    },
    [178] = {
        Map = "TstudioFleeca", -- Sdoor2Coords
        Zone = "Sandy Fleeca Bank",
        Model = 1138019403,
        Coordinates = vector3(1174.255, 2712.164, 38.23789),
        Heading = 0.0,
        Locked = true
    },
    [179] = {
        Map = "TstudioFleeca", -- SCdoorCoords
        Zone = "Sandy Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(1178.465, 2716.851, 37.088),
        Heading = nil,
        Locked = true
    },
    [180] = {
        Map = "TstudioFleeca", -- SC2doorCoords
        Zone = "Sandy Fleeca Bank",
        Model = -1869718918,
        Coordinates = vector3(1174.345, 2716.851, 37.088),
        Heading = nil,
        Locked = true
    },
    -- ## WXMaps Fleeca Robbery --
    -- legion
    [181] = {
        Map = "WxMapsFleeca", -- LVaultCoords
        Zone = "Legion Fleeca Bank",
        Model = 1523647760,
        Coordinates = vector3(150.108, -1049.015, 29.52858),
        Heading = 340.0,
        OpenHeading = 223.0,
        Locked = true
    },
    [182] = {
        Map = "WxMapsFleeca", -- LdoorCoords
        Zone = "Legion Fleeca Bank",
        Model = 948717488,
        Coordinates = vector3(151.5535, -1045.945, 29.51773),
        Heading = 159.99,
        Locked = true
    },
    -- hawick
    [183] = {
        Map = "WxMapsFleeca", -- HVaultCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = 1523647760,
        Coordinates = vector3(314.440, -287.354, 54.333),
        Heading = 340.0,
        OpenHeading = 218.16,
        Locked = true
    },
    [184] = {
        Map = "WxMapsFleeca", -- HdoorCoords
        Zone = "Hawick Fleeca Bank 1",
        Model = 948717488,
        Coordinates = vector3(315.885, -284.284, 54.322),
        Heading = 160.0,
        Locked = true
    },
    -- hawick2
    [185] = {
        Map = "WxMapsFleeca", -- H2VaultCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = 1523647760,
        Coordinates = vector3(-352.7577, -53.56987, 49.29495),
        Heading = 341.0,
        OpenHeading = 222.6,
        Locked = true
    },
    [186] = {
        Map = "WxMapsFleeca", -- H2doorCoords
        Zone = "Hawick Fleeca Bank 2",
        Model = 948717488,
        Coordinates = vector3(-349.199, -55.122, 49.184),
        Heading = 160.9,
        Locked = true
    },
    -- del perro blvrd
    [187] = {
        Map = "WxMapsFleeca", -- DpdVaultCoords
        Zone = "Del Perro Fleeca Bank",
        Model = 1523647760,
        Coordinates = vector3(-1211.278, -334.5731, 38.03941),
        Heading = 26.99,
        OpenHeading = 277.22,
        Locked = true
    },
    [188] = {
        Map = "WxMapsFleeca", -- DpddoorCoords
        Zone = "Del Perro Fleeca Bank",
        Model = 948717488,
        Coordinates = vector3(-1207.702, -333.0605, 37.93215),
        Heading = 206.9,
        Locked = true
    },
    -- great ocean hwy fleeca
    [189] = {
        Map = "WxMapsFleeca", -- GohVaultCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 1523647760,
        Coordinates = vector3(-2954.732, 485.631, 15.858),
        Heading = 87.53,
        OpenHeading = 336.42,
        Locked = true
    },
    [190] = {
        Map = "WxMapsFleeca", -- GohdoorCoords
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = 948717488,
        Coordinates = vector3(-2958.095, 486.0837, 15.84716),
        Heading = 267.53,
        Locked = true
    },
    -- sandy fleeca
    [191] = {
        Map = "WxMapsFleeca", -- SVaultCoords
        Zone = "Sandy Fleeca Bank",
        Model = 1523647760,
        Coordinates = vector3(1175.563, 2710.866, 38.34641),
        Heading = 180.0,
        OpenHeading = 70.40,
        Locked = true
    },
    [192] = {
        Map = "WxMapsFleeca", -- SdoorCoords
        Zone = "Sandy Fleeca Bank",
        Model = 948717488,
        Coordinates = vector3(1171.717, 2711.053, 38.31456),
        Heading = 360.0,
        Locked = true
    },
    -- ✦•······················•PALETO BANK ROBBERIES•······················•✦
    --- #### Paleto Bank Robbery Default ###
    [193] = {
        -- VaultDoor
        Map = "DefaultPaleto",
        Zone = "Paleto Bank",
        Model = 3109761617,
        Coordinates = vector3(-104.605, 6473.444, 31.795),
        Heading = 45.0,
        Locked = true
    },
    [194] = {
        -- CellDoor
        Map = "DefaultPaleto",
        Zone = "Paleto Bank",
        Model = 1309269072,
        Coordinates = vector3(-106.471, 6476.158, 31.955),
        Heading = 318.0,
        Locked = true
    },
    --- #### Gabz Paleto Bank Robbery ###
    [195] = {
        -- Back Door
        Map = "Gabzpaleto",
        Zone = "Paleto Bank",
        Model = 1248599813,
        Coordinates = vector3(-95.8135, 6473.8589, 31.4379),
        Heading = nil,
        Locked = true
    },
    [196] = {
        -- Inner Door
        Map = "Gabzpaleto",
        Zone = "Paleto Bank",
        Model = 4147641866,
        Coordinates = vector3(-99.1918, 6474.2466, 31.6341),
        Heading = nil,
        Locked = true
    },
    [197] = {
        -- Administrator Room Door
        Map = "Gabzpaleto",
        Zone = "Paleto Bank",
        Model = -368548260,
        Coordinates = vector3(-103.8766, 6473.8828, 31.6341),
        Heading = nil,
        Locked = true
    },
    [198] = {
        -- Vault Door
        Map = "Gabzpaleto",
        Zone = "Paleto Bank",
        Model = 2244758654,
        Coordinates = vector3(-101.1293, 6464.1924, 31.6341),
        Heading = 225.0,
        Locked = true
    },
    -- ## K4MB1 Paleto Bank Robbery Extended --
    [199] = {
        --- Vault Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = 3109761617,
        Coordinates = vector3(-104.9889, 6472.1841, 31.6267),
        Heading = 45.0,
        OpenHeading = 134.8,
        Locked = true
    },
    [200] = {
        --- Cell Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = 1309269072,
        Coordinates = vector3(-106.3582, 6475.0718, 31.6267),
        Heading = 225.0,
        Locked = true
    },
    [201] = {
        --- Office Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = -538477509,
        Coordinates = vector3(-99.556465148926, 6462.8759765625, 31.784196853638),
        Heading = 225.0,
        Locked = true
    },
    [202] = {
        --- Wooden Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = -2051651622,
        Coordinates = vector3(-104.39409637451, 6464.7080078125, 31.784196853638),
        Heading = 135.0,
        Locked = true
    },
    [203] = {
        --- Small Vault Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = -1528546233,
        Coordinates = vector3(-101.59841918945, 6460.408203125, 31.884601593018),
        Heading = 134.88,
        OpenHeading = 110.0,
        Locked = true
    },
    [204] = {
        --- Cell Gate Door
        Map = "K4MB1Paleto",
        Zone = "Paleto Bank",
        Model = -275220570,
        Coordinates = vector3(-101.59841918945, 6460.408203125, 31.884601593018),
        Heading = 318.0,
        OpenHeading = 110.0,
        Locked = true
    },
    -- ✦•······················•Vangelico / Jewelry Robberies•······················•✦
    -- ### MXC Vangelico Robbery ### --
    [205] = {
        -- MainR
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = 107887591,
        Coordinates = vector3(-628.5203, -236.6468, 37.16948),
        Heading = 74.99,
        Locked = true
    },
    [206] = {
        -- MainL
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = 1258046722,
        Coordinates = vector3(-627.9439, -234.4959, 37.16948),
        Heading = 255.04,
        Locked = true
    },
    [207] = {
        -- WarehouseR
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -1181546872,
        Coordinates = vector3(-621.6277, -248.2239, 38.58327),
        Heading = 30.08,
        Locked = true
    },
    [208] = {
        -- WarehouseL
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -1181546872,
        Coordinates = vector3(-619.4216, -246.9502, 38.58327),
        Heading = 210.04,
        Locked = true
    },
    [209] = {
        -- ManagerR
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -1181546872,
        Coordinates = vector3(-614.9355, -230.1478, 38.58327),
        Heading = 119.79,
        Locked = true
    },
    [210] = {
        -- ManagerL
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -1181546872,
        Coordinates = vector3(-616.2092, -227.9417, 38.58327),
        Heading = 300.09,
        Locked = true
    },
    [211] = {
        -- VaultUp
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -1812204145,
        Coordinates = vector3(-612.598, -239.782, 38.542),
        Heading = nil,
        Locked = true
    },
    [212] = {
        -- VaultDown
        Map = "MXCVangelico",
        Zone = "Vangelico Jewelry",
        Model = -866455682,
        Coordinates = vector3(-612.598, -239.782, 38.542),
        Heading = nil,
        Locked = true
    },
    -- ## Default Vangelico ## --
    [213] = {
        -- Right Glass Door
        Map = "DefaultVangelico",
        Zone = "Vangelico Jewelry",
        Model = 9467943,
        Coordinates = vector3(-630.427, -238.438, 38.207),
        Heading = 305.41,
        Locked = true
    },
    [214] = {
        -- Left Glass Door
        Map = "DefaultVangelico",
        Zone = "Vangelico Jewelry",
        Model = 1425919976,
        Coordinates = vector3(-631.955, -236.333, 38.207),
        Heading = 306.26,
        Locked = true
    },
    -- ## FM Jewelry Robbery ## --
    [215] = {
        -- Right Door
        Map = "FMJewelry",
        Zone = "Vangelico Jewelry",
        Model = 356916122,
        Coordinates = vector3(-630.5058, -238.3028, 38.2064),
        Heading = 126.0,
        Locked = true
    },
    [216] = {
        -- Left Door
        Map = "FMJewelry",
        Zone = "Vangelico Jewelry",
        Model = -872216303,
        Coordinates = vector3(-631.8514, -236.4504, 38.20645),
        Heading = 306.0,
        Locked = true
    },
    [217] = {
        -- Manager Office Door
        Map = "FMJewelry",
        Zone = "Vangelico Jewelry",
        Model = -254192963,
        Coordinates = vector3(-614.5324, -234.4546, 38.20565),
        Heading = 216.9,
        Locked = true
    },
    -- ## K4MB1 Vangelico Robbery --
    [218] = {
        --- Right Door
        Map = "K4MB1Jewelry",
        Zone = "K4MB1 Jewelry",
        Model = 517314340,
        Coordinates = vector3(-448.1791, -76.39101, 41.44738),
        Heading = 39.196,
        Locked = true
    },
    [219] = {
        --- Left Door
        Map = "K4MB1Jewelry",
        Zone = "K4MB1 Jewelry",
        Model = 1118133947,
        Coordinates = vector3(-450.1856, -78.02727, 41.44738),
        Heading = 39.196,
        Locked = true
    },
    [220] = {
        --- Vault Door
        Map = "K4MB1Jewelry",
        Zone = "K4MB1 Jewelry",
        Model = -543262073,
        Coordinates = vector3(-444.3960, -66.1135, 41.2904),
        Heading = 219.196,
        OpenHeading = 139.43,
        Locked = true
    },
    [221] = {
        --- Vault Room Door
        Map = "K4MB1Jewelry",
        Zone = "K4MB1 Jewelry",
        Model = -1366017393,
        Coordinates = vector3(-448.0119, -67.82509, 41.44677),
        Heading = 309.184,
        Locked = true
    },
    -- # K4MB1 xGems Robbery ---
    [222] = {
        --- Right Door
        Map = "K4MB1Xgems",
        Zone = "K4MB1 xGems",
        Model = -1068245448,
        Coordinates = vector3(233.5195, 365.1927, 106.2963),
        Heading = 340.996,
        Locked = true
    },
    [223] = {
        --- Left Door
        Map = "K4MB1Xgems",
        Zone = "K4MB1 xGems",
        Model = 1317403306,
        Coordinates = vector3(231.0598, 366.0398, 106.2963),
        Heading = 340.996,
        Locked = true
    },
    -- ## PF Vangelico Robbery --
    [224] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1014536781,
        Coordinates = vector3(-837.430, -162.677, 37.904),
        Heading = 254.92,
        Locked = true
    },
    [225] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1014536781,
        Coordinates = vector3(-836.927, -160.718, 37.904),
        Heading = 75.04,
        Locked = true
    },
    [226] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1107477421,
        Coordinates = vector3(-816.946, -158.964, 37.788),
        Heading = 79.95,
        Locked = true
    },
    [227] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1107477421,
        Coordinates = vector3(-809.903, -161.926, 37.789),
        Heading = 120.11,
        Locked = true
    },
    [228] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1107477421,
        Coordinates = vector3(-807.253, -166.504, 37.788),
        Heading = 119.90,
        Locked = true
    },
    [229] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1931912680,
        Coordinates = vector3(-808.261, -167.667, 33.135),
        Heading = 299.71,
        Locked = true
    },
    [230] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -1931912680,
        Coordinates = vector3(-815.964, -169.128, 33.138),
        Heading = 30.26,
        Locked = true
    },
    [231] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = 2045468393,
        Coordinates = vector3(-816.2120, -174.0689, 33.0409),
        Heading = nil,
        Locked = true
    },
    [232] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -32476113,
        Coordinates = vector3(-816.2120, -174.0689, 33.0409),
        Heading = nil,
        Locked = true
    },
    [233] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -2009369468,
        Coordinates = vector3(-816.353, -177.058, 33.302),
        Heading = 30.0,
        Locked = true
    },
    [234] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -2009369468,
        Coordinates = vector3(-821.529, -180.046, 33.302),
        Heading = 30.0,
        Locked = true
    },
    [235] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -2009369468,
        Coordinates = vector3(-818.485, -173.365, 33.302),
        Heading = 30.0,
        Locked = true
    },
    [236] = {
        Map = "PFVangelico",
        Zone = "Vangelico Jewelry Custom",
        Model = -2009369468,
        Coordinates = vector3(-823.643, -176.385, 33.302),
        Heading = 30.0,
        Locked = true
    },
    -- RFC Jewels Robbery --
    [237] = {
        Map = "RFCJewels", -- RMainDoorCoords
        Zone = "RFC Jewelry",
        Model = -51627623,
        Coordinates = vector3(-1381.809, -254.762, 43.657),
        Heading = -100.0,
        Locked = true
    },
    [238] = {
        Map = "RFCJewels", -- LMainDoorCoords
        Zone = "RFC Jewelry",
        Model = -1891606973,
        Coordinates = vector3(-1382.192, -256.921, 43.657),
        Heading = -100.0,
        Locked = true
    },
    [239] = {
        Map = "RFCJewels", -- RDRDoorCoords
        Zone = "RFC Jewelry",
        Model = 1544814335,
        Coordinates = vector3(-1402.665, -240.927, 43.305),
        Heading = 42.99,
        Locked = true
    },
    [240] = {
        Map = "RFCJewels", -- RDLDoorCoords
        Zone = "RFC Jewelry",
        Model = 1883598999,
        Coordinates = vector3(-1404.449, -242.590, 43.305),
        Heading = 42.99,
        Locked = true
    },
    [241] = {
        Map = "RFCJewels", -- Cell1DoorCoords
        Zone = "RFC Jewelry",
        Model = -1508355822,
        Coordinates = vector3(-1406.091, -241.144, 38.986),
        Heading = 210.99,
        Locked = true
    },
    [242] = {
        Map = "RFCJewels", -- Cell2DoorCoords
        Zone = "RFC Jewelry",
        Model = -1508355822,
        Coordinates = vector3(-1399.645, -247.293, 38.986),
        Heading = 223.0,
        Locked = true
    },
    -- ✦•······················•Shop Robberies•······················•✦
    -- ## Default Shop Robbery (Liquor stores ONLY) ## --
    [243] = {
        --- Inseno road liquior
        Map = "Default247",
        Zone = "Inseno Road Liquor",
        Model = 1173348778,
        Coordinates = vector3(-2961.749, 390.257, 15.193),
        Heading = 86.39,
        Locked = true
    },
    [244] = {
        --- Route 68 liquior
        Map = "Default247",
        Zone = "Route 68 Liquor",
        Model = 1173348778,
        Coordinates = vector3(1166.271, 2715.510, 38.308),
        Heading = 179.99,
        Locked = true
    },
    [245] = {
        --- Prosperity street liquior
        Map = "Default247",
        Zone = "Prosperity Street Liquor",
        Model = 1173348778,
        Coordinates = vector3(-1482.693, -374.937, 40.313),
        Heading = 134.92,
        Locked = true
    },
    [246] = {
        --- San andreas avenue liquior
        Map = "Default247",
        Zone = "San Andreas Avenue Liquor",
        Model = 1173348778,
        Coordinates = vector3(-1219.633, -912.406, 12.476),
        Heading = 33.85,
        Locked = true
    },
    [247] = {
        --- Vespucci boulevard liquior
        Map = "Default247",
        Zone = "Vespucci Boulevard Liquor",
        Model = 1173348778,
        Coordinates = vector3(1129.510, -982.776, 46.566),
        Heading = 277.83,
        Locked = true
    },
    -- FM Shop Robberies Only ---
    [248] = {
        --- Strawberry 24/7
        Map = "FMShops",
        Zone = "Strawberry 24/7",
        Model = 549302953,
        Coordinates = vector3(23.670, -1341.432, 29.6385),
        Heading = 0,
        Locked = true
    },
    [249] = {
        --- Clinton avenue 24/7
        Map = "FMShops",
        Zone = "Clinton Avenue 24/7",
        Model = 549302953,
        Coordinates = vector3(373.217, 332.316, 103.708),
        Heading = 345.88,
        Locked = true
    },
    [250] = {
        --- ROUTE 68 24/7
        Map = "FMShops",
        Zone = "Route 68 24/7",
        Model = 549302953,
        Coordinates = vector3(550.626, 2665.616, 42.298),
        Heading = 187.49,
        Locked = true
    },
    [251] = {
        --- Sandy shores 24/7
        Map = "FMShops",
        Zone = "Sandy Shores 24/7",
        Model = 549302953,
        Coordinates = vector3(1956.457, 3744.702, 32.485),
        Heading = 29.99,
        Locked = true
    },
    [252] = {
        --- Chumash 24/7
        Map = "FMShops",
        Zone = "Chumash 24/7",
        Model = 549302953,
        Coordinates = vector3(-3248.192, 999.689, 12.972),
        Heading = 85.07,
        Locked = true
    },
    [253] = {
        --- Inseno road 24/7
        Map = "FMShops",
        Zone = "Inseno Road 24/7",
        Model = 549302953,
        Coordinates = vector3(-3044.322, 581.977, 8.050),
        Heading = 107.55,
        Locked = true
    },
    [254] = {
        --- Palomino freeway 24/7
        Map = "FMShops",
        Zone = "Palomino Freeway 24/7",
        Model = 549302953,
        Coordinates = vector3(2551.305, 380.252, 108.764),
        Heading = 87.71,
        Locked = true
    },
    [255] = {
        --- Senora freeway 24/7
        Map = "FMShops",
        Zone = "Senora Freeway 24/7",
        Model = 549302953,
        Coordinates = vector3(2672.515, 3281.570, 55.382),
        Heading = 60.87,
        Locked = true
    },
    [256] = {
        --- Paleto Route 1 24/7
        Map = "FMShops",
        Zone = "Paleto Route 1 24/7",
        Model = 549302953,
        Coordinates = vector3(1729.750, 6420.846, 35.179),
        Heading = 333.64,
        Locked = true
    },
    --- FM LTDS --
    [257] = {
        --- Grove Street LTD
        Map = "FMLtds",
        Zone = "Grove Street LTD",
        Model = -2143696468,
        Coordinates = vector3(-42.868, -1750.412, 29.573),
        Heading = 229.98,
        Locked = true
    },
    [258] = {
        --- Little Seoul LTD
        Map = "FMLtds",
        Zone = "Little Seoul LTD",
        Model = -2143696468,
        Coordinates = vector3(-707.988, -905.346, 19.368),
        Heading = 270.0,
        Locked = true
    },
    [259] = {
        --- North rockford drive LTD
        Map = "FMLtds",
        Zone = "North rockford drive LTD",
        Model = -2143696468,
        Coordinates = vector3(-1827.093, 799.060, 138.306),
        Heading = 312.46,
        Locked = true
    },
    [260] = {
        --- Mirror Park LTD
        Map = "FMLtds",
        Zone = "Mirror Park LTD",
        Model = -2143696468,
        Coordinates = vector3(1161.428, -314.908, 69.357),
        Heading = 280.0,
        Locked = true
    },
    [261] = {
        --- Grapeseed LTD
        Map = "FMLtds",
        Zone = "Grapeseed LTD",
        Model = -2143696468,
        Coordinates = vector3(1705.915, 4919.691, 42.216),
        Heading = 144.99,
        Locked = true
    },
    -- ## Gabz Shop Robberies ## --
    [262] = {
        --- Strawberry 24/7
        Map = "Gabz247",
        Zone = "Strawberry 24/7",
        Model = 1266035946,
        Coordinates = vector3(24.265, -1341.910, 29.648),
        Heading = 0,
        Locked = true
    },
    [263] = {
        --- Clinton avenue 24/7
        Map = "Gabz247",
        Zone = "Clinton Avenue 24/7",
        Model = 1266035946,
        Coordinates = vector3(373.217, 332.316, 103.708),
        Heading = 345.88,
        Locked = true
    },
    [264] = {
        --- ROUTE 68 24/7
        Map = "Gabz247",
        Zone = "Route 68 24/7",
        Model = 1266035946,
        Coordinates = vector3(550.626, 2665.616, 42.298),
        Heading = 187.49,
        Locked = true
    },
    [265] = {
        --- Sandy shores 24/7
        Map = "Gabz247",
        Zone = "Sandy Shores 24/7",
        Model = 1266035946,
        Coordinates = vector3(1956.457, 3744.702, 32.485),
        Heading = 29.99,
        Locked = true
    },
    [266] = {
        --- Chumash 24/7
        Map = "Gabz247",
        Zone = "Chumash 24/7",
        Model = 1266035946,
        Coordinates = vector3(-3248.192, 999.689, 12.972),
        Heading = 85.07,
        Locked = true
    },
    [267] = {
        --- Inseno road 24/7
        Map = "Gabz247",
        Zone = "Inseno Road 24/7",
        Model = 1266035946,
        Coordinates = vector3(-3044.322, 581.977, 8.050),
        Heading = 107.55,
        Locked = true
    },
    [268] = {
        --- Palomino freeway 24/7
        Map = "Gabz247",
        Zone = "Palomino Freeway 24/7",
        Model = 1266035946,
        Coordinates = vector3(2551.305, 380.252, 108.764),
        Heading = 87.71,
        Locked = true
    },
    [269] = {
        --- Senora freeway 24/7
        Map = "Gabz247",
        Zone = "Senora Freeway 24/7",
        Model = 1266035946,
        Coordinates = vector3(2672.515, 3281.570, 55.382),
        Heading = 60.87,
        Locked = true
    },
    [270] = {
        --- Paleto Route 1 24/7
        Map = "Gabz247",
        Zone = "Paleto Route 1 24/7",
        Model = 1266035946,
        Coordinates = vector3(1729.750, 6420.846, 35.179),
        Heading = 333.64,
        Locked = true
    },
    [271] = {
        --- Paleto Bay 24/7 [Gabz Map]
        Map = "Gabz247",
        Zone = "Paleto Bay 24/7",
        Model = 1266035946,
        Coordinates = vector3(164.196, 6645.578, 31.850),
        Heading = 315.0,
        Locked = true
    },
    [272] = {
        --- Ottos Auto 24/7 [Gabz Map]
        Map = "Gabz247",
        Zone = "Ottos Auto 24/7",
        Model = 1266035946,
        Coordinates = vector3(812.252, -777.177, 26.326),
        Heading = 359.87,
        Locked = true
    },
    [273] = {
        --- Paleto Bay liquior [Gabz Map]
        Map = "Gabz247",
        Zone = "Paleto Bay liquor",
        Model = 1173348778,
        Coordinates = vector3(-164.652, 6318.269, 31.737),
        Heading = 314.93,
        Locked = true
    },
    -- ## MXC Liquor Robberies --
    [274] = {
        Map = "MXCLiquor",
        Zone = "Inseno Road Liquor",
        Model = 1760805631,
        Coordinates = vector3(-2965.470, 389.057, 15.127),
        Heading = 266.123,
        Locked = true
    },
    [275] = {
        Map = "MXCLiquor",
        Zone = "Inseno Road Liquor",
        Model = 889972030,
        Coordinates = vector3(-2964.575, 389.819, 15.127),
        Heading = 85.84,
        Locked = true
    },
    [276] = {
        Map = "MXCLiquor",
        Zone = "Inseno Road Liquor",
        Model = 1760805631,
        Coordinates = vector3(-2961.487, 389.720, 15.127),
        Heading = 86.11,
        Locked = true
    },
    [277] = {
        Map = "MXCLiquor",
        Zone = "Prosperity Street Liquor",
        Model = 1760805631,
        Coordinates = vector3(-1484.087, -378.672, 40.244),
        Heading = 315.0,
        Locked = true
    },
    [278] = {
        Map = "MXCLiquor",
        Zone = "Prosperity Street Liquor",
        Model = 889972030,
        Coordinates = vector3(-1484.074, -377.497, 40.244),
        Heading = 134.99,
        Locked = true
    },
    [279] = {
        Map = "MXCLiquor",
        Zone = "Prosperity Street Liquor",
        Model = 1760805631,
        Coordinates = vector3(-1481.974, -375.231, 40.244),
        Heading = 135.0,
        Locked = true
    },
    [280] = {
        Map = "MXCLiquor",
        Zone = "Route 68 Liquor",
        Model = 1760805631,
        Coordinates = vector3(1167.645, 2711.891, 38.228),
        Heading = 359.96,
        Locked = true
    },
    [281] = {
        Map = "MXCLiquor",
        Zone = "Route 68 Liquor",
        Model = 889972030,
        Coordinates = vector3(1166.823, 2712.731, 38.228),
        Heading = 179.97,
        Locked = true
    },
    [282] = {
        Map = "MXCLiquor",
        Zone = "Route 68 Liquor",
        Model = 1760805631,
        Coordinates = vector3(1166.706, 2715.818, 38.228),
        Heading = 179.84,
        Locked = true
    },
    [283] = {
        Map = "MXCLiquor",
        Zone = "San Andreas Avenue Liquor",
        Model = 1760805631,
        Coordinates = vector3(-1222.775, -910.188, 12.404),
        Heading = 213.98,
        Locked = true
    },
    [284] = {
        Map = "MXCLiquor",
        Zone = "San Andreas Avenue Liquor",
        Model = 889972030,
        Coordinates = vector3(-1221.625, -910.428, 12.404),
        Heading = 33.64,
        Locked = true
    },
    [285] = {
        Map = "MXCLiquor",
        Zone = "San Andreas Avenue Liquor",
        Model = 1760805631,
        Coordinates = vector3(-1219.810, -912.928, 12.404),
        Heading = 33.82,
        Locked = true
    },
    [286] = {
        Map = "MXCLiquor",
        Zone = "Vespucci Boulevard Liquor",
        Model = 1760805631,
        Coordinates = vector3(1132.969, -981.002, 46.502),
        Heading = 98.41,
        Locked = true
    },
    [287] = {
        Map = "MXCLiquor",
        Zone = "Vespucci Boulevard Liquor",
        Model = 889972030,
        Coordinates = vector3(1132.259, -981.938, 46.502),
        Heading = 278.41,
        Locked = true
    },
    [288] = {
        Map = "MXCLiquor",
        Zone = "Vespucci Boulevard Liquor",
        Model = 1760805631,
        Coordinates = vector3(1129.223, -982.506, 46.502),
        Heading = 278.42,
        Locked = true
    },
    [289] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 2",
        Model = 1760805631,
        Coordinates = vector3(2448.102, 4063.213, 38.137),
        Heading = 67.46,
        Locked = true
    },
    [290] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 2",
        Model = 889972030,
        Coordinates = vector3(2447.012, 4062.774, 38.137),
        Heading = 247.57,
        Locked = true
    },
    [291] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 2",
        Model = 1760805631,
        Coordinates = vector3(2444.114, 4063.843, 38.137),
        Heading = 247.70,
        Locked = true
    },
    [292] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 1",
        Model = 1760805631,
        Coordinates = vector3(-163.943, 6322.646, 31.652),
        Heading = 134.89,
        Locked = true
    },
    [293] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 1",
        Model = 889972030,
        Coordinates = vector3(-163.955, 6321.472, 31.652),
        Heading = 315.08,
        Locked = true
    },
    [294] = {
        Map = "MXCLiquor",
        Zone = "MXC Custom liquor 1",
        Model = 1760805631,
        Coordinates = vector3(-166.055, 6319.207, 31.652),
        Heading = 315.10,
        Locked = true
    },
    -- ✦•······················•Bobcat Heists•······················•✦
    -- ## K4MB1 Bobcat Heist ## --
    [295] = {
        --- Main Door 1
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 1502160405,
        Coordinates = vector3(1408.73, -2618.128, 49.87587),
        Heading = 94.852,
        Locked = true
    },
    [296] = {
        --- Main Door 2
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 665403990,
        Coordinates = vector3(1408.523, -2615.766, 49.87587),
        Heading = 94.999,
        Locked = true
    },
    [297] = {
        --- Inner Door 1
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 4165413875,
        Coordinates = vector3(1402.308, -2618.552, 49.82543),
        Heading = 275.0,
        Locked = true
    },
    [298] = {
        --- Inner Door 2
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 4165413875,
        Coordinates = vector3(1402.082, -2615.964, 49.82543),
        Heading = 94.999,
        Locked = true
    },
    [299] = {
        --- Inner Single Door
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 4165413875,
        Coordinates = vector3(1395.951, -2617.782, 49.8252),
        Heading = 275.0,
        Locked = true
    },
    [300] = {
        --- Inner Double Door 1
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 1438783233,
        Coordinates = vector3(1392.431, -2619.42, 49.8246),
        Heading = 94.897,
        Locked = true
    },
    [301] = {
        --- Inner Double Door 2
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 1438783233,
        Coordinates = vector3(1392.204, -2616.831, 49.8246),
        Heading = 275.086,
        Locked = true
    },
    [302] = {
        --- Garage Door
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 754917838,
        Coordinates = vector3(1375.376, -2607.757, 50.05686),
        Heading = nil,
        Locked = true
    },
    [303] = {
        --- Back Double Door 1
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 1438783233,
        Coordinates = vector3(1372.276, -2611.788, 49.82515),
        Heading = 94.999,
        Locked = true
    },
    [304] = {
        --- Back Double Door 2
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = 1438783233,
        Coordinates = vector3(1372.049, -2609.199, 49.82515),
        Heading = 275.0,
        Locked = true
    },
    [305] = {
        --- Vault Door
        Map = "K4MB1Bobcat",
        Zone = "K4MB1 Bobcat",
        Model = -1116507785,
        Coordinates = vector3(1378.8894042969, -2629.9367675781, 50.049026489258),
        Heading = 94.9,
        OpenHeading = 275.0,
        Locked = true
    },
    -- ## Gabz Bobcat Heist ## --
    [306] = {
        --- Right Main Door
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = -2023754432,
        Coordinates = vector3(914.786, -2120.547, 31.395),
        Heading = -95.11,
        Locked = true
    },
    [307] = {
        --- Left Main Door
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = -2023754432,
        Coordinates = vector3(914.559, -2123.138, 31.395),
        Heading = 85.0,
        Locked = true
    },
    [308] = {
        --- Office Door
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = -2023754432,
        Coordinates = vector3(908.440, -2121.276, 31.381),
        Heading = 85.0,
        Locked = true
    },
    [309] = {
        --- Inner Double Doors Left
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = 1438783233,
        Coordinates = vector3(904.914, -2119.686, 31.380),
        Heading = -95.0,
        Locked = true
    },
    [310] = {
        --- Inner Double Doors Right
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = 1438783233,
        Coordinates = vector3(904.687, -2122.276, 31.380),
        Heading = 85.0,
        Locked = true
    },
    [311] = {
        --- Garage Door
        Map = "GabzBobcat",
        Zone = "Gabz Bobcat",
        Model = 1438783233,
        Coordinates = vector3(889.914, -2107.781, 30.238),
        Heading = nil,
        Locked = true
    },
    -- ✦•······················•Casino Robberies•······················•✦
    -- ## K4MB1 Casino Robbery ##
    [312] = {
        --- Garage
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1081024910,
        Coordinates = vector3(936.79876708984, 2.0370280742645, 77.812423706055),
        Heading = nil,
        Locked = true
    },
    [313] = {
        --- Single Door
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 634417522,
        Coordinates = vector3(931.193359375, 32.758609771729, 81.267692565918),
        Heading = 148.0,
        Locked = true
    },
    [314] = {
        --- Inner Right Door
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 37530187,
        Coordinates = vector3(921.0094, 20.68193, 81.25546),
        Heading = 328.031,
        Locked = true
    },
    [315] = {
        --- Inner Left Door
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 37530187,
        Coordinates = vector3(922.7065, 19.62145, 81.25546),
        Heading = 148.0,
        Locked = true
    },
    [316] = {
        --- Inner Right Door 2
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 37530187,
        Coordinates = vector3(929.8862, 25.16949, 81.25546),
        Heading = 148.037,
        Locked = true
    },
    [317] = {
        --- Inner Left Door 2
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 37530187,
        Coordinates = vector3(928.191, 26.22882, 81.25546),
        Heading = 328.067,
        Locked = true
    },
    [318] = {
        --- Lower Door
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 634417522,
        Coordinates = vector3(939.2563, 27.42797, 78.95571),
        Heading = 57.897,
        Locked = true
    },
    [319] = {
        --- Garage to Guard Room
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 634417522,
        Coordinates = vector3(943.049, 23.70649, 78.94761),
        Heading = 58.040,
        Locked = true
    },
    [320] = {
        --- Garage Slider Right
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1929764584,
        Coordinates = vector3(946.4028, 11.87978, 77.79363),
        Heading = nil,
        Locked = true
    },
    [321] = {
        --- Garage Slider Left
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1929764584,
        Coordinates = vector3(941.4604, 14.96816, 77.79363),
        Heading = nil,
        Locked = true
    },
    [322] = {
        --- Elevator Right
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 87445183,
        Coordinates = vector3(951.1687, 13.30923, 77.84391),
        Heading = nil,
        Locked = true
    },
    [323] = {
        --- Elevator Left
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 87445183,
        Coordinates = vector3(953.4191, 16.91384, 77.84391),
        Heading = nil,
        Locked = true
    },
    [324] = {
        --- Guard to Vault
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 634417522,
        Coordinates = vector3(941.4492, 28.69982, 78.96188),
        Heading = 328.0,
        Locked = true
    },
    [325] = {
        --- Casino to Stairs
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 634417522,
        Coordinates = vector3(957.4836, 25.41841, 81.16417),
        Heading = 327.93,
        Locked = true
    },
    [326] = {
        --- Vault Glass Right
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1740884984,
        Coordinates = vector3(950.29, 32.33371, 73.07195),
        Heading = 238.0,
        Locked = true
    },
    [327] = {
        --- Vault Glass Left
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1740884984,
        Coordinates = vector3(951.4854, 34.24665, 73.07195),
        Heading = 57.999,
        Locked = true
    },
    [328] = {
        --- Vault Door
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -127348208,
        Coordinates = vector3(956.1699, 30.18544, 73.39164),
        Heading = 58.247,
        OpenHeading = 163.9,
        Locked = true
    },
    [329] = {
        --- Vault Cell
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 1671627351,
        Coordinates = vector3(957.6292, 30.40726, 73.15677),
        Heading = 237.826,
        OpenHeading = 133.65,
        Locked = true
    },
    [330] = {
        --- Small Vault
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = 1405979971,
        Coordinates = vector3(971.5598, 23.28996, 73.10324),
        Heading = 238.0,
        OpenHeading = 121.73,
        Locked = true
    },
    [331] = {
        --- Mini Safe
        Map = "K4MB1Casino",
        Zone = "Casino",
        Model = -1992154984,
        Coordinates = vector3(930.6054, 7.890648, 80.878),
        Heading = 147.99,
        OpenHeading = 277.74,
        Locked = true
    },
    -- ## MOLO Casino Robbery --
    [332] = {
        --- Cashier 1 Door
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 680601509,
        Coordinates = vector3(967.310, 6.566, 80.998),
        Heading = 327.123,
        Locked = true
    },
    [333] = {
        --- Cashier 2 Door
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 680601509,
        Coordinates = vector3(979.721, 26.429, 80.825),
        Heading = 321.60,
        Locked = true
    },
    [334] = {
        --- Double Door Right 1
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1266543998,
        Coordinates = vector3(941.4272, 55.4952, 76.04625),
        Heading = 327.98,
        Locked = true
    },
    [335] = {
        --- Double Door Left 1
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1266543998,
        Coordinates = vector3(943.6215, 54.12306, 76.04625),
        Heading = 147.98,
        Locked = true
    },
    [336] = {
        --- Double Door Right 2
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1266543998,
        Coordinates = vector3(934.5703, 44.54092, 76.0883),
        Heading = 327.98,
        Locked = true
    },
    [337] = {
        --- Double Door Left 2
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1266543998,
        Coordinates = vector3(936.775, 43.16229, 76.0883),
        Heading = 147.98,
        Locked = true
    },
    [338] = {
        --- Door To Stairs
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1266543998,
        Coordinates = vector3(929.029, 46.231, 76.049),
        Heading = 237.84,
        Locked = true
    },
    [339] = {
        --- Slider Right
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1857164650,
        Coordinates = vector3(921.8926, 50.60622, 70.88344),
        Heading = nil,
        Locked = true
    },
    [340] = {
        --- Slider Left
        Map = "MoloCasino",
        Zone = "Casino",
        Model = 1857164650,
        Coordinates = vector3(920.7323, 48.87393, 70.88344),
        Heading = nil,
        Locked = true
    },
    [341] = {
        --- Vault Door
        Map = "MoloCasino",
        Zone = "Casino",
        Model = -1520917551,
        Coordinates = vector3(915.185, 55.970, 72.441),
        Heading = 237.98,
        OpenHeading = 38.56,
        Locked = true
    },
    -- ✦•······················•Other Robberies•······················•✦
    -- ## Molo Ammunation Robbery --
    [342] = {
        --- Main Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 1",
        Model = -2125024355,
        Coordinates = vector3(13.39828, -1110.284, 28.8038),
        Heading = nil,
        Locked = true
    },
    [343] = {
        --- Second Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 1",
        Model = -2125024355,
        Coordinates = vector3(22.97718, -1102.337, 28.77193),
        Heading = nil,
        Locked = true
    },
    [344] = {
        --- Third Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 1",
        Model = -2125024355,
        Coordinates = vector3(18.59882, -1100.659, 23.42363),
        Heading = nil,
        Locked = true
    },
    [345] = {
        --- Fourth Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 1",
        Model = -2125024355,
        Coordinates = vector3(18.64436, -1112.886, 23.41875),
        Heading = nil,
        Locked = true
    },
    [346] = {
        --- Fifth Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 1",
        Model = -2125024355,
        Coordinates = vector3(16.83496, -1117.195, 23.41875),
        Heading = nil,
        Locked = true
    },
    [347] = {
        --- Ammo 2 Main Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 2",
        Model = -2125024355,
        Coordinates = vector3(817.1796, -2151.352, 28.60809),
        Heading = nil,
        Locked = true
    },
    [348] = {
        --- Ammo 2 Second Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 2",
        Model = -2125024355,
        Coordinates = vector3(810.9099, -2162.108, 28.57306),
        Heading = nil,
        Locked = true
    },
    [349] = {
        --- Ammo 2 Third Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 2",
        Model = -2125024355,
        Coordinates = vector3(815.5983, -2162.178, 23.22627),
        Heading = nil,
        Locked = true
    },
    [350] = {
        --- Ammo 2 Fourth Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 2",
        Model = -2125024355,
        Coordinates = vector3(811.3558, -2150.712, 23.21952),
        Heading = nil,
        Locked = true
    },
    [351] = {
        --- Ammo 2 Fifth Slider
        Map = "MoloAmmunation",
        Zone = "Ammunation 2",
        Model = -2125024355,
        Coordinates = vector3(811.5734, -2146.044, 23.21952),
        Heading = nil,
        Locked = true
    },
    -- ## MXC Branches robbery --
    [352] = {
        --- Grapeseed Door
        Map = "MXCBranches",
        Zone = "BC Branches Grapeseed",
        Model = -101507800,
        Coordinates = vector3(1689.406, 4857.751, 42.34183),
        Heading = 278.315,
        Locked = true
    },
    [353] = {
        --- Grapeseed Vault
        Map = "MXCBranches",
        Zone = "BC Branches Grapeseed",
        Model = -1185205679,
        Coordinates = vector3(1695.996, 4852.542, 42.36007),
        Heading = 8.007,
        OpenHeading = 117.335,
        Locked = true
    },
    [354] = {
        --- Grapeseed Second Door
        Map = "MXCBranches",
        Zone = "BC Branches Grapeseed",
        Model = 125089835,
        Coordinates = vector3(1692.507, 4850.973, 42.24558),
        Heading = 277.946,
        Locked = true
    },
    [355] = {
        --- Sandy Door
        Map = "MXCBranches",
        Zone = "BC Branches Sandy",
        Model = -101507800,
        Coordinates = vector3(1698.057, 3783.170, 35.004),
        Heading = 34.060,
        Locked = true
    },
    [356] = {
        --- Sandy Vault
        Map = "MXCBranches",
        Zone = "BC Branches Sandy",
        Model = -1185205679,
        Coordinates = vector3(1699.851, 3791.377, 35.023),
        Heading = 124.0,
        OpenHeading = 230.334,
        Locked = true
    },
    [357] = {
        --- Sandy Second Door
        Map = "MXCBranches",
        Zone = "BC Branches Sandy",
        Model = 125089835,
        Coordinates = vector3(1702.791, 3788.928, 34.908),
        Heading = 33.376,
        Locked = true
    },
    [358] = {
        --- Palomino Door
        Map = "MXCBranches",
        Zone = "BC Branches Paleto",
        Model = -101507800,
        Coordinates = vector3(2552.792, 403.900, 108.722),
        Heading = 89.0,
        Locked = true
    },
    [359] = {
        --- Palomino Vault
        Map = "MXCBranches",
        Zone = "BC Branches Paleto",
        Model = -1185205679,
        Coordinates = vector3(2547.098, 410.077, 108.740),
        Heading = 179.015,
        OpenHeading = 289.176,
        Locked = true
    },
    [360] = {
        --- Palomino Second Door
        Map = "MXCBranches",
        Zone = "BC Branches Paleto",
        Model = 125089835,
        Coordinates = vector3(2550.790, 411.080, 108.626),
        Heading = 89.0,
        Locked = true
    },
    [361] = {
        --- Chumash Door
        Map = "MXCBranches",
        Zone = "BC Branches Chumash",
        Model = -101507800,
        Coordinates = vector3(-3151.031, 1131.022, 20.992),
        Heading = 65.787,
        Locked = true
    },
    [362] = {
        --- Chumash Vault
        Map = "MXCBranches",
        Zone = "BC Branches Chumash",
        Model = -1185205679,
        Coordinates = vector3(-3153.832, 1138.942, 21.010),
        Heading = 155.651,
        OpenHeading = 265.229,
        Locked = true
    },
    [363] = {
        --- Chumash Second Door
        Map = "MXCBranches",
        Zone = "BC Branches Chumash",
        Model = 125089835,
        Coordinates = vector3(-3150.043, 1138.410, 20.896),
        Heading = 65.844,
        Locked = true
    },
    [364] = {
        --- Route68 Door
        Map = "MXCBranches",
        Zone = "BC Branches Route68",
        Model = -101507800,
        Coordinates = vector3(581.018, 2673.116, 42.122),
        Heading = -171.965,
        Locked = true
    },
    [365] = {
        --- Route68 Vault
        Map = "MXCBranches",
        Zone = "BC Branches Route68",
        Model = -1185205679,
        Coordinates = vector3(575.808, 2666.527, 42.140),
        Heading = 357.542,
        OpenHeading = 21.098,
        Locked = true
    },
    [366] = {
        --- Route68 Second Door
        Map = "MXCBranches",
        Zone = "BC Branches Route68",
        Model = 125089835,
        Coordinates = vector3(574.240, 2670.016, 42.026),
        Heading = -172.0,
        Locked = true
    },
    -- ## Merryweather Heist ## --
    [367] = {
        --- Garage Door
        Map = "MerryweatherHQHeist",
        Zone = "Merryweather HQ",
        Model = -2076929163,
        Coordinates = vector3(936.1826, -1490.1329, 30.298),
        Heading = nil,
        Locked = true
    },
    [368] = {
        --- Garage Door
        Map = "MerryweatherHQHeist",
        Zone = "Merryweather HQ",
        Model = -2076929163,
        Coordinates = vector3(943.3367, -1490.0801, 30.2981),
        Heading = nil,
        Locked = true
    },
    [369] = {
        --- Door
        Map = "MerryweatherHQHeist",
        Zone = "Merryweather HQ",
        Model = 1052098579,
        Coordinates = vector3(939.03, -1489.57, 30.24),
        Heading = 0.0,
        Locked = true
    },
    -- ## K4MB1 Art Gallery Heist ## --
    [370] = {
        --- Main Right
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = 110411286,
        Coordinates = vector3(11.04154, 147.6955, 93.91224),
        Heading = 69.750,
        Locked = true
    },
    [371] = {
        --- Main Left
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = 110411286,
        Coordinates = vector3(11.93743, 150.1374, 93.91224),
        Heading = 249.765,
        Locked = true
    },
    [372] = {
        --- Slider Right
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = -1726883306,
        Coordinates = vector3(17.19212, 145.4035, 92.79331),
        Heading = nil,
        Locked = true
    },
    [373] = {
        --- Slider Left
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = -1726883306,
        Coordinates = vector3(18.09389, 147.8586, 92.79331),
        Heading = nil,
        Locked = true
    },
    [374] = {
        --- Cell Right
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = -1508355822,
        Coordinates = vector3(33.83084, 135.0609, 93.94281),
        Heading = 340.112,
        Locked = true
    },
    [375] = {
        --- Cell Left
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = -1508355822,
        Coordinates = vector3(37.47181, 144.9566, 93.91935),
        Heading = 340.112,
        Locked = true
    },
    [376] = {
        --- Office Right
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = 110411286,
        Coordinates = vector3(21.22908, 156.5222, 93.91043),
        Heading = 249.796,
        Locked = true
    },
    [377] = {
        --- Office Left
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = 110411286,
        Coordinates = vector3(20.33793, 154.0804, 93.91622),
        Heading = 70.796,
        Locked = true
    },
    [378] = {
        --- Main Vault
        Map = "K4MB1ArtGallery",
        Zone = "Art Gallery",
        Model = -660779536,
        Coordinates = vector3(14.76239, 138.72, 93.98164),
        Heading = 69.832,
        OpenHeading = 173.939,
        Locked = true
    },
    -- ## K4MB1 Maze Bank Robbery ## --
    [379] = {
        --- Garage Door
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = -1521424759,
        Coordinates = vector3(-1416.558, -478.5776, 34.82399),
        Heading = nil,
        Locked = true
    },
    [380] = {
        --- Slide Door Right
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1713143427,
        Coordinates = vector3(-1374.885, -480.7227, 32.20386),
        Heading = nil,
        Locked = true
    },
    [381] = {
        --- Slide Door Left
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1713143427,
        Coordinates = vector3(-1375.273, -478.138, 32.20586),
        Heading = nil,
        Locked = true
    },
    [382] = {
        --- Cell Door
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1592277678,
        Coordinates = vector3(-1372.822, -478.4039, 33.34608),
        Heading = 99.022,
        Locked = true
    },
    [383] = {
        --- Glass Double Right
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1132595229,
        Coordinates = vector3(-1368.889, -482.0516, 33.45769),
        Heading = 188.41,
        Locked = true
    },
    [384] = {
        --- Glass Double Left
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1132595229,
        Coordinates = vector3(-1366.661, -481.6991, 33.45769),
        Heading = 9.48,
        Locked = true
    },
    [385] = {
        --- Office Right
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 468486142,
        Coordinates = vector3(-1360.635, -495.0457, 32.16894),
        Heading = nil,
        Locked = true
    },
    [386] = {
        --- Office Left
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 468486142,
        Coordinates = vector3(-1361.686, -488.284, 32.172),
        Heading = nil,
        Locked = true
    },
    [387] = {
        --- Inner Single
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 763341604,
        Coordinates = vector3(-1360.2803955078, -499.36904907227, 33.360599517822),
        Heading = 279.34,
        Locked = true
    },
    [388] = {
        --- Rear Entrance
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 763341604,
        Coordinates = vector3(-1348.693, -474.669, 33.830),
        Heading = 126.0,
        Locked = true
    },
    [389] = {
        --- Large Vault
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = 1691349984,
        Coordinates = vector3(-1368.871, -475.859, 33.757),
        Heading = -170.95,
        OpenHeading = 322.87,
        Locked = true
    },
    [390] = {
        --- Right Small
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = -1800283608,
        Coordinates = vector3(-1363.685, -466.0654, 33.42692),
        Heading = 278.54,
        Locked = true
    },
    [391] = {
        --- Left Small
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = -1800283608,
        Coordinates = vector3(-1374.476, -469.4482, 33.44666),
        Heading = 98.47,
        Locked = true
    },
    [392] = {
        --- Mini Safe Right
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = -1992154984,
        Coordinates = vector3(-1356.131, -492.050, 32.957),
        Heading = -81.30,
        OpenHeading = 46.72,
        Locked = true
    },
    [393] = {
        --- Mini Safe Left
        Map = "K4MB1MazeBank",
        Zone = "Maze Bank",
        Model = -1992154984,
        Coordinates = vector3(-1357.075, -485.936, 32.959),
        Heading = -81.30,
        OpenHeading = 46.72,
        Locked = true
    },
    -- ## K4MB1 Underground Heist ## --
    [394] = {
        --- Vault Door
        Map = "K4MB1UnderGround",
        Zone = "Underground Heist Location",
        Model = 961976194,
        Coordinates = vector3(940.97033691406, -95.801216125488, 26.481204986572),
        Heading = 306.9,
        OpenHeading = 160.0,
        Locked = true
    },
    [395] = {
        --- Slide Door Left
        Map = "K4MB1UnderGround",
        Zone = "Underground Heist Location",
        Model = 2099085616,
        Coordinates = vector3(948.6918, -108.1124, 24.79509),
        Heading = 36.929,
        Locked = true
    },
    [396] = {
        --- Slide Door Right
        Map = "K4MB1UnderGround",
        Zone = "Underground Heist Location",
        Model = 2099085616,
        Coordinates = vector3(946.5952, -109.6847, 24.79509),
        Heading = 216.839,
        Locked = true
    },
    -- ## Roxwood Bank # 1 --
    [397] = {
        Map = "Roxwood", -- DTofficeCoords
        Zone = "Roxwood Banks",
        Model = 757185140,
        Coordinates = vector3(-474.657, 7436.872, 8.456),
        Heading = 1.54,
        Locked = true
    },
    [398] = {
        Map = "Roxwood", -- DToCashierCoords
        Zone = "Roxwood Banks",
        Model = 757185140,
        Coordinates = vector3(-479.859, 7433.479, 8.454),
        Heading = 270.01,
        Locked = true
    },
    [399] = {
        Map = "Roxwood", -- DToMofficeCoords
        Zone = "Roxwood Banks",
        Model = 757185140,
        Coordinates = vector3(-482.214, 7449.627, 8.454),
        Heading = 359.90,
        Locked = true
    },
    [400] = {
        Map = "Roxwood", -- DToVaultCoords
        Zone = "Roxwood Banks",
        Model = 757185140,
        Coordinates = vector3(-475.758, 7435.418, 8.457),
        Heading = 90.113,
        Locked = true
    },
    [401] = {
        Map = "Roxwood", -- VDoorCoords
        Zone = "Roxwood Banks",
        Model = 2134657899,
        Coordinates = vector3(-486.9050, 7428.2368, 5.2728),
        Heading = 89.99,
        OpenHeading = 355.25,
        Locked = true
    },
    -- ✦•······················•Kiiya Route 68 Bank Robbery•······················•✦
    [402] = {
        --- R68 Garage
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = -1077196394,
        Coordinates = vector3(1007.830, 2659.042, 40.461),
        Heading = nil,
        Locked = true
    },
    [403] = {
        --- R68 Garage Door Right
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = -43618751,
        Coordinates = vector3(1001.19, 2644.355, 39.86685),
        Heading = 89.99,
        Locked = true
    },
    [404] = {
        --- R68 Garage Door Left
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = -43618751,
        Coordinates = vector3(1001.19, 2646.935, 39.86685),
        Heading = 270.04,
        Locked = true
    },
    [405] = {
        --- R68 To Garage
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = -43618751,
        Coordinates = vector3(995.2109, 2647.614, 39.85857),
        Heading = 0.089,
        Locked = true
    },
    [406] = {
        --- R68 To Vault
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 849926341,
        Coordinates = vector3(979.7412, 2652.174, 39.86833),
        Heading = 270.0,
        Locked = true
    },
    [407] = {
        --- R68 To Manager
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 849926341,
        Coordinates = vector3(975.372, 2650.336, 39.868),
        Heading = 179.99,
        Locked = true
    },
    [408] = {
        --- R68 Cell Door 1
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 1249337532,
        Coordinates = vector3(971.5209, 2648.225, 39.88058),
        Heading = 0.05,
        Locked = true
    },
    [409] = {
        --- R68 Vault Door
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 862797247,
        Coordinates = vector3(967.9645, 2644.764, 39.88051),
        Heading = 89.67,
        OpenHeading = 342.294,
        Locked = true
    },
    [410] = {
        --- R68 Cell Door 2
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 1309269072,
        Coordinates = vector3(963.816, 2646.985, 40.046),
        Heading = -0.777,
        Locked = true
    },
    [411] = {
        --- R68 Cell Door 3
        Map = "KiiyaRoute68",
        Zone = "Kiiya Route 68",
        Model = 1249337532,
        Coordinates = vector3(965.017, 2653.786, 39.881),
        Heading = 360.0,
        Locked = true
    },
    -- ## Roxwood Bank # 2 --
    [412] = {
        Map = "Roxwood2", -- CellDoor
        Zone = "Roxwood Banks2",
        Model = -222270721,
        Coordinates = vector3(-2823.4953613281, 6220.2294921875, 9.9183988571167),
        Heading = 200.15,
        Locked = true
    },
    [413] = {
        Map = "Roxwood2", -- Vaultdoor
        Zone = "Roxwood Banks2",
        Model = 961976194,
        Coordinates = vector3(-2840.893, 6224.916, 3.890),
        Heading = 108.910,
        OpenHeading = 353.63,
        Locked = true
    },
        -- ## Kivo Fleeca Robbery --
    -- legion fleeca
    [414] = {
        Map = "KivoFleeca", -- Legion Door to vault
        Zone = "Legion Fleeca Bank",
        Model = -1514036087,
        Coordinates = vector3(146.095, -1046.366, 28.342),
        Heading = nil,
        Locked = true
    },
    [415] = {
        Map = "KivoFleeca", -- Legion Vault door
        Zone = "Legion Fleeca Bank",
        Model = -67770993,
        Coordinates = vector3(146.562, -1049.440, 29.453),
        Heading = 69.97,
        OpenHeading = 163.52,
        Locked = true
    },
    [416] = {
        Map = "KivoFleeca", -- Legion Celldoor 1
        Zone = "Legion Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(149.297, -1051.219, 29.687),
        Heading = 160.197,
        Locked = true
    },
    [417] = {
        Map = "KivoFleeca", -- Legion CellDoor 2
        Zone = "Legion Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(146.039, -1051.461, 29.687),
        Heading = -109.752,
        Locked = true
    },
    -- hawick fleeca
    [418] = {
        Map = "KivoFleeca", -- Hawick door to vault
        Zone = "Hawick Fleeca Bank 1",
        Model = -1514036087,
        Coordinates = vector3(310.416, -284.745, 53.136),
        Heading = nil,
        Locked = true
    },
    [419] = {
        Map = "KivoFleeca", -- Hawick Vault door
        Zone = "Hawick Fleeca Bank 1",
        Model = -67770993,
        Coordinates = vector3(310.886, -287.817, 54.243),
        Heading = 70.0,
        OpenHeading = 163.67,
        Locked = true
    },
    [420] = {
        Map = "KivoFleeca", -- Hawick Celldoor 1
        Zone = "Hawick Fleeca Bank 1",
        Model = -1884597839,
        Coordinates = vector3(313.621, -289.596, 54.478),
        Heading = 160.0,
        Locked = true
    },
    [421] = {
        Map = "KivoFleeca", -- Hawick Celldoor 2
        Zone = "Hawick Fleeca Bank 1",
        Model = -1884597839,
        Coordinates = vector3(310.362, -289.838, 54.478),
        Heading = -110.000,
        Locked = true
    },
    -- hawick 2
    [422] = {
        Map = "KivoFleeca", -- Hawick2 Door to vault
        Zone = "Hawick Fleeca Bank 2",
        Model = -1514036087,
        Coordinates = vector3(-354.638, -55.601, 48.019),
        Heading = nil,
        Locked = true
    },
    [423] = {
        Map = "KivoFleeca", -- Hawick2 Vault door
        Zone = "Hawick Fleeca Bank 2",
        Model = -67770993,
        Coordinates = vector3(-354.118, -58.666, 49.128),
        Heading = 71.061,
        OpenHeading = 165.70,
        Locked = true
    },
    [424] = {
        Map = "KivoFleeca", -- Hawick2 Celldoor1
        Zone = "Hawick Fleeca Bank 2",
        Model = -1884597839,
        Coordinates = vector3(-351.352, -60.397, 49.363),
        Heading = 161.062,
        Locked = true
    },
    [425] = {
        Map = "KivoFleeca", -- Hawick2 Celldoor2
        Zone = "Hawick Fleeca Bank 2",
        Model = -1884597839,
        Coordinates = vector3(-354.606, -60.696, 49.363),
        Heading = -109.032,
        Locked = true
    },
    -- del perro blvrd
    [426] = {
        Map = "KivoFleeca", -- Del Perro Door to vault
        Zone = "Del Perro Fleeca Bank",
        Model = -1514036087,
        Coordinates = vector3(-1209.379, -338.025, 36.778),
        Heading = nil,
        Locked = true
    },
    [427] = {
        Map = "KivoFleeca", -- Del perro Vault door
        Zone = "Del Perro Fleeca Bank",
        Model = -67770993,
        Coordinates = vector3(-1208.547, -339.086, 37.884),
        Heading = 117.000,
        OpenHeading = 211.02,
        Locked = true
    },
    [428] = {
        Map = "KivoFleeca", -- Del Perro Celldoor 1
        Zone = "Del Perro Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(-1205.380, -338.299, 38.119),
        Heading = -153.000,
        Locked = true
    },
    [429] = {
        Map = "KivoFleeca", -- Del Perro Celldoor 2
        Zone = "Del Perro Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(-1207.426, -340.847, 38.119),
        Heading = -63.000,
        Locked = true
    },
    -- great ocean hwy
    [430] = {
        Map = "KivoFleeca", --  Ocean Highway Door to vault
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1514036087,
        Coordinates = vector3(-2956.057, 481.090, 14.674),
        Heading = nil,
        Locked = true
    },
    [431] = {
        Map = "KivoFleeca", -- Ocean Highway Vault Door
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -67770993,
        Coordinates = vector3(-2953.278, 482.483, 15.785),
        Heading = 177.929,
        OpenHeading = 273.457,
        Locked = true
    },
    [432] = {
        Map = "KivoFleeca", -- Ocean Highway CellDoor 1
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(-2952.432, 485.635, 16.020),
        Heading = -92.000,
        Locked = true
    },
    [433] = {
        Map = "KivoFleeca", -- Ocean Highway CellDoor 2
        Zone = "Great Ocean Highway Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(-2951.195, 482.610, 16.020),
        Heading = -2.000,
        Locked = true
    },
    -- sandy fleeca
    [434] = {
        Map = "KivoFleeca", -- Sandy Door To Vault
        Zone = "Sandy Fleeca Bank",
        Model = -1514036087,
        Coordinates = vector3(1176.682, 2713.375, 37.133),
        Heading = nil,
        Locked = true
    },
    [435] = {
        Map = "KivoFleeca", -- Sandy Vault Door
        Zone = "Sandy Fleeca Bank",
        Model = -67770993,
        Coordinates = vector3(1175.192, 2716.101, 38.242),
        Heading = -90.000,
        OpenHeading = 1.76,
        Locked = true
    },
    [436] = {
        Map = "KivoFleeca", -- Sandy CellDoor 1
        Zone = "Sandy Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(1172.013, 2716.837, 38.477),
        Heading = 0.0,
        Locked = true
    },
    [437] = {
        Map = "KivoFleeca", -- Sandy CellDoor 2
        Zone = "Sandy Fleeca Bank",
        Model = -1884597839,
        Coordinates = vector3(1174.993, 2718.179, 38.477),
        Heading = 90.019,
        Locked = true
    },
    -- ## NPO Small Jewlery --
    [438] = {
        Map = "NPOSmalljewels", -- Entrance Left Door 1 (Left)
        Zone = "NpoJewelry",
        Model = 638216879,
        Coordinates = vector3(-519.264, -1224.770, 18.809),
        Heading = 155.301,
        Locked = true
    },
    [439] = {
        Map = "NPOSmalljewels", -- Entrance Right Door 2 (Left)
        Zone = "NpoJewelry",
        Model = 916851345,
        Coordinates = vector3(-521.239, -1223.842, 18.806),
        Heading = -25.232,
        Locked = true
    },
    [440] = {
        Map = "NPOSmalljewels", -- Entrance Left Door 1 (Right)
        Zone = "NpoJewelry",
        Model = 638216879,
        Coordinates = vector3(-537.484, -1218.434, 18.293),
        Heading = -159.903,
        Locked = true
    },
    [441] = {
        Map = "NPOSmalljewels", -- Entrance Right Door 2 (Right)
        Zone = "NpoJewelry",
        Model = 916851345,
        Coordinates = vector3(-539.536, -1219.175, 18.292),
        Heading = 20.102,
        Locked = true
    },
    [442] = {
        Map = "NPOSmalljewels", -- Door To Managers Office
        Zone = "NpoJewelry",
        Model = -551608542,
        Coordinates = vector3(-543.768, -1226.945, 18.640),
        Heading = -25.267,
        Locked = true
    },
    [443] = {
        Map = "NPOSmalljewels", -- Managers Door
        Zone = "NpoJewelry",
        Model = -551608542,
        Coordinates = vector3(-532.987, -1234.011, 18.277),
        Heading = -114.962,
        Locked = true
    },
    [444] = {
        Map = "NPOSmalljewels", -- Vault Door
        Zone = "NpoJewelry",
        Model = 1860212178,
        Coordinates = vector3(-535.832, -1235.290, 18.277),
        Heading = -25.508,
        Locked = true
    },
    [445] = {
        Map = "NPOSmalljewels", -- Back Door
        Zone = "NpoJewelry",
        Model = -311575617,
        Coordinates = vector3(-540.516, -1235.710, 18.277),
        Heading = 65.276,
        Locked = true
    },
}
