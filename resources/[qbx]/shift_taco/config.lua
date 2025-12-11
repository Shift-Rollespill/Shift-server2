-- config.lua
Config = {}

-- Jobbnavn som kreves
Config.jobName = "taco"
Config.blipName = "Taco Farmer"

-- Lagring / stash
-- Config.storageName = "taco_storage"
-- Config.storageSlots = 50
-- Config.storageWeight = 150000 -- gram

-- -- Trays
-- Config.trays = {
--     { id = "taco_tray1", label = "Taco Brett 1", coords = vec3(14.35, -1600.2, 29.4) },
--     { id = "taco_tray2", label = "Taco Brett 2", coords = vec3(12.56, -1602.32, 29.4) },
-- }

-- Koordinater (støtter vec3 eller vec4: vec4(x,y,z,heading) bruker heading, vec3 fallback)
Config.coords = {
    shop   = vec3(13.63, -1596.52, 29.38), -- blip
    grill  = vec4(10.28, -1599.76, 29.31, 90.0),
    chop   = vec4(9.13, -1601.29, 29.32, 180.0),
    drinks = vec4(9.88, -1605.31, 29.79, 270.0),
    sink   = vec4(12.34, -1597.3, 29.27, 45.0),
    storage= vec3(13.34, -1595.81, 29.39),
    duty   = vec3(16.02, -1598.56, 29.38),
    boss   = vec3(16.02, -1598.56, 29.38),
}

-- Recipes (full liste: chop/grill/drinks)
Config.recipes = {
    -- chopping
    chopped_lettuce = {
        label = "Kuttet salat",
        station = "chop",
        cookTime = 3000,
        image = "nui://ox_inventory/web/images/lettuce.png",
        ingredients = { lettuce = 1 },
        result = { item = "chopped_lettuce", count = 1 }
    },
    chopped_cucumber = {
        label = "Kuttet agurk",
        station = "chop",
        cookTime = 3000,
        image = "nui://ox_inventory/web/images/chopped_cucumber.png",
        ingredients = { cucumber = 1 },
        result = { item = "chopped_cucumber", count = 1 }
    },
    chopped_avocado = {
        label = "Kuttet avokado",
        station = "chop",
        cookTime = 3000,
        image = "nui://ox_inventory/web/images/chopped_avocado.png",
        ingredients = { avocado = 1 },
        result = { item = "chopped_avocado", count = 1 }
    },

    -- grill / cook
    cooked_meat = {
        label = "Stekt kjøtt",
        station = "grill",
        cookTime = 5000,
        image = "nui://ox_inventory/web/images/meat_deig.png",
        ingredients = { raw_meat = 1 },
        result = { item = "meat_deig", count = 1 }
    },
    cooked_chicken = {
        label = "Stekt kylling",
        station = "grill",
        cookTime = 5000,
        image = "nui://ox_inventory/web/images/cooked_chicken.png",
        ingredients = { chicken = 1 },
        result = { item = "cooked_chicken", count = 1 }
    },

    -- ferdig mat
    taco_lefse_beef = {
        label = "Taco i lefse (Okse)",
        station = "grill",
        cookTime = 8000,
        image = "nui://ox_inventory/web/images/taco_lefse.png",
        ingredients = { tortilla = 1, chopped_lettuce = 1, chopped_cucumber = 1, chopped_avocado = 1, cooked_meat = 1 },
        result = { item = "taco_lefse", count = 1 }
    },
    taco_shell_beef = {
        label = "Taco i skjell (Okse)",
        station = "grill",
        cookTime = 8000,
        image = "nui://ox_inventory/web/images/taco_shell_2.png",
        ingredients = { taco_shell = 1, chopped_lettuce = 1, chopped_cucumber = 1, chopped_avocado = 1, cooked_meat = 1 },
        result = { item = "taco_shell_2", count = 1 }
    },
    taco_lefse_chicken = {
        label = "Taco i lefse (Kylling)",
        station = "grill",
        cookTime = 8000,
        image = "nui://ox_inventory/web/images/taco.png",
        ingredients = { tortilla = 1, chopped_lettuce = 1, chopped_cucumber = 1, chopped_avocado = 1, cooked_chicken = 1 },
        result = { item = "taco_chicken", count = 1 }
    },
    taco_shell_chicken = {
        label = "Taco i skjell (Kylling)",
        station = "grill",
        cookTime = 8000,
        image = "nui://ox_inventory/web/images/taco_shell_chicken.png",
        ingredients = { taco_shell = 1, chopped_lettuce = 1, chopped_cucumber = 1, chopped_avocado = 1, cooked_chicken = 1 },
        result = { item = "taco_shell_chicken", count = 1 }
    },
    nachos = {
        label = "Nachos",
        station = "grill",
        cookTime = 6000,
        image = "nui://ox_inventory/web/images/nplate.png",
        ingredients = { cheese = 1, taco_chips = 1, dressing = 1, cooked_meat = 1, chopped_avocado = 1 },
        result = { item = "nplate", count = 1 }
    },
    taco_salad = {
        label = "Taco salat",
        station = "grill",
        cookTime = 6000,
        image = "nui://ox_inventory/web/images/taco_salad.png",
        ingredients = { chopped_lettuce = 1, chopped_cucumber = 1, chopped_avocado = 1, cheese = 1, taco_chips = 1, cooked_meat = 1 },
        result = { item = "taco_salad", count = 1 }
    },

    -- drinks
    slush = {
        label = "Slush",
        station = "drinks",
        cookTime = 3000,
        image = "nui://ox_inventory/web/images/slush.png",
        ingredients = { water = 1 },
        result = { item = "slush", count = 1 }
    },
    milkshake = {
        label = "Milkshake",
        station = "drinks",
        cookTime = 3500,
        image = "nui://ox_inventory/web/images/milkshake.png",
        ingredients = { milk = 1 },
        result = { item = "milkshake", count = 1 }
    },
    cola_15l = {
        label = "Ecola",
        station = "drinks",
        cookTime = 3000, 
        image = "nui://ox_inventory/web/images/cola.png",
        ingredients = { sugar = 1, water = 1 },
        result = { item = "ecola", count = 1 }
    },
    pepsi_15l = {
        label = "Ecola lite",
        station = "drinks",
        cookTime = 3000,
        image = "nui://ox_inventory/web/images/ecolalight.png",
        ingredients = { sugar = 1, water = 1 },
        result = { item = "ecolalight", count = 1 }
    },
}
