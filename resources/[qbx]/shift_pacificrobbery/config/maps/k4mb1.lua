-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
--[[
    THIS CONFIG FILE IS PURELY FOR THE K4MB1 MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.K4MB1 = {
    start = {
        door = {
            model = -222270721,
            coords = vector3(256.9607, 220.3147, 106.2852),
        },
        requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
            { item = 'WEAPON_SWITCHBLADE',  label = 'Switchblade',   amount = 1, remove = false },
            { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
            { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 4, remove = false },
            { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 6, remove = false },
            { item = 'usb_stick',           label = 'USB Stick',     amount = 1, remove = false },
            { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
        },
    },
    -- Loot under here is started when the robbery is started, we recommend putting the loot in the doors below, to prevent hackers to exploit.
    -- Unless there is no specific door for the loot, the loot will be set in here
    startLoot = {
        trollies = {},
        lockers = {},
        paintings = {},
        displays = {},
    },
    -- Loot is mostly setupped within the doors below, so it spawns when a door has been opened, in order to prevent hackers from exploiting.
    lockedDoors = {
        entranceDoor = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(257.40, 220.20, 106.35),
                rotation = vector3(0.0, 0.0, 336.48),
            }
        },
        stairsDoor = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(261.75, 221.420, 106.35),
                rotation = vector3(0.0, 0.0, 255.48),
            }
        },
        vaultDoor = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(252.95, 220.70, 101.76),
                rotation = vector3(0.0, 0.0, 160.0),
            }
        },
        vaultDoor2 = {
            action = 'thermite',
            requiredItems = {
                { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for thermite
                coords = vector3(261.65, 215.60, 101.76),
                rotation = vector3(0.0, 0.0, 252.0),
            }
        },
    },
    cellDoors = { -- Only possible action type for cell doors is c4 due to the map
        doorOne = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = { -- Scene settings are required for c4
                coords = vector3(264.409, 254.055, 101.801),
                rotation = vector3(0.0, 0.0, 250.0),
            }
        },
        doorTwo = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(262.399, 248.455, 101.801),
                rotation = vector3(0.0, 0.0, 250.0),
            }
        },
        doorThree = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(260.399, 242.955, 101.801),
                rotation = vector3(0.0, 0.0, 250.0),
            }
        },
        doorFour = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(255.205, 244.726, 101.801),
                rotation = vector3(0.0, 0.0, 70.0),
            }
        },
        doorFive = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(257.205, 250.276, 101.801),
                rotation = vector3(0.0, 0.0, 70.0),
            }
        },
        doorSix = {
            requiredItems = {
                { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
            },
            scene = {
                coords = vector3(259.225, 255.886, 101.801),
                rotation = vector3(0.0, 0.0, 70.0),
            }
        },
    },
    automaticDoors = {
        extendedDoor = {
            action = 'usb',
            requiredItems = {
                { item = 'usb_stick', label = 'USB Stick', amount = 1, remove = false },
            },
            lockers = {
                {
                    coords = vector3(262.164, 236.037, 102.15),
                    rotation = vector3(0.0, 0.0, -105.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'platinum_bar', label = 'Platinum Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(261.555, 234.402, 101.877),
                    rotation = vector3(0.0, 0.0, -105.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'platinum_bar', label = 'Platinum Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(259.857, 233.644, 102.159),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'platinum_bar', label = 'Platinum Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(257.398, 234.538, 101.889),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'platinum_bar', label = 'Platinum Bar', min = 0, max = 2 },
                        }
                    }
                },
            },
            trollies = {
                {
                    model = 'imp_prop_impexp_coke_trolly',
                    coords = vector3(259.4634, 236.4119, 100.6835),
                    heading = 200.0,
                    rewards = {
                        items = {
                            { item = 'platinum_bar', label = 'Platinum Bar', min = 10, max = 25 },
                        }
                    }
                },
            }
        },
        vaultDoor = {
            action = 'usb',
            requiredItems = {
                { item = 'usb_stick', label = 'USB Stick', amount = 1, remove = false },
            },
            paintings = { -- Paintings gets spawned when this door is opened
                {
                    model = 'h4_prop_h4_painting_01e',
                    coords = vector3(267.025, 259.545, 101.853),
                    heading = 250.0,
                    requiredItems = {
                        { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                    },
                    rewards = {
                        items = {
                            { item = 'van_gogh', label = 'Van Gogh', min = 1, max = 1 },
                        }
                    },
                    scene = { -- Scene settings are required for stealing paintings
                        coords = vector3(266.575, 259.565, 101.663),
                        rotation = vector3(0.0, 0.0, 250.0),
                    }
                },
                {
                    model = 'h4_prop_h4_painting_01f',
                    coords = vector3(260.842, 261.932, 101.853),
                    heading = 70.85,
                    requiredItems = {
                        { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                    },
                    rewards = {
                        items = {
                            { item = 'rembrandt', label = 'Rembrandt', min = 1, max = 1 },
                        }
                    },
                    scene = {
                        coords = vector3(261.302, 261.792, 101.663),
                        rotation = vector3(0.0, 0.0, 70.0),
                    }
                },
            },
            displays = {                                                 -- Displays gets spawned when this door is opened
                {
                    glassCoords = vector3(263.0253, 261.0523, 100.6837), -- Coords for the glass
                    glassHeading = 340.0,                                -- Heading for the glass
                    valuables = {                                        -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                        {
                            model = 'h4_prop_h4_diamond_01a',
                            heading = -53.06,                            -- Heading for the valuable
                            displayRotation = vector3(360.0, 0.0, 70.0), -- Rotation for the display
                            rewards = {
                                items = {
                                    { item = 'ruby_diamond', label = 'Ruby Diamond', min = 1, max = 1 },
                                }
                            },
                        },
                        {
                            model = 'h4_prop_h4_necklace_01a',
                            heading = 340.06,                             -- Heading for the valuable
                            displayRotation = vector3(360.0, 0.0, 340.0), -- Rotation for the display
                            rewards = {
                                items = {
                                    { item = 'diamond_necklace', label = 'Diamond Necklace', min = 1, max = 1 },
                                }
                            },
                        },
                    },
                    requiredItems = {
                        { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                    },
                },
                {
                    glassCoords = vector3(264.8809, 260.3899, 100.6837), -- Coords for the glass
                    glassHeading = 340.0,                                -- Heading for the glass
                    valuables = {                                        -- It takes a random valuable out of this list, if you always want it to be 1, just remove the others
                        {
                            model = 'h4_prop_h4_t_bottle_02a',
                            heading = 340.06,
                            rewards = {
                                items = {
                                    { item = 'antique_bottle', label = 'Antique Bottle', min = 1, max = 1 },
                                }
                            },
                        },
                        {
                            model = 'vw_prop_vw_pogo_gold_01a',
                            heading = 340.06,
                            rewards = {
                                items = {
                                    { item = 'gold_monkey', label = 'Gold Monkey', min = 1, max = 1 },
                                }
                            },
                        },
                        {
                            model = 'h4_prop_h4_art_pant_01a',
                            heading = -53.06,
                            rewards = {
                                items = {
                                    { item = 'lapis_panther', label = 'Lapis Panther', min = 1, max = 1 },
                                }
                            },
                        },
                    },
                    requiredItems = {
                        { item = 'WEAPON_SWITCHBLADE', label = 'Switchblade', amount = 1, remove = false },
                    },
                }
            },
        },
    },
    vaults = {
        mainVault = {
            action = 'laptop',
            requiredItems = {
                { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
            },
            lockers = {
                {
                    coords = vector3(258.267, 213.848, 101.883),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(256.597, 214.445, 101.82),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(257.468, 214.128, 102.11),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(260.107, 213.167, 101.917),
                    rotation = vector3(0.0, 0.0, 160.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(259.682, 218.327, 101.883),
                    rotation = vector3(0.0, 0.0, 350.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(258.196, 218.858, 102.102),
                    rotation = vector3(0.0, 0.0, 350.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(259.095, 218.53, 102.311),
                    rotation = vector3(0.0, 0.0, 350.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
                {
                    coords = vector3(261.318, 217.721, 102.102),
                    rotation = vector3(0.0, 0.0, 350.0),
                    requiredItems = {
                        { item = 'drill', label = 'Drill', amount = 1, remove = false },
                    },
                    rewards = {
                        money = { type = 'bank', min = 0, max = 5000 },
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 0, max = 2 },
                        }
                    }
                },
            },
            stacks = { -- Stacks gets spawned when this door is opened
                {
                    model = 'h4_prop_h4_cash_stack_01a',
                    coords = vector3(264.265, 213.735, 101.531),
                    heading = 250.0,
                    rewards = {
                        money = { type = 'bank', min = 10000, max = 25000 },
                    }
                },
            },
            trollies = { -- Trollies gets spawned when this door is opened
                {
                    model = 'ch_prop_ch_cash_trolly_01b',
                    coords = vector3(255.6992, 219.0216, 100.6833),
                    heading = 157.0,
                    rewards = {
                        money = { type = 'bank', min = 10000, max = 25000 },
                    }
                },
                {
                    model = 'ch_prop_gold_trolly_01a',
                    coords = vector3(254.8448, 216.0726, 100.6833),
                    heading = 340.0,
                    rewards = {
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                        }
                    }
                },
            },
        },
        extendedVault = {
            action = 'drill',
            requiredItems = {
                { item = 'drill', label = 'Drill', amount = 1, remove = false },
            },
            scene = { -- Scene settings are required for drilling
                coords = vector3(257.35, 240.312, 102.0),
                rotation = vector3(0.0, 0.0, 340.0)
            },
            stacks = {
                {
                    model = 'h4_prop_h4_cash_stack_01a',
                    coords = vector3(265.812, 241.233, 101.581),
                    heading = 250.0,
                    rewards = {
                        money = { type = 'bank', min = 10000, max = 25000 },
                    }
                },
                {
                    model = 'h4_prop_h4_cash_stack_01a',
                    coords = vector3(268.112, 247.533, 101.581),
                    heading = 250.0,
                    rewards = {
                        money = { type = 'bank', min = 10000, max = 25000 },
                    }
                },
                {
                    model = 'h4_prop_h4_cash_stack_01a',
                    coords = vector3(254.062, 258.454, 101.581),
                    heading = 70.0,
                    rewards = {
                        money = { type = 'bank', min = 10000, max = 25000 },
                    }
                },
                {
                    model = 'h4_prop_h4_gold_stack_01a',
                    coords = vector3(250.019, 247.602, 101.581),
                    heading = 70.0,
                    rewards = {
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                        }
                    }
                },
                {
                    model = 'h4_prop_h4_gold_stack_01a',
                    coords = vector3(251.988, 252.979, 101.581),
                    heading = 70.0,
                    rewards = {
                        items = {
                            { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                        }
                    }
                },
            },
            trollies = { -- Trollies gets spawned when this door is opened
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(266.334, 255.849, 101.691),
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                    skipSpawn = true, -- Skip the spawn of this trolley (because trolly already exists on the coords)
                },
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(269.230, 254.744, 101.691),
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(268.085, 251.274, 101.723),
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                    skipSpawn = true,
                },
                {
                    model = 'ch_prop_diamond_trolly_01c',
                    coords = vector3(266.076, 252.015, 101.691),
                    rewards = {
                        items = {
                            { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                        }
                    },
                    skipSpawn = true,
                },
            }
        }
    },
    laserZones = { -- Uses mka_lasers
        {
            deactivate = vector3(244.3508, 230.5322, 106.2162),
            lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                {
                    vector3(251.626, 225.372, 104.628),
                    { vector3(257.451, 228.145, 100.683),      vector3(260.808, 227.235, 100.683), vector3(263.425, 225.924, 100.683), vector3(264.46, 223.304, 101.956), vector3(261.635, 223.514, 100.683), vector3(256.143, 224.341, 100.876), vector3(254.045, 228.102, 100.683), vector3(255.795, 228.191, 100.683) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 },   randomTargetSelection = false,      name = "bank_laser_1" }
                },
                {
                    vector3(270.204, 223.946, 108.375),
                    { vector3(262.387, 222.073, 100.683),      vector3(261.455, 219.489, 108.637), vector3(267.073, 218.929, 103.883), vector3(268.685, 223.056, 102.483), vector3(263.563, 225.777, 100.683), vector3(260.358, 225.322, 100.683) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 },   randomTargetSelection = false,      name = "bank_laser_2" }
                },
            }
        },
        {
            deactivate = vector3(265.5940, 220.2254, 101.6201),
            lasers = {
                {
                    vector3(259.054, 247.219, 103.9),
                    { vector3(257.193, 247.815, 100.691),      vector3(260.006, 249.96, 100.691), vector3(260.761, 246.266, 100.691), vector3(257.721, 243.756, 100.691) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 },  randomTargetSelection = false,      name = "bank_laser_3" }
                },
                {
                    vector3(261.074, 252.818, 103.9),
                    { vector3(262.175, 255.947, 100.691),      vector3(262.885, 252.107, 100.691), vector3(259.961, 249.883, 100.691), vector3(259.123, 253.433, 100.691) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 },   randomTargetSelection = false,      name = "bank_laser_4" }
                },
            }
        },
        {
            deactivate = vector3(252.0417, 235.8173, 101.4885),
            lasers = {
                {
                    vector3(263.814, 260.477, 103.955),
                    { vector3(262.057, 261.326, 100.684),      vector3(264.444, 262.13, 100.684), vector3(265.779, 259.986, 100.684), vector3(263.381, 259.235, 100.684) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 },  randomTargetSelection = false,      name = "bank_laser_6" }
                },
                {
                    vector3(260.061, 259.728, 103.743),
                    { vector3(267.71, 261.639, 100.738) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "bank_laser_7" }
                },
                {
                    vector3(261.754, 263.807, 103.693),
                    { vector3(266.183, 257.543, 100.684) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "bank_laser_8" }
                },
                {
                    vector3(267.691, 261.646, 103.702),
                    { vector3(260.085, 259.732, 100.736) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "bank_laser_9" }
                },
                {
                    vector3(266.274, 257.402, 103.752),
                    { vector3(261.779, 263.798, 100.752) },
                    { travelTimeBetweenTargets = { 1.5, 1.5 }, waitTimeAtTargets = { 0.0, 0.0 }, randomTargetSelection = false, name = "bank_laser_10" }
                },
            }
        },
    },
    cameras = { -- Viewable cameras when the robbery is started
        enabled = true,
        open = {
            everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
            jobs = { 'police', },
            coords = vector3(256.8093, 230.9108, 152.0328),
            rotation = vector3(0.0, 0.0, 158.0),
        },
        cams = {
            -- Default Bank Cams
            { x = 232.86, y = 221.46, z = 107.83, r = { x = -25.0, y = 0.0, z = -140.91 } },
            { x = 257.45, y = 210.07, z = 109.08, r = { x = -25.0, y = 0.0, z = 28.05 } },
            { x = 261.50, y = 218.08, z = 107.95, r = { x = -25.0, y = 0.0, z = -149.49 } },
            { x = 241.64, y = 233.83, z = 111.48, r = { x = -35.0, y = 0.0, z = 120.46 } },
            { x = 269.66, y = 223.67, z = 113.23, r = { x = -30.0, y = 0.0, z = 111.29 } },
            { x = 261.98, y = 217.92, z = 113.25, r = { x = -40.0, y = 0.0, z = -159.49 } },
            { x = 258.44, y = 204.97, z = 113.25, r = { x = -30.0, y = 0.0, z = 10.50 } },
            { x = 235.53, y = 227.37, z = 113.23, r = { x = -35.0, y = 0.0, z = -160.29 } },
            { x = 254.72, y = 206.06, z = 113.28, r = { x = -35.0, y = 0.0, z = 44.70 } },
            { x = 269.89, y = 223.76, z = 106.48, r = { x = -35.0, y = 0.0, z = 112.62 } },
            { x = 252.27, y = 225.52, z = 103.99, r = { x = -35.0, y = 0.0, z = -74.87 } },

            -- Extended (K4MB1) Cams
            { x = 248.71, y = 232.86, z = 104.83, r = { x = -35.0, y = -0.0, z = -65.89 } },
            { x = 261.05, y = 252.66, z = 104.13, r = { x = -35.0, y = -0.0, z = 162.39 } },
            { x = 259.12, y = 247.38, z = 104.21, r = { x = -35.0, y = -0.0, z = -17.54 } },
            { x = 263.82, y = 260.55, z = 103.99, r = { x = -100.0, y = -0.0, z = -146.56 } },
        }
    }
}
