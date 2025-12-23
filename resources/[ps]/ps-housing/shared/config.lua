PropertiesTable = {}
ApartmentsTable = {}

exports('GetProperties', function() return PropertiesTable end)
exports('GetApartments', function() return ApartmentsTable end)

Config = {}

-- If you're not utilizing ox_lib, it's time to question your approach.
Config.Target = "ox" -- "ox" or "qb"
Config.Notify = "ox" -- "ox" or "qb"
Config.Radial = "ox" -- "ox" or "qb"
Config.Inventory = "ox" -- "ox" or "qb"
Config.Logs = "qb" -- "qb"

-- Anyone provided with keys to a property has the ability to modify its furnishings.
Config.AccessCanEditFurniture = true

-- Draw the poly for the property
Config.DebugMode = false

function Debug(...)
    if Config.DebugMode then
        print(...)
    end
end

-- Log System
Config.EnableLogs = false

-- Enables Dynamic Doors
Config.DynamicDoors = true

Config.PoliceJobNames = {  -- add multiple police jobs that are allowed to raid properties!
    "police",
    -- "police2",
    -- "police3",
}

Config.MinGradeToRaid = 3  -- Minimum grade to raid a property

Config.RaidTimer = 5  -- 5 minutes

Config.RaidItem = "police_stormram"  -- The item required to raid a property

-- If you are using ox_inventory, it is encouraged to use the consume property within data/items.lua and keeping this config option false
Config.ConsumeRaidItem = false          -- Whether or not to consume the raid item upon successful entry.

-- Set your Real Estate jobs here
Config.RealtorJobNames = { -- add multiple realestate jobs that are allowed to sell properties!
    "realestate",
    -- "realestate2",
    -- "realestate3",
}

-- If you are utilizing qb-banking and wish for the funds to be deposited directly into the Realestate bank account, set this value to true. 
-- In case you are using an alternative Boss Menu, replace the qb-banking export with the appropriate script export or event.
Config.QBManagement = false

-- Realtor Commisions based on job grade, the rest goes to the owner, if any.
Config.Commissions = {
    [0] = 0.05, -- 5% commision for each sale
    [1] = 0.10,
    [2] = 0.15,
    [3] = 0.20,
    [4] = 0.25,
}

-- Set this value to false if you don't want to assign a starting apartment.
Config.StartingApartment = true

--- With this enabled, the customizer will open when starting apartment is false.
Config.ShowCustomizerWhenNoStartingApartment = true

Config.Apartments = {
    ["Integrity Way"] = {
        label = "Integrity Way",
        door = { x = 269.73, y = -640.75, z = 42.02, h = 249.07, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/e5a352a3-afb1-4452-ab52-e239e53d901a.png",
                label = "Outside",
            },
        },
        shell = "Apartment Furnished",
    },

    ["South Rockford Drive"] = {
        label = "South Rockford Drive",
        door = { x = -667.02, y = -1105.24, z = 14.63, h = 242.32, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/aa88b5df-c4c8-4706-beb0-8d8197e0ccff.png",
                label = "Outside",
            },
        },
        shell = "Apartment Furnished",
    },

    ['Morningwood Blvd'] = {
        label = 'Morningwood Blvd',
        door = { x = -1288.52, y = -430.51, z = 35.15, h = 124.81, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/c53dbc10-d161-4b34-a095-316949588f33.png",
                label = "Outside",
            },
        },
        shell = "Apartment Furnished",
    },

    ['Tinsel Towers'] = {
        label = 'Tinsel Towers',
        door = { x = -619.29, y = 37.69, z = 43.59, h = 181.03, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/0663c90e-2e90-426d-80ea-a780727b4a76.png",
                label = "Outside",
            },
        },
        shell = "Apartment Furnished",
    },

    ['Fantastic Plaza'] = {
        label = 'Fantastic Plaza',
        door = { x = 291.517, y = -1078.674, z = 29.405, h = 270.75, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/d618a25e-2f88-47c5-b065-515cbd34cb3f.png",
                label = "Outside",
            },
        },
        shell = "Apartment Furnished",
    },

    ---ipl
    ['Modern 1 Apartment'] = {
        label = 'Modern 1 Apartment',
        door = { x = -771.18, y = 319.64, z = 85.66, h = 351.95, length = 1, width = 2 },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/d618a25e-2f88-47c5-b065-515cbd34cb3f.png",
                label = "Outside",
            },
        },
        interior = vector3(-786.8663, 315.7642, 217.6385),
        thickness = 7.5,
        zone = {
            vector3(-787.3, 317.37, 219.5),
            vector3(-787.29, 314.34, 219.5),
            vector3(-780.56, 314.15, 219.5),
            vector3(-780.54, 343.62, 219.5),
            vector3(-793.98, 343.54, 219.5),
            vector3(-793.33, 333.82, 219.5),
            vector3(-794.68, 339.83, 219.5),
            vector3(-800.69, 339.94, 219.5),
            vector3(-807.54, 334.88, 219.5),
            vector3(-807.29, 331.75, 219.5),
            vector3(-799.8, 321.23, 219.5)
        },
        shell = "mlo",
    },
}

-- Shells provided by K4MB1 https://www.k4mb1maps.com/
Config.Shells = {
    ["mlo"] = {
        label = "Mlo",
        doorOffset = { x = -0.5, y = -2.3, z = 0.0, h = 90.0, width = 1.5 },
        stash = {
            maxweight = 100000,
            slots = 12,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/e39bd4a6-bc3f-41e7-876e-cc03d77f953b.jpg",
                label = "Motel",
            },
        }
    },

    ["Standard Motel"] = {
        label = "Standard Motel",
        hash = `standardmotel_shell`,
        doorOffset = { x = -0.5, y = -2.3, z = 0.0, h = 90.0, width = 1.5 },
        stash = {
            maxweight = 100000,
            slots = 12,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/fb1f1038-2b38-4cee-b031-e0bca4c108ed.webp",
                label = "Motel",
            },
        }
    },

    ["Modern Hotel"] = {
        label = "Modern Hotel",
        hash = `modernhotel_shell`,
        doorOffset = { x = 4.98, y = 4.35, z = 0.0, h = 179.79, width = 2.0  },
        stash = {
            maxweight = 150000,
            slots = 20,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/33d4b3e2-9c5a-43d8-a43e-f111f25a62df.webp",
                label = "Angle 1",
            },
            {
                url = "https://files.fivemerr.com/images/7dc8efd9-d2c7-4878-a7d7-74d69e47cc96.webp",
                label = "Angle 2",
            },
        }
    },

    ["Apartment Furnished"] = {
        label = "Apartment Furnished",
        hash = `furnitured_midapart`,
        doorOffset = { x = 1.44, y = -10.25, z = 0.0, h = 0.0, width = 1.5  },
        stash = {
            maxweight = 200000,
            slots = 25,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/884a835f-9d5d-4121-8576-b23c51f48a00.webp",
                label = "Bathroom",
            },
            {
                url = "https://files.fivemerr.com/images/3381c0b8-1e57-4aa7-bb61-5b1202523db9.webp",
                label = "Bedroom",
            },
            {
                url = "https://files.fivemerr.com/images/5b5b66a5-50f5-437c-9fb8-ebb5a7ecec11.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/5e07d5e9-c069-4db1-a677-d2d0a02def70.webp",
                label = "Kitchen and Dining",
            },
            {
                url = "https://files.fivemerr.com/images/41998ae1-e2f0-4e8a-b9e3-4613e46b3356.webp",
                label = "Living Room Angle 1",
            },
            {
                url = "https://files.fivemerr.com/images/b60325be-e75c-4985-89f2-6e2dfe65951c.webp",
                label = "Living Room Angle 2",
            },
        },
    },

    ["Apartment Unfurnished"] = {
        label = "Apartment Unfurnished",
        hash = `shell_v16mid`,
        doorOffset = { x = 1.34, y = -14.36, z = -0.5, h = 354.08, width = 1.5  },
        stash = {
            maxweight = 200000,
            slots = 25,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/90238f10-e65e-4c89-a879-6be664194258.webp",
                label = "Bathroom",
            },
            {
                url = "https://files.fivemerr.com/images/edfcda70-bca6-419c-84b5-11e173e9edc3.webp",
                label = "Bedroom",
            },
            {
                url = "https://files.fivemerr.com/images/aed9c846-7314-4869-948f-3262e1d141ee.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/a51a4844-2141-472f-bde2-0c07a940ddd0.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/bcbc0b02-5648-4eb2-bd16-5585a2f14e12.webp",
                label = "Living Room",
            },
        },
    },

    ["Apartment 2 Unfurnished"] = {
        label = "Apartment 2 Unfurnished",
        hash = `shell_v16low`,
        doorOffset = { x = 4.69, y = -6.5, z = -1.0, h = 358.50, width = 1.5  },
        stash = {
            maxweight = 200000,
            slots = 25,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/6e111f0d-a663-4baf-9f64-e38e8c2c6cf8.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/5202fb7b-c178-4a30-8113-2b5d7bd45ea8.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/f3676be4-49c5-4b4a-9c56-e5ceb228329c.webp",
                label = "Living Room",
            },
        },
    },

    ["Garage"] = {
        label = "Garage",
        hash = `shell_garagem`,
        doorOffset = { x = 14.0, y = 1.7, z = -0.76, h = 88.49, width = 2.0  },
        stash = {
            maxweight = 500000,
            slots = 50,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/dad29136-63f4-486a-8b0c-73bf6717ac10.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/b94621eb-1c3d-4cd6-b849-bd74fe94b601.webp",
                label = "Garage",
            },
        },
    },

    ["Office"] = {
        label = "Office",
        hash = `shell_office1`,
        doorOffset = { x = 1.2, y = 4.90, z = -0.73, h = 180.0, width = 2.0  },
        stash = {
            maxweight = 250000,
            slots = 30,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/b6894303-56a5-4ed6-9c3c-3108563b32b5.webp",
                label = "Entance",
            },
            {
                url = "https://files.fivemerr.com/images/938945b9-fa86-4b88-8264-870c8d25b780.webp",
                label = "Office",
            },
        },
    },

    ["Store"] = {
        label = "Store",
        hash = `shell_store1`,
        doorOffset = { x = -2.69, y = -4.56, z = -0.62, h = 1.91, width = 2.0  },
        stash = {
            maxweight = 500000,
            slots = 50,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/4b071bca-fd50-4d41-ba83-f9080c2da0be.webp",
                label = "Room 1",
            },
            {
                url = "https://files.fivemerr.com/images/ef1ccd1f-85b8-4681-abdd-c798b73eb1e2.webp",
                label = "Room 2",
            },
        },
    },

    ["Warehouse"] = {
        label = "Warehouse",
        hash = `shell_warehouse1`,
        doorOffset = { x = -8.96, y = 0.11, z = -0.95, h = 270.64, width = 2.0  },
        stash = {
            maxweight = 1000000,
            slots = 100,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/35d75b18-aa4f-4226-9b42-8e8ceb723946.webp",
                label = "Angle 1",
            },
            {
                url = "https://files.fivemerr.com/images/b25f0c5d-9c6a-43e4-b082-eac8d1730f98.webp",
                label = "Angle 2",
            },
        },
    },

    ["Container"] = {
        label = "Container",
        hash = `container_shell`,
        doorOffset = { x = 0.05, y = -5.7, z = -0.22, h = 1.7, width = 2.2  },
        stash = {
            maxweight = 500000,
            slots = 100,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/29930411-18a3-4e39-bb4b-80bb5ca9c233.webp",
                label = "Container",
            },
        },
    },

    ["2 Floor House"] = {
        label = "2 Floor House",
        hash = `shell_michael`,
        doorOffset = { x = -9.6, y = 5.63, z = -4.07, h = 268.55, width = 2.0  },
        stash = {
            maxweight = 300000,
            slots = 50,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/5b3fc4b4-fbc7-4020-bb63-50d5bd5ae1ca.webp",
                label = "Bathroom",
            },
            {
                url = "https://files.fivemerr.com/images/a7537dd9-94d7-47ad-bd74-ae3c7fc728d3.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/75f3cc72-ace3-40af-836f-40112fde2ba8.webp",
                label = "Floor 2",
            },
            {
                url = "https://files.fivemerr.com/images/348e6af7-f247-49a0-a4d4-e99995f20d7f.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/9e8689a9-5860-41b5-b5f1-df9f68cfaea2.webp",
                label = "Living Room",
            },
            {
                url = "https://files.fivemerr.com/images/e4cb286e-acb2-42a4-b41a-e31b0482d7a7.webp",
                label = "Room 1",
            },
            {
                url = "https://files.fivemerr.com/images/b3c0eeec-b5e7-4f41-a82b-f4bdf954c1a7.webp",
                label = "Room 2",
            },
            {
                url = "https://files.fivemerr.com/images/0f327cda-e432-4fd3-9002-973544f3b46a.webp",
                label = "Room 3",
            },
            {
                url = "https://files.fivemerr.com/images/5e2e0778-2709-4bb0-a17d-ac6154fdbd77.webp",
                label = "Room 3 Dresser",
            },
        },
    },

    ["House 1"] = {
        label = "House 1",
        hash = `shell_frankaunt`,
        doorOffset = { x = -0.34, y = -5.97, z = -0.57, h = 357.23, width = 2.0  },
        stash = {
            maxweight = 200000,
            slots = 50,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/5b3fc4b4-fbc7-4020-bb63-50d5bd5ae1ca.webp",
                label = "Bathroom",
            },
            {
                url = "https://files.fivemerr.com/images/71df6160-68b0-4233-a8df-abc0b76401a0.webp",
                label = "Dining Room",
            },
            {
                url = "https://files.fivemerr.com/images/5830cc1b-fd3b-4ff5-8e7b-4a9c81725daf.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/7be14444-b37c-4ad1-b215-e126525f23b0.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/f7e3d82b-26d3-4550-acdb-a5d6f2aacdce.webp",
                label = "Living Room",
            },
            {
                url = "https://files.fivemerr.com/images/b0d64302-f411-40fd-9d08-b2c19473960b.webp",
                label = "Room 1",
            },
            {
                url = "https://files.fivemerr.com/images/5b3fc4b4-fbc7-4020-bb63-50d5bd5ae1ca.webp",
                label = "Room 2",
            },
        },
    },

    ["House 2"] = {
        label = "House 2",
        hash = `shell_ranch`,
        doorOffset = { x = -1.23, y = -5.54, z = -1.1, h = 272.21, width = 2.0  },
        stash = {
            maxweight = 500000,
            slots = 50,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/5f9b5a4a-d607-4fef-954e-aab0c25457d6.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/31be06b1-d092-41e4-bd90-b23ca06fdf51.webp",
                label = "Hallway",
            },
            {
                url = "https://files.fivemerr.com/images/a498685d-31bc-487c-83be-d479529dc36e.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/87cbc4d9-e3aa-4709-9504-26a56816b3d9.webp",
                label = "Main Area",
            },
            {
                url = "https://files.fivemerr.com/images/2bc3d6b6-3d22-4865-82dd-594c2d48fad9.webp",
                label = "Room",
            },
        },
    },

    ["House 3"] = {
        label = "House 3",
        hash = `shell_lester`,
        doorOffset = { x = -1.61, y = -6.02, z = -0.37, h = 357.7, width = 2.0  },
        stash = {
            maxweight = 15000,
            slots = 20,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/c43c554f-8bc4-4028-9d6e-599aff60c4e8.jpeg",
                label = "Angle 1",
            },
            {
                url = "https://files.fivemerr.com/images/a2cf4128-2d3a-4aa4-a19b-186edc7813c5.jpeg",
                label = "Angle 2",
            },
            {
                url = "https://files.fivemerr.com/images/5a669e54-2080-45fd-bf8c-0dd9075e3258.jpeg",
                label = "Entrance",
            },
        },
    },

    ["House 4"] = {
        label = "House 4",
        hash = `shell_trevor`,
        doorOffset = { x = 0.2, y = -3.82, z = -0.41, h = 358.4, width = 2.0  },
        stash = {
            maxweight = 10000,
            slots = 12,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/cfc6d14e-d198-427a-a45c-fa1e0b1a8121.webp",
                label = "Bathroom",
            },
            {
                url = "https://files.fivemerr.com/images/30f5c5b2-8591-4fef-9ebf-2095c508605b.webp",
                label = "Entrance",
            },
            {
                url = "https://files.fivemerr.com/images/9babd5ff-7421-4a38-9b86-4900b3c0901f.webp",
                label = "Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/d2dda0ca-aa9d-4826-9cd0-be6e1ee37f6b.webp",
                label = "Living Room",
            },
            {
                url = "https://files.fivemerr.com/images/9309b115-3266-48af-952d-cdcb39573b3e.webp",
                label = "Room 1",
            },
            {
                url = "https://files.fivemerr.com/images/2c5625ed-af05-49f3-a7ca-256fef131988.webp",
                label = "Room 2",
            },
        },
    },

    ["Trailer"] = {
        label = "Trailer",
        hash = `shell_trailer`,
        doorOffset = { x = -1.27, y = -2.08, z = -0.48, h = 358.84, width = 2.0  },
        stash = {
            maxweight = 10000,
            slots = 12,
        },
        imgs = {
            {
                url = "https://files.fivemerr.com/images/a52b4053-ffb5-430c-a578-1aa09ebea723.webp",
                label = "Entrance and Kitchen",
            },
            {
                url = "https://files.fivemerr.com/images/603bc770-1a8f-43a1-b8d2-d15f9af87f59.webp",
                label = "Main",
            },
            {
                url = "https://files.fivemerr.com/images/222716c0-9a27-4269-8c5b-698c218ec2d9.webp",
                label = "Room",
            },
        },
    },
}

Config.FurnitureTypes = {
    ["storage"] = function(entity, property_id, shell, id)
        local stash = ("property_%s"):format(property_id)
        id = type(id) == "boolean" and stash or stash..id

        Framework[Config.Target].AddTargetEntity(entity, "Storage", "fas fa-box-open", function()
            local stashConfig = Config.Shells[shell].stash
            Framework[Config.Inventory].OpenInventory('property_'..property_id, stashConfig, property_id)
        end)

        local property = Property.Get(property_id)
        property.storageTarget = property.storageTarget or {}
        property.storageTarget[entity] = id
    end,

    ["clothing"] = function(entity, property_id)
        Framework[Config.Target].AddTargetEntity(entity, "Clothing", "fas fa-shirt", function()
            local heading = GetEntityHeading(cache.ped)
            SetEntityHeading(cache.ped, heading - 180.0)
            TriggerEvent("qb-clothing:client:openOutfitMenu")
        end)

        local property = Property.Get(property_id)
        property.clothingTarget = entity
    end
}

Config.Furnitures = {
    {
        category = "Prerequisites",
        items = {
            { ["object"] = "v_res_tre_storagebox", ["price"] = 0, ["label"] = "Storage Unit", ["type"] = "storage", ["max"] = 2 },
            { ["object"] = "v_res_tre_wardrobe", ["price"] = 0, ["label"] = "Wardrobe", ["type"] = "clothing", ["max"] = 2 },
        }
    },

    {
category = "Sofaer",
items = {
    { object = "miss_rub_couch_01", price = 1500, label = "Gammel sofa" },
    { object = "prop_fib_3b_bench", price = 3500, label = "Treseters sofa" },
    { object = "prop_ld_farm_chair01", price = 1200, label = "Gammel stol" },
    { object = "prop_ld_farm_couch01", price = 1500, label = "Gammel treseters sofa" },
    { object = "prop_ld_farm_couch02", price = 1500, label = "Gammel stripete sofa" },
    { object = "v_res_d_armchair", price = 1500, label = "Gammel lenestol gul" },
    { object = "v_res_fh_sofa", price = 18500, label = "Hjørnesofa" },
    { object = "v_res_mp_sofa", price = 18500, label = "Hjørnesofa 2" },
    { object = "v_res_d_sofa", price = 3500, label = "Sofa modell 1" },
    { object = "v_res_j_sofa", price = 3500, label = "Sofa modell 2" },
    { object = "v_res_mp_stripchair", price = 3500, label = "Sofa modell 3" },
    { object = "v_res_m_h_sofa_sml", price = 3500, label = "Sofa modell 4" },
    { object = "v_res_r_sofa", price = 3500, label = "Sofa modell 5" },
    { object = "v_res_tre_sofa", price = 3500, label = "Sofa modell 6" },
    { object = "v_res_tre_sofa_mess_a", price = 3500, label = "Slitt sofa A" },
    { object = "v_res_tre_sofa_mess_b", price = 3500, label = "Slitt sofa B" },
    { object = "v_res_tre_sofa_mess_c", price = 3500, label = "Slitt sofa C" },
    { object = "v_res_tt_sofa", price = 3500, label = "Sofa modell 10" },
    { object = "prop_rub_couch02", price = 3500, label = "Sofa modell 11" },
    { object = "v_ilev_m_sofa", price = 10000, label = "Hvit sofa" },
    { object = "v_med_p_sofa", price = 5000, label = "Brun skinnsofa" },
    { object = "v_club_officesofa", price = 2500, label = "Sliten rød sofa" },
    { object = "bkr_prop_clubhouse_sofa_01a", price = 5000, label = "Svart sofa" },
    { object = "apa_mp_h_stn_sofacorn_01", price = 25000, label = "Hjørnesofa 3" },
    { object = "prop_couch_lg_02", price = 5000, label = "Sofa i trestil" },
    { object = "apa_mp_h_stn_sofacorn_10", price = 25000, label = "Hjørnesofa 4" },
    { object = "apa_mp_h_yacht_sofa_02", price = 5000, label = "Brun sofa" },
    { object = "apa_mp_h_yacht_sofa_01", price = 25000, label = "Lang hvit sofa" },
    { object = "prop_couch_01", price = 5000, label = "Sofa med puter" },
    { object = "prop_couch_03", price = 5000, label = "Gul sofa" },
    { object = "prop_couch_04", price = 5000, label = "Skinnsofa med puter" },
    { object = "prop_couch_lg_05", price = 2500, label = "Cordfløyelsofa" },
    { object = "prop_couch_lg_06", price = 5000, label = "Brun skinnsofa 2" },
    { object = "prop_couch_lg_07", price = 5000, label = "Sofa med puter 2" },
    { object = "prop_couch_lg_08", price = 5000, label = "Brun skinnsofa 3" },
    { object = "prop_couch_sm1_07", price = 2500, label = "Skinnsofa hjørne" },
    { object = "prop_couch_sm2_07", price = 2500, label = "Skinnsofa rett" },
    { object = "prop_couch_sm_06", price = 2500, label = "Liten skinnsofa" },
    { object = "apa_mp_h_stn_sofa2seat_02", price = 5000, label = "Toseters sofa" },
    { object = "apa_mp_h_stn_sofacorn_05", price = 25000, label = "Hjørnesofa 5" },
    { object = "apa_mp_h_stn_sofacorn_06", price = 25000, label = "Hjørnesofa 6" },
    { object = "apa_mp_h_stn_sofacorn_07", price = 25000, label = "Hjørnesofa 7" },
    { object = "apa_mp_h_stn_sofacorn_08", price = 25000, label = "Hjørnesofa 8" },
    { object = "apa_mp_h_stn_sofacorn_09", price = 25000, label = "Hjørnesofa 9" },
    { object = "ex_mp_h_off_sofa_003", price = 5000, label = "Blå stoffsofa" },
    { object = "ex_mp_h_off_sofa_01", price = 5000, label = "Hvit skinnsofa" },
    { object = "ex_mp_h_off_sofa_02", price = 5000, label = "Svart skinnsofa" },
    { object = "hei_heist_stn_sofa2seat_03", price = 5000, label = "Moderne sofa" },
    { object = "hei_heist_stn_sofa2seat_06", price = 5000, label = "Brun sofa" },
    { object = "hei_heist_stn_sofa3seat_01", price = 5000, label = "Chaiselong" },
    { object = "hei_heist_stn_sofa3seat_02", price = 5000, label = "Moderne sofa 2" },
    { object = "hei_heist_stn_sofa3seat_06", price = 5000, label = "Moderne sofa 3" },
    { object = "imp_prop_impexp_sofabed_01a", price = 7500, label = "Sovesofa" },
    { object = "prop_t_sofa_02", price = 7500, label = "Sovesofa 2" },
}
    },

    {
category = "Stoler",
items = {
    { object = "v_res_d_highchair", price = 1800, label = "Barnestol" },
    { object = "apa_mp_h_stn_chairstrip_03", price = 2500, label = "Sittestol 4" },
    { object = "v_res_fa_chair01", price = 2000, label = "Stol 1" },
    { object = "v_res_fa_chair02", price = 2000, label = "Stol 2" },
    { object = "v_res_fh_barcchair", price = 2200, label = "Barstol" },
    { object = "v_res_fh_dineeamesa", price = 1800, label = "Kjøkkenstol 1" },
    { object = "v_res_fh_dineeamesb", price = 1800, label = "Kjøkkenstol 2" },
    { object = "v_res_fh_dineeamesc", price = 1800, label = "Kjøkkenstol 3" },
    { object = "v_res_fh_easychair", price = 2500, label = "Lenestol" },
    { object = "v_res_fh_kitnstool", price = 1500, label = "Kjøkkenkrakk" },
    { object = "v_res_fh_singleseat", price = 2200, label = "Høy stol" },
    { object = "v_res_jarmchair", price = 3000, label = "Lenestol med armlener" },
    { object = "v_res_j_dinechair", price = 1800, label = "Kjøkkenstol 4" },
    { object = "v_res_j_stool", price = 1500, label = "Krakke" },
    { object = "v_res_mbchair", price = 2000, label = "Designstol" },
    { object = "v_res_m_armchair", price = 3200, label = "Lenestol 2" },
    { object = "v_res_m_dinechair", price = 1800, label = "Kjøkkenstol 5" },
    { object = "v_res_study_chair", price = 2500, label = "Studie-/kontorstol" },
    { object = "v_res_trev_framechair", price = 2000, label = "Stol med ramme" },
    { object = "v_res_tre_chair", price = 1800, label = "Trestol" },
    { object = "v_res_tre_officechair", price = 3500, label = "Kontorstol" },
    { object = "v_res_tre_stool", price = 1500, label = "Trekrakk" },
    { object = "v_res_tre_stool_leather", price = 2200, label = "Skinnkrakk" },
    { object = "v_res_tre_stool_scuz", price = 1200, label = "Slitt krakk" },
    { object = "v_med_p_deskchair", price = 3500, label = "Skrivebordsstol" },
    { object = "v_med_p_easychair", price = 3000, label = "Komfortstol" },
    { object = "v_med_whickerchair1", price = 2500, label = "Kurvstol" },
    { object = "prop_direct_chair_01", price = 2000, label = "Regissørstol" },
    { object = "prop_direct_chair_02", price = 2000, label = "Regissørstol 2" },
    { object = "prop_yacht_lounger", price = 4500, label = "Yacht-lenestol" },
    { object = "prop_yacht_seat_01", price = 4000, label = "Yacht-stol 1" },
    { object = "prop_yacht_seat_02", price = 4000, label = "Yacht-stol 2" },
    { object = "prop_yacht_seat_03", price = 4000, label = "Yacht-stol 3" },
    { object = "v_ret_chair_white", price = 900, label = "Hvit stol" },
    { object = "v_ret_chair", price = 900, label = "Enkel stol" },
    { object = "v_ret_ta_stool", price = 900, label = "Bar-/krakkstol" },
    { object = "prop_cs_office_chair", price = 1800, label = "Kontorstol 2" },
    { object = "apa_mp_h_yacht_armchair_01", price = 5500, label = "Hvit lenestol" },
    { object = "v_club_barchair", price = 1600, label = "Barstol 2" },
    { object = "prop_off_chair_04", price = 2800, label = "Skrivebordsstol 2" },
    { object = "v_club_stagechair", price = 3200, label = "Scene-lenestol rosa" },
    { object = "v_club_officechair", price = 3000, label = "Skrivebordsstol 3" },
    { object = "prop_armchair_01", price = 3000, label = "Lenestol enkel" },
    { object = "prop_bar_stool_01", price = 1600, label = "Barstol" },
    { object = "apa_mp_h_yacht_stool_01", price = 1800, label = "Hvit puff" },
    { object = "apa_mp_h_stn_chairarm_12", price = 2800, label = "Sittestol 3" },
    { object = "apa_mp_h_stn_chairstool_12", price = 1500, label = "Fotskammel" },
    { object = "prop_chair_03", price = 900, label = "Trestol enkel" },
    { object = "prop_couch_sm_05", price = 3200, label = "Cordfløyel lenestol" },
    { object = "prop_couch_sm_07", price = 3000, label = "Hvit lenestol 2" },
    { object = "prop_couch_sm_02", price = 3000, label = "Oransje lenestol" },
    { object = "apa_mp_h_stn_sofa_daybed_01", price = 6000, label = "Loungestol" },
    { object = "apa_mp_h_stn_sofa_daybed_02", price = 6000, label = "Loungestol 2" },
    { object = "apa_mp_h_din_chair_04", price = 2800, label = "Moderne stol" },
    { object = "apa_mp_h_din_chair_08", price = 2800, label = "Moderne stol 2" },
    { object = "apa_mp_h_din_chair_09", price = 2800, label = "Moderne stol 3" },
    { object = "apa_mp_h_din_chair_12", price = 2800, label = "Moderne stol 4" },
    { object = "apa_mp_h_din_stool_04", price = 2200, label = "Moderne krakk" },
    { object = "apa_mp_h_stn_chairarm_01", price = 3000, label = "Moderne lenestol 1" },
    { object = "apa_mp_h_stn_chairarm_02", price = 3000, label = "Moderne lenestol 2" },
    { object = "apa_mp_h_stn_chairarm_03", price = 3000, label = "Moderne lenestol 3" },
    { object = "apa_mp_h_stn_chairarm_09", price = 3000, label = "Moderne lenestol 4" },
    { object = "apa_mp_h_stn_chairarm_11", price = 3000, label = "Moderne lenestol 5" },
    { object = "apa_mp_h_stn_chairarm_13", price = 3000, label = "Moderne lenestol 6" },
    { object = "apa_mp_h_stn_chairarm_24", price = 3000, label = "Moderne lenestol 7" },
    { object = "apa_mp_h_stn_chairarm_25", price = 3000, label = "Moderne lenestol 8" },
    { object = "apa_mp_h_stn_chairarm_26", price = 3000, label = "Moderne lenestol 9" },
    { object = "apa_mp_h_stn_chairstrip_04", price = 2600, label = "Moderne stol 5" },
    { object = "apa_mp_h_stn_chairstrip_05", price = 2600, label = "Moderne stol 6" },
    { object = "apa_mp_h_stn_chairstrip_08", price = 2600, label = "Moderne stol 7" },
    { object = "apa_mp_h_stn_foot_stool_01", price = 1800, label = "Puff" },
    { object = "apa_mp_h_stn_foot_stool_02", price = 1800, label = "Puff 2" },
    { object = "apa_mp_h_yacht_barstool_01", price = 2200, label = "Barstol yacht" },
    { object = "ba_prop_int_glam_stool", price = 2200, label = "Barstol glam" },
    { object = "ba_prop_battle_club_chair_01", price = 3500, label = "Kontorstol premium" },
    { object = "ba_prop_battle_club_chair_02", price = 3500, label = "Kontorstol premium 2" },
    { object = "ba_prop_battle_club_chair_03", price = 3500, label = "Kontorstol premium 3" },
    { object = "ba_prop_battle_control_seat", price = 4500, label = "Gamingstol" },
}
    },

    {
category = "Oppbevaring",
items = {
    { object = "v_res_cabinet", price = 12000, label = "Stort skap" },
    { object = "v_res_d_dressingtable", price = 9000, label = "Sminkebord" },
    { object = "v_res_d_sideunit", price = 7000, label = "Sidebord" },
    { object = "v_res_fh_sidebrddine", price = 7500, label = "Skjenk" },
    { object = "v_res_fh_sidebrdlngb", price = 8000, label = "Lang skjenk" },
    { object = "v_res_mbbedtable", price = 4500, label = "Nattbord" },
    { object = "v_res_j_tvstand", price = 9000, label = "TV-benk" },
    { object = "v_res_mbdresser", price = 10000, label = "Kommode" },
    { object = "v_res_mbottoman", price = 6500, label = "Oppbevaringspuff" },
    { object = "v_res_mconsolemod", price = 8000, label = "Konsollbord" },
    { object = "v_res_mcupboard", price = 11000, label = "Skap" },
    { object = "v_res_mdchest", price = 9500, label = "Kiste" },
    { object = "v_res_msoncabinet", price = 10000, label = "Skap med dører" },
    { object = "v_res_m_armoire", price = 14000, label = "Garderobeskap" },
    { object = "v_res_m_sidetable", price = 6000, label = "Lite sidebord" },
    { object = "v_res_son_desk", price = 9500, label = "Skrivebord" },
    { object = "v_res_tre_bedsidetable", price = 4500, label = "Nattbord tre" },
    { object = "v_res_tre_bedsidetableb", price = 5000, label = "Nattbord tre 2" },
    { object = "v_res_tre_smallbookshelf", price = 7000, label = "Liten bokhylle" },
    { object = "v_res_tre_storageunit", price = 9000, label = "Oppbevaringsenhet" },
    { object = "v_res_tre_wardrobe", price = 15000, label = "Klesskap" },
    { object = "v_res_tre_wdunitscuz", price = 6000, label = "Slitt treenhet" },

    { object = "prop_devin_box_closed", price = 500, label = "Oppbevaringsboks" },
    { object = "prop_mil_crate_01", price = 800, label = "Militærkasse 1" },
    { object = "prop_mil_crate_02", price = 800, label = "Militærkasse 2" },

    { object = "prop_ld_int_safe_01", price = 12000, label = "Safe" },
    { object = "prop_toolchest_05", price = 20000, label = "Verktøybenk" },

    { object = "v_corp_filecablow", price = 3500, label = "Arkivskap lavt" },
    { object = "v_corp_filecabtall", price = 4500, label = "Arkivskap høyt" },

    { object = "apa_mp_h_str_shelffloorm_02", price = 10000, label = "Moderne skap stort" },
    { object = "v_ilev_frnkwarddr1", price = 9000, label = "Skap (Franklin)" },
    { object = "prop_coathook_01", price = 1200, label = "Kleshenger" },

    { object = "v_corp_lowcabdark01", price = 4000, label = "Arkivskap lavt svart" },
    { object = "v_corp_tallcabdark01", price = 5000, label = "Arkivskap høyt svart" },
    { object = "v_corp_cabshelves01", price = 6000, label = "Arkivskap med hyller" },
    { object = "v_corp_offshelf", price = 6000, label = "Kontorhylle" },

    { object = "v_61_lng_mesh_unitc", price = 6500, label = "Bokhylle hvit" },
    { object = "ba_wardrobe", price = 14000, label = "Garderobeskap" },

    { object = "apa_mp_h_str_sideboardl_06", price = 9000, label = "Moderne skjenk" },
    { object = "apa_mp_h_str_sideboardl_09", price = 9500, label = "Moderne skjenk 2" },
    { object = "apa_mp_h_str_shelfwallm_01", price = 8500, label = "Vegghylle" },
    { object = "apa_mp_h_str_sideboardl_11", price = 10000, label = "Moderne skjenk 3" },

    { object = "imp_prop_impexp_parts_rack_03a", price = 7000, label = "Bildel-hylle" },
    { object = "imp_prop_impexp_parts_rack_04a", price = 7000, label = "Bildel-hylle 2" },
    { object = "imp_prop_impexp_parts_rack_05a", price = 7000, label = "Bildel-hylle 3" },

    { object = "apa_mp_h_bed_chestdrawer_02", price = 9000, label = "Kommode med skuffer" },
    { object = "hei_heist_bed_chestdrawer_04", price = 9500, label = "Kommode med skuffer 2" },

    { object = "prop_rub_cabinet", price = 500, label = "Rustent arkivskap" },

    { object = "prop_tv_cabinet_03", price = 7000, label = "Liten TV-benk" },
    { object = "prop_tv_cabinet_04", price = 7500, label = "Liten TV-benk 2" },
    { object = "prop_tv_cabinet_05", price = 8000, label = "Liten TV-benk 3" },

    { object = "apa_mp_h_str_shelffreel_01", price = 8500, label = "Åpen hylle (IKEA-stil)" },
    { object = "apa_mp_h_str_sideboardl_13", price = 10000, label = "Moderne skap 4" },
    { object = "apa_mp_h_str_sideboardl_14", price = 10500, label = "Moderne skap 5" },
    { object = "apa_mp_h_str_sideboardm_02", price = 9500, label = "Moderne skap 6" },

    { object = "bkr_prop_biker_garage_locker_01", price = 8000, label = "Garderobeskap MC" },
    { object = "gr_prop_gr_bench_04b", price = 6000, label = "Arbeidsbenk" },
}
    },

    {
category = "Elektronikk",
items = {
    { object = "prop_trailr_fridge", price = 2500, label = "Gammelt kjøleskap" },
    { object = "v_res_fh_speaker", price = 1200, label = "Høyttaler" },
    { object = "v_res_fh_speakerdock", price = 900, label = "Høyttalerdokking" },
    { object = "v_res_fh_bedsideclock", price = 400, label = "Vekkerklokke" },
    { object = "v_res_fa_phone", price = 700, label = "Telefon" },
    { object = "v_res_fh_towerfan", price = 1500, label = "Tårnvifte" },
    { object = "v_res_fa_fan", price = 900, label = "Vifte" },

    { object = "v_res_lest_bigscreen", price = 4500, label = "Stor TV" },
    { object = "v_res_lest_monitor", price = 1800, label = "Skjerm" },
    { object = "prop_ld_monitor_01", price = 1200, label = "Kontorskjerm" },

    { object = "prop_ld_lap_top", price = 3500, label = "Laptop" },
    { object = "prop_laptop_01a", price = 4200, label = "Åpen laptop" },
    { object = "prop_dyn_pc", price = 6500, label = "Stasjonær PC" },
    { object = "prop_keyboard_01b", price = 600, label = "Tastatur" },
    { object = "prop_mouse_01b", price = 400, label = "Datamus" },
    { object = "v_res_mousemat", price = 250, label = "Musematte" },
    { object = "v_res_pcheadset", price = 1200, label = "Headset" },

    { object = "v_res_pcspeaker", price = 1000, label = "PC-høyttaler" },
    { object = "v_res_pcwoofer", price = 1300, label = "PC-subwoofer" },

    { object = "prop_tv_flat_03b", price = 3500, label = "Liten flatskjerm-TV" },
    { object = "prop_tv_flat_02", price = 6000, label = "Stående flatskjerm-TV" },
    { object = "prop_tv_flat_michael", price = 7500, label = "Vegghengt TV" },
    { object = "prop_tv_flat_01", price = 10000, label = "Stor flatskjerm-TV" },

    { object = "apa_mp_h_str_avunits_01", price = 8500, label = "TV-møbel 1" },
    { object = "apa_mp_h_str_avunits_04", price = 8500, label = "TV-møbel 2" },
    { object = "apa_mp_h_str_avunitl_01_b", price = 9000, label = "TV-møbel 3" },
    { object = "apa_mp_h_str_avunitl_04", price = 9000, label = "TV-møbel 4" },
    { object = "apa_mp_h_str_avunitm_01", price = 8000, label = "TV-møbel 5" },
    { object = "apa_mp_h_str_avunitm_03", price = 8000, label = "TV-møbel 6" },

    { object = "prop_arcade_01", price = 15000, label = "Arkademaskin" },
    { object = "prop_console_01", price = 3500, label = "Spillkonsoll" },
    { object = "prop_controller_01", price = 800, label = "Kontroller" },
    { object = "v_res_tre_dvdplayer", price = 900, label = "DVD-spiller" },

    { object = "prop_cs_cctv", price = 1200, label = "Overvåkningskamera" },
    { object = "prop_cctv_cam_01a", price = 1500, label = "Overvåkningskamera 2" },
    { object = "prop_cctv_cam_07a", price = 1700, label = "Overvåkningskamera 3" },
    { object = "prop_cctv_mon_02", price = 2200, label = "Overvåkningsmonitor" },
    { object = "prop_dest_cctv_02", price = 2500, label = "Overvåkningsmonitor 2" },

    { object = "prop_speaker_05", price = 2000, label = "Vegghøyttaler" },
    { object = "prop_speaker_08", price = 2500, label = "Trehøyttaler" },
    { object = "prop_speaker_01", price = 1500, label = "Høyttaler" },

    { object = "ba_prop_battle_club_speaker_small", price = 3000, label = "Liten høyttalerboks" },
    { object = "ba_prop_battle_club_speaker_med", price = 4500, label = "Høyttalerboks" },
    { object = "ba_prop_battle_club_speaker_large", price = 6500, label = "Stor høyttalerboks" },

    { object = "prop_cs_remote_01", price = 300, label = "Fjernkontroll" },
    { object = "prop_portable_hifi_01", price = 1200, label = "Radio" },
    { object = "prop_dj_deck_02", price = 7000, label = "DJ-bord" },
    { object = "v_club_vu_deckcase", price = 12000, label = "DJ-sett" },

    { object = "v_res_printer", price = 2500, label = "Skriver" },
    { object = "v_ret_gc_phone", price = 900, label = "Kontortelefon" },
    { object = "apa_mp_h_acc_phone_01", price = 600, label = "Gammeldags telefon" },
    { object = "v_corp_servercln", price = 14000, label = "Serverrack" },
}
    },

    {
category = "Senger",
items = {
    { object = "v_res_d_bed", price = 3500, label = "Enkeltseng" },
    { object = "v_res_lestersbed", price = 4000, label = "Dobbeltseng enkel" },
    { object = "v_res_mbbed", price = 4500, label = "Dobbeltseng klassisk" },
    { object = "v_res_mdbed", price = 4800, label = "Dobbeltseng moderne" },
    { object = "v_res_msonbed", price = 4200, label = "Dobbeltseng standard" },
    { object = "v_res_tre_bed1", price = 3800, label = "Tremøbel seng 1" },
    { object = "v_res_tre_bed2", price = 4000, label = "Tremøbel seng 2" },
    { object = "v_res_tt_bed", price = 4500, label = "Dobbeltseng mørk" },

    { object = "apa_mp_h_bed_with_table_02", price = 12000, label = "Eksklusiv seng med nattbord" },
    { object = "apa_mp_h_bed_wide_05", price = 11000, label = "Stor dobbeltseng (rød)" },
    { object = "apa_mp_h_bed_double_08", price = 8500, label = "Moderne dobbeltseng firkantet" },
    { object = "apa_mp_h_bed_double_09", price = 9000, label = "Moderne dobbeltseng" },

    { object = "apa_mp_h_yacht_bed_01", price = 16000, label = "King size-seng" },
    { object = "apa_mp_h_yacht_bed_02", price = 16500, label = "King size-seng luksus" },

    { object = "bkr_prop_biker_campbed_01", price = 1200, label = "Feltseng" },
    { object = "ex_prop_exec_bed_01", price = 3000, label = "Liten seng" },
    { object = "gr_prop_bunker_bed_01", price = 2500, label = "Enkel køyeseng" },
    { object = "p_mbbed_s", price = 3700, label = "Dobbeltseng enkel modell" },
}

    },

    {
category = "Belysning",
items = {
    { object = "v_corp_cd_desklamp", price = 450, label = "Kontorlampe" },
    { object = "v_res_desklamp", price = 400, label = "Skrivebordslampe" },
    { object = "v_res_d_lampa", price = 350, label = "Bordlampe enkel" },
    { object = "v_res_fa_lamp1on", price = 500, label = "Bordlampe moderne" },

    { object = "v_res_fh_floorlamp", price = 1500, label = "Gulvlampe" },
    { object = "v_res_fh_lampa_on", price = 550, label = "Bordlampe 2" },
    { object = "v_res_j_tablelamp1", price = 450, label = "Bordlampe klassisk" },
    { object = "v_res_j_tablelamp2", price = 500, label = "Bordlampe klassisk 2" },
    { object = "v_res_mdbedlamp", price = 400, label = "Nattbordslampe" },

    { object = "v_res_mplanttongue", price = 600, label = "Dekorlampe plante" },
    { object = "v_res_mtblelampmod", price = 650, label = "Bordlampe moderne" },
    { object = "v_res_m_lampstand", price = 1200, label = "Gulvlampe stativ" },
    { object = "v_res_m_lampstand2", price = 1300, label = "Gulvlampe stativ 2" },
    { object = "v_res_m_lamptbl", price = 500, label = "Bordlampe 3" },

    { object = "v_res_tre_lightfan", price = 2200, label = "Takvifte med lys" },
    { object = "v_res_tre_talllamp", price = 1700, label = "Høy gulvlampe" },
    { object = "v_ret_fh_walllighton", price = 700, label = "Vegglampe" },
    { object = "v_ret_gc_lamp", price = 600, label = "Dekorlampe" },

    { object = "prop_dummy_light", price = 300, label = "Blinkende lys" },
    { object = "prop_ld_cont_light_01", price = 650, label = "Side-vegglampe" },
    { object = "V_44_D_emis", price = 200, label = "Testlys" },

    { object = "prop_wall_light_07a", price = 900, label = "Lykt vegglampe" },
    { object = "prop_wall_light_01a", price = 300, label = "Enkel vegglampe" },

    { object = "v_serv_tu_light2_", price = 1200, label = "Industriell lampe" },
    { object = "v_serv_tu_light3_", price = 1300, label = "Industriell lampe 2" },

    { object = "ba_prop_battle_lights_ceiling_l_a", price = 2500, label = "Taklampe hengende" },
    { object = "v_med_p_floorlamp", price = 2200, label = "Stor gulvlampe" },
    { object = "v_club_vu_lamp", price = 900, label = "Smal gulvlampe" },

    { object = "ba_prop_battle_lights_wall_l_a", price = 800, label = "Vegglampe 2" },
    { object = "ba_prop_battle_lights_ceiling_l_c", price = 2600, label = "Taklampe hengende 2" },
    { object = "ba_prop_battle_lights_ceiling_l_b", price = 4200, label = "Lysekrone" },
    { object = "ba_prop_battle_lights_wall_l_c", price = 850, label = "Vegglampe 3" },
    { object = "ba_prop_battle_lights_wall_l_b", price = 900, label = "Vegglampe 4" },

    { object = "hei_heist_lit_lightpendant_02", price = 2800, label = "Pendellampe" },
    { object = "prop_oldlight_01b", price = 650, label = "Gammel vegglampe" },

    { object = "apa_mp_h_lit_floorlampnight_07", price = 1600, label = "Stemningslampe blå" },

    { object = "apa_mp_h_ceiling_light_01", price = 1800, label = "Taklampe kommersiell" },
    { object = "apa_mp_h_ceiling_light_01_day", price = 1800, label = "Taklampe kommersiell 2" },
    { object = "apa_mp_h_ceiling_light_02", price = 2000, label = "Taklampe moderne" },
    { object = "apa_mp_h_ceiling_light_02_day", price = 2000, label = "Taklampe moderne 2" },

    { object = "ba_prop_battle_lights_ceiling_l_d", price = 1900, label = "Taklampe industriell" },
    { object = "ba_prop_battle_lights_ceiling_l_f", price = 2100, label = "Taklampe industriell 2" },
    { object = "ba_prop_battle_lights_ceiling_l_e", price = 2200, label = "Taklampe industriell 3" },

    { object = "apa_mp_h_floorlamp_a", price = 1400, label = "Gulvlampe enkel" },
    { object = "apa_mp_h_floorlamp_b", price = 1500, label = "Gulvlampe enkel 2" },
    { object = "apa_mp_h_floorlamp_c", price = 1600, label = "Gulvlampe enkel 3" },
    { object = "apa_mp_h_floor_lamp_int_08", price = 1700, label = "Gulvlampe interiør" },

    { object = "apa_mp_h_lampbulb_multiple_a", price = 2300, label = "Taklampe med flere pærer" },

    { object = "apa_mp_h_lit_floorlamp_02", price = 1800, label = "Gulvlampe design" },
    { object = "apa_mp_h_lit_floorlampnight_14", price = 1900, label = "Gulvlampe nattlys" },
    { object = "apa_mp_h_lit_floorlamp_03", price = 1700, label = "Gulvlampe design 2" },
    { object = "apa_mp_h_lit_floorlamp_06", price = 1750, label = "Gulvlampe design 3" },
    { object = "apa_mp_h_lit_floorlamp_10", price = 1850, label = "Gulvlampe design 4" },
    { object = "apa_mp_h_lit_floorlamp_13", price = 1950, label = "Gulvlampe design 5" },
    { object = "apa_mp_h_lit_floorlamp_17", price = 2050, label = "Gulvlampe design 6" },

    { object = "apa_mp_h_lit_lamptablenight_16", price = 550, label = "Nattlampe" },
    { object = "apa_mp_h_lit_lamptablenight_24", price = 600, label = "Nattlampe 2" },
    { object = "apa_mp_h_lit_lamptable_005", price = 650, label = "Nattlampe 3" },
    { object = "apa_mp_h_lit_lamptable_04", price = 650, label = "Nattlampe 4" },
    { object = "apa_mp_h_lit_lamptable_09", price = 700, label = "Nattlampe 5" },
    { object = "apa_mp_h_lit_lamptable_14", price = 750, label = "Nattlampe 6" },
    { object = "apa_mp_h_lit_lamptable_17", price = 800, label = "Nattlampe 7" },
    { object = "apa_mp_h_yacht_table_lamp_01", price = 1200, label = "Luksus nattlampe" },
}

    },

    {
category = "Bord",
items = {
    { object = "v_res_d_coffeetable", price = 1200, label = "Sofabord" },
    { object = "v_res_d_roundtable", price = 1400, label = "Rundt bord" },
    { object = "v_res_d_smallsidetable", price = 800, label = "Lite sidebord" },

    { object = "v_res_fh_coftablea", price = 1300, label = "Sofabord A" },
    { object = "v_res_fh_coftableb", price = 1350, label = "Sofabord B" },
    { object = "v_res_fh_coftbldisp", price = 1500, label = "Utstillingsbord" },
    { object = "v_res_fh_diningtable", price = 4200, label = "Spisebord" },

    { object = "v_res_j_coffeetable", price = 1250, label = "Sofabord 2" },
    { object = "v_res_j_lowtable", price = 1100, label = "Lavt bord" },

    { object = "v_res_mdbedtable", price = 700, label = "Nattbord" },
    { object = "v_res_mddesk", price = 2800, label = "Skrivebord" },
    { object = "v_res_msidetblemod", price = 1000, label = "Moderne sidebord" },
    { object = "v_res_m_console", price = 2000, label = "Konsollbord" },
    { object = "v_res_m_dinetble_replace", price = 4500, label = "Spisebord 2" },
    { object = "v_res_m_h_console", price = 2200, label = "Konsollbord høy" },

    { object = "v_res_m_stool", price = 500, label = "Krakk" },

    { object = "v_res_tre_sideboard", price = 3800, label = "Skjenk" },
    { object = "v_res_tre_table2", price = 1600, label = "Bord" },
    { object = "v_res_tre_tvstand", price = 2500, label = "TV-benk" },
    { object = "v_res_tre_tvstand_tall", price = 2800, label = "TV-benk høy" },

    { object = "v_med_p_coffeetable", price = 1400, label = "Sofabord moderne" },
    { object = "v_med_p_desk", price = 3000, label = "Kontorpult" },

    { object = "prop_yacht_table_01", price = 6000, label = "Yachtbord" },
    { object = "prop_yacht_table_02", price = 6500, label = "Yachtbord 2" },
    { object = "prop_yacht_table_03", price = 7000, label = "Yachtbord 3" },

    { object = "v_ret_csr_table", price = 1200, label = "Butikkbord" },
    { object = "v_res_mconsoletrad", price = 1800, label = "Tradisjonelt sidebord" },

    { object = "v_ilev_liconftable_sml", price = 3500, label = "Møtebord lite" },
    { object = "v_ret_tablesml", price = 900, label = "Lite sidebord" },

    { object = "apa_mp_h_yacht_coffee_table_02", price = 5200, label = "Sofabord luksus brun" },
    { object = "apa_mp_h_yacht_side_table_01", price = 2600, label = "Sidebord brun" },
    { object = "apa_mp_h_yacht_side_table_02", price = 2600, label = "Rundt sidebord" },
    { object = "apa_mp_h_tab_sidelrg_04", price = 3000, label = "Rundt sidebord stort" },

    { object = "v_club_vu_table", price = 1800, label = "Dekketøy bord" },
    { object = "apa_mp_h_tab_sidelrg_07", price = 3200, label = "Sofabord glass" },

    { object = "bkr_prop_weed_table_01b", price = 900, label = "Sammenleggbart bord" },
    { object = "ba_prop_int_trad_table", price = 1500, label = "Ståbord" },

    { object = "apa_mp_h_str_sideboards_02", price = 4200, label = "Sidebord glass" },
    { object = "apa_mp_h_yacht_coffee_table_01", price = 5500, label = "Sofabord luksus moderne" },

    { object = "apa_mp_h_din_table_04", price = 6000, label = "Spisebord glass" },

    { object = "xm_prop_base_staff_desk_01", price = 12000, label = "Arbeidsstasjon komplett" },

    { object = "apa_mp_h_tab_coffee_07", price = 2200, label = "Trekantet sidebord" },
    { object = "apa_mp_h_tab_coffee_08", price = 2200, label = "Hvitt sidebord" },

    { object = "apa_mp_h_tab_sidelrg_01", price = 2600, label = "Sidebord glass" },
    { object = "apa_mp_h_tab_sidelrg_02", price = 2700, label = "Sidebord glass 2" },
    { object = "apa_mp_h_tab_sidesml_01", price = 1400, label = "Sammenleggbart bord" },

    { object = "ba_prop_int_edgy_table_01", price = 3800, label = "Marmorbord" },
    { object = "ba_prop_int_edgy_table_02", price = 4200, label = "Marmorbord høyt" },

    { object = "xm_prop_lab_desk_01", price = 5000, label = "Laboratoriebord" },
}

    },

    {
category = "Bad",
items = {
    { ["object"] = "prop_ld_toilet_01", ["price"] = 1200, ["label"] = "Toalett (enkelt)" },
    { ["object"] = "prop_toilet_01", ["price"] = 1500, ["label"] = "Toalett (standard)" },
    { ["object"] = "prop_toilet_02", ["price"] = 1800, ["label"] = "Toalett (moderne)" },

    { ["object"] = "prop_sink_02", ["price"] = 900, ["label"] = "Servant 1" },
    { ["object"] = "prop_sink_04", ["price"] = 1100, ["label"] = "Servant 2" },
    { ["object"] = "prop_sink_05", ["price"] = 1300, ["label"] = "Servant 3" },
    { ["object"] = "prop_sink_06", ["price"] = 1500, ["label"] = "Servant 4" },

    { ["object"] = "prop_soap_disp_01", ["price"] = 250, ["label"] = "Såpedispenser" },
    { ["object"] = "prop_shower_rack_01", ["price"] = 450, ["label"] = "Dusjhylle" },

    { ["object"] = "prop_handdry_01", ["price"] = 1200, ["label"] = "Håndtørker 1" },
    { ["object"] = "prop_handdry_02", ["price"] = 1500, ["label"] = "Håndtørker 2" },

    { ["object"] = "prop_towel_rail_01", ["price"] = 350, ["label"] = "Håndkleholder 1" },
    { ["object"] = "prop_towel_rail_02", ["price"] = 450, ["label"] = "Håndkleholder 2" },

    { ["object"] = "prop_towel_01", ["price"] = 150, ["label"] = "Håndkle" },
    { ["object"] = "v_res_mbtowel", ["price"] = 200, ["label"] = "Håndkle (brettet)" },
    { ["object"] = "v_res_mbtowelfld", ["price"] = 250, ["label"] = "Håndkle (stablet)" },

    { ["object"] = "v_res_mbath", ["price"] = 6000, ["label"] = "Badekar (klassisk)" },
    { ["object"] = "apa_mp_h_bathtub_01", ["price"] = 9000, ["label"] = "Badekar (moderne)" },

    { ["object"] = "v_res_mbsink", ["price"] = 1800, ["label"] = "Servant med skap" },
    { ["object"] = "v_ilev_mm_faucet", ["price"] = 500, ["label"] = "Vannkran" },

    { ["object"] = "v_res_tre_washbasket", ["price"] = 600, ["label"] = "Vaskekurv" },

    { ["object"] = "prop_toilet_soap_02", ["price"] = 200, ["label"] = "Såpeskål" },
    { ["object"] = "prop_bar_sink_01", ["price"] = 1400, ["label"] = "Servant (bar)" },

    { ["object"] = "prop_toilet_brush_01", ["price"] = 180, ["label"] = "Toalettbørste" },
    { ["object"] = "prop_toilet_roll_01", ["price"] = 120, ["label"] = "Toalettpapir" },
    { ["object"] = "prop_toilet_roll_02", ["price"] = 150, ["label"] = "Toalettpapir (dobbel)" },

    { ["object"] = "prop_toilet_shamp_01", ["price"] = 220, ["label"] = "Sjampoflaske" },
    { ["object"] = "prop_toilet_shamp_02", ["price"] = 250, ["label"] = "Sjampoflaske 2" },
}

    },

    {
category = "Veggdekor",
items = {
    { ["object"] = "apa_p_h_acc_artwalll_02", ["price"] = 4500, ["label"] = "Maleri med struktur" },
    { ["object"] = "v_ind_cs_toolboard", ["price"] = 1200, ["label"] = "Verktøytavle" },
    { ["object"] = "apa_mp_stilts_bed_art", ["price"] = 1800, ["label"] = "3D veggkunst" },
    { ["object"] = "ex_office_swag_paintings03", ["price"] = 3500, ["label"] = "Moderne maleri" },

    { ["object"] = "ex_mp_h_acc_artwallm_03", ["price"] = 2800, ["label"] = "Abstrakt maleri" },
    { ["object"] = "ex_p_h_acc_artwallm_04", ["price"] = 2800, ["label"] = "Abstrakt maleri II" },
    { ["object"] = "ex_p_h_acc_artwalll_01", ["price"] = 5200, ["label"] = "Abstrakt maleri (stor)" },
    { ["object"] = "apa_p_h_acc_artwalll_03", ["price"] = 3000, ["label"] = "Abstrakt kunst" },
    { ["object"] = "ex_mp_h_acc_artwallm_02", ["price"] = 2800, ["label"] = "Abstrakt kunst II" },
    { ["object"] = "ex_p_h_acc_artwallm_03", ["price"] = 2800, ["label"] = "Abstrakt kunst III" },

    { ["object"] = "apa_mp_stilts_a_study_pics", ["price"] = 2000, ["label"] = "Veggbilder" },
    { ["object"] = "apa_mp_h_acc_artwallm_02", ["price"] = 3000, ["label"] = "Abstrakt kunst IV" },
    { ["object"] = "apa_mp_h_acc_artwalll_02", ["price"] = 3500, ["label"] = "Abstrakt kunst V" },
    { ["object"] = "apa_mp_h_acc_artwallm_04", ["price"] = 3000, ["label"] = "Abstrakt kunst VI" },

    { ["object"] = "prop_dart_bd_cab_01", ["price"] = 1500, ["label"] = "Dartskive med skap" },
    { ["object"] = "prop_dart_bd_01", ["price"] = 900, ["label"] = "Dartskive" },

    { ["object"] = "hei_heist_acc_artwalll_01", ["price"] = 2200, ["label"] = "Dekorpanel" },
    { ["object"] = "hei_heist_acc_artgolddisc_01", ["price"] = 1800, ["label"] = "Gullskive dekor I" },
    { ["object"] = "hei_heist_acc_artgolddisc_02", ["price"] = 1800, ["label"] = "Gullskive dekor II" },
    { ["object"] = "hei_heist_acc_artgolddisc_03", ["price"] = 1800, ["label"] = "Gullskive dekor III" },
    { ["object"] = "hei_heist_acc_artgolddisc_04", ["price"] = 1800, ["label"] = "Gullskive dekor IV" },

    { ["object"] = "v_ilev_ra_doorsafe", ["price"] = 6000, ["label"] = "Eksklusiv veggdekor" },
}

    },

    {
category = "Kjøkken",
items = {
    { ["object"] = "prop_washer_01", ["price"] = 1200, ["label"] = "Vaskemaskin 1" },
    { ["object"] = "prop_washer_02", ["price"] = 1200, ["label"] = "Vaskemaskin 2" },
    { ["object"] = "prop_washer_03", ["price"] = 1200, ["label"] = "Vaskemaskin 3" },
    { ["object"] = "prop_washing_basket_01", ["price"] = 150, ["label"] = "Vasketøyskurv" },
    { ["object"] = "v_res_fridgemoda", ["price"] = 2500, ["label"] = "Kjøleskap 1" },
    { ["object"] = "v_res_fridgemodsml", ["price"] = 2000, ["label"] = "Kjøleskap 2" },
    { ["object"] = "prop_fridge_01", ["price"] = 1800, ["label"] = "Kjøleskap 3" },
    { ["object"] = "prop_fridge_03", ["price"] = 2000, ["label"] = "Kjøleskap 4" },
    { ["object"] = "prop_cooker_03", ["price"] = 2500, ["label"] = "Komfyr" },
    { ["object"] = "prop_micro_01", ["price"] = 1200, ["label"] = "Mikrobølgeovn 1" },
    { ["object"] = "prop_micro_02", ["price"] = 1200, ["label"] = "Mikrobølgeovn 2" },
    { ["object"] = "prop_wok", ["price"] = 500, ["label"] = "Wokpanne" },
    { ["object"] = "v_res_cakedome", ["price"] = 350, ["label"] = "Kakedeksel" },
    { ["object"] = "v_res_fa_chopbrd", ["price"] = 250, ["label"] = "Skjærebrett" },
    { ["object"] = "v_res_mutensils", ["price"] = 300, ["label"] = "Kjøkkenredskaper" },
    { ["object"] = "v_res_pestle", ["price"] = 200, ["label"] = "Morter" },
    { ["object"] = "v_ret_ta_paproll", ["price"] = 100, ["label"] = "Kjøkkenpapir 1" },
    { ["object"] = "v_ret_ta_paproll2", ["price"] = 100, ["label"] = "Kjøkkenpapir 2" },
    { ["object"] = "v_ret_fh_pot01", ["price"] = 300, ["label"] = "Kjele 1" },
    { ["object"] = "v_ret_fh_pot02", ["price"] = 300, ["label"] = "Kjele 2" },
    { ["object"] = "v_ret_fh_pot05", ["price"] = 300, ["label"] = "Kjele 3" },
    { ["object"] = "prop_pot_03", ["price"] = 300, ["label"] = "Kjele 4" },
    { ["object"] = "prop_pot_04", ["price"] = 300, ["label"] = "Kjele 5" },
    { ["object"] = "prop_pot_05", ["price"] = 300, ["label"] = "Kjele 6" },
    { ["object"] = "prop_pot_06", ["price"] = 300, ["label"] = "Kjele 7" },
    { ["object"] = "prop_pot_rack", ["price"] = 250, ["label"] = "Kjeleramme" },
    { ["object"] = "prop_kitch_juicer", ["price"] = 400, ["label"] = "Juicemaskin" },
    { ["object"] = "v_res_ovenhobmod", ["price"] = 5000, ["label"] = "Komfyr med ovn" },
    { ["object"] = "v_res_mkniferack", ["price"] = 200, ["label"] = "Knivstativ" },
    { ["object"] = "v_res_mchopboard", ["price"] = 250, ["label"] = "Skjærefjøl" },
    { ["object"] = "prop_cs_kitchen_cab_l", ["price"] = 3500, ["label"] = "Kjøkkenskap bred" },
    { ["object"] = "prop_cs_kitchen_cab_r", ["price"] = 2500, ["label"] = "Kjøkkenskap smal" },
    { ["object"] = "v_res_tre_fridge", ["price"] = 3000, ["label"] = "Kjøleskap tre" },
    { ["object"] = "apa_mp_h_acc_coffeemachine_01", ["price"] = 1200, ["label"] = "Kaffemaskin" },
    { ["object"] = "p_new_j_counter_02", ["price"] = 1500, ["label"] = "Kjøkkenbenk" },
    { ["object"] = "prop_bar_pump_09", ["price"] = 900, ["label"] = "Drikkepumpe 1" },
    { ["object"] = "prop_bar_pump_01", ["price"] = 900, ["label"] = "Drikkepumpe 2" },
    { ["object"] = "prop_chip_fryer", ["price"] = 1500, ["label"] = "Friteuse" },
    { ["object"] = "prop_cleaver", ["price"] = 300, ["label"] = "Kjøttkniv" },
    { ["object"] = "prop_coffee_mac_02", ["price"] = 1200, ["label"] = "Kaffemaskin 2" },
    { ["object"] = "prop_coffee_mac_01", ["price"] = 1200, ["label"] = "Kaffemaskin 3" },
    { ["object"] = "prop_cs_fork", ["price"] = 50, ["label"] = "Gaffel" },
    { ["object"] = "prop_cs_sink_filler", ["price"] = 150, ["label"] = "Vannfyller til vask" },
    { ["object"] = "prop_toaster_01", ["price"] = 400, ["label"] = "Brødrister" },
    { ["object"] = "prop_cs_plate_01", ["price"] = 50, ["label"] = "Tallerken" },
    { ["object"] = "prop_foodprocess_01", ["price"] = 1500, ["label"] = "Matprosessor" },
    { ["object"] = "prop_food_sugarjar", ["price"] = 150, ["label"] = "Sukkerkrukke" },
    { ["object"] = "prop_juice_dispenser", ["price"] = 900, ["label"] = "Juice-dispenser" },
    { ["object"] = "prop_knife_stand", ["price"] = 250, ["label"] = "Knivholder" },
    { ["object"] = "prop_knife", ["price"] = 200, ["label"] = "Kniv 2" },
    { ["object"] = "prop_micro_04", ["price"] = 1200, ["label"] = "Mikrobølgeovn 4" },
    { ["object"] = "v_ret_fh_plate3", ["price"] = 50, ["label"] = "Tallerken 5" },
    { ["object"] = "v_ilev_tt_plate01", ["price"] = 50, ["label"] = "Tallerken 6" },
    { ["object"] = "v_res_fa_grater", ["price"] = 200, ["label"] = "Rivjern" },
    { ["object"] = "v_res_tt_pizzaplate", ["price"] = 150, ["label"] = "Pizzatallerken" },
    { ["object"] = "v_ret_247_ketchup2", ["price"] = 100, ["label"] = "Ketchupflaske" },
}

    },

    {
category = "Planter",
items = {
    { ["object"] = "prop_fib_plant_01", ["price"] = 300, ["label"] = "Fiberglassplante" },
    { ["object"] = "v_corp_bombplant", ["price"] = 350, ["label"] = "Bombplante" },
    { ["object"] = "v_res_mflowers", ["price"] = 350, ["label"] = "Blomsterplante" },
    { ["object"] = "v_res_mvasechinese", ["price"] = 350, ["label"] = "Kinesisk blomstervase" },
    { ["object"] = "v_res_m_bananaplant", ["price"] = 350, ["label"] = "Bananplante" },
    { ["object"] = "v_res_m_palmplant1", ["price"] = 350, ["label"] = "Palmeplante" },
    { ["object"] = "v_res_m_palmstairs", ["price"] = 350, ["label"] = "Palmeplante 2" },
    { ["object"] = "v_res_m_urn", ["price"] = 350, ["label"] = "Urneplante" },
    { ["object"] = "v_res_rubberplant", ["price"] = 350, ["label"] = "Gummiplante" },
    { ["object"] = "v_res_tre_plant", ["price"] = 350, ["label"] = "Treplante" },
    { ["object"] = "v_res_tre_tree", ["price"] = 350, ["label"] = "Tre" },
    { ["object"] = "v_med_p_planter", ["price"] = 350, ["label"] = "Plantepotte" },
    { ["object"] = "v_ret_flowers", ["price"] = 200, ["label"] = "Blomster" },
    { ["object"] = "v_ret_j_flowerdisp", ["price"] = 200, ["label"] = "Blomster 1" },
    { ["object"] = "v_ret_j_flowerdisp_white", ["price"] = 200, ["label"] = "Blomster 2" },
    { ["object"] = "v_res_m_vasefresh", ["price"] = 400, ["label"] = "Frisk blomstervase" },
    { ["object"] = "v_res_rosevasedead", ["price"] = 400, ["label"] = "Rosa vase 2" },
    { ["object"] = "v_res_exoticvase", ["price"] = 400, ["label"] = "Eksotisk blomstervase" },
    { ["object"] = "v_res_rosevase", ["price"] = 400, ["label"] = "Rosa vase" },
    { ["object"] = "prop_pot_plant_6a", ["price"] = 400, ["label"] = "Hengende plante" },
    { ["object"] = "prop_pot_plant_02a", ["price"] = 400, ["label"] = "Blomsterpotte" },
    { ["object"] = "apa_mp_h_acc_plant_palm_01", ["price"] = 400, ["label"] = "Palmeplante 2" },
    { ["object"] = "prop_plant_interior_05a", ["price"] = 400, ["label"] = "Blomsterkasse" },
    { ["object"] = "prop_plant_int_01a", ["price"] = 400, ["label"] = "Plante" },
    { ["object"] = "prop_plant_int_01b", ["price"] = 400, ["label"] = "Plante 2" },
    { ["object"] = "prop_plant_int_02a", ["price"] = 400, ["label"] = "Plante 3" },
    { ["object"] = "prop_plant_int_02b", ["price"] = 400, ["label"] = "Plante 4" },
    { ["object"] = "prop_plant_int_03a", ["price"] = 400, ["label"] = "Plante 5" },
    { ["object"] = "prop_plant_int_03b", ["price"] = 400, ["label"] = "Plante 6" },
    { ["object"] = "prop_plant_int_03c", ["price"] = 400, ["label"] = "Plante 7" },
    { ["object"] = "prop_plant_int_04a", ["price"] = 400, ["label"] = "Plante 8" },
    { ["object"] = "prop_plant_int_04c", ["price"] = 400, ["label"] = "Plante 9" },
    { ["object"] = "prop_plant_int_05b", ["price"] = 400, ["label"] = "Blomsterkasse 2" },
    { ["object"] = "prop_pot_plant_01a", ["price"] = 400, ["label"] = "Plantepotte 2" },
    { ["object"] = "prop_pot_plant_01b", ["price"] = 400, ["label"] = "Plantepotte 3" },
    { ["object"] = "prop_pot_plant_01c", ["price"] = 400, ["label"] = "Plantepotte 4" },
    { ["object"] = "prop_pot_plant_01d", ["price"] = 400, ["label"] = "Plantepotte 5" },
    { ["object"] = "prop_pot_plant_01e", ["price"] = 400, ["label"] = "Plantepotte 6" },
    { ["object"] = "prop_pot_plant_03b", ["price"] = 400, ["label"] = "Plantepotte 7" },
    { ["object"] = "prop_pot_plant_05a", ["price"] = 400, ["label"] = "Plantepotte 8" },
    { ["object"] = "prop_pot_plant_05b", ["price"] = 400, ["label"] = "Plantepotte 9" },
    { ["object"] = "p_int_jewel_plant_01", ["price"] = 400, ["label"] = "Plantepotte 10" },
    { ["object"] = "p_int_jewel_plant_02", ["price"] = 400, ["label"] = "Plantepotte 11" },
    { ["object"] = "apa_mp_h_acc_vase_flowers_01", ["price"] = 400, ["label"] = "Plantepotte 12" },
    { ["object"] = "apa_mp_h_acc_vase_flowers_02", ["price"] = 400, ["label"] = "Plantepotte 13" },
    { ["object"] = "apa_mp_h_acc_vase_flowers_03", ["price"] = 400, ["label"] = "Plantepotte 14" },
    { ["object"] = "apa_mp_h_acc_vase_flowers_04", ["price"] = 400, ["label"] = "Plantepotte 15" },
}

    },

    {
category = "Detaljer",
items = {
    { ["object"] = "v_res_r_figcat", ["price"] = 300, ["label"] = "Figur Katt" },
    { ["object"] = "v_res_r_figclown", ["price"] = 300, ["label"] = "Figur Klovn" },
    { ["object"] = "v_res_r_figauth2", ["price"] = 300, ["label"] = "Figur Autoritet" },
    { ["object"] = "v_res_r_figfemale", ["price"] = 300, ["label"] = "Figur Dame" },
    { ["object"] = "v_res_r_figflamenco", ["price"] = 300, ["label"] = "Figur Flamenco" },
    { ["object"] = "v_res_r_figgirl", ["price"] = 300, ["label"] = "Figur Jente" },
    { ["object"] = "v_res_r_figgirlclown", ["price"] = 300, ["label"] = "Figur Jente Klovn" },
    { ["object"] = "v_res_r_figoblisk", ["price"] = 300, ["label"] = "Figur Obelisk" },
    { ["object"] = "v_res_r_figpillar", ["price"] = 300, ["label"] = "Figur Søyle" },
    { ["object"] = "v_res_r_teapot", ["price"] = 300, ["label"] = "Tekanne" },
    { ["object"] = "v_res_sculpt_dec", ["price"] = 300, ["label"] = "Skulptur 1" },
    { ["object"] = "v_res_sculpt_decd", ["price"] = 300, ["label"] = "Skulptur 2" },
    { ["object"] = "v_res_sculpt_dece", ["price"] = 300, ["label"] = "Skulptur 3" },
    { ["object"] = "v_res_sculpt_decf", ["price"] = 300, ["label"] = "Skulptur 4" },
    { ["object"] = "v_res_skateboard", ["price"] = 300, ["label"] = "Skateboard" },
    { ["object"] = "v_res_sketchpad", ["price"] = 300, ["label"] = "Skisseblokk" },
    { ["object"] = "v_res_tissues", ["price"] = 300, ["label"] = "Papirservietter" },
    { ["object"] = "v_res_tre_basketmess", ["price"] = 300, ["label"] = "Kurv" },
    { ["object"] = "v_res_tre_bin", ["price"] = 300, ["label"] = "Søppelbøtte" },
    { ["object"] = "v_res_tre_cushiona", ["price"] = 300, ["label"] = "Pute 1" },
    { ["object"] = "v_res_tre_cushionb", ["price"] = 300, ["label"] = "Pute 2" },
    { ["object"] = "v_res_tre_cushionc", ["price"] = 300, ["label"] = "Pute 3" },
    { ["object"] = "v_res_tre_cushiond", ["price"] = 300, ["label"] = "Pute 4" },
    { ["object"] = "v_res_tre_cushnscuzb", ["price"] = 300, ["label"] = "Pute 5" },
    { ["object"] = "v_res_tre_cushnscuzd", ["price"] = 300, ["label"] = "Pute 6" },
    { ["object"] = "v_res_tre_fruitbowl", ["price"] = 300, ["label"] = "Fruktskål" },
    { ["object"] = "v_med_p_sideboard", ["price"] = 300, ["label"] = "Skjenk" },
    { ["object"] = "prop_idol_01", ["price"] = 100, ["label"] = "Idol 1" },
    { ["object"] = "v_res_r_fighorsestnd", ["price"] = 300, ["label"] = "Figur Svart Hest" },
    { ["object"] = "v_res_r_fighorse", ["price"] = 300, ["label"] = "Figur Stor Hest" },
    { ["object"] = "v_res_r_figdancer", ["price"] = 300, ["label"] = "Figur Danser" },
    { ["object"] = "v_res_fa_idol02", ["price"] = 300, ["label"] = "Elefantfigur" },
    { ["object"] = "v_res_m_statue", ["price"] = 300, ["label"] = "Skulptur" },
    { ["object"] = "v_20_ornaeagle", ["price"] = 300, ["label"] = "Figur Ørn" },
    { ["object"] = "v_med_p_vaseround", ["price"] = 300, ["label"] = "Rund Vase" },
    { ["object"] = "ex_mp_h_acc_vase_05", ["price"] = 300, ["label"] = "Violet Vase" },
    { ["object"] = "apa_mp_h_acc_dec_head_01", ["price"] = 300, ["label"] = "Kunstverk" },
    { ["object"] = "apa_mp_h_acc_dec_sculpt_02", ["price"] = 300, ["label"] = "Kunstverk 2" },
    { ["object"] = "ex_mp_h_acc_dec_plate_02", ["price"] = 300, ["label"] = "Kunstverk 3" },
    { ["object"] = "apa_mp_h_acc_bowl_ceramic_01", ["price"] = 300, ["label"] = "Skål" },
    { ["object"] = "apa_mp_h_acc_dec_plate_01", ["price"] = 300, ["label"] = "Skål 2" },
    { ["object"] = "apa_mp_h_acc_vase_01", ["price"] = 300, ["label"] = "Vase Svart/Hvit" },
    { ["object"] = "apa_mp_h_acc_vase_02", ["price"] = 300, ["label"] = "Rød Vase" },
    { ["object"] = "apa_mp_h_acc_vase_05", ["price"] = 300, ["label"] = "Vase" },
    { ["object"] = "apa_mp_h_acc_vase_06", ["price"] = 300, ["label"] = "Vase Svart/Hvit 2" },
}

    },

    {
category = "Dører", -- Alt fra Base Game
items = {
    { ["object"] = "v_ilev_fa_frontdoor", ["price"] = 300, ["type"] = "door", ["label"] = "Hvit Dør" },
    { ["object"] = "v_ilev_247_offdorr", ["price"] = 300, ["type"] = "door", ["label"] = "24/7 Tre Dør" },
    { ["object"] = "v_ilev_arm_secdoor", ["price"] = 300, ["type"] = "door", ["label"] = "Sikkerhetsdør" },
    { ["object"] = "v_ilev_bank4door01", ["price"] = 300, ["type"] = "door", ["label"] = "Bank Glassdør" },
    { ["object"] = "v_ilev_bk_gate", ["price"] = 300, ["type"] = "door", ["label"] = "Fasjonert Metallport" },
    { ["object"] = "v_ilev_cbankcountdoor01", ["price"] = 300, ["type"] = "door", ["label"] = "Bankkontordør" },
    { ["object"] = "v_ilev_cd_door", ["price"] = 300, ["type"] = "door", ["label"] = "Tredør med Glass" },
    { ["object"] = "v_ilev_cm_door1", ["price"] = 300, ["type"] = "door", ["label"] = "Lyseblå Dør" },
    { ["object"] = "v_ilev_dev_door", ["price"] = 300, ["type"] = "door", ["label"] = "Svart Husdør" },
    { ["object"] = "v_ilev_door_orangesolid", ["price"] = 300, ["type"] = "door", ["label"] = "Oransje Solid Dør" },
    { ["object"] = "v_ilev_fa_backdoor", ["price"] = 300, ["type"] = "door", ["label"] = "Skitten Glassdør" },
    { ["object"] = "v_ilev_gangsafedoor", ["price"] = 300, ["type"] = "door", ["label"] = "Gjent Safe Dør" },
    { ["object"] = "v_ilev_gc_door02", ["price"] = 300, ["type"] = "door", ["label"] = "Kontordør" },
    { ["object"] = "v_ilev_janitor_frontdoor", ["price"] = 300, ["type"] = "door", ["label"] = "Hvit Nett Dør" },
    { ["object"] = "v_ilev_rc_door1", ["price"] = 300, ["type"] = "door", ["label"] = "Gul Brann Dør" },
    { ["object"] = "v_ilev_roc_door2", ["price"] = 300, ["type"] = "door", ["label"] = "Solid Rød Dør" },
    { ["object"] = "v_ilev_sol_off_door01", ["price"] = 300, ["type"] = "door", ["label"] = "Solid Tre Dør" },
    { ["object"] = "v_ilev_stad_fdoor", ["price"] = 300, ["type"] = "door", ["label"] = "Glassdør med Rekkverk" },
    { ["object"] = "v_ilev_tort_door", ["price"] = 300, ["type"] = "door", ["label"] = "Dør med Fare Skilt" },
    { ["object"] = "v_ilev_trevtraildr", ["price"] = 300, ["type"] = "door", ["label"] = "Trailer Dør" },
    { ["object"] = "prop_cs_fridge_door", ["price"] = 300, ["type"] = "door", ["label"] = "Kjøleskapsdør" },
    { ["object"] = "prop_artgallery_dl", ["price"] = 300, ["type"] = "door", ["label"] = "Hvit Kunstgalleri Dør" },
    { ["object"] = "prop_bh1_09_mp_l", ["price"] = 300, ["type"] = "door", ["label"] = "Weazel Plaza Dør" },
    { ["object"] = "prop_bh1_48_backdoor_l", ["price"] = 300, ["type"] = "door", ["label"] = "Svart Glassdør" },
    { ["object"] = "prop_casino_door_01r", ["price"] = 300, ["type"] = "door", ["label"] = "Casino Glassdør" },
    { ["object"] = "prop_cs4_11_door", ["price"] = 300, ["type"] = "door", ["label"] = "Hvit Dør med Lite Vindu" },
    { ["object"] = "prop_cs6_03_door_r", ["price"] = 300, ["type"] = "door", ["label"] = "Antikk Tredør" },
    { ["object"] = "prop_grumandoor_r", ["price"] = 300, ["type"] = "door", ["label"] = "Gylden Slangedør" },
    { ["object"] = "prop_motel_door_09", ["price"] = 300, ["type"] = "door", ["label"] = "Motell Dør" },
    { ["object"] = "prop_fnclink_03gate5", ["price"] = 300, ["type"] = "door", ["label"] = "Kjedelink Gjerde" },
}

    },

    {
category = "Vegger",
items = {
    { ["object"] = "ps_wall_aqua", ["price"] = 1000, ["label"] = "Aqua Vegg" },
    { ["object"] = "ps_wall_black", ["price"] = 1000, ["label"] = "Svart Vegg" },
    { ["object"] = "ps_wall_green", ["price"] = 1000, ["label"] = "Grønn Vegg" },
    { ["object"] = "ps_wall_grey", ["price"] = 1000, ["label"] = "Grå Vegg" },
    { ["object"] = "ps_wall_purple", ["price"] = 1000, ["label"] = "Lilla Vegg" },
    { ["object"] = "ps_wall_red", ["price"] = 1000, ["label"] = "Rød Vegg" },
    { ["object"] = "ps_wall_white", ["price"] = 1000, ["label"] = "Hvit Vegg" },
    { ["object"] = "ps_wall_yellow", ["price"] = 1000, ["label"] = "Gul Vegg" },
    { ["object"] = "ps_wall_wall", ["price"] = 1000, ["label"] = "Murvegg" },
}

    },

    {
        category = "Ekstra",
        items = {
            { ["object"] = "v_corp_facebeanbag", ["price"] = 100, ["label"] = "Bean Bag 1" },
            { ["object"] = "v_res_cherubvase", ["price"] = 2500, ["label"] = "White Vase" },
            { ["object"] = "v_res_d_paddedwall", ["price"] = 300, ["label"] = "Padded Wall" },
            { ["object"] = "v_res_d_ramskull", ["price"] = 300, ["label"] = "Item" },
            { ["object"] = "v_res_d_whips", ["price"] = 300, ["label"] = "Whips" },
            { ["object"] = "v_res_fashmag1", ["price"] = 300, ["label"] = "Mags" },
            { ["object"] = "v_res_fashmagopen", ["price"] = 300, ["label"] = "Mags Open" },
            { ["object"] = "v_res_fa_magtidy", ["price"] = 300, ["label"] = "Mag Tidy" },
            { ["object"] = "v_res_fa_yogamat002", ["price"] = 300, ["label"] = "Yoga Mat 1" },
            { ["object"] = "v_res_fa_yogamat1", ["price"] = 300, ["label"] = "Yoga Mat 2" },
            { ["object"] = "v_res_fh_aftershavebox", ["price"] = 300, ["label"] = "Aftershave" },
            { ["object"] = "v_res_fh_flowersa", ["price"] = 300, ["label"] = "Flowers" },
            { ["object"] = "v_res_fh_fruitbowl", ["price"] = 300, ["label"] = "Fruitbowl" },
            { ["object"] = "v_res_fh_laundrybasket", ["price"] = 300, ["label"] = "Laundry Basket" },
            { ["object"] = "v_res_fh_pouf", ["price"] = 300, ["label"] = "Pouf" },
            { ["object"] = "v_res_fh_sculptmod", ["price"] = 300, ["label"] = "Sculpture" },
            { ["object"] = "v_res_j_magrack", ["price"] = 300, ["label"] = "Mag Rack" },
            { ["object"] = "v_res_jewelbox", ["price"] = 300, ["label"] = "Jewel Box" },
            { ["object"] = "v_res_mbbin", ["price"] = 300, ["label"] = "Bin" },
            { ["object"] = "v_res_mbowlornate", ["price"] = 300, ["label"] = "Ornate Bowl" },
            { ["object"] = "v_res_mbronzvase", ["price"] = 300, ["label"] = "Bronze Vase" },
            { ["object"] = "v_res_mchalkbrd", ["price"] = 300, ["label"] = "Chalk Board" },
            { ["object"] = "v_res_mddresser", ["price"] = 300, ["label"] = "Dresser" },
            { ["object"] = "v_res_mplinth", ["price"] = 300, ["label"] = "Linth" },
            { ["object"] = "v_res_mp_ashtrayb", ["price"] = 300, ["label"] = "Ashtray" },
            { ["object"] = "v_res_m_candle", ["price"] = 300, ["label"] = "Candle" },
            { ["object"] = "v_res_m_candlelrg", ["price"] = 300, ["label"] = "Candle Large" },
            { ["object"] = "v_res_m_kscales", ["price"] = 300, ["label"] = "Scales" },
            { ["object"] = "v_res_tt_bedpillow", ["price"] = 300, ["label"] = "Bed Pillow" },
            { ["object"] = "v_med_cor_whiteboard", ["price"] = 300, ["label"] = "whiteboard" },
            { ["object"] = "prop_ashtray_01", ["price"] = 100, ["label"] = "asbak black" },
            { ["object"] = "v_ret_fh_ashtray", ["price"] = 100, ["label"] = "asbak stone" },
            { ["object"] = "v_24_wdr_mesh_rugs", ["price"] = 500, ["label"] = "Rag" },
            { ["object"] = "apa_mp_h_acc_rugwooll_04", ["price"] = 500, ["label"] = "Rug 2" },
            { ["object"] = "ex_mp_h_acc_rugwoolm_04", ["price"] = 500, ["label"] = "Rug 3" },
            { ["object"] = "apa_mp_h_acc_rugwoolm_03", ["price"] = 500, ["label"] = "Rug 4" },
            { ["object"] = "apa_mp_h_acc_rugwooll_03", ["price"] = 500, ["label"] = "Rug 5" },
            { ["object"] = "apa_mp_h_acc_rugwoolm_04", ["price"] = 500, ["label"] = "Rug 6" },
            { ["object"] = "v_club_rack", ["price"] = 500, ["label"] = "kledingrek" },
            { ["object"] = "prop_a4_pile_01", ["price"] = 100, ["label"] = "A4 Pile" },
            { ["object"] = "prop_amb_40oz_03", ["price"] = 100, ["label"] = "40 oz" },
            { ["object"] = "prop_amb_beer_bottle", ["price"] = 100, ["label"] = "Beer" },
            { ["object"] = "prop_aviators_01", ["price"] = 100, ["label"] = "Aviators" },
            { ["object"] = "prop_barry_table_detail", ["price"] = 100, ["label"] = "Detail" },
            { ["object"] = "prop_beer_box_01", ["price"] = 100, ["label"] = "Beers" },
            { ["object"] = "prop_binoc_01", ["price"] = 100, ["label"] = "Binoculars" },
            { ["object"] = "prop_blox_spray", ["price"] = 100, ["label"] = "Blox Spray" },
            { ["object"] = "prop_bongos_01", ["price"] = 100, ["label"] = "Bongos" },
            { ["object"] = "prop_bong_01", ["price"] = 100, ["label"] = "Bong" },
            { ["object"] = "prop_boombox_01", ["price"] = 100, ["label"] = "Boombox" },
            { ["object"] = "prop_bowl_crisps", ["price"] = 100, ["label"] = "Bowl Crisps" },
            { ["object"] = "prop_candy_pqs", ["price"] = 100, ["label"] = "Candy" },
            { ["object"] = "prop_carrier_bag_01", ["price"] = 100, ["label"] = "Carrier bag" },
            { ["object"] = "prop_ceramic_jug_01", ["price"] = 100, ["label"] = "Ceramic Jug" },
            { ["object"] = "prop_cigar_pack_01", ["price"] = 100, ["label"] = "Cigar Pack 1" },
            { ["object"] = "prop_cigar_pack_02", ["price"] = 100, ["label"] = "Cigar Pack 2" },
            { ["object"] = "prop_cs_beer_box", ["price"] = 100, ["label"] = "Beer Box 2" },
            { ["object"] = "prop_cs_binder_01", ["price"] = 100, ["label"] = "Binder" },
            { ["object"] = "prop_cs_bs_cup", ["price"] = 100, ["label"] = "Cup" },
            { ["object"] = "prop_cs_cashenvelope", ["price"] = 100, ["label"] = "Envelope" },
            { ["object"] = "prop_cs_champ_flute", ["price"] = 100, ["label"] = "Flute" },
            { ["object"] = "prop_cs_duffel_01", ["price"] = 100, ["label"] = "Duffel Bag" },
            { ["object"] = "prop_cs_dvd", ["price"] = 50, ["label"] = "DVD" },
            { ["object"] = "prop_cs_dvd_case", ["price"] = 50, ["label"] = "DVD Case" },
            { ["object"] = "prop_cs_film_reel_01", ["price"] = 100, ["label"] = "Film Reel" },
            { ["object"] = "prop_cs_ilev_blind_01", ["price"] = 100, ["label"] = "Blind" },
            { ["object"] = "p_ld_bs_bag_01", ["price"] = 100, ["label"] = "Bag" },
            { ["object"] = "prop_cs_ironing_board", ["price"] = 100, ["label"] = "Ironing Board" },
            { ["object"] = "prop_cs_katana_01", ["price"] = 100, ["label"] = "Katana" },
            { ["object"] = "prop_cs_kettle_01", ["price"] = 100, ["label"] = "Kettle" },
            { ["object"] = "prop_cs_lester_crate", ["price"] = 100, ["label"] = "Crate" },
            { ["object"] = "prop_cs_petrol_can", ["price"] = 100, ["label"] = "Petrol Can" },
            { ["object"] = "prop_cs_sack_01", ["price"] = 100, ["label"] = "Sack" },
            { ["object"] = "prop_cs_script_bottle_01", ["price"] = 100, ["label"] = "Script Bottle" },
            { ["object"] = "prop_cs_script_bottle", ["price"] = 100, ["label"] = "Script Bottle 2" },
            { ["object"] = "prop_cs_street_binbag_01", ["price"] = 100, ["label"] = "Bin Bag" },
            { ["object"] = "prop_cs_whiskey_bottle", ["price"] = 100, ["label"] = "Whiskey Bottle" },
            { ["object"] = "prop_sh_bong_01", ["price"] = 100, ["label"] = "Bong" },
            { ["object"] = "prop_peanut_bowl_01", ["price"] = 100, ["label"] = "Peanuts" },
            { ["object"] = "prop_tumbler_01", ["price"] = 100, ["label"] = "Tumbler" },
            { ["object"] = "prop_weed_bottle", ["price"] = 100, ["label"] = "Weed koker" },
            { ["object"] = "p_cs_lighter_01", ["price"] = 100, ["label"] = "Lighter" },
            { ["object"] = "p_cs_papers_01", ["price"] = 100, ["label"] = "Rolling papers" },
            { ["object"] = "v_res_d_dildo_f", ["price"] = 100, ["label"] = "dildo Black" },
            { ["object"] = "v_res_d_dildo_c", ["price"] = 100, ["label"] = "dildo white" },
            { ["object"] = "v_res_d_dildo_a", ["price"] = 100, ["label"] = "Mommy's toy" },
            { ["object"] = "prop_champ_cool", ["price"] = 100, ["label"] = "Champagne cooler" },
            { ["object"] = "prop_champ_01b", ["price"] = 100, ["label"] = "champagnebottle" },
            { ["object"] = "prop_champ_flute", ["price"] = 100, ["label"] = "champagneglas" },
            { ["object"] = "ba_prop_club_champset", ["price"] = 300, ["label"] = "champagneset" },
            { ["object"] = "v_res_fa_candle01", ["price"] = 100, ["label"] = "candle blue" },
            { ["object"] = "v_res_fa_candle02", ["price"] = 100, ["label"] = "candle red" },
            { ["object"] = "v_res_fa_candle03", ["price"] = 100, ["label"] = "candle black" },
            { ["object"] = "v_res_fa_candle04", ["price"] = 100, ["label"] = "candle small" },
            { ["object"] = "v_med_bottles2", ["price"] = 100, ["label"] = "Chemicals" },
            { ["object"] = "v_res_desktidy", ["price"] = 100, ["label"] = "Office stuf" },
            { ["object"] = "v_med_p_notebook", ["price"] = 100, ["label"] = "Note's" },
            { ["object"] = "bkr_prop_weed_dry_01a", ["price"] = 100, ["label"] = "mountain of weed" },
            { ["object"] = "ba_prop_battle_trophy_battler", ["price"] = 100, ["label"] = "fist trofee" },
            { ["object"] = "ba_prop_battle_trophy_no1", ["price"] = 100, ["label"] = "ster trofee" },
            { ["object"] = "prop_golf_bag_01c", ["price"] = 100, ["label"] = "Golf bag" },
            { ["object"] = "hei_heist_kit_bin_01", ["price"] = 100, ["label"] = "Garbage can" },
            { ["object"] = "prop_wooden_barrel", ["price"] = 100, ["label"] = "wooden vat" },
            { ["object"] = "bkr_prop_bkr_cash_scatter_01", ["price"] = 100, ["label"] = "scatter" },
            { ["object"] = "bkr_prop_bkr_cashpile_01", ["price"] = 100, ["label"] = "Cash" },
            { ["object"] = "bkr_prop_bkr_cash_roll_01", ["price"] = 100, ["label"] = "Cash roll" },
            { ["object"] = "bkr_prop_bkr_cashpile_04", ["price"] = 100, ["label"] = "pile of cash" },
            { ["object"] = "bkr_prop_weed_bigbag_open_01a", ["price"] = 100, ["label"] = "Weed open bag" },
            { ["object"] = "bkr_prop_weed_bigbag_02a", ["price"] = 100, ["label"] = "Weed bag 2" },
            { ["object"] = "bkr_prop_weed_bigbag_03a", ["price"] = 100, ["label"] = "Weed bag 3" },
            { ["object"] = "bkr_prop_weed_scales_01a", ["price"] = 100, ["label"] = "scales" },
            { ["object"] = "bkr_prop_weed_smallbag_01a", ["price"] = 100, ["label"] = "small bag" },
            { ["object"] = "prop_gold_bar", ["price"] = 100, ["label"] = "Gold Bar" },
            { ["object"] = "beerrow_world", ["price"] = 100, ["label"] = "beer bottles" },
            { ["object"] = "beerrow_local", ["price"] = 100, ["label"] = "beer bottles 2" },
            { ["object"] = "p_cs_bbbat_01", ["price"] = 100, ["label"] = "Bat" },
            { ["object"] = "p_cs_cuffs_02_s", ["price"] = 100, ["label"] = "handcuffs" },
            { ["object"] = "p_cs_joint_02", ["price"] = 100, ["label"] = "Joint" },
            { ["object"] = "p_ing_coffeecup_01", ["price"] = 100, ["label"] = "Coffee mug" },
            { ["object"] = "p_tumbler_cs2_s", ["price"] = 100, ["label"] = "Tumbler" },
            { ["object"] = "prop_turkey_leg_01", ["price"] = 100, ["label"] = "chicken leg" },
            { ["object"] = "prop_amb_donut", ["price"] = 100, ["label"] = "Donut" },
            { ["object"] = "prop_donut_02", ["price"] = 100, ["label"] = "Donut 2" },
            { ["object"] = "prop_bar_shots", ["price"] = 100, ["label"] = "Bar shots" },
            { ["object"] = "prop_bar_stirrers", ["price"] = 100, ["label"] = "Bar stirrers" },
            { ["object"] = "prop_beer_amopen", ["price"] = 100, ["label"] = "Beer open" },
            { ["object"] = "prop_beer_blr", ["price"] = 100, ["label"] = "Beer 1" },
            { ["object"] = "prop_beer_logger", ["price"] = 100, ["label"] = "Beer 2" },
            { ["object"] = "prop_beer_stzopen", ["price"] = 100, ["label"] = "Beer 3" },
            { ["object"] = "prop_bikerset", ["price"] = 100, ["label"] = "Biker Set" },
            { ["object"] = "prop_bottle_brandy", ["price"] = 100, ["label"] = "Bottle brandy" },
            { ["object"] = "prop_tequila_bottle", ["price"] = 100, ["label"] = "Tequila bottle" },
            { ["object"] = "prop_tequila", ["price"] = 100, ["label"] = "Tequila" },
            { ["object"] = "prop_bottle_cognac", ["price"] = 100, ["label"] = "Bottle of Cognac" },
            { ["object"] = "prop_bottle_macbeth", ["price"] = 100, ["label"] = "Bottle of Macbeth" },
            { ["object"] = "prop_brandy_glass", ["price"] = 100, ["label"] = "Brandy Glass" },
            { ["object"] = "prop_mug_01", ["price"] = 100, ["label"] = "Mug 1" },
            { ["object"] = "prop_mug_02", ["price"] = 100, ["label"] = "Mug 2" },
            { ["object"] = "prop_mug_03", ["price"] = 100, ["label"] = "Mug 3" },
            { ["object"] = "prop_optic_vodka", ["price"] = 100, ["label"] = "Vodka" },
            { ["object"] = "prop_optic_jd", ["price"] = 100, ["label"] = "JD" },
            { ["object"] = "prop_pint_glass_01", ["price"] = 100, ["label"] = "Pint Glass" },
            { ["object"] = "prop_pizza_box_03", ["price"] = 100, ["label"] = "Pizza box" },
            { ["object"] = "prop_sandwich_01", ["price"] = 100, ["label"] = "Sandwich" },
            { ["object"] = "prop_cava", ["price"] = 100, ["label"] = "Cava" },
            { ["object"] = "prop_drink_redwine", ["price"] = 100, ["label"] = "Red wine" },
            { ["object"] = "vodkarow", ["price"] = 100, ["label"] = "Vodka Row" },
            { ["object"] = "prop_cherenkov_02", ["price"] = 100, ["label"] = "Cherenkov" },
            { ["object"] = "prop_cherenkov_03", ["price"] = 100, ["label"] = "Cherenkov 2" },
            { ["object"] = "prop_cocktail_glass", ["price"] = 100, ["label"] = "Cocktail glass" },
            { ["object"] = "prop_cs_bottle_opener", ["price"] = 100, ["label"] = "Fles opener" },
            { ["object"] = "prop_food_bs_chips", ["price"] = 100, ["label"] = "Chips" },
            { ["object"] = "prop_cs_burger_01", ["price"] = 100, ["label"] = "Burger" },
            { ["object"] = "prop_cs_hand_radio", ["price"] = 100, ["label"] = "Hand radio" },
            { ["object"] = "prop_cs_hotdog_01", ["price"] = 100, ["label"] = "Hotdog" },
            { ["object"] = "prop_cs_milk_01", ["price"] = 100, ["label"] = "Milk" },
            { ["object"] = "prop_cs_panties", ["price"] = 100, ["label"] = "Panties" },
            { ["object"] = "prop_cs_steak", ["price"] = 100, ["label"] = "Meat" },
            { ["object"] = "v_ret_csr_bin", ["price"] = 100, ["label"] = "CSR Bin" },
            { ["object"] = "v_ret_fh_wickbskt", ["price"] = 100, ["label"] = "Basket" },
            { ["object"] = "v_ret_gc_bag01", ["price"] = 100, ["label"] = "GC Bag 1" },
            { ["object"] = "v_ret_gc_bag02", ["price"] = 100, ["label"] = "GC Bag 2" },
            { ["object"] = "v_ret_gc_bin", ["price"] = 100, ["label"] = "GC Bin" },
            { ["object"] = "v_ret_gc_cashreg", ["price"] = 100, ["label"] = "Cash Register" },
            { ["object"] = "v_ret_gc_chair01", ["price"] = 100, ["label"] = "GC Chair 01" },
            { ["object"] = "v_ret_gc_chair02", ["price"] = 100, ["label"] = "GC Chair 02" },
            { ["object"] = "v_ret_gc_clock", ["price"] = 100, ["label"] = "Clock" },
            { ["object"] = "v_ret_hd_prod1_", ["price"] = 100, ["label"] = "Prod 1" },
            { ["object"] = "v_ret_hd_prod2_", ["price"] = 100, ["label"] = "Prod 2" },
            { ["object"] = "v_ret_hd_prod3_", ["price"] = 100, ["label"] = "Prod 3" },
            { ["object"] = "v_ret_hd_prod4_", ["price"] = 100, ["label"] = "Prod 4" },
            { ["object"] = "v_ret_hd_prod5_", ["price"] = 100, ["label"] = "Prod 5" },
            { ["object"] = "v_ret_hd_prod6_", ["price"] = 100, ["label"] = "Prod 6" },
            { ["object"] = "v_ret_hd_unit1_", ["price"] = 100, ["label"] = "HD Unit 1" },
            { ["object"] = "v_ret_hd_unit2_", ["price"] = 100, ["label"] = "HD Unit 2" },
            { ["object"] = "v_ret_ml_fridge02", ["price"] = 100, ["label"] = "Fridge" },
            { ["object"] = "v_ret_ps_bag_01", ["price"] = 100, ["label"] = "Bag 1" },
            { ["object"] = "v_ret_ps_bag_02", ["price"] = 100, ["label"] = "Bag 2" },
            { ["object"] = "v_ret_ta_book1", ["price"] = 100, ["label"] = "Book 1" },
            { ["object"] = "v_ret_ta_book2", ["price"] = 100, ["label"] = "Book 2" },
            { ["object"] = "v_ret_ta_book3", ["price"] = 100, ["label"] = "Book 3" },
            { ["object"] = "v_ret_ta_book4", ["price"] = 100, ["label"] = "Book 4" },
            { ["object"] = "v_ret_ta_camera", ["price"] = 100, ["label"] = "Cam" },
            { ["object"] = "v_ret_ta_firstaid", ["price"] = 100, ["label"] = "First Aid" },
            { ["object"] = "v_ret_ta_hero", ["price"] = 100, ["label"] = "Hero" },
            { ["object"] = "v_ret_ta_mag1", ["price"] = 100, ["label"] = "Mag 1" },
            { ["object"] = "v_ret_ta_mag2", ["price"] = 100, ["label"] = "Mag 2" },
            { ["object"] = "v_ret_ta_skull", ["price"] = 100, ["label"] = "Skull" },
            { ["object"] = "prop_acc_guitar_01", ["price"] = 100, ["label"] = "Guitar" },
            { ["object"] = "prop_amb_handbag_01", ["price"] = 100, ["label"] = "Handbag" },
            { ["object"] = "prop_attache_case_01", ["price"] = 100, ["label"] = "Case" },
            { ["object"] = "prop_big_bag_01", ["price"] = 100, ["label"] = "Big Bag" },
            { ["object"] = "prop_bonesaw", ["price"] = 100, ["label"] = "Bonesaw" },
            { ["object"] = "prop_cs_fertilizer", ["price"] = 100, ["label"] = "Fertilizer" },
            { ["object"] = "prop_cs_shopping_bag", ["price"] = 100, ["label"] = "Shopping Bag" },
            { ["object"] = "prop_cs_vial_01", ["price"] = 100, ["label"] = "Vial" },
            { ["object"] = "prop_defilied_ragdoll_01", ["price"] = 100, ["label"] = "Ragdoll" },
            { ["object"] = "v_res_fa_book03", ["price"] = 100, ["label"] = "boek kamasutra" },
            { ["object"] = "prop_weight_rack_02", ["price"] = 500, ["label"] = "dumbbellrek" },
            { ["object"] = "prop_weight_bench_02", ["price"] = 500, ["label"] = "Couchdrukset" },
            { ["object"] = "prop_tool_broom", ["price"] = 100, ["label"] = "Broom" },
            { ["object"] = "prop_fire_exting_2a", ["price"] = 100, ["label"] = "Fire extinguisher" },
            { ["object"] = "v_res_vacuum", ["price"] = 100, ["label"] = "vacuum cleaner" },
            { ["object"] = "v_ret_gc_fan", ["price"] = 100, ["label"] = "Fan" },
            { ["object"] = "prop_paint_stepl01b", ["price"] = 100, ["label"] = "ladder" },
            { ["object"] = "bkr_prop_weed_bucket_01b", ["price"] = 100, ["label"] = "Fertilizer" },
            { ["object"] = "v_club_vusnaketank", ["price"] = 500, ["label"] = "terrarium" },
            { ["object"] = "prop_pooltable_02", ["price"] = 1500, ["label"] = "poolTable" },
            { ["object"] = "prop_pool_rack_02", ["price"] = 100, ["label"] = "poolcues" },
            { ["object"] = "v_club_vu_deckcase", ["price"] = 1000, ["label"] = "dj set" },
            { ["object"] = "v_corp_servercln", ["price"] = 1000, ["label"] = "serverrack" },
            { ["object"] = "prop_dummy_01", ["price"] = 100, ["label"] = "Dummy" },
            { ["object"] = "prop_egg_clock_01", ["price"] = 100, ["label"] = "Egg Clock" },
            { ["object"] = "prop_el_guitar_01", ["price"] = 100, ["label"] = "E Guitar 1" },
            { ["object"] = "prop_el_guitar_02", ["price"] = 100, ["label"] = "E Guitar 2" },
            { ["object"] = "prop_el_guitar_03", ["price"] = 100, ["label"] = "E Guitar 2" },
            { ["object"] = "prop_feed_sack_01", ["price"] = 100, ["label"] = "Feed Sack" },
            { ["object"] = "prop_floor_duster_01", ["price"] = 100, ["label"] = "Floor Duster" },
            { ["object"] = "prop_fruit_basket", ["price"] = 100, ["label"] = "Fruit Basket" },
            { ["object"] = "prop_f_duster_02", ["price"] = 100, ["label"] = "Duster" },
            { ["object"] = "prop_grapes_02", ["price"] = 100, ["label"] = "Grapes" },
            { ["object"] = "prop_hotel_clock_01", ["price"] = 100, ["label"] = "Hotel Clock" },
            { ["object"] = "prop_idol_case_01", ["price"] = 100, ["label"] = "Idol Case" },
            { ["object"] = "prop_jewel_02a", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_02b", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_02c", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_03a", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_03b", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_04a", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_jewel_04b", ["price"] = 100, ["label"] = "Jewels" },
            { ["object"] = "prop_j_disptray_01", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_01b", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_02", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_03", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_04", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_04b", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_05", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_j_disptray_05b", ["price"] = 100, ["label"] = "Display Tray" },
            { ["object"] = "prop_ld_greenscreen_01", ["price"] = 100, ["label"] = "Green Screen" },
            { ["object"] = "prop_ld_handbag", ["price"] = 100, ["label"] = "Handbag" },
            { ["object"] = "prop_ld_jerrycan_01", ["price"] = 100, ["label"] = "Jerry Can" },
            { ["object"] = "prop_ld_keypad_01", ["price"] = 100, ["label"] = "Keypad 1" },
            { ["object"] = "prop_ld_keypad_01b", ["price"] = 100, ["label"] = "Keypad 2" },
            { ["object"] = "prop_ld_suitcase_01", ["price"] = 100, ["label"] = "Suitcase 1" },
            { ["object"] = "prop_ld_suitcase_02", ["price"] = 100, ["label"] = "Suitcase 2" },
            { ["object"] = "hei_p_attache_case_shut", ["price"] = 100, ["label"] = "Suitcase 3"},
            { ["object"] = "prop_mr_rasberryclean", ["price"] = 100, ["label"] = "Rasberry Clean" },
            { ["object"] = "prop_paper_bag_01", ["price"] = 100, ["label"] = "Paper Bag" },
            { ["object"] = "prop_shopping_bags01", ["price"] = 100, ["label"] = "Shopping Bags" },
            { ["object"] = "prop_shopping_bags02", ["price"] = 100, ["label"] = "Shopping Bags 2" },
            { ["object"] = "prop_yoga_mat_01", ["price"] = 100, ["label"] = "Yoga Mat 1" },
            { ["object"] = "prop_yoga_mat_02", ["price"] = 100, ["label"] = "Yoga Mat 2" },
            { ["object"] = "prop_yoga_mat_03", ["price"] = 100, ["label"] = "Yoga Mat 3" },
            { ["object"] = "p_ld_sax", ["price"] = 100, ["label"] = "Sax" },
            { ["object"] = "p_ld_soc_ball_01", ["price"] = 100, ["label"] = "SOCCER Ball" },
            { ["object"] = "p_watch_01", ["price"] = 100, ["label"] = "Watch 1" },
            { ["object"] = "p_watch_02", ["price"] = 100, ["label"] = "Watch 2" },
            { ["object"] = "p_watch_03", ["price"] = 100, ["label"] = "Watch 3" },
            { ["object"] = "p_watch_04", ["price"] = 100, ["label"] = "Watch 4" },
            { ["object"] = "p_watch_05", ["price"] = 100, ["label"] = "Watch 5" },
            { ["object"] = "p_watch_06", ["price"] = 100, ["label"] = "Watch 6" },
            { ["object"] = "apa_mp_h_acc_candles_01", ["price"] = 100, ["label"] = "candle" },
            { ["object"] = "apa_mp_h_acc_candles_02", ["price"] = 100, ["label"] = "candle 2" },
            { ["object"] = "apa_mp_h_acc_candles_04", ["price"] = 100, ["label"] = "candle 3" },
            { ["object"] = "apa_mp_h_acc_candles_06", ["price"] = 100, ["label"] = "candle 4" },
            { ["object"] = "apa_mp_h_acc_fruitbowl_02", ["price"] = 100, ["label"] = "fruit bowl" },
            { ["object"] = "apa_mp_h_acc_tray_01", ["price"] = 100, ["label"] = "thingies" },
            { ["object"] = "prop_bskball_01", ["price"] = 100, ["label"] = "Basketball" },
            { ["object"] = "prop_cs_wrench", ["price"] = 100, ["label"] = "Wrench" },
            { ["object"] = "prop_cs_bowie_knife", ["price"] = 100, ["label"] = "Bowie Knife" },
            { ["object"] = "prop_w_me_hatchet", ["price"] = 100, ["label"] = "Hatchet" },
        }
    }

}
