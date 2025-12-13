Config.Kitchens = {
    ["mxc-drivein-lapuerta"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
        },
        required = {
            resource = "cfx-mxc-drivein"
        },

        exec = function()
            CreateBurgerTable(vec3(-305.693542, -1469.27686, 29.941721), vec3(0.0, 0.0, 180.0), {
                tableHidden = false,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(-305.691833, -1468.27991, 29.941721), vec3(0.0, 0.0, 180.0), {
                tableHidden = false,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateFryer(vec3(-304.2826, -1471.25049, 30.3790169), vec3(0.0, 0.0, 180.0))
            CreateFryer(vec3(-304.2833, -1470.4043, 30.3790169), vec3(0.0, 0.0, 180.0))

            CreateChipsTable(vec3(-303.806335, -1469.58374, 29.9410744), vec3(0.0, 0.0, -90.0))
            
            CreateGriddle(vec3(-303.214, -1470.875, 30.1634445), vec3(0.0, 0.0, 180.0))
            
            local spatulas = {
                vec4(-302.9245, -1471.6050, 31.9716473, 90.0),
                vec4(-304.7163, -1468.75659, 31.9695473, -90.0),
            }

            -- TODO: rename everything good
            for k,v in pairs(spatulas) do
                CreateSpatula(v.xyz, vec3(90.0, 0.0, v.w))
            end


            CreateBin(vec3(-301.8792, -1474.73633, 29.5946846), vec3(0.0, 0.0, -90.0))

            local containers = {
                vec4(-305.521576, -1465.53821, 30.38302, -180),
                vec4(-304.5891, -1465.58179, 30.38302, -90),
            }

            for k,v in pairs(containers) do
                CreateMeatContainer(v.xyz, vec3(0.0, 0.0, v.w))
            end
        end
    },
    ["mxc-drivein-paleto"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
        },
        required = {
            resource = "cfx-mxc-drivein"
        },

        exec = function()
            CreateBurgerTable(vec3(50.3341064, 6507.795, 30.6827545), vec3(0.0, 0.0, 45.0), {
                tableHidden = false,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(51.04191, 6507.0874, 30.6827545), vec3(0.0, 0.0, 45.0), {
                tableHidden = false,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateFryer(vec3(48.54058, 6507.593, 31.1214237), vec3(0.0, 0.0, 45.0))
            CreateFryer(vec3(47.9404221, 6508.193, 31.1214237), vec3(0.0, 0.0, 45.0))

            CreateChipsTable(vec3(48.78108, 6506.678, 30.6827545), vec3(0.0, 0.0, 135.0))
            
            CreateGriddle(vec3(47.451088, 6507.16943, 30.9055519), vec3(0.0, 0.0, 45.0))
            
            local spatulas = {
                vec4(46.73877, 6507.492, 32.71023563, 90.0),
                vec4(50.03763, 6506.69336, 32.7102356, -90.0),
            }

            -- TODO: rename everything good
            for k,v in pairs(spatulas) do
                CreateSpatula(v.xyz, vec3(90.0, 0.0, v.w))
            end


            CreateBin(vec3(46.96379, 6511.34375, 30.3311234), vec3(0.0, 0.0, -90.0))

            local containers = {
                vec4(52.8165779, 6505.03662, 30.7606773, -150),
                vec4(52.2614021, 6504.474, 31.1258984, 40),
            }

            for k,v in pairs(containers) do
                CreateMeatContainer(v.xyz, vec3(0.0, 0.0, v.w))
            end
        end
    },

    ["mxc-spacerestaurant"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
        },
        required = {
            resource = "cfx-mxc-spacerestaurant"
        },

        exec = function()
            CreateBurgerTable(vec3(-912.145752, -2511.62183, 13.9568882), vec3(0.0, 0.0, -50.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(-914.163757, -2513.27051, 13.9568882), vec3(0.0, 0.0, -50.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateFryer(vec3(-912.628967, -2507.08447, 14.4146967), vec3(0.0, 0.0, 250.0))
            CreateFryer(vec3(-915.526733, -2506.173, 14.4146719), vec3(0.0, 0.0, 250.0))


            CreateChipsTable(vec3(-914.344055, -2508.235, 13.9555607), vec3(0.0, 0.0, 265.0), {
                tableHidden = true,
            })
            
            CreateGriddle(vec3(-914.8365, -2509.525, 14.15251), vec3(0.0, 0.0, 10.0), {
                tableHidden = true,
            })

            local spatulas = {
                vec4(-914.888245, -2509.999, 15.989975, 0.0),
                vec4(-913.618835, -2510.03662, 14.51158, 0.0),
            }

            for k,v in pairs(spatulas) do
                CreateSpatula(v.xyz, vec3(90.0, 0.0, v.w))
            end


            CreateBin(vec3(-916.3346, -2506.51636, 13.6361456), vec3(0.0, 0.0, -90.0))

            local containers = {
                vec4(-915.515564, -2513.06128, 14.6019592, 130.0),
                vec4(-916.1327, -2512.35083, 15.0877342, 130.0),
            }

            for k,v in pairs(containers) do
                CreateMeatContainer(v.xyz, vec3(0.0, 0.0, v.w))
            end
        end
    },
    ["as_rex_diner"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
            ["mechanic3"] = 1
        },
        required = {
            resource = "as_rex_diner"
        },
        exec = function()
            CreateBurgerTable(vec3(2536.14, 2579.11, 38.15), vec3(0.0, 0.0, 20.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(2538.69922, 2585.40015, 37.89484), vec3(0.0, 0.0, 20.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateChipsTable(vec3(2535.16528, 2587.71655, 37.89384), vec3(0.0, 0.0, 200.0), {
                tableHidden = true,
            })

            CreateFryer(vec3(2535.58325, 2586.66382, 38.3216476), vec3(0.0, 0.0, 20.0))
            CreateFryer(vec3(2535.88062, 2585.85181, 38.3216476), vec3(0.0, 0.0, 20.0))
            CreateBin(vec3(2536.6530, 2583.128, 37.55), vec3(0.0, 0.0, 25.0))
            CreateGriddle(vec3(2536.48584, 2584.58, 38.10742), vec3(0.0, 0.0, 200.0))
            CreateMeatContainer(vec3(2538.06226, 2587.057, 38.5211563), vec3(0.0, 0.0, 180.0))
            CreateSpatula(vec3(2536.50879, 2583.54443, 39.350), vec3(90.0, 0.0, 80.0))
        end
    },
    ["gabz-hornys"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
            ["hornys"] = 1
        },
        required = {
            resource = "cfx-gabz-hornys"
        },
        exec = function()
            CreateBurgerTable(vec3(1250.5426, -355.948, 68.40), vec3(0.0, 0.0, -105.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(1249.47607, -355.6622, 68.40), vec3(0.0, 0.0, -105.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateChipsTable(vec3(1251.89429, -356.2667, 68.392), vec3(0.0, 0.0, -105.0), {
                tableHidden = true,
            })

            CreateFryer(vec3(1246.99036, -354.858978, 68.8840942), vec3(0.0, 0.0, -15.0))

            CreateGriddle(vec3(1253.33142, -355.404877, 68.64), vec3(0.0, 0.0, -15.0), {
                tableHidden = true,
            })

            CreateMeatContainer(vec3(1249.310, -351.8914, 69.358), vec3(0.0, 0.0, 70.0))
            CreateMeatContainer(vec3(1248.4861, -351.7348, 69.695), vec3(0.0, 0.0, 140.0))

            CreateSpatula(vec3(1253.70776, -355.543518, 70.20), vec3(90.0, 0.0, -70.0))

            CreateBin(vec3(1248.72046, -355.452118, 68.08), vec3(0.0, 0.0, -105.0))
        end
    },
    ["gabz-burgershot"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
            ["burgershot"] = 0
        },
        required = {
            resource = "cfx-gabz-burgershot"
        },
        exec = function()
            CreateBurgerTable(vec3(-1189.199, -904.8527, 13.1093311), vec3(0.0, 0.0, -55.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(-1187.76392, -903.8479, 13.1093311), vec3(0.0, 0.0, -55.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })

            CreateChipsTable(vec3(-1186.10364, -899.5079, 13.120888), vec3(0.0, 0.0, -145.0), {
                tableHidden = true,
            })

            CreateFryer(vec3(-1184.84827, -897.090942, 13.5903292), vec3(0.0, 0.0, 215.0))
            CreateFryer(vec3(-1184.3573, -897.7921, 13.5903292), vec3(0.0, 0.0, 215.0))

            CreateGriddle(vec3(-1186.80627, -900.753357, 13.371), vec3(0.0, 0.0, 124.0), {
                tableHidden = true,
            })

            CreateMeatContainer(vec3(-1188.24976, -900.8084, 13.7320385), vec3(0.0, 0.0, 140.0))
            CreateMeatContainer(vec3(-1188.34839, -904.2641, 13.736), vec3(0.0, 0.0, 140.0))
            CreateSpatula(vec3(-1187.6876, -901.0304, 13.6899), vec3(0.0, 0.0, 40.0))
            CreateSpatula(vec3(-1185.7413, -902.7070, 14.44), vec3(90.0, 0.0, 160.0))

            CreateBin(vec3(-1190.1466, -904.4678, 12.7984), vec3(0.0, 0.0, 125.0))
        end
    },
    ["kiiya-wigwam"] = {
        jobs = {
            -- ["mechanic"] = 1, -- [job_name] = job_grade
            -- ["mechanic2"] = 1
            --
            -- OR
            -- 
            -- "mechanic", -- job_name
            -- "mechanic2"
        },
        required = {
            resource = "kiiya_wigwam"
        },
        exec = function()
            CreateBurgerTable(vec3(-854.466064, -1123.30115, 6.36887646), vec3(0.0, 0.0, 30.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            CreateBurgerTable(vec3(-853.6418, -1124.72888, 6.36887646), vec3(0.0, 0.0, 30.0), {
                tableHidden = true,
                containers = {
                    [1] = "mxc_kitchen_prop_burger_littlecontainer_salad",
                    [2] = "mxc_kitchen_prop_burger_littlecontainer_bacon",
                    [3] = "mxc_kitchen_prop_burger_littlecontainer_tomatoes",
                    [4] = "mxc_kitchen_prop_burger_littlecontainer_cheddar",
                    [5] = "mxc_kitchen_prop_burger_littlecontainer_pickles",
                    [6] = "mxc_kitchen_prop_burger_littlecontainer_onions",
                    [7] = "prop_food_ketchup",
                    [8] = "prop_food_mustard",
                }
            })
            
            CreateChipsTable(vec3(-853.7911, -1122.84753, 6.36826944), vec3(0.0, 0.0, -150.0), {
                tableHidden = true,
            })

            CreateFryer(vec3(-851.554565, -1122.2533, 6.79210758), vec3(0.0, 0.0, -150.0))
            CreateFryer(vec3(-851.1449, -1122.966, 6.79210758), vec3(0.0, 0.0, -150.0))
            CreateBin(vec3(-856.238159, -1120.97107, 6.00522137), vec3(0.0, 0.0, 30.0))
            CreateGriddle(vec3(-852.33606, -1121.12866, 6.57584), vec3(0.0, 0.0, 30))
            CreateMeatContainer(vec3(-854.7463, -1121.87085, 6.956026), vec3(0.0, 0.0, 125.0))
            CreateMeatContainer(vec3(-855.099548, -1122.07312, 6.956026), vec3(0.0, 0.0, 115.0))
            CreateSpatula(vec3(-852.097656, -1121.13123, 8.417391), vec3(90.0, 0.0, 80.0))
        end
    },
}