--[[
    THIS CONFIG FILE IS PURELY FOR THE FM MAP CONFIGURATION
    Are you using any different map? Make sure to edit the other config.
--]]

Config.Robberies.FM = {
    fleecaOne = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(149.629761, -1037.230835, 29.3386),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(150.8438, -1037.5954, 29.4990),
                    rotation = vector3(0.0, -0.0, 160.0),
                }
            },

        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(147.741928, -1048.186401, 29.976860),
                    rotation =  vec3(-0.0,-0.0,69.846176147461),
                },
                lockers = {
                    {
                        coords = vector3(144.64910888671876, -1050.424072265625, 29.86722450256347),
                        rotation = vector3(-0.000000, -0.000000, 159.148926),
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
                        coords = vector3(141.67799377441407, -1049.333740234375, 29.87855415344238),
                        rotation = vector3(-0.000000, -0.000000, 157.793182),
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
                        coords = vector3(142.4410400390625, -1046.0953369140626, 29.82484703063965),
                        rotation = vector3(-0.000000, -0.000000, -21.356216),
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
                        coords = vector3(145.29759216308595, -1047.143798828125, 29.85350875854492),
                        rotation = vector3(-0.000000, -0.000000, -17.801889),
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
                        coords = vector3(140.9759979248047, -1046.569091796875, 28.50822830200195),
                        heading = 250.58,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vector3(143.35581970214845, -1049.2249755859376, 28.50822830200195),
                        heading = 341.81,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vector3(144.038232421875, -1050.013427734375, 29.47804412841797),
                        heading = 156.70048904418945,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vector3(149.26449584960938, -1044.951904296875, 29.96231079101562),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(140.999, -1045.618, 31.185),
                        { vector3(147.195, -1048.276, 28.521),     vector3(146.254, -1050.579, 28.558), vector3(143.128, -1049.432, 28.622), vector3(143.28, -1046.945, 28.508), vector3(140.167, -1048.221, 28.508) },
                        { travelTimeBetweenTargets = { 3.0, 3.0 }, waitTimeAtTargets = { 2.0, 2.0 },    randomTargetSelection = true,        name = "laser1" }
                    },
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
                { x = 143.97125244141, y = -1036.1691894531, z = 32.083470153809, r = { x = -35.0, y = -0.0, z = -149.86003112793 } },
                { x = 141.26593017578, y = -1044.7790527344, z = 31.69705657959,  r = { x = -35.0, y = -0.0, z = -78.560516357422 } },
                { x = 149.04205322266, y = -1052.0164794922, z = 31.673104095459, r = { x = -35.0, y = 0.0, z = 14.668037414551 } },
                { x = 146.21574401855, y = -1050.3070068359, z = 31.387242126465, r = { x = -35.0, y = 0.0, z = 49.588684082031 } },
                { x = 140.77821350098, y = -1047.6520996094, z = 31.659939575195, r = { x = -35.0, y = -0.0, z = -105.29294586182 } },
            }
        },
    },
    fleecaTwo = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(-1215.386230, -328.523712, 38.132111),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(-1214.2805, -327.9057, 37.7810),
                    rotation = vector3(0.0, 0.0, -154.0),
                }
            },
        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-1208.658691, -337.374023, 38.389816),
                    rotation = vec3(0.0,-0.0,116.86372375488),
                },
                lockers = {
                    {
                        coords = vec3(-1209.0184326172, -341.10556030273, 38.253955841064),
                        rotation = vector3(0.0, 0.0, 206.4940),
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
                        coords = vec3(-1211.8935546875, -342.56192016602, 38.258724212646),
                        rotation = vector3(0.0, 0.0, 206.4940),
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
                        coords = vec3(-1213.4219970703, -339.63369750977, 38.261764526367),
                        rotation = vector3(0.0, 0.0, 28.0659),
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
                        coords = vec3(-1210.7352294922, -338.2727355957, 38.265100097656),
                        rotation = vector3(0.0, 0.0, 28.0659),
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
                        coords = vec3(-1214.4566650391, -341.23162841797, 36.921188354492),
                        heading = 295.68,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-1211.0028076172, -341.3200378418, 36.921188354492),
                        heading = 36.72,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vec3(-1209.7308349609, -337.87396240234, 37.881801605225),
                        heading = 23.640380859375,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vec3(-1210.0118408203, -334.06756591797, 38.262390136719),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-1215.142, -340.543, 39.626),
                        { vector3(-1208.996, -337.886, 36.921),    vector3(-1207.892, -340.078, 36.925), vector3(-1209.534, -339.41, 36.921), vector3(-1211.094, -338.91, 37.163), vector3(-1210.556, -340.623, 36.921), vector3(-1211.411, -341.77, 36.921), vector3(-1212.566, -340.015, 36.921), vector3(-1213.667, -340.328, 36.921), vector3(-1213.669, -341.952, 36.921), vector3(-1211.955, -342.118, 36.921), vector3(-1213.839, -342.778, 36.921), vector3(-1209.444, -340.865, 36.96) },
                        { travelTimeBetweenTargets = { 3.0, 3.0 }, waitTimeAtTargets = { 0.0, 0.0 },     randomTargetSelection = true,        name = "fleecaTwo" }
                    },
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
                { x = -1219.9291992188, y = -332.24130249023, z = 40.533360290527, r = { x = -35.0, y = -0.0, z = -91.160301208496 } },
                { x = -1215.6301269531, y = -339.75039672852, z = 40.099217224121, r = { x = -35.0, y = -0.0, z = -47.538017272949 } },
                { x = -1205.25390625, y = -339.02450561523, z = 39.871605682373, r = { x = -35.0, y = 0.0, z = 58.249313354492 } },
                { x = -1207.6540527344, y = -340.40533447266, z = 39.939751434326, r = { x = -35.0, y = 0.0, z = 87.698188781738 } },
                { x = -1213.7885742188, y = -343.0657043457, z = 39.858197021484, r = { x = -35.0, y = -0.0, z = -37.656265258789 } },
            }
        },
    },
    fleecaThree = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(-2965.821289, 481.629669, 16.048162),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(-2965.8250, 482.8901, 15.6960),
                    rotation = vector3(0.0, -0.0, -92.0),
                }
            },

        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vector3(-2954.6096, 483.7891, 15.8308),
                    rotation =  vec3(0.0,-0.0,177.84617614746),
                },
                lockers = {
                    {
                        coords = vec3(-2951.7348632812, 481.02822875977, 16.177101135254),
                        rotation = vec3(-0.000000, -0.000000, -89.653381),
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
                        coords = vec3(-2951.8623046875, 477.64102172852, 16.170665740967),
                        rotation = vec3(-0.000000, -0.000000, -89.653381),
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
                        coords = vec3(-2955.1447753906, 478.24523925781, 16.158359527588),
                        rotation = vec3(0.000000, -0.000000, 95.494301),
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
                        coords = vec3(-2955.3803710938, 480.7626953125, 16.071115493774),
                        rotation = vec3(0.000000, -0.000000, 95.494301),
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
                        coords = vec3(-2954.2946777344, 476.27429199219, 14.838141441345),
                        heading = 354.66,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-2952.5283203125, 479.34896850586, 14.838141441345),
                        heading = 91.57,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vec3(-2954.8923339844, 482.01538085938, 15.798755645752),
                        heading = 449.96282958984,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vec3(-2958.3696289062, 483.53768920898, 16.253791809082),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-2955.228, 476.029, 17.54),
                        { vector3(-2952.107, 482.568, 14.838),     vector3(-2953.15, 482.19, 14.838), vector3(-2954.01, 482.147, 14.838), vector3(-2954.573, 482.659, 14.874), vector3(-2954.629, 481.157, 15.011), vector3(-2954.366, 480.864, 14.838), vector3(-2953.822, 480.826, 14.838), vector3(-2952.705, 481.57, 14.838), vector3(-2952.169, 480.322, 15.181), vector3(-2952.193, 479.683, 14.978), vector3(-2952.124, 479.898, 15.827), vector3(-2953.192, 479.001, 14.838), vector3(-2953.974, 478.251, 14.838), vector3(-2954.751, 477.901, 14.912), vector3(-2954.729, 479.814, 15.908), vector3(-2953.209, 479.899, 14.838), vector3(-2952.331, 478.329, 15.347), vector3(-2952.2, 477.877, 15.852), vector3(-2952.233, 476.381, 15.799), vector3(-2954.474, 476.325, 14.838), vector3(-2953.179, 477.654, 14.838), vector3(-2952.254, 478.051, 14.987), vector3(-2954.42, 477.112, 14.838), vector3(-2953.354, 476.265, 14.838), vector3(-2954.338, 482.717, 16.006), vector3(-2952.302, 482.64, 16.103), vector3(-2952.129, 481.098, 15.799), vector3(-2954.634, 481.027, 15.742), vector3(-2954.592, 482.137, 15.731), vector3(-2951.827, 478.575, 16.307), vector3(-2951.914, 476.263, 16.432) },
                        { travelTimeBetweenTargets = { 2.0, 2.0 }, waitTimeAtTargets = { 2.0, 2.0 },  randomTargetSelection = true,       name = "fleecaThree" }
                    },
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-2948.014, 481.364, 15.639),
                rotation = vector3(0.0, 0.0, 88.0),
            },
            cams = {
                { x = -2962.19,  y = 486.476, z = 17.399, r = { x = -35.0, y = -0.0, z = 130.09020996094 } },
                { x = -2960.804, y = 476.381, z = 17.899, r = { x = -35.0, y = -0.0, z = 10.027630805969 } },
                { x = -2959.605, y = 476.328, z = 17.899, r = { x = -35.0, y = -0.0, z = -50.775436401367 } },
                { x = -2958.886, y = 478.919, z = 17.686, r = { x = -35.0, y = -0.0, z = 310.23242950439 } },
                { x = -2956.931, y = 485.982, z = 17.805, r = { x = -35.0, y = 0.0, z = 140.059226989746 } },
            }
        },
    },
    fleecaFour = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(313.958710, -275.596527, 54.515862),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(315.1759, -276.0, 54.1643),
                    rotation = vector3(0.0, -0.0, 160.0),
                }
            },
        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(312.074615, -286.552826, 54.773575),
                    rotation = vec3(-0.0,-0.0,69.86595916748),
                },
                lockers = {
                    {
                        coords = vec3(308.7311706543, -288.69931030273, 54.629047393799),
                        rotation = vec3(0.000000, -0.000000, 162.690170),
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
                        coords = vec3(305.84552001953, -287.64138793945, 54.637783050537),
                        rotation = vec3(0.000000, -0.000000, 162.690170),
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
                        coords = vec3(307.18319702148, -284.61389160156, 54.631034851074),
                        rotation = vec3(-0.000000, -0.000000, -21.286123),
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
                        coords = vec3(309.70629882812, -285.53894042969, 54.635949707031),
                        rotation = vec3(-0.000000, -0.000000, -21.286123),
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
                        coords = vec3(305.28253173828, -284.84408569336, 53.304943084717),
                        heading = 248.41,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(307.57196044922, -287.58584594727, 53.304943084717),
                        heading = 340.31,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vec3(310.94387817383, -286.13925170898, 54.265556335449),
                        heading = 338.92538452148,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vec3(313.56103515625, -283.30685424805, 54.67896270752),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(305.336, -283.972, 55.98),
                        { vector3(311.044, -286.758, 53.305),      vector3(310.307, -288.046, 53.305), vector3(309.176, -288.429, 53.431), vector3(309.555, -288.087, 53.305), vector3(310.319, -288.79, 53.305), vector3(310.693, -288.919, 54.104), vector3(311.429, -286.912, 54.064), vector3(309.677, -286.916, 53.305), vector3(309.43, -286.099, 53.305), vector3(307.941, -287.408, 53.305), vector3(308.553, -288.014, 53.305), vector3(307.563, -286.356, 53.305), vector3(307.282, -285.107, 53.305), vector3(305.566, -284.635, 53.305), vector3(306.218, -286.374, 53.305), vector3(306.346, -287.389, 53.305), vector3(305.986, -287.324, 54.343), vector3(306.954, -287.679, 54.323), vector3(308.286, -288.167, 54.396), vector3(309.421, -288.583, 54.36), vector3(309.394, -285.803, 54.347), vector3(311.172, -286.509, 54.202), vector3(309.753, -287.432, 53.305), vector3(308.811, -287.372, 53.305), vector3(307.057, -287.121, 53.305), vector3(306.579, -285.704, 53.305), vector3(306.025, -285.986, 53.305), vector3(304.825, -285.432, 53.305) },
                        { travelTimeBetweenTargets = { 2.0, 2.0 }, waitTimeAtTargets = { 2.0, 2.0 },   randomTargetSelection = true,       name = "FleecaFour" }
                    },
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
                { x = 308.31985473633, y = -274.62167358398, z = 56.878887939453, r = { x = -35.0, y = -0.0, z = -144.61318969727 } },
                { x = 305.72332763672, y = -283.01965332031, z = 56.425400543213, r = { x = -35.0, y = -0.0, z = -98.392601013184 } },
                { x = 313.41293334961, y = -290.40518188477, z = 56.415734100342, r = { x = -35.0, y = 0.0, z = 18.300188064575 } },
                { x = 310.4306640625, y = -288.98828125, z = 56.542168426514, r = { x = -35.0, y = 0.0, z = 46.213684082031 } },
                { x = 304.73248291016, y = -287.17916870117, z = 56.413273620605, r = { x = -35.0, y = -0.0, z = -77.762588500977 } },
            }
        },
    },
    fleecaFive = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(-351.259796, -46.412209, 49.387650),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(-350.0250, -46.7967, 49.0368),
                    rotation = vector3(-0.0, 0.0, 160.0),
                }
            },
        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(-352.953491, -57.399513, 49.645363),
                    rotation =  vec3(-0.0,-0.0,70.859817504883),
                },
                lockers = {
                    {
                        coords = vec3(-356.31118774414, -59.58568572998, 49.497394561768),
                        rotation = vec3(0.000000, -0.000000, 163.659668),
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
                        coords = vec3(-359.13732910156, -58.604824066162, 49.483253479004),
                        rotation = vec3(0.000000, -0.000000, 163.659668),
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
                        coords = vec3(-357.87280273438, -55.547492980957, 49.491054534912),
                        rotation = vec3(-0.000000, -0.000000, -24.201836),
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
                        coords = vec3(-355.4072265625, -56.403205871582, 49.491660766602),
                        rotation = vec3(-0.000000, -0.000000, -24.201836),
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
                        coords = vec3(-359.77081298828, -55.801639556885, 48.176731109619),
                        heading = 250.32,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(-357.4801940918, -58.509017944336, 48.176731109619),
                        heading = 338.72,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vec3(-354.11477661133, -56.980976104736, 49.137344360352),
                        heading = 338.99569702148,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vec3(-351.57345581055, -54.111114501953, 49.557258605957),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(-359.738, -54.942, 50.86),
                        { vector3(-353.81, -57.549, 48.177),       vector3(-354.548, -59.282, 48.177), vector3(-355.335, -59.493, 48.4), vector3(-355.867, -59.309, 48.524), vector3(-356.583, -59.06, 48.528), vector3(-355.268, -56.965, 48.177), vector3(-354.618, -57.107, 48.254), vector3(-355.098, -57.971, 48.177), vector3(-356.233, -58.254, 48.177), vector3(-355.798, -58.774, 48.177), vector3(-355.058, -58.513, 48.177), vector3(-357.585, -58.612, 48.177), vector3(-357.154, -57.566, 48.177), vector3(-356.292, -57.403, 48.177), vector3(-356.804, -58.429, 48.177), vector3(-358.178, -56.893, 48.177), vector3(-358.192, -55.867, 48.365), vector3(-357.572, -56.031, 49.162), vector3(-354.368, -59.837, 49.137), vector3(-356.269, -59.223, 49.137), vector3(-358.576, -58.369, 49.131), vector3(-360.502, -57.536, 48.177), vector3(-358.461, -57.679, 48.177), vector3(-359.269, -57.198, 48.177), vector3(-358.619, -56.347, 48.177), vector3(-357.612, -56.119, 48.177), vector3(-357.831, -57.572, 48.177), vector3(-356.874, -58.698, 48.177), vector3(-356.53, -59.079, 48.28), vector3(-355.577, -58.831, 48.177), vector3(-355.714, -59.356, 48.177), vector3(-354.766, -59.026, 48.177), vector3(-354.119, -58.078, 48.177) },
                        { travelTimeBetweenTargets = { 2.0, 2.0 }, waitTimeAtTargets = { 2.0, 2.0 },   randomTargetSelection = true,     name = "fleecaFive" }
                    },
                }
            },
        },
        cameras = {
            enabled = true,
            open = {
                everyone = false, -- If true, everyone can view the cameras, otherwise only the jobs below
                jobs = { 'police', },
                coords = vector3(-356.126, -50.662, 54.607),
                rotation = vector3(0.0, -0.0, -108.0),
            },
            cams = {
                { x = -356.88165283203, y = -45.559001922607, z = 51.771240997314, r = { x = -35.0, y = -0.0, z = -144.81018066406 } },
                { x = -359.43670654297, y = -53.975090026855, z = 51.359791564941, r = { x = -35.0, y = -0.0, z = -80.873435974121 } },
                { x = -351.48281860352, y = -61.328422546387, z = 51.358433532715, r = { x = -35.0, y = 0.0, z = 12.079316139221 } },
                { x = -354.51959228516, y = -60.004489898682, z = 51.005387115479, r = { x = -35.0, y = 0.0, z = 45.228931427002 } },
                { x = -360.31314086914, y = -58.160430908203, z = 51.279785919189, r = { x = -35.0, y = -0.0, z = -68.747886657715 } },

            }
        },
    },
    fleecaSix = {
        start = {
            door = {
                model = -1152174184,
                coords = vector3(1176.494751, 2703.612793, 38.439110),
            },
            requiredItems = { -- Required items to start the robbery, when remove = true, the item(s) will be removed when the robbery starts
                { item = 'WEAPON_ASSAULTRIFLE', label = 'Assault Rifle', amount = 1, remove = false },
                { item = 'c4_bomb',             label = 'C4 Bomb',       amount = 2, remove = false },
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
                    coords = vector3(1175.1962, 2703.5556, 38.1428),
                    rotation = vector3(-0.0, -0.0, -0.0),
                }
            },
        },
        movingDoors = {
            vault = {
                action = 'laptop',
                requiredItems = {
                    { item = 'laptop', label = 'Laptop', amount = 1, remove = false },
                },
                scene = { -- Scene settings are required for c4
                    coords = vec3(1174.492310, 2714.547852, 38.696815),
                    rotation = vec3(-0.0,-0.0,-90.0),
                },
                lockers = {
                    {
                        coords = vec3(1176.9487304688, 2717.7141113281, 38.557487487793),
                        rotation = vec3(-0.000000, -0.000000, -3.490489),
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
                        coords = vec3(1179.9425048828, 2717.7141113281, 38.563529968262),
                        rotation = vec3(-0.000000, -0.000000, -3.490489),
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
                        coords = vec3(1179.7456054688, 2714.4113769531, 38.558757781982),
                        rotation = vec3(0.000000, -0.000000, 173.682236),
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
                        coords = vec3(1177.1606445312, 2714.4113769531, 38.558757781982),
                        rotation = vec3(0.000000, -0.000000, 173.682236),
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
                        coords = vec3(1181.4196777344, 2715.3068847656, 37.228187561035),
                        heading = 92.61,
                        rewards = {
                            items = {
                                { item = 'gold_bar', label = 'Gold Bar', min = 10, max = 25 },
                            }
                        }
                    },
                    {
                        model = 'ch_prop_diamond_trolly_01c',
                        coords = vec3(1178.3642578125, 2717.0563964844, 37.228187561035),
                        heading = 180.84,
                        rewards = {
                            items = {
                                { item = 'diamond', label = 'Diamond', min = 10, max = 25 },
                            }
                        },
                    },
                },
                stacks = {
                    {
                        model = 'h4_prop_h4_cash_stack_01a',
                        coords = vec3(1175.7066650391, 2714.5456542969, 38.188800811768),
                        heading = 179.54774475098,
                        rewards = {
                            money = { type = 'bank', min = 25000, max = 50000 },
                        }
                    },
                },
            },
        },
        laserZones = {
            {
                deactivate = vec3(1174.3416748047, 2710.9885253906, 38.681015014648),
                lasers = { -- Only change these lasers if you have experience setting it up with mka_lasers
                    {
                        vector3(1181.708, 2714.453, 39.898),
                        { vector3(1175.119, 2714.902, 37.228),     vector3(1175.167, 2717.307, 37.292), vector3(1176.638, 2715.912, 37.228), vector3(1176.984, 2714.817, 37.269), vector3(1175.998, 2715.403, 37.228), vector3(1176.476, 2716.904, 37.228), vector3(1177.055, 2717.307, 37.337), vector3(1176.288, 2717.307, 37.624), vector3(1177.225, 2717.307, 37.542), vector3(1180.028, 2717.307, 37.437), vector3(1178.634, 2717.307, 37.567), vector3(1178.716, 2715.603, 37.228), vector3(1180.036, 2714.817, 37.305), vector3(1177.68, 2717.307, 38.147), vector3(1175.735, 2717.346, 38.189), vector3(1175.546, 2716.322, 37.228), vector3(1175.509, 2715.643, 37.228), vector3(1177.396, 2716.622, 37.228), vector3(1178.098, 2715.599, 37.228), vector3(1178.698, 2716.653, 37.228), vector3(1179.415, 2715.179, 37.228), vector3(1179.48, 2717.122, 37.228), vector3(1179.375, 2714.817, 37.444), vector3(1180.721, 2715.163, 37.228), vector3(1181.074, 2716.055, 37.228) },
                        { travelTimeBetweenTargets = { 2.0, 2.0 }, waitTimeAtTargets = { 2.0, 2.0 },    randomTargetSelection = true,        name = "fleecaSix" }
                    },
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
                { x = 1182.1717529297, y = 2704.6818847656, z = 40.836193847656, r = { x = -35.0, y = 0.0, z = 52.590518951416 } },
                { x = 1181.3106689453, y = 2713.2561035156, z = 40.364910888672, r = { x = -35.0, y = -0.0, z = 128.41741943359 } },
                { x = 1171.8939208984, y = 2717.7624511719, z = 40.36188583374, r = { x = -35.0, y = -0.0, z = -144.7321472168 } },
                { x = 1175.05078125, y = 2717.3537597656, z = 40.075257110596, r = { x = -35.0, y = -0.0, z = -120.59841918945 } },
                { x = 1181.2478027344, y = 2717.6794433594, z = 40.22183303833, r = { x = -35.0, y = -0.0, z = 126.68505859375 } },
            }
        },
    }
}
