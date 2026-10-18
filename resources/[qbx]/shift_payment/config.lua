Config = {}

Config.Businesses = {

    -- =====================================================
    --  BURGERSHOT
    -- =====================================================
    burgershot = {
        label   = "Burgershot",
        address = "Senora Freeway, Blaine County",
        phone   = "66 66 66 66",
        position = {
            vector3(-1187.52, -893.66, 14.0),
            vector3(-1188.94, -894.73, 14.0),
            vector3(-1190.56, -895.75, 14.0),
        },
        menuPosition = {
            vector3(-1187.52, -893.66, 14.0),
            vector3(-1188.94, -894.73, 14.0),
            vector3(-1190.56, -895.75, 14.0),
        },
        jobs = { "burgershot" },
        menus = {
            -- BURGERE
            { item = "hamburger", label = "Classic Burger",  price = 345, category = "BURGERE",
              ingredients = "Kjøttdeig, salat, tomat, sylteagurk, ketchup, majones" },
            { item = "hamburger", label = "Cheeseburger",    price = 385, category = "BURGERE",
              ingredients = "Kjøttdeig, cheddar, salat, tomat, sylteagurk, ketchup, majones" },
            { item = "hamburger", label = "Bacon Burger",    price = 435, category = "BURGERE",
              ingredients = "Kjøttdeig, bacon, cheddar, salat, tomat, ketchup, majones" },
            { item = "hamburger", label = "Double Stacker",  price = 510, category = "BURGERE",
              ingredients = "Dobbel kjøttdeig, cheddar, bacon, sylteagurk, spesialsaus" },
            { item = "hotdog",    label = "Hotdog",          price = 235, category = "BURGERE",
              ingredients = "Grillpølse, brød, ketchup, sennep, ristede løk" },

            -- TILBEHØR
            { item = "fries",     label = "Pommes Frites",      price = 165, category = "TILBEHØR",
              ingredients = "Poteter, salt" },
            { item = "phatc_rib", label = "Phat Chips: Ribs",   price = 130, category = "TILBEHØR" },
            { item = "phatc_bch", label = "Phat Chips: Cheese", price = 130, category = "TILBEHØR" },

            -- DRIKKER
            { item = "ecola",  label = "eCola",   price = 90, category = "DRIKKER" },
            { item = "sprunk", label = "Sprunk",  price = 90, category = "DRIKKER" },
            { item = "water",  label = "Imsdal",  price = 85, category = "DRIKKER" },
            { item = "ejunk",  label = "Junk Energy", price = 95, category = "DRIKKER" },
        },
    },

    -- =====================================================
    --  PIZZATHIS
    -- =====================================================
    pizzathis = {
        label   = "Pizzathis",
        address = "Del Perro, Los Santos",
        phone   = "77 77 77 77",
        position = {
            vector3(541.796, 106.178, 96.819),
        },
        menuPosition = {
            vector3(541.796, 106.178, 96.819),
        },
        jobs = { "pizzathis" },
        menus = {
            -- PIZZA
            { item = "pizza_slice", label = "Margherita",       price = 415, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, basilikum" },
            { item = "pizza_slice", label = "Pepperoni",        price = 455, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, pepperoni, spicy salami" },
            { item = "pizza_slice", label = "Quattro Stagioni", price = 475, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, skinke, sopp, artisjokk, oliven" },
            { item = "pizza_slice", label = "Diavola",          price = 475, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, spicy salami, pepperoni, paprika" },
            { item = "pizza_slice", label = "Funghi",           price = 445, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, sopp, basilikum, oliven" },
            { item = "pizza_slice", label = "Prosciutto",       price = 470, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, parmaskinke, rucola" },
            { item = "pizza_slice", label = "Tonno",            price = 460, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, tunfisk, løk, oliven" },
            { item = "pizza_slice", label = "Capricciosa",      price = 485, category = "PIZZA",
              ingredients = "Tomatsaus, mozzarella, skinke, sopp, artisjokk, oliven, pølse" },

            -- DRIKKER
            { item = "ecola",  label = "eCola",   price = 90, category = "DRIKKER" },
            { item = "sprunk", label = "Sprunk",  price = 90, category = "DRIKKER" },
            { item = "water",  label = "Imsdal",  price = 85, category = "DRIKKER" },
            { item = "ejunk",  label = "Junk Energy", price = 95, category = "DRIKKER" },
        },
    },

    -- =====================================================
    --  AMIR KEBAB
    -- =====================================================
    -- Nøkkelen må være jobbnavnet i qbx_core/shared/jobs.lua (pengene går til bedriftskontoen
    -- med samme navn). Het før 'amirkebab'; server.lua flytter gamle data ved oppstart.
    kebab = {
        label   = "Amir Kebab",
        address = "Vespucci Beach, Los Santos",
        phone   = "99 88 77 66",
        position = {
            vector3(-1266.44, -1198.46, 5.49),
        },
        menuPosition = {
            vector3(-1266.44, -1198.46, 5.49),
        },
        jobs = { "kebab" },
        menus = {
            -- KEBAB
            { item = "doner_kebab_pita", label = "Pita Kebab", price = 340, category = "KEBAB" },
            { item = "doner_kebab_wrap", label = "Wrap Kebab", price = 325, category = "KEBAB" },
            { item = "falafels",         label = "Falafel",    price = 265, category = "KEBAB" },

            -- DRIKKER
            { item = "ecola",  label = "eCola",       price = 90, category = "DRIKKER" },
            { item = "sprunk", label = "Sprunk",       price = 90, category = "DRIKKER" },
            { item = "water",  label = "Imsdal",       price = 85, category = "DRIKKER" },
            { item = "ejunk",  label = "Junk Energy",  price = 95, category = "DRIKKER" },
        },
    },

}
