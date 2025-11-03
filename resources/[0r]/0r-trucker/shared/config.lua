Config = {}

Config.Framework = 'qb' -- [ 'qb' / 'esx' ]

Config.SQL = 'oxmysql'

Config.FirstStep = 6 --min
Config.Cooldown = 30 --min

Config.Ped = 's_m_m_trucker_01'

Config.PedCoords = vector4(-445.7733, -2820.2981, 6.0041, 317.7779)

Config.InvitaionTimer = 10000 --10 second for accepting invitaion.

Config.InteractionType = 'ox_target' -- [ 'drawtext' / 'qb-target' / 'ox_target' ]

Config.Blips = {
    Sprite = 477,
    Colour = 5,
    Scale = 0.6,
    Name = 'Lastebil jobb'
}

Config.DeliveryBlips = {
    name = 'Leveranse punkt',
    sprite = 615,
    color = 5,
    scale = 0.8,
}

Config.Commands = {
    OpenMenu = {
        active = false,
        command = 'truckerjob',
        item_name = 'tablet' -- for using the item you need to do action = false.
    },
    
    LeaveCommand = {
        active = true,
        command = 'leavetruckertask',
    }
}

Config.Truck = 'packer'

Config.Trailer = {
    [1] = 'freighttrailer',
    [2] = 'tr2'
}

Config.Forklifts = {
    [1] = 'forklift',
    [2] = 'handler'
}

Config.Notify = function(text, type, source)
    if (source ~= nil) then
        if source > 0 then
            
            if Config.Framework == 'qb' then
                TriggerClientEvent('QBCore:Notify', source, text, type)
            elseif Config.Framework == 'esx' then
                TriggerClientEvent('ox_lib:notify', source, {
                    title = type,
                    description = text,
                    type = type
                })
            end
        end
    else
        if Config.Framework == 'qb' then
            TriggerEvent('QBCore:Notify', text, type)
        elseif Config.Framework == 'esx' then
            lib.notify({
                title = type,
                description = text,
                type = type
            })
        end
    end
end

----------------------INITIAL SETTINGS YOU DO NOT NEED TO EDIT THESE -----------------------------

Config.TruckCoords = {
    [1] = vector4(-430.3709, -2713.8008, 6.0003, 226.4759),
}

Config.TrailerCoords = {
    [1] = vector4(-434.0056, -2710.3677, 6.0003, 225.6684),
}

Config.ForkliftCoords = {
    [1] = vector4(-438.3169, -2806.8076, 6.0001, 228.8320),
    [2] = vector4(-440.8077, -2809.4260, 6.0001, 231.0375),
}

Config.ContainerForkliftCoords = {
    [1] = vector4(-459.8324, -2717.5085, 5.9927, 320.1060),
}


Config.ObjectCoords = {
    Containers = {
        vector4(-485.5084, -2718.5166, 5.0003, 138.6446),
        vector4(-476.3734, -2709.2625, 5.0003, 133.0976),
    },
    Cargos = {
        vector4(-425.8391, -2799.8682, 5.0001, 226.7333),
        vector4(-428.2391, -2802.2682, 5.0001, 226.7333),
        vector4(-430.6391, -2804.6682, 5.0001, 226.7333),
        vector4(-432.8391, -2806.8682, 5.0001, 226.7333),
    },
    Vehicles = {
        vector4(-433.0559, -2821.2234, 6.0001, 42.0032),
        vector4(-430.3803, -2818.4753, 6.0001, 47.3595),
        vector4(-440.2821, -2809.0132, 6.0001, 229.0809),
    }
}

----------------------INITIAL SETTINGS YOU DO NOT NEED TO EDIT THESE -----------------------------





--------------------- SECTION TO BE EDITED. MISSION CORRIDOR SETTINGS --------------------------------


Config.DeliveryLocations = {
    DeliveryLocation = { --cargo delivery location
        easy = {
            [1] = vector3(176.1846, -3228.4609, 5.6024),
        },
        normal = {
            [1] = vector3(574.5592, -3028.3960, 6.0693),
        },
        medium = {
            [1] = vector3(-1647.2737, -205.2533, 55.1236),
        },
        hard = {
            [1] = vector3(-1647.2737, -205.2533, 55.123),
        }
    },
    VehicleDeliveryLocation = { --Vehicle delivery location
        easy = {
            [1] = vector3(36.0821, -1606.3314, 29.3345),
        },
        normal = {
            [1] = vector3(631.7012, 181.5951, 96.5734),
        },
        medium = {
            [1] = vector3(1209.8053, 2705.0105, 38.0054),
        },
        hard = {
            [1] = vector3(1209.8053, 2705.0105, 38.0054),
        }
    },
    ContainerDeliveryLocation = { --Container delivery location
        easy = {
            [1] = vector3(301.7198, -3219.8662, 5.782),
        },
        normal = {
            [1] = vector3(549.6287, -2982.7356, 5.8856),
        },
        medium = {
            [1] = vector3(210.8543, 2703.3223, 42.5033),
        },
        hard = {
            [1] = vector3(210.8543, 2703.3223, 42.5033),
        },
    },

    ContainerForklifts = { -- container first forklift location
        easy = {
            [1] = vector4(283.7175, -3218.4697, 5.8126, 254.2306),
        },
        normal = {
            [1] = vector4(524.5345, -2976.0146, 6.0445, 94.3741),
        },
        medium = {
            [1] = vector4(185.8246, 2706.9731, 42.3497, 16.9673),
        },
        hard = {
            [1] = vector4(185.8246, 2706.9731, 42.3497, 16.9673),
        }
    },

    Cargos = {
        easy = {
            [1] = vector4(161.5242, -3232.6997, 5.0678, 263.1421),
            [2] = vector4(161.5546, -3230.0161, 5.0672, 273.6826),
            [3] = vector4(161.5232, -3227.9221, 5.0678, 273.1189),
            [4] = vector4(161.5769, -3225.7612, 5.0667, 275.9848)
        },
        normal = {
            [1] = vector4(577.1217, -3039.3669, 5.0693, 0.9715),
            [2] = vector4(574.9883, -3039.4116, 5.0693, 358.1921),
            [3] = vector4(572.8323, -3039.4458, 5.0693, 357.3233),
            [4] = vector4(570.4559, -3039.3728, 5.0693, 351.3163)
        },
        medium = {
            [1] = vector4(-1659.3037, -205.1012, 54.2965, 242.0619),
            [2] = vector4(-1658.1133, -201.7928, 54.3407, 245.1790),
            [3] = vector4(-1656.8630, -198.4261, 54.3845, 239.7711),
            [4] = vector4(-1655.8610, -195.0613, 54.4383, 255.6009)
        },
        hard = {
            [1] = vector4(-1659.3037, -205.1012, 54.2965, 242.0619),
            [2] = vector4(-1658.1133, -201.7928, 54.3407, 245.1790),
            [3] = vector4(-1656.8630, -198.4261, 54.3845, 239.7711),
            [4] = vector4(-1655.8610, -195.0613, 54.4383, 255.6009)
        }
    },


    Vehicles = {
        easy = {
            [1] = {
                coords = vector4(43.8789, -1608.4062, 28.3967, 322.2953),
                loaded = false,
                unique_id = 1,
            },
            [2] = {
                coords = vector4(46.1427, -1610.6282, 28.3871, 292.6052),
                loaded = false,
                unique_id = 2
            },
            [3] = {
                coords = vector4(48.3394, -1612.9019, 28.3853, 317.4628),
                loaded = false,
                unique_id = 3
            }
        },
        normal = {
            [1] = {
                coords = vector4(619.1569, 173.1080, 96.4366, 254.3463),
                loaded = false
            },
            [2] = {
                coords = vector4(617.3561, 169.3745, 96.4861, 255.2338),
                loaded = false
            },
            [3] = {
                coords = vector4(615.7190, 165.7238, 96.5212, 250.2748),
                loaded = false
            }
        },
        medium = {
            [1] = {
                coords = vector4(1225.7753, 2703.7463, 37.0061, 83.8975),
                loaded = false
            },
            [2] = {
                coords = vector4(1226.7620, 2709.5620, 37.0060, 83.8975),
                loaded = false
            },
            [3] = {
                coords = vector4(1226.1738, 2714.7573, 37.0058, 90.0655),
                loaded = false
            }
        },
        hard = {
            [1] = {
                coords = vector4(1225.7753, 2703.7463, 37.0061, 83.8975),
                loaded = false
            },
            [2] = {
                coords = vector4(1226.7620, 2709.5620, 37.0060, 83.8975),
                loaded = false
            },
            [3] = {
                coords = vector4(1226.1738, 2714.7573, 37.0058, 90.0655),
                loaded = false
            }
        }
    },

    Containers = {
        easy = {
            [1] = vector4(305.1633, -3227.2449, 5.0066, 274.2063),
            [2] = vector4(304.9653, -3235.8569, 5.0658, 262.6756),
        },
        normal = {
            [1] = vector4(549.0758, -2974.1487, 5.0445, 356.4871),
            [2] = vector4(539.4295, -2974.2717, 5.0445, 19.3049),
        },
        medium = {
            [1] = vector4(179.1057, 2722.3555, 41.1746, 2.7781),
            [2] = vector4(187.3717, 2723.5718, 41.3283, 19.2379),
        },
        hard = {
            [1] = vector4(179.1057, 2722.3555, 41.1746, 2.7781),
            [2] = vector4(187.3717, 2723.5718, 41.3283, 19.2379),
        }
    },

    FinishLocation = {
        [1] = vector4(-523.92, -2851.82, 6.1, 134.35)
    }
}





Config.Tasks = {
    [1] = {
        unique_id = 1,
        level = 1,
        title = 'Vehicle Transport',
        exp = 10,
        reward = 5000,
        icon = 'img/easyicon.svg',
        jobtype = 'vehicle',
        difficulty = 'easy'
    },
    [2] = {
        unique_id = 2,
        level = 2,
        title = 'Vehicle Transport',
        exp = 20,
        reward = 6000,
        icon = 'img/normalicon.svg',
        jobtype = 'vehicle',
        difficulty = 'normal'
    },
    [3] = {
        unique_id = 3,
        level = 3,
        title = 'Vehicle Transport',
        exp = 30,
        reward = 7000,
        icon = 'img/mediumicon.svg',
        jobtype = 'vehicle',
        difficulty = 'medium'
    },
    [4] = {
        unique_id = 4,
        level = 3,
        title = 'Vehicle Transport',
        exp = 40,
        reward = 7000,
        icon = 'img/hardicon.svg',
        jobtype = 'vehicle',
        difficulty = 'hard'
    },
    [5] = {
        unique_id = 5,
        level = 2,
        title = 'Cargo Job',
        exp = 10,
        reward = 8000,
        icon = 'img/easyicon.svg',
        jobtype = 'cargo',
        difficulty = 'easy'
    },
    [6] = {
        unique_id = 6,
        level = 2,
        title = 'Cargo Job',
        exp = 20,
        reward = 9000,
        icon = 'img/normalicon.svg',
        jobtype = 'cargo',
        difficulty = 'normal'
    },
    [7] = {
        unique_id = 7,
        level = 2,
        title = 'Cargo Job',
        exp = 30,
        reward = 10000,
        icon = 'img/mediumicon.svg',
        jobtype = 'cargo',
        difficulty = 'medium'
    },
    [8] = {
        unique_id = 8,
        level = 2,
        title = 'Cargo Job',
        exp = 40,
        reward = 10000,
        icon = 'img/hardicon.svg',
        jobtype = 'cargo',
        difficulty = 'hard'
    },
    [9] = {
        unique_id = 9,
        level = 3,
        title = 'Container Job',
        exp = 10,
        reward = 12000,
        icon = 'img/easyicon.svg',
        jobtype = 'container',
        difficulty = 'easy'
    },
    [10] = {
        unique_id = 10,
        level = 3,
        title = 'Container Job',
        exp = 20,
        reward = 14000,
        icon = 'img/normalicon.svg',
        jobtype = 'container',
        difficulty = 'normal'
    },
    [11] = {
        unique_id = 11,
        level = 3,
        title = 'Container Job',
        exp = 30,
        reward = 18000,
        icon = 'img/mediumicon.svg',
        jobtype = 'container',
        difficulty = 'medium'
    },
    [12] = {
        unique_id = 12,
        level = 3,
        title = 'Container Job',
        exp = 40,
        reward = 18000,
        icon = 'img/hardicon.svg',
        jobtype = 'container',
        difficulty = 'hard'
    }
}