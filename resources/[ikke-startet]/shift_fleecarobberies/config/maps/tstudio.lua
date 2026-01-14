--[[
    THIS CONFIG FILE IS PURELY FOR THE TSTUDIOS MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.TSTUDIO = {
    fleecaOne = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(149.629761, -1037.230835, 29.3386),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(150.86, -1037.63, 29.5),
                    rotation = vector3(0.0, -0.0, 160.0),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(150.11, -1045.45, 29.5),
                    rotation = vector3(0.0, -0.0, 163.52),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(148.38, -1047.21, 29.5),
                    rotation = vector3(0.0, -0.0, 70.79),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(146.02, -1047.75, 29.8),
                    rotation = vec3(0.0, 0.0, 162.74),
                },
                lockers = {
                    {
                        coords = vec3(141.68, -1050.1, 29.55),
                        rotation = vec3(-0.000000, -0.000000, 160.4),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(139.97, -1048.35, 29.55),
                        rotation = vec3(-0.000000, -0.000000, 72.44),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(141.74, -1046.7, 29.55),
                        rotation = vec3(-0.000000, -0.000000, 341.55),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(144.86, -1050.88, 28.37),
                        heading = 341.56,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(148.1, -1051.62, 28.37),
                        heading = 336.99,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(149.35, -1050.61, 28.37),
                        heading = 111.37,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(147.03, -1050.4, 29.50),
                    rotation = vec3(0.0, 0.0, 249.95),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(143.27, -1049.02, 29.50),
                    rotation = vec3(0.0, 0.0, 71.75),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(151.15, -1047.78, 29.4),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(142.884, -1050.521, 31.347),
                        {vector3(149.543, -1052.761, 28.409), vector3(150.549, -1050, 28.407), vector3(147.267, -1048.8, 28.368), vector3(144.056, -1047.692, 28.368)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"},
                    },
                    {
                        vector3(147.4, -1048.81, 31.38),
                        {vector3(140.755, -1046.547, 28.368), vector3(139.664, -1049.272, 28.38), vector3(142.894, -1050.525, 28.368), vector3(146.355, -1051.777, 28.368)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(135.705, -1046.496, 29.611),
                rotation = vector3(-0.0, -0.0, -19.0),
            },
            cams = {
                { x = 151.44, y = -1045.48, z = 31.5,  r = { x = -35.0, y = -0.0, z = 32.22 } },
                { x = 148.31, y = -1045.5, z = 31.15,  r = { x = -35.0, y = -0.0, z = 116.19 } },
                { x = 149.55, y = -1051.3, z = 31.4,  r = { x = -35.0, y = -0.0, z = 69.78 } },
                { x = 140.72, y = -1048.01, z = 31.45, r = { x = -35.0, y = -0.0, z = 249.86 } },
            }
        },
    },
    fleecaTwo = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(-1215.397, -328.5208, 38.13196),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-1214.25, -327.9, 37.85),
                    rotation = vector3(0.0, -0.0, 205.68),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-1209.07, -333.77, 37.90),
                    rotation = vector3(0.0, -0.0, 210.03),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-1208.91, -336.23, 37.90),
                    rotation = vector3(0.0, -0.0, 117.08),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-1210.14, -338.28, 38.20),
                    rotation = vec3(0.0, 0.0, 208.17),
                },
                lockers = {
                    {
                        coords = vec3(-1211.35, -343.06, 38.0),
                        rotation = vec3(-0.000000, -0.000000, 207.35),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-1213.8, -343.18, 38.0),
                        rotation = vec3(-0.000000, -0.000000, 118.07),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-1213.85, -340.74, 38.0),
                        rotation = vec3(-0.000000, -0.000000, 27.24),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(-1208.75, -341.32, 36.78),
                        heading = 27.62,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(-1205.73, -339.35, 36.78),
                        heading = 29.2,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-1205.73, -337.73, 36.78),
                        heading = 160.77,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-1211.09, -341.21, 37.85),
                    rotation = vec3(0.0, 0.0, 118.31),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-1207.52, -339.38, 37.85),
                    rotation = vec3(0.0, 0.0, 298.35),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(-1206.6, -334.57, 37.8),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-1210.237, -342.503, 39.765),
                        {vector3(-1204.082, -339.103, 36.781), vector3(-1205.384, -336.507, 36.781), vector3(-1208.413, -338.069, 36.781), vector3(-1211.619, -339.683, 36.781)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"}
                    },
                    {
                        vector3(-1208.395, -337.99, 39.759),
                        {vector3(-1214.515, -341.374, 36.781), vector3(-1213.327, -344.036, 36.781), vector3(-1210.202, -342.381, 36.781), vector3(-1207.002, -340.814, 36.781)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-1211.3393, -337.2661, 42.5771),
                rotation = vector3(0.0, 0.0, 27.0),
            },
            cams = {
                { x = -1208.12, y = -332.82, z = 39.85,  r = { x = -35.0, y = -0.0, z = 67.7 } },
                { x = -1210.26, y = -335.13, z = 39.55,  r = { x = -35.0, y = -0.0, z = 151.8 } },
                { x = -1205.18, y = -338.12, z = 39.8,  r = { x = -35.0, y = -0.0, z = 114.65 } },
                { x = -1213.5, y = -342.39, z = 39.8, r = { x = -35.0, y = -0.0, z = 294.56 } },
            }
        },
    },
    fleecaThree = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(-2965.821, 481.6289, 16.04802)
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-2965.81, 482.93, 15.75),
                    rotation = vector3(0.0, -0.0, 269.87),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-2958.14, 484.56, 15.80),
                    rotation = vector3(0.0, -0.0, 269.87),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-2955.91, 483.51, 15.80),
                    rotation = vector3(0.0, -0.0, 173.63),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-2954.75, 481.39, 16.10),
                    rotation = vec3(0.0, 0.0, 268.41),
                },
                lockers = {
                    {
                        coords = vec3(-2951.18, 477.99, 15.9),
                        rotation = vec3(-0.000000, -0.000000, 270.42),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-2952.28, 475.87, 15.9),
                        rotation = vec3(-0.000000, -0.000000, 179.38),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-2954.39, 476.98, 15.9),
                        rotation = vec3(-0.000000, -0.000000, 86.86),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(-2951.49, 481.01, 14.7),
                        heading = 91.74,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(-2951.72, 484.56, 14.7),
                        heading = 91.74,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-2952.99, 485.48, 14.7),
                        heading = 215.5,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-2952.47, 483.17, 15.80),
                    rotation = vec3(0.0, 0.0, 358.28),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-2952.65, 479.09, 15.80),
                    rotation = vec3(0.0, 0.0, 174.05),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(-2956.24, 486.28, 15.75),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-2951.109, 479.254, 17.678),
                        {vector3(-2950.994, 486.385, 14.712), vector3(-2953.82, 486.451, 14.697), vector3(-2954.088, 483.046, 14.697), vector3(-2954.258, 479.401, 14.697)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"}
                    },
                    {
                        vector3(-2954.127, 483.069, 17.684),
                        {vector3(-2954.323, 475.924, 14.732), vector3(-2951.372, 475.797, 14.717), vector3(-2951.123, 479.237, 14.717), vector3(-2951.026, 482.912, 14.697)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "lasers2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-2948.014, 481.364, 15.639),
                rotation = vector3(-0.0, -0.0, 87.96),
            },
            cams = {
                { x = -2958.54, y = 485.85, z = 17.75,  r = { x = -35.0, y = -0.0, z = 124.07 } },
                { x = -2957.53, y = 482.89, z = 17.45,  r = { x = -35.0, y = -0.0, z = 215.52 } },
                { x = -2952.4, y = 485.79, z = 17.75,  r = { x = -35.0, y = -0.0, z = 179.2 } },
                { x = -2952.83, y = 476.54, z = 17.75, r = { x = -35.0, y = -0.0, z = 358.31 } },
            }
        },
    },
    fleecaFour = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(313.958, -275.5963, 54.51572)
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(315.2, -276.0, 54.15),
                    rotation = vector3(0.0, -0.0, 161.47),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(314.41, -283.81, 54.25),
                    rotation = vector3(0.0, -0.0, 159.96),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(312.72, -285.59, 54.25),
                    rotation = vector3(0.0, -0.0, 74.23),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(310.32, -286.08, 54.60),
                    rotation = vec3(0.0, 0.0, 158.31),
                },
                lockers = {
                    {
                        coords = vec3(306.03, -288.46, 54.35),
                        rotation = vec3(-0.000000, -0.000000, 161.67),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(304.33, -286.74, 54.35),
                        rotation = vec3(-0.000000, -0.000000, 70.25),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(306.06, -285.09, 54.35),
                        rotation = vec3(-0.000000, -0.000000, 339.9),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(309.18, -289.02, 53.16),
                        heading = 342.04,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(312.4, -289.99, 53.16),
                        heading = 341.69,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(313.9, -288.96, 53.16),
                        heading = 123.55,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(311.39, -288.77, 54.25),
                    rotation = vec3(0.0, 0.0, 250.09),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(307.56, -287.37, 54.25),
                    rotation = vec3(0.0, 0.0, 77.49),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(315.51, -286.14, 54.2),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(307.212, -288.888, 56.173),
                        {vector3(313.992, -291.154, 53.183), vector3(314.978, -288.466, 53.206), vector3(311.467, -287.288, 53.165), vector3(308.397, -285.988, 53.165)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"}
                    },
                    {
                        vector3(311.783, -287.167, 56.125),
                        {vector3(305.026, -284.841, 53.165), vector3(304.582, -287.71, 53.288), vector3(307.273, -288.861, 53.165), vector3(310.633, -290.07, 53.165)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(306.205, -227.673, 54.508),
                rotation = vector3(-0.0, 0.0, -23.0),
            },
            cams = {
                { x = 315.73, y = -283.78, z = 56.25,  r = { x = -35.0, y = -0.0, z = 20.19 } },
                { x = 312.64, y = -283.9, z = 55.9,  r = { x = -35.0, y = -0.0, z = 111.86 } },
                { x = 313.84, y = -289.64, z = 56.2,  r = { x = -35.0, y = -0.0, z = 68.77 } },
                { x = 305.13, y = -286.41, z = 56.2, r = { x = -35.0, y = -0.0, z = 250.29 } },
            }
        },
    },
    fleecaFive = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(-351.2605, -46.41198, 49.3875)
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-350.03, -46.82, 49.15),
                    rotation = vector3(0.0, -0.0, 162.5),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-350.68, -54.64, 49.15),
                    rotation = vector3(0.0, -0.0, 157.28),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-352.36, -56.43, 49.15),
                    rotation = vector3(0.0, -0.0, 72.87),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-354.71, -56.95, 49.45),
                    rotation = vec3(0.0, 0.0, 171.14),
                },
                lockers = {
                    {
                        coords = vec3(-358.96, -59.41, 49.25),
                        rotation = vec3(-0.000000, -0.000000, 164.67),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-360.7, -57.72, 49.2),
                        rotation = vec3(-0.000000, -0.000000, 77.08),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(-359.0, -56.02, 49.25),
                        rotation = vec3(-0.000000, -0.000000, 358.39),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(-355.85, -60.01, 48.04),
                        heading = 347.6,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(-352.51, -60.75, 48.04),
                        heading = 351.25,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-351.14, -59.76, 48.04),
                        heading = 121.9,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-353.61, -59.65, 49.15),
                    rotation = vec3(0.0, 0.0, 257),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-357.46, -58.34, 49.15),
                    rotation = vec3(0.0, 0.0, 82.9),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(-349.52, -56.91, 49.05),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-357.766, -59.791, 51.026),
                        {vector3(-350.971, -62.009, 48.072), vector3(-350.012, -59.247, 48.071), vector3(-353.423, -57.941, 48.059), vector3(-356.732, -56.81, 48.038)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"}
                    },
                    {
                        vector3(-353.274, -58.045, 51.048),
                        {vector3(-360.042, -55.834, 48.09), vector3(-361.008, -58.618, 48.039), vector3(-357.76, -59.819, 48.036), vector3(-354.29, -60.993, 48.036)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "lasers2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-355.8, -50.11, 55.0),
                rotation = vector3(0.0, -0.0, -108.0),
            },
            cams = {
                { x = -349.35, y = -54.59, z = 51.1,  r = { x = -35.0, y = -0.0, z = 16.37 } },
                { x = -352.44, y = -54.71, z = 50.8,  r = { x = -35.0, y = -0.0, z = 111.86 } },
                { x = -351.12, y = -60.46, z = 51.05,  r = { x = -35.0, y = -0.0, z = 73.6 } },
                { x = -359.87, y = -57.4, z = 51.05, r = { x = -35.0, y = -0.0, z = 255.49 } },
            }
        },
    },
    fleecaSix = {
        start = {
            door = {
                model = 1174415861,
                coords = vector3(1176.495, 2703.613, 38.43896)
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                -- { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                -- { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 3, remove = false },
                -- { item = 'thermite_bomb',       label = 'Thermite Bomb', amount = 2, remove = false },
                -- { item = 'drill',               label = 'Drill',         amount = 1, remove = false },
                -- { item = 'laptop',              label = 'Laptop',        amount = 1, remove = false },
            },
        },
        doors = {
            entrance = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(1175.2, 2703.56, 38.3),
                    rotation = vector3(0.0, -0.0, 3.21),
                }
            },
            officeDoor1 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(1173.27, 2711.15, 38.2),
                    rotation = vector3(0.0, -0.0, 2.2),
                },
            },
            officeDoor2 = {
                action = 'c4',
                requiredItems = {
                    { item = 'c4_bomb', label = 'C4 Bomb', amount = 1, remove = true },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(1174.21, 2713.44, 38.2),
                    rotation = vector3(0.0, -0.0, 282.62),
                },
            },
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(1176.27, 2714.72, 38.65),
                    rotation = vec3(0.0, 0.0, 10.63),
                },
                lockers = {
                    {
                        coords = vec3(1179.5, 2718.39, 38.3),
                        rotation = vec3(-0.000000, -0.000000, 6.7),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(1181.68, 2717.38, 38.3),
                        rotation = vec3(-0.000000, -0.000000, 284.21),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        coords = vec3(1180.65, 2715.23, 38.3),
                        rotation = vec3(-0.000000, -0.000000, 187.27),
                        requiredItems = {
                            { item = 'drill', label = 'Drill', amount = 1, remove = false },
                        },
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                },
                trollies = {
                    {
                        model = 'ch_prop_gold_trolly_01a',
                        coords = vec3(1176.4, 2717.89, 37.09),
                        heading = 195.91,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_cash_low_trolly_01c',
                        coords = vec3(1172.85, 2717.62, 37.09),
                        heading = 191.51,
                        rewards = {
                            money = { type = 'bank', min = 2500, max = 10000 },
                            items = {
                                -- { item = 'black_money', label = 'Black Money', min = 1000, max = 5000 }, -- Example if you want to give item(s)
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(1172.06, 2716.27, 37.09),
                        heading = 318.29,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
            },
            ironDoor1 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(1174.37, 2716.87, 38.2),
                    rotation = vec3(0.0, 0.0, 107.22),
                },
            },
            ironDoor2 = {
                action = 'thermite',
                requiredItems = {
                    { item = 'thermite_bomb', label = 'Thermite Bomb', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(1178.44, 2716.87, 38.2),
                    rotation = vec3(0.0, 0.0, 282.02),
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(1171.38, 2712.96, 38.1),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(1178.225, 2718.414, 40.087),
                        {vector3(1171.648, 2718.214, 37.229), vector3(1171.27, 2715.349, 37.088), vector3(1174.585, 2715.245, 37.088), vector3(1178.244, 2715.254, 37.088)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser1"}
                    },
                    {
                        vector3(1174.574, 2715.214, 40.066),
                        {vector3(1181.702, 2715.286, 37.114), vector3(1181.702, 2718.296, 37.104), vector3(1178.255, 2718.406, 37.099), vector3(1174.61, 2718.367, 37.088)},
                        {travelTimeBetweenTargets = {1.0, 1.0}, waitTimeAtTargets = {0.0, 0.0}, randomTargetSelection = false, name = "laser2"}
                    }
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(1158.136, 2708.957, 38.402),
                rotation = vector3(0.0, -0.0, -90.0),
            },
            cams = {
                { x = 1172.0, y = 2710.68, z = 40.15,  r = { x = -35.0, y = -0.0, z = 223.37 } },
                { x = 1174.87, y = 2711.85, z = 39.85,  r = { x = -35.0, y = -0.0, z = 321.9 } },
                { x = 1171.8, y = 2716.83, z = 40.15,  r = { x = -35.0, y = -0.0, z = 281.87 } },
                { x = 1181.01, y = 2716.79, z = 40.1, r = { x = -35.0, y = -0.0, z = 100.45 } },
            }
        },
    }
}