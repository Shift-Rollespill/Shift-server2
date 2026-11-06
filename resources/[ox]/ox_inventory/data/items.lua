return {
['store_safe_note'] = {
    label = 'Krøllete kodelapp', weight = 1, stack = false, close = true, consume = 0,
    description = 'En gul lapp med en håndskrevet kode.',
    client = { export = 'shift_storerobbery.readSafeNote' },
},
['store_shutter_key'] = {
    label = 'Portnøkkel', weight = 10, stack = false, close = true,
    description = 'Nøkkelen til porten foran butikken.',
    client = { image = 'handcuffkey.png' },
},
['sandwich'] = {
    label = 'Smørbrød',
    weight = 350,
    stack = true,
    close = true,
    description = "Et enkelt smørbrød for en enkel dag",
    client = {
        status = { hunger = 120000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_sandwich_01', 
        pos = vec3(0.05, -0.02, -0.03), rot = vec3(150.0, 340.0, 170.0) },
        usetime = 7500,
    },
},


['burger'] = {
    label = 'Hamburger',
    weight = 350,
    stack = true,
    close = true,
    description = "En testhamburger du kan spise",
    client = {
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_burger_01',
        pos = vec3(0.05, -0.02, -0.03), rot = vec3(150.0, 340.0, 170.0) },
        usetime = 7500,
    },
},

['burger_chs'] = {
    label = 'Cheeseburger',
    weight = 350,
    stack = true,
    close = true,
    description = "En testhamburger du kan spise, med ost",
    client = {
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_burger_01',
        pos = vec3(0.05, -0.02, -0.03), rot = vec3(150.0, 340.0, 170.0) },
        usetime = 7500,
    },
},

['burger_chsbcn'] = {
    label = 'Bacon Cheeseburger',
    weight = 350,
    stack = true,
    close = true,
    description = "En testhamburger du kan spise, med ost og bacon",
    client = {
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_burger_01',
        pos = vec3(0.05, -0.02, -0.03), rot = vec3(150.0, 340.0, 170.0) },
        usetime = 7500,
    },
},

['hotdog'] = {
    label = 'Pølse i brød',
    weight = 350,
    stack = true,
    close = true,
    description = "Ikke laget med ekte hunder eller kjøtt",
    client = {
        status = { hunger = 160000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_hotdog_01',
        pos = vec3(0.06, -0.01, -0.03), rot = vec3(60.0, -90.0, 0.0) },
        usetime = 7500,
    },
},

['fr_fries'] = {
    label = 'Pommes frites',
    weight = 350,
    stack = true,
    close = true,
    description = "Ribbesmakende chips, laget med ekte treflis",
    client = {
        status = { hunger = 180000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_food_chips',
        pos = vec3(-0.01, 0.0, -0.02), rot = vec3(0.0, 0.0, -45.0) },
        usetime = 5000,
    },
},

['pizza_pep'] = {
    label = 'Pepperonipizza',
    weight = 350,
    stack = true,
    close = true,
    description = "Hvem la ost på min pepperoni?",
    client = {
        status = { hunger = 170000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger' },
        prop = { model = `mxc_kitchen_prop_pizza_cooked_slice`,
        pos = vec3(0.15, 0.05, 0.03),
        rot = vec3(-220.0, -40.0, 7.0),
        bone = 18905 },
        usetime = 7500,
    },
},

['pizza_chs'] = {
    label = 'Ostepizza',
    weight = 350,
    stack = true,
    close = true,
    description = "Er det nok ost? Nei",
    client = {
        status = { hunger = 170000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger' },
        prop = { model = `mxc_kitchen_prop_pizza_cooked_slice`,
        pos = vec3(0.15, 0.05, 0.03),
        rot = vec3(-220.0, -40.0, 7.0),
        bone = 18905 },
        usetime = 7500,
    },
},

['pizza_msh'] = {
    label = 'Soppizza',
    weight = 350,
    stack = true,
    close = true,
    description = "Sopp på pizzaen? Hvem kom på dette?",
    client = {
        status = { hunger = 170000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger' },
        prop = { model = `mxc_kitchen_prop_pizza_cooked_slice`,
        pos = vec3(0.15, 0.05, 0.03),
        rot = vec3(-220.0, -40.0, 7.0),
        bone = 18905 },
        usetime = 7500,
    },
},

['pizza_mgt'] = {
    label = 'Margheritapizza',
    weight = 350,
    stack = true,
    close = true,
    description = "Jeg vet, jeg trodde også det var alkoholpizza",
    client = {
        status = { hunger = 170000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger' },
        prop = { model = `mxc_kitchen_prop_pizza_cooked_slice`,
        pos = vec3(0.15, 0.05, 0.03),
        rot = vec3(-220.0, -40.0, 7.0),
        bone = 18905 },
        usetime = 7500,
    },
},

['pizza_dmt'] = {
    label = 'Dobbel kjøttpizza',
    weight = 350,
    stack = true,
    close = true,
    description = "Når én type kjøtt ikke er nok, og tre er for mye",
    client = {
        status = { hunger = 170000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger' },
        prop = { model = `mxc_kitchen_prop_pizza_cooked_slice`,
        pos = vec3(0.15, 0.05, 0.03),
        rot = vec3(-220.0, -40.0, 7.0),
        bone = 18905 },
        usetime = 7500,
    },
},


----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- FOOD: Snacks


['phatc_rib'] = {
    label = 'Phat Chips: Ribs',
    weight = 350,
    stack = true,
    close = true,
    description = "Ribbesmak chips, laget med ekte treflis",
    client = {
        status = { hunger = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_food_chips01b', 
        pos = vec3(0.0, 0.08, 0.05), rot = vec3(90.0, 0.0, -45.0) },
        usetime = 5000,
    },
},

['phatc_bch'] = {
    label = 'Phat Chips: Big Cheese',
    weight = 350,
    stack = true,
    close = true,
    description = "Ostesmak chips, laget med ekte rotter",
    client = {
        status = { hunger = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_food_chips01a', 
        pos = vec3(0.0, 0.08, 0.05), rot = vec3(90.0, 0.0, -45.0) },
        usetime = 5000,
    },
},

['ps_qs'] = {
    label = 'P\'s & Q\'s',
    weight = 350,
    stack = true,
    close = true,
    description = "Godteri som får tunga di til å gå brrrr",
    client = {
        status = { hunger = 90000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_candy_pqs', 
        pos = vec3(0.0, 0.02, 0.05), rot = vec3(90.0, 0.0, -45.0) },
        usetime = 5000,
    },
},

['apple'] = {
    label = 'Eple',
    weight = 350,
    stack = true,
    close = true,
    description = "Ja, fra trærne kommer disse eplene",
    client = {
        status = { hunger = 90000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'sf_prop_sf_apple_01a', 
        pos = vec3(0.03, -0.02, -0.03), rot = vec3(300.0, 340.0, 170.0) },
        usetime = 3000,
    },
},

['banana'] = {
    label = 'Banan',
    weight = 350,
    stack = true,
    close = true,
    description = "b a n a n a n a n a n a",
    client = {
        status = { hunger = 90000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'v_res_tre_banana', 
        pos = vec3(0.05, -0.02, 0.01), rot = vec3(270.0, 90.0, 0.0) },
        usetime = 3000,
    },
},

-- Desserter

['donut_chc'] = {
    label = 'Sjokoladedonut',
    weight = 350,
    stack = true,
    close = true,
    description = "Mmmmm, referanse",
    client = {
        status = { hunger = 110000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_foodpack_donut002', 
        bone = 18905,
        pos = vec3(0.13, 0.050, 0.020), 
        rot = vec3(-50.0, 100.0, 270.0) },
        usetime = 7500,
    },
},

['donut_sby'] = {
    label = 'Jordbærdonut',
    weight = 350,
    stack = true,
    close = true,
    description = "Mmmmm, referanse",
    client = {
        status = { hunger = 120000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_foodpack_donut001', 
        bone = 18905,
        pos = vec3(0.13, 0.050, 0.020), 
        rot = vec3(-50.0, 100.0, 270.0) },
        usetime = 7500,
    },
},

['smore'] = {
    label = 'Smore',
    weight = 350,
    stack = true,
    close = true,
    description = "Mmmmm, referanse",
    client = {
        status = { hunger = 90000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_food_dessert_a', 
        bone = 18905,
        pos = vec3(0.15, 0.03, 0.03), 
        rot = vec3(-42.0, -36.0, 0.0) },
        usetime = 7500,
    },
},

['icecream_chr'] = {
    label = 'Kirsebæriskrem',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_cherry', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_chc'] = {
    label = 'Sjokoladeiskrem',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_chocolate', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_lmn'] = {
    label = 'Sitroniskrem',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_lemon', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_pso'] = {
    label = 'Pistasjis',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_pistachio', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_rpy'] = {
    label = 'Bringebæris',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_raspberry', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_ckd'] = {
    label = 'Cookie Dough Iskrem',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_stracciatella', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_sby'] = {
    label = 'Jordbæris',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_strawberry', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

['icecream_vna'] = {
    label = 'Vaniljeiskrem',
    weight = 350,
    stack = true,
    close = true,
    description = "Hjernen din fryser, ja",
    client = {
        status = { hunger = 50000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'bzzz_icecream_walnut', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},





----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- DRINKS: General

['water'] = { -- Carbonized syrup is good for the soul
    label = 'Imsdal',
    weight = 350,
    stack = true,
    close = true,
    description = "Godt norsk vann",
    client = {
        status = { thirst = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_ld_flow_bottle',
        pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
        usetime = 5000,
    },
},

-- KAFFER

['coffee_black'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Svart kaffe',
    weight = 350,
    stack = true,
    close = true,
    description = "Så svart som fargesirkelen tillater",
    client = {
        status = { thirst = 280000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'p_amb_coffeecup_01', bone = 28422,
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 7500,
    },
},

['coffee_mocha'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Mocha',
    weight = 350,
    stack = true,
    close = true,
    description = "Hva er egentlig en mocha?",
    client = {
        status = { thirst = 180000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'p_amb_coffeecup_01', bone = 28422,
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 7500,
    },
},

['coffee_cpcno'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Cappuccino',
    weight = 350,
    stack = true,
    close = true,
    description = "Dette kan kanskje vekke deg litt",
    client = {
        status = { thirst = 170000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'p_amb_coffeecup_01', bone = 28422,
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 7500,
    },
},

['coffee_amrcno'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Americano',
    weight = 350,
    stack = true,
    close = true,
    description = "Amerikansk kaffe, med en o",
    client = {
        status = { thirst = 180000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'p_amb_coffeecup_01', bone = 28422,
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        usetime = 7500,
    },
},

-- BRUS

['ecola'] = { -- Karbonisert sirup er godt for sjelen
    label = 'eCola',
    weight = 350,
    stack = true,
    close = true,
    description = "Hei, det er brus i kokainen min",
    client = {
        status = { thirst = 210000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_ecola_can', bone = 18905,
        pos = vec3(0.12, 0.008, 0.03), rot = vec3(240.0, -60.0, 0.0) },
        usetime = 5000,
    },
},

['ecolalight'] = { -- selges i brusautomatene på Burgershot og Pizza This
    label = 'eCola Light',
    weight = 350,
    stack = true,
    close = true,
    description = "Samme brus, null sukker, like mye kokain",
    client = {
        status = { thirst = 210000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_ecola_can', bone = 18905,
        pos = vec3(0.12, 0.008, 0.03), rot = vec3(240.0, -60.0, 0.0) },
        usetime = 5000,
    },
},

['sprunk'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Sprunk',
    weight = 350,
    stack = true,
    close = true,
    description = "Det smaker som om vann slo deg i halsen",
    client = {
        status = { thirst = 210000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_tt_can03', bone = 18905,
        pos = vec3(0.12, 0.008, 0.03), rot = vec3(240.0, -60.0, 0.0) },
        usetime = 5000,
    },
},

['sprunklight'] = { -- selges i brusautomatene på Burgershot og Pizza This
    label = 'Sprunk Light',
    weight = 350,
    stack = true,
    close = true,
    description = "Som Sprunk, bare lettere",
    client = {
        status = { thirst = 210000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_tt_can03', bone = 18905,
        pos = vec3(0.12, 0.008, 0.03), rot = vec3(240.0, -60.0, 0.0) },
        usetime = 5000,
    },
},

['orangotang'] = { -- Karbonisert sirup er godt for sjelen
    label = 'Orang-o-tang',
    weight = 350,
    stack = true,
    close = true,
    description = "Jeg visste ikke engang at folk ville ha dette",
    client = {
        status = { thirst = 210000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
        prop = { model = `mxc_vend_prop_item_cansoda2`, bone = 57005,
        pos = vec3(0.14, 0.01, -0.04), rot = vec3(-64.96, 36.0, -3.0) },
        usetime = 5000,
    },
},

['ejunk'] = { -- Å drikke for mye av dette vil nok ikke drepe deg. Tror jeg.
    label = 'Junk Energy',
    weight = 350,
    stack = true,
    close = true,
    description = "Å drikke for mye av dette vil nok ikke drepe deg. Tror jeg.",
    client = {
        status = { thirst = 200000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
        prop = { model = `mxc_vend_prop_item_cansoda3`, bone = 57005,
        pos = vec3(0.14, 0.01, -0.04), rot = vec3(-64.96, 36.0, -3.0) },
        usetime = 5000,
    },
},

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- ALKOHOL: Øl
['rancho_beer'] = { -- Godt gammelt importert øl fra Mexico
    label = 'Cerbesa Barracho',
    weight = 290,
    stack = true,
    close = true,
    description = "Godt gammelt importert øl fra Mexico",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_bottle', 
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['dusche_beer'] = { -- Godt gammelt importert øl fra Tyskland
    label = 'Dusche Beer',
    weight = 290,
    stack = true,
    close = true,
    description = "Godt gammelt importert øl fra Tyskland",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beerdusche', 
        pos = vec3(0.01, -0.01, -0.12), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},

['patriot_beer'] = { -- Godt gammelt hjemmelaget øl fra bryggeriet
    label = 'Patriot Beer',
    weight = 290,
    stack = true,
    close = true,
    description = "Godt gammelt hjemmelaget øl fra bryggeriet",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_patriot', 
        pos = vec3(0.01, -0.02, -0.15), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},

-- selges på Polet (Liquor i shops.lua), manglet som item
['ambeer'] = {
    label = 'A.M. Beer',
    weight = 290,
    stack = true,
    close = true,
    description = "Øl til frokost, for de som tør",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_am',
        pos = vec3(0.01, -0.02, -0.15), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},

['blarny_beer'] = {
    label = 'Blarneys Beer',
    weight = 290,
    stack = true,
    close = true,
    description = "Irsk øl, på godt og vondt",
    client = {
        image = 'can_blarneys.png',
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_blr',
        pos = vec3(0.01, -0.02, -0.15), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},

['logger'] = {
    label = 'Logger Beer',
    weight = 290,
    stack = true,
    close = true,
    description = "Lett øl for tunge dager",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_logger',
        pos = vec3(0.01, -0.02, -0.15), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},

['dusche'] = { -- Polet selger også dusche_beer, se rapporten
    label = 'Dusche',
    weight = 290,
    stack = true,
    close = true,
    description = "Godt gammelt importert øl fra Tyskland",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beerdusche',
        pos = vec3(0.01, -0.01, -0.12), rot = vec3(5.0, 5.0, -180.5) },
        usetime = 7500,
    },
},







----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- ALCOHOL: Bottles
['bb_bourgeoix'] = {
    label = 'Flaske med Bourgeoix Cognac',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_bottle_cognac',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['bb_cariaque'] = {
    label = 'Flaske med Cariaque Bourbon',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_bottle_brandy',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['cb_bleuterd'] = {
    label = 'Flaske med Bleuter\'d Champagne',
    weight = 290,
    stack = true,
    close = true,
    description = "For de fine anledningene",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_champ_01b',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['rb_ragga'] = {
    label = 'Flaske med Ragga Rum',
    weight = 290,
    stack = true,
    close = true,
    description = "En pirats drikk for meg",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_rum_bottle',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['tb_tequilya'] = {
    label = 'Flaske med Tequilya Tequila',
    weight = 290,
    stack = true,
    close = true,
    description = "For ekstra kick, tilsett slangegift",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_tequila_bottle',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['vb_nogo'] = {
    label = 'Flaske med Nogo Vodka',
    weight = 290,
    stack = true,
    close = true,
    description = "Kald som fjellene i Sibir",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_vodka_bottle',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['wb_mount'] = {
    label = 'Flaske med Mount Whiskey',
    weight = 290,
    stack = true,
    close = true,
    description = "Cowboyens valg for å bli full",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_cs_whiskey_bottle',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['wb_richards'] = {
    label = 'Flaske med Richard\'s Whiskey',
    weight = 290,
    stack = true,
    close = true,
    description = "For de sofistikerte smaksløkene du tydelig har",
    client = {
        status = { drunk = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_bottle_richard',
        pos = vec3(0.02, -0.01, -0.14), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
-- ALKOHOL: Glass

['bg_bourgeiox'] = {
    label = 'Glass med Bourgeoix Cognac',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_whisky',
        pos = vec3(0.16, -0.02, -0.06),
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['bg_cariaque'] = {
    label = 'Glass med Cariaque Bourbon',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_whisky',
        pos = vec3(0.16, -0.02, -0.06),
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['bs_bourgeiox'] = {
    label = 'Shot med Bourgeoix Cognac',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'p_cs_shot_glass_2_s',
        pos = vec3(0.02, -0.01, 0.08),
        rot = vec3(1.0, 5.0, -182.5) },
        usetime = 2000,
    },
},

['bs_cariaque'] = {
    label = 'Shot med Cariaque Bourbon',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'p_cs_shot_glass_2_s',
        pos = vec3(0.02, -0.01, 0.08),
        rot = vec3(1.0, 5.0, -182.5) },
        usetime = 2000,
    },
},

['cg_bleuterd'] = {
    label = 'Glass med Bleuter\'d Champagne',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_champ',
        pos = vec3(0.16, -0.19, -0.06),
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['tg_martini'] = {
    label = 'Martini',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_tequila',
        pos = vec3(0.16, -0.12, -0.06),
        rot = vec3(280.00, 90.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['tg_sunrise'] = {
    label = 'Tequilya Sunrise',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_tequsunrise',
        pos = vec3(0.16, -0.1, -0.05),
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['tg_tequilya'] = {
    label = 'Glass med Tequilya',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_whisky',
        pos = vec3(0.16, -0.02, -0.06),
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000
    },
},

['vg_nogo'] = {
    label = 'Glass med Nogo Vodka',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_whisky', 
        pos = vec3(0.16, -0.02, -0.06), 
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['vs_nogo'] = {
    label = 'Shot med Nogo Vodka',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'p_cs_shot_glass_2_s', 
        pos = vec3(0.02, -0.01, 0.08), 
        rot = vec3(1.0, 5.0, -182.5) },
        usetime = 2000,
    },
},

['wg_mount'] = {
    label = 'Glass med Mount Whiskey',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 70000 },
        anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_c' },
        prop = { model = 'prop_drink_whisky', 
        pos = vec3(0.16, -0.02, -0.06), 
        rot = vec3(270.00, 0.00, 0.00),
        bone = 57005},
        usetime = 12000,
    },
},

['ws_mount'] = {
    label = 'Shot med Mount Whiskey',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'p_cs_shot_glass_2_s', 
        pos = vec3(0.02, -0.01, 0.08), 
        rot = vec3(1.0, 5.0, -182.5) },
        usetime = 2000,
    },
},

['ws_richards'] = {
    label = 'Shot med Richard\'s Whiskey',
    weight = 290,
    stack = true,
    close = true,
    description = "Som whiskey, men mer ouch",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'p_cs_shot_glass_2_s', 
        pos = vec3(0.02, -0.01, 0.08), 
        rot = vec3(1.0, 5.0, -182.5) },
        usetime = 2000,
    },
},


['box_rancho_beer'] = {
    label = 'Eske med Rancho Beer',
    weight = 8500,
    description = "Åh, jeg elsker øl",
},

['box_dusche_beer'] = {
    label = 'Eske med Dusche Beer',
    weight = 8500,
    description = "Åh, jeg elsker øl",
},

['box_patriot_beer'] = {
    label = 'Eske med Patriot Beer',
    weight = 8500,
    description = "Åh, jeg elsker øl",
},









----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- USABLES: Pizza boxes

----------------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------

['dingus'] = {
    label = 'Dingus',
    weight = 6969,
    consume = 0,
    description = "Åh mann, for en dingus, bare se på den",
},

['clothing_bag'] = {
    label = 'Klesbag',
    weight = 3250,
    description = "For å bytte antrekk på farten",
    stack = false,
    consume = 1,
},

['wallet'] = {
    label = 'Lommebok',
    weight = 115,
    description = "Hvis du mister denne, blir du lei deg",
},

['bandage'] = {
    label = 'Bandasje',
    weight = 115,
    consume = 1,
    description = "Ja, dette vil definitivt lege det skuddsåret",
},

['medkit'] = {
    label = 'Førstehjelpsskrin',
    weight = 1500,
    consume = 1,
    description = "For de store smertene og ting",
},

['cig_69brand'] = {
    label = 'Pakke med 69Brand-sigaretter',
    weight = 250,
    stack = false,
    consume = 0.08,
    description = "Bra for lungene dine",
},

['cig_redwood'] = {
    label = 'Pakke med Redwood-sigaretter',
    weight = 250,
    stack = false,
    consume = 0.08,
    description = "Bra for lungene dine",
},

['cig_debonaire'] = {
    label = 'Pakke med Debonaire-sigaretter',
    weight = 250,
    stack = false,
    consume = 0.08,
    description = "Bra for lungene dine",
},

['cigar'] = {
    label = 'Sigar',
    weight = 115,
    description = "Disse er virkelig ikke bra for deg, men faen ta det",
},

['vape'] = {
    label = 'Vape',
    weight = 115,
    description = "Vape-nash, smaker som skuffelse",
    consume = 0,
    degrade = 60,
},

['parachute'] = {
    label = 'Fallskjerm',
    weight = 3000,
    stack = false,
    description = "For din egen skyld, håper den åpner på siste sekund",
    client = {
        anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
        usetime = 1500
    }
},

['lockpick'] = {
    label = 'Lockpick',
    weight = 115,
    description = "Moderne problemer krever smarte løsninger",
    stack = false,
    durability = true,
},

['advancedlockpick'] = {
    label = 'Advanced Lockpick',
    weight = 140,
    stack = false,
    description = "En bedre lockpick med flere bruk",
    durability = true,
},

['money'] = {
    label = 'Kontanter',
    weight = 0.05,
    description = "Roten til alt ondt og betaleren av husleie",
},

['black_money'] = {
    label = 'Markerte sedler',
    weight = 0.05,
    description = "Hvis du ikke vasker disse, kan du ikke bruke dem. Og du lukter vondt",
},

-- Fra minibankran (shift_minibankran). Bruker black_money-bildet inntil et
-- eget rolled_cash.png legges i ox_inventory/web/images.
['rolled_cash'] = {
    label = 'Rullede sedler',
    weight = 8,
    stack = true,
    description = 'En bunt sedler rett ut av en minibank. Noen kommer til å lete etter dem.',
    client = { image = 'black_money.png' },
},

['cleaner_key'] = {
    label = 'Vaskenøkkel',
    weight = 50,
    stack = false,
    description = 'En slitt nøkkel. Ingen vet hvem den tilhører.',
},

['portable_washer'] = {
    label = 'Vaskemaskin',
    weight = 8000,
    stack = false,
    description = 'Gammel dritt maskin, kan brukes til alt.',
    client = {
        event = 'shift_moneywash:client:usePortableWasher',
    },
},







----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- LEO: Tools

['handcuffs'] = { 
    label = 'håndjern',
    weight = 2000,
    stack = true,
    description = "Ikke engang en magiker kan slå stål",
},

['boltcutter'] = {
    label = 'Boltekutter',
    weight = 1800,
    stack = true,
    description = 'Kan brukes til å kutte metall, håndjern også?',
    client = {
        image = 'cable_cutter.png'
    }
},

['spikestrip'] = {
    label = 'Spikermatte',
    weight = 500,
    client = {
        export = 'shift_police.deploySpikestrip'
    }
},

['cuffs'] = {
    label = 'Håndjern',
    weight = 150,
    client = {
        export = 'shift_police.cuff'
    }
},

['zipties'] = {
    label = 'Strips',
    weight = 10,
    stack = false,
    consume = 0,
    durability = true,
    client = {
        export = 'shift_police.ziptie'
    }
},

['tools'] = {
    label = 'Verktøy',
    description = 'Kan brukes til å tjuvkoble kjøretøy.',
    weight = 800,
    consume = 1,
    stack = true,
    close = true,
    client = {
        export = 'ND_Core.hotwire',
        event = 'ND_Police:unziptie'
    }
},

['handcuffkey'] = {
    label = 'Håndjernnøkkel',
    weight = 10,
    client = {
        export = 'shift_police.uncuff'
    }
},

['weed_sativa'] = {
    label = '85 gram Amnesia Haze',
    consume = 0.267,
    weight = 85,
    description = "Jeg ser etter en oppkvikker",
},

['weed_indica'] = {
    label = '85 gram Afghan Kush',
    consume = 0.267,
    weight = 85,
    description = "Vekk meg om hundre år",
},

['weed_hybrid'] = {
    label = '85 gram White Widow',
    consume = 0.267,
    weight = 85,
    description = "Jeg vet ikke helt, men dette her funker",
},

['badge_fib'] = {
    label = 'FIB Merke',
    weight = 444,
    consume = 0,
    description = "Kun for offisiell bruk av FIB-agenter",
    client = {
        anim = { dict = 'paper_1_rcm_alt1-8', clip = 'player_one_dual-8', flag = 49 },
        prop = { model = 'prop_fibb_badge', 
        pos = vec3(0.13, 0.023, -0.04), rot = vec3(-90.0, -180.0, 300.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['badge_bcso'] = {
    label = 'BCSO Merke',
    weight = 444,
    consume = 0,
    description = "Kun for offisiell bruk av FIB-agenter",
    client = {
        anim = { dict = 'paper_1_rcm_alt1-8', clip = 'player_one_dual-8', flag = 49 },
        prop = { model = 'prop_bcso_badge', 
        pos = vec3(0.13, 0.023, -0.04), rot = vec3(-90.0, -180.0, 300.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['badge_lssd'] = {
    label = 'LSSD Merke',
    weight = 444,
    consume = 0,
    description = "Kun for offisiell bruk av FIB-agenter",
    client = {
        anim = { dict = 'paper_1_rcm_alt1-8', clip = 'player_one_dual-8', flag = 49 },
        prop = { model = 'prop_lssd_badge', 
        pos = vec3(0.13, 0.023, -0.04), rot = vec3(-90.0, -180.0, 300.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['badge_lspd'] = {
    label = 'Politibevis',
    weight = 444,
    consume = 0,
    description = "Kun for offisiell bruk av Politi-betjenter",
    client = {
        anim = { dict = 'paper_1_rcm_alt1-8', clip = 'player_one_dual-8', flag = 49 },
        prop = { model = 'prop_lspd_badge', 
        pos = vec3(0.13, 0.023, -0.04), rot = vec3(-90.0, -180.0, 300.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['mre_1'] = { 
    label = 'MRE-001',
    weight = 3500,
    stack = false,
    close = false,
    description = "Inneholder: Hovedrett, Tilbehør, Brød, Dessert",
},

['mre_chilimac'] = { 
    label = 'MRE - Chili Mac',
    weight = 1250,
    stack = true,
    close = true,
    description = "Måltid klart til å spise",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_beefstew'] = { 
    label = 'MRE - Biffgryte',
    weight = 1250,
    stack = true,
    close = true,
    description = "Måltid klart til å spise",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_chkenchilada'] = { 
    label = 'MRE - Kylling Enchiladas',
    weight = 1250,
    stack = true,
    close = true,
    description = "Måltid klart til å spise",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_veggieomelet'] = { 
    label = 'MRE - Vegetaromelett',
    weight = 1250,
    stack = true,
    close = true,
    description = "Måltid klart til å spise",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_chknking'] = { 
    label = 'MRE - Kylling a la king',
    weight = 1250,
    stack = true,
    close = true,
    description = "Måltid klart til å spise",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_tmsoup'] = { 
    label = 'MRE Tomatsuppe',
    weight = 1250,
    stack = true,
    close = true,
    description = "Standard militært tilbehørssuppe",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tintomsoup', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_corn'] = { 
    label = 'MRE Hermetisk Mais',
    weight = 1250,
    stack = true,
    close = true,
    description = "Standard militært tilbehør",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_fa_tincorn', 
        pos = vec3(-0.01, -0.01, 0.01), rot = vec3(1.0, 5.0, -182.5) },
        usetime = 7500,
    },
},

['mre_bread'] = { 
    label = 'MRE Brød',
    weight = 1250,
    stack = true,
    close = true,
    description = "Standard militært brød",
    client = {
        status = { hunger = 250000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'v_res_fa_bread03', 
        bone = 18905,
        pos = vec3(0.14, 0.03, 0.01), 
        rot = vec3(85.0, 70.0, -203.0) },
        usetime = 7500,
    },
},

-- Elektronikk Utstyr
['radio'] = {
    label = 'Radio',
    stack = false,
    weight = 1000,
    allowArmed = true,
    consume = 0,
    buttons = {
        {
            label = 'Åpne tilbehørslomme',
            action = function(slot)
                TriggerEvent('shift_radio:client:accessories', slot)
            end
        }
    },
    client = {
        event = 'shift_radio:client:use'
    }
},

['radio_earpiece'] = {
    label = 'øreplugg',
    description = '',
    weight = 25,
    stack = false,
    close = false,
},

['jammer'] = {
    label = 'Radio Jammer',
    weight = 10000,
    allowArmed = true,
    client = {
        event = 'shift_radio:client:usejammer'
    }
},

['radiocell'] = {
    label = 'AAA Cells',
    weight = 1000,
    stack = true,
    allowArmed = true,
    client = {
        event = 'shift_radio:client:recharge'
    }
},


----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- TICKETS: mba events
['mbaticket_lux'] = { 
    label = 'MBA-billett: Luksus',
    weight = 500,
    stack = false,
    degrade = 2,
    consume = 1,
    description = "VIP-lounge med kjøkken og bar",
},

['mbaticket_dlx'] = { 
    label = 'MBA-billett: Delux',
    weight = 500,
    stack = false,
    degrade = 2,
    consume = 1,
    description = "Sitt i øvre område for bedre utsikt",
},

['mbaticket_std'] = { 
    label = 'MBA-billett: Standard',
    weight = 500,
    stack = false,
    degrade = 2,
    consume = 1,
    description = "Standard sitteplasser nær arenaen",
},

['bag_blackmoney'] = { 
    label = 'Markerte sedler',
    weight = 5000,
    stack = false,
    description = "De kunne trengt en vask eller to",
},

['drill_thermal'] = { 
    label = 'Termisk drill',
    weight = 20000,
    stack = false,
    description = "Dette er en stor sak",
},

['hack_tablet'] = { 
    label = 'Hacking-nettbrett',
    weight = 1200,
    stack = false,
    description = "Kraften til nettet i håndflaten min",
},

['scard_fleeca'] = { 
    label = 'Fleeca sikkerhetskort',
    weight = 350,
    stack = false,
    description = "Holdes av Fleeca Banks ledere",
},

['joint'] = {
    label = 'Joint',
    weight = 200,
},

['rolling_paper'] = {
    label = 'Rullingspapir',
    weight = 0,
},

['firstaid'] = {
    label = 'Førstehjelp',
    weight = 2500,
},

['ifaks'] = {
    label = 'Individuelt førstehjelpssett',
    weight = 2500,
},

['painkillers'] = {
    label = 'Smertestillende',
    weight = 400,
},

['firework1'] = {
    label = '2Brothers',
    weight = 1000,
},

['firework2'] = {
    label = 'Poppelers',
    weight = 1000,
},

['firework3'] = {
    label = 'WipeOut',
    weight = 1000,
},

['firework4'] = {
    label = 'Weeping Willow',
    weight = 1000,
},

['steel'] = {
    label = 'Stål',
    weight = 100,
},

['rubber'] = {
    label = 'Gummi',
    weight = 100,
},

['metalscrap'] = {
    label = 'Metallskrap',
    weight = 100,
},

['iron'] = {
    label = 'Jern',
    weight = 100,
},

['copper'] = {
    label = 'Kobber',
    weight = 100,
},

['aluminum'] = {
    label = 'Aluminium',
    weight = 100,
},

['plastic'] = {
    label = 'Plast',
    weight = 100,
},

['glass'] = {
    label = 'Glass',
    weight = 100,
},

['security_card_01'] = {
    label = 'Sikkerhetskort A',
    weight = 100,
},

['security_card_02'] = {
    label = 'Sikkerhetskort B',
    weight = 100,
},

['drill'] = {
    label = 'Drill',
    weight = 5000,
},

['thermite'] = {
    label = 'Termitt',
    weight = 1000,
},

['diving_gear'] = {
    label = 'Dykkeutstyr',
    weight = 30000,
},

['diving_fill'] = {
    label = 'Dykketank',
    weight = 3000,
},

['antipatharia_coral'] = {
    label = 'Antipatharia',
    weight = 1000,
},

['dendrogyra_coral'] = {
    label = 'Dendrogyra',
    weight = 1000,
},

['jerrycan'] = {
    label = 'Bensinkanne',
    weight = 3000,
},

['nitrous'] = {
    label = 'Lystgass',
    weight = 1000,
},

['wine'] = {
    label = 'Vin',
    weight = 500,
},

['grape'] = {
    label = 'Druer',
    weight = 10,
},

['grapejuice'] = {
    label = 'Drujuice',
    weight = 200,
},

['vodka'] = {
    label = 'Vodka',
    weight = 500,
},

['whiskey'] = {
    label = 'Whiskey',
    weight = 200,
},

['beer'] = {
    label = 'Øl',
    weight = 200,
},
    
    ['lighter'] = {
        label = 'Lighter',
        weight = 200,
    },
    
    ['harness'] = {
        label = 'Racing Sele',
        weight = 200,
    },

    ['filled_evidence_bag'] = {
        consume = 0.0,
        label = 'Innsamlet Bevis',
        weight = 0,
        stack = false,
        description = 'Dette er politi-bevis.',
        server = {export = 'shift_evidence.filled_evidence_bag'},
    },
    
    ['empty_evidence_bag'] = {
        consume = 0.0,
        label = 'Tom Bevispose',
        weight = 0,
        stack = true,
        description = 'Dette er en bevispose.',
    },
    
    ['nikon'] = {
        consume = 0.0,
        label = 'Nikoff G600',
        weight = 500,
        stack = false,
        description = 'Tatt på fersken i 4K',
        server = {export = 'shift_evidence.nikon'},
    },
    
    ['sdcard'] = {
        consume = 0.0,
        label = 'SD-Kort',
        weight = 100,
        stack = false,
        description = 'Folk bruker fortsatt disse??',
        server = {export = 'shift_evidence.sdcard'},
    },
    
    ['gsrtestkit'] = {
        consume = 0.0,
        label = 'GSR Felt-Testsett',
        weight = 100,
        stack = true,
        close = true,
        description = "Et GSR testsett for feltbruk med flere teststrimler",
        server = {export = 'shift_evidence.gsrtestkit'},
    },
    
    ['dnatestkit'] = {
        consume = 0.0,
        label = 'DNA Feltprøve-Sett',
        weight = 100,
        stack = true,
        close = true,
        description = "Et DNA testsett for feltbruk med flere prøverør og bomullspinner",
        server = {export = 'shift_evidence.dnatestkit'},
    },
    
    ['drugtestkit'] = {
        consume = 0.0,
        label = 'Narkotikatestsett',
        weight = 100,
        stack = true,
        description = 'Et munnbasert multipanel narkotikatestsett – akkurat som pappa eller sjefen din ville brukt... men for politiet.',
        server = {export = 'shift_evidence.drugtestkit'},
    },
    
    ['breathalyzer'] = {
        consume = 0.0,
        label = 'Alkotest',
        weight = 200,
        stack = true,
        close = true,
        description = "En WiWang-alkotester fra 2000-tallet, inngravert med Eiendom til LSPD",
        server = {export = 'shift_evidence.breathalyzer'},
    },
    
    ['fingerprintreader'] = {
        consume = 0.0,
        label = 'Pro Tech XFR8001',
        weight = 200,
        stack = false,
        close = true,
        description = "En Pro Tech mobil fingeravtrykksleser som ser godt brukt ut, og den er for øyeblikket låst til fransk språk.",
        server = {export = 'shift_evidence.fingerprintreader'},
    },
    
    ['accesstool'] = {
        consume = 0.0,
        label = 'Tilgangsverktøy',
        weight = 200,
        stack = false,
        description = 'Koble deg til med et tilgangsverktøy.',
        server = {export = 'shift_evidence.accesstool'},
    },
    
    ['fingerprintkit'] = {
        consume = 0.0,
        label = 'Fingeravtrykkssett',
        weight = 1000,
        stack = true,
        close = true,
        description = "Et lite sett med pulver, kjemikalier og børste for å hente frem fingeravtrykk",
    },
    
    ['mikrosil'] = {
        consume = 0.0,
        label = 'Mikrosil',
        weight = 200,
        stack = true,
        close = true,
        description = "To tuber med silikonmateriale for å hente fingeravtrykk fra ujevne overflater",
    },
    
    ['fingerprinttape'] = {
        consume = 0.0,
        label = 'Fingeravtrykkstape',
        weight = 200,
        stack = true,
        close = true,
        description = "Ekstra klar tape for å hente fingeravtrykk fra glatte, ikke-porøse overflater",
    },
    
    ['blox'] = {
        consume = 0.0,
        label = 'Blox Multioverflate',
        weight = 200,
        stack = true,
        close = true,
        description = 'Dreper alt!',
    },
    
    ['microfibercloth'] = {
        consume = 0.0,
        label = 'Mikrofiberklut',
        weight = 200,
        stack = true,
        description = 'Polyester, men myk',
        server = {export = 'shift_evidence.microfibercloth'},
        allowArmed = true,
    },

    -- Jg mechanic Items
  ["engine_oil"] = {
    label = "Engine Oil",
    weight = 1000,
  },
  ["tyre_replacement"] = {
    label = "Tyre Replacement",
    weight = 1000,
  },
  ["clutch_replacement"] = {
    label = "Clutch Replacement",
    weight = 1000,
  },
  ["air_filter"] = {
    label = "Air Filter",
    weight = 100,
  },
  ["spark_plug"] = {
    label = "Spark Plug",
    weight = 1000,
  },
  ["brakepad_replacement"] = {
    label = "Brakepad Replacement",
    weight = 1000,
  },
  ["suspension_parts"] = {
    label = "Suspension Parts",
    weight = 1000,
  },
  -- Engine Items
  ["i4_engine"] = {
    label = "I4 Engine",
    weight = 1000,
  },
  ["v6_engine"] = {
    label = "V6 Engine",
    weight = 1000,
  },
  ["v8_engine"] = {
    label = "V8 Engine",
    weight = 1000,
  },
  ["v12_engine"] = {
    label = "V12 Engine",
    weight = 1000,
  },
  ["turbocharger"] = {
    label = "Turbocharger",
    weight = 1000,
  },
  -- Electric Engines
  ["ev_motor"] = {
    label = "EV Motor",
    weight = 1000,
  },
  ["ev_battery"] = {
    label = "EV Battery",
    weight = 1000,
  },
  ["ev_coolant"] = {
    label = "EV Coolant",
    weight = 1000,
  },
  -- Drivetrain Items
  ["awd_drivetrain"] = {
    label = "AWD Drivetrain",
    weight = 1000,
  },
  ["rwd_drivetrain"] = {
    label = "RWD Drivetrain",
    weight = 1000,
  },
  ["fwd_drivetrain"] = {
    label = "FWD Drivetrain",
    weight = 1000,
  },
  -- Tuning Items
  ["slick_tyres"] = {
    label = "Slick Tyres",
    weight = 1000,
  },
  ["semi_slick_tyres"] = {
    label = "Semi Slick Tyres",
    weight = 1000,
  },
  ["offroad_tyres"] = {
    label = "Offroad Tyres",
    weight = 1000,
  },
  ["drift_tuning_kit"] = {
    label = "Drift Tuning Kit",
    weight = 1000,
  },
  ["ceramic_brakes"] = {
    label = "Ceramic Brakes",
    weight = 1000,
  },
  -- Cosmetic Items
  ["lighting_controller"] = {
    label = "Lighting Controller",
    weight = 100,
    client = {
      event = "jg-mechanic:client:show-lighting-controller",
    }
  },
  ["stancing_kit"] = {
    label = "Stancer Kit",
    weight = 100,
    client = {
      event = "jg-mechanic:client:show-stancer-kit",
    }
  },
  ["cosmetic_part"] = {
    label = "Cosmetic Parts",
    weight = 100,
  },
  ["respray_kit"] = {
    label = "Respray Kit",
    weight = 1000,
  },
  ["vehicle_wheels"] = {
    label = "Vehicle Wheels Set",
    weight = 1000,
  },
  ["tyre_smoke_kit"] = {
    label = "Tyre Smoke Kit",
    weight = 1000,
  },
  ["bulletproof_tyres"] = {
    label = "Bulletproof Tyres",
    weight = 1000,
  },
  ["extras_kit"] = {
    label = "Extras Kit",
    weight = 1000,
  },
  -- Nitrous & Cleaning Items
  ["nitrous_bottle"] = {
    label = "Nitrous Bottle",
    weight = 1000,
    client = {
      event = "jg-mechanic:client:use-nitrous-bottle",
    }
  },
  ["empty_nitrous_bottle"] = {
    label = "Empty Nitrous Bottle",
    weight = 1000,
  },
  ["nitrous_install_kit"] = {
    label = "Nitrous Install Kit",
    weight = 1000,
  },
  ["cleaning_kit"] = {
    label = "Cleaning Kit",
    weight = 1000,
    client = {
      event = "jg-mechanic:client:clean-vehicle",
    }
  },
  ["repair_kit"] = {
    label = "Repair Kit",
    weight = 1000,
    client = {
      event = "shift_mechanic:client:quickEngineRepair",
    }
  },
  ["duct_tape"] = {
    label = "Duct Tape",
    weight = 1000,
    client = {
      event = "jg-mechanic:client:use-duct-tape",
    }
  },
  -- Performance Item
  ["performance_part"] = {
    label = "Performance Parts",
    weight = 1000,
  },
  -- Mechanic Tablet Item
  ["mechanic_tablet"] = {
    label = "Mechanic Tablet",
    weight = 1000,
    client = {
      event = "jg-mechanic:client:use-tablet",
    }
  },
  -- Gearbox
  ["manual_gearbox"] = {
    label = "Manual Gearbox",
    weight = 1000,
  },

  -- LB phone/ tablet

["tablet"] = {
    label = "Tablet",
    weight = 840,
    stack = false,
    consume = 0,
    client = {
        export = "lb-tablet.toggleOpen"
    }
},

["phone"] = {
    label = "Telefon",
    weight = 190,
    stack = false,
    consume = 0,
    client = {
        export = "shift_telefon.UsePhoneItem"
    }
},

-- lb-tablet MDT report export
["document"] = {
    label = "Dokument",
    weight = 10,
    stack = false,
    close = true,
    description = "Et eksportert dokument fra MDT-en",
},

-- shift_radar: utskrift av en fartsmåling (metadata.radar). Bruk = arket åpnes.
["radarutskrift"] = {
    label = "Radarutskrift",
    weight = 10,
    stack = false,
    close = true,
    client = {
        export = "shift_radar.usePaper",
    },
},

-- Ambulanse
	-- Helsetjenesten
	['medikit'] = { 
        label = 'Medikit',
        weight = 165,
        stack = true,
        close = true,
    },
    ['medbag'] = {
        label = 'Medical Bag',
        weight = 165,
        stack = false,
        close = true, 
    },
    
    ['tweezers'] = {
        label = 'Tweezers',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['suturekit'] = {
        label = 'Suture Kit',
        weight = 15,
        stack = true,
        close = true,
    },
    
    ['icepack'] = {
        label = 'Ice Pack',
        weight = 29,
        stack = true,
        close = true,
    },
    
    ['burncream'] = {
        label = 'Burn Cream',
        weight = 19,
        stack = true,
        close = true,
    },
    
    ['defib'] = {
        label = 'Defibrillator',
        weight = 225,
        stack = false,
        close = true,
    },
    
    ['sedative'] = {
        label = 'Sedative',
        weight = 15,
        stack = true,
        close = true,
    },
    
    ['morphine30'] = {
        label = 'Morphine 30MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['morphine15'] = {
        label = 'Morphine 15MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['perc30'] = {
        label = 'Percocet 30MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['perc10'] = {
        label = 'Percocet 10MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['perc5'] = {
        label = 'Percocet 5MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['vic10'] = {
        label = 'Vicodin 10MG',
        weight = 2,
        stack = true,
        close = true,
    },
    
    ['vic5'] = {
        label = 'Vicodin 5MG',
        weight = 2,
        stack = true,
        close = true,
    },

["pizza_box"] = {
    label = "Pizzaboks",
    weight = 1,
    stack = false,
},
["pizza_slice"] = {
    label = "Pizzastykke",
    weight = 1,
    stack = true,
},
["dough"] = {
    label = "Deig",
    weight = 1,
    stack = true,
},
["sausage"] = {
    label = "Pølse",
    weight = 1,
    stack = true,
},
["artichoke"] = {
    label = "Artisjokk",
    weight = 1,
    stack = true,
},
["fries_pizza"] = {
    label = "Pommes frites",
    weight = 1,
    stack = true,
},
["ham"] = {
    label = "Skinke",
    weight = 1,
    stack = true,
},
["mushroom"] = {
    label = "Sopp",
    weight = 1,
    stack = true,
},
["olive"] = {
    label = "Oliven",
    weight = 1,
    stack = true,
},
["pepper"] = {
    label = "Paprika",
    weight = 1,
    stack = true,
},
["rawham"] = {
    label = "Rå skinke",
    weight = 1,
    stack = true,
},
["pepperoni"] = {
    label = "Pepperoni",
    weight = 1,
    stack = true,
},
["wurstel"] = {
    label = "Wienerpølse",
    weight = 1,
    stack = true,
},
["basil"] = {
    label = "Basilikum",
    weight = 1,
    stack = true,
},
["rucola"] = {
    label = "Ruccola",
    weight = 1,
    stack = true,
},
["tuna"] = {
    label = "Tunfisk",
    weight = 1,
    stack = true,
},

["fries"] = {
    label = "Pommes frites",
    weight = 1,
    stack = true,
},
["sunflower_oil"] = {
    label = "Solsikkeolje",
    weight = 1,
    stack = true,
},
["patty"] = {
    label = "Burgerpatty",
    weight = 1,
    stack = true,
},

["lettuce"] = {
    label = "Salat",
    weight = 1,
    stack = true,
},
["tomato"] = {
    label = "Tomat",
    weight = 1,
    stack = true,
},
["cheddar"] = {
    label = "Cheddar",
    weight = 1,
    stack = true,
},
["pickle"] = {
    label = "Sylteagurk",
    weight = 1,
    stack = true,
},
["onion"] = {
    label = "Løk",
    weight = 1,
    stack = true,
},
["bacon"] = {
    label = "Bacon",
    weight = 1,
    stack = true,
},
["hamburger"] = {
    label = "Hamburger",
    weight = 1,
    stack = true,
},
["frozen_fries"] = {
    label = "Frosne pommes frites",
    weight = 1,
    stack = true,
},


-- ID card and driver license

    ['id_card'] = {
        label = 'ID Kort',
        weight = 0,
        stack = false,
        close = true,
        description = "",
        client = {image = 'id_card.png'}
    },
    ['politi_adgangskort'] = {
        label = 'Adgangskort',
        weight = 20,
        stack = false,
        close = true,
        description = "Tjeneste-ID og adgangskort for politiet. Gjelder kun sammen med et gyldig register i shift_accesscard.",
        client = {image = 'politi_adgangskort.png'}
    },
    ['helse_adgangskort'] = {
        label = 'Adgangskort',
        weight = 20,
        stack = false,
        close = true,
        description = "Tjeneste-ID og adgangskort for helsevesenet. Gjelder kun sammen med et gyldig register i shift_accesscard.",
        client = {image = 'helse_adgangskort.png'}
    },
    ['tjeneste_gps'] = {
        label = 'Tjeneste-GPS',
        weight = 250,
        stack = false,
        close = true,
        -- consume = 0 er pakrevd: uten den setter ox_inventory automatisk consume = 1
        -- for items med server.export, og GPS-en ville blitt brukt opp ved hver bruk.
        consume = 0,
        description = "GPS-enhet for kommunikasjon av posisjon mellom tjenestepersonell.",
        server = {export = 'shift_dutygps.useGpsItem'},
        client = {image = 'tjeneste_gps.png'}
    },
    ['driver_license'] = {
        label = 'Førerkort',
        weight = 0,
        stack = false,
        close = true,
        description = "",
        client = {image = 'driver_license.png'}
    },
    ['temporary_driver_permit'] = {
        label = 'Midlertidig Førerbevis',
        weight = 0,
        stack = false,
        close = true,
        description = "",
    },
    ['weaponlicense'] = {
        label = 'Våpen Lisens',
        weight = 0,
        stack = false,
        close = true,
        description = "",
        client = {image = 'weaponlicense.png'}
    },
    ['lawyerpass'] = {
        label = 'Advokatbevilling',
        weight = 0,
        stack = false,
        close = true,
        description = "",
        client = {image = 'advokatbevilling.png'}
    }, 
    -- lunar
    
    ['coke_bag'] = {
        label = 'Pose med kokain',
        description = "1 gram kokain per pose",
        weight = 10,
        stack = true
    },

    ['coke'] = {
        label = 'Kokain',
        description = "Rent kokain",
        weight = 1,
        stack = true
    },

    ['coke_leaf'] = {
        label = 'Kokainblader',
        weight = 5,
        stack = true
    },
    
    ['empty_bag'] = {
        label = 'Tom pose',
        weight = 1,
        stack = true,
        buttons = {
            {
                label = 'Pakk',
                action = function(slot)
                    exports.shift_drugs:packBag(slot)
                end,
            },
        },
    },

    ['trimming_scissors'] = {
        label = 'Saks',
        weight = 200,
        stack = true,
        close = true,
    },

    ['baking_soda'] = {
        label = 'Bakepulver',
        weight = 50,
        stack = true,
        client = { image = 'bakingsoda.png' },
    },

    ['coke_brick_small'] = {
        label = 'Liten kokainbrikk',
        description = "En presset brikk kokain, klar for gatesalg",
        weight = 500,
        stack = true,
        close = true
    },

    ['coke_brick_large'] = {
        label = 'Stor kokainbrikk',
        description = "En stor, tett presset brikk kokain. Selges dyrt.",
        weight = 5000,
        stack = true,
        close = true
    },
    
    ['fertilizer'] = {
        label = 'Gjødsel',
        description = "God plantegjødsel",
        weight = 500,
        stack = true
    },
    
    ['ammonia'] = {
        label = 'Ammoniakk',
        weight = 100,
        stack = true
    },
    
    ['chemicals'] = {
        label = 'Kjemikalier',
        weight = 100,
        stack = true
    },
    
    ['meth_bag'] = {
        label = 'Pose med metamfetamin',
        description = "1 gram metamfetamin per pose",
        weight = 1,
        stack = true
    },
    
    ['meth'] = {
        label = 'Metamfetamin',
        description = "Ren metamfetamin",
        weight = 1,
        stack = true
    },
    
    ['weed_bag'] = {
        label = 'Pose med marihuana',
        description = "10 gram marihuana",
        weight = 10,
        stack = true
    },
    
    ['weed_seed'] = {
        label = 'Hunnfrø',
        description = "Frø til marihuanaplante (hunn)",
        weight = 5,
        stack = true,
        close = true,
        client = {
            export = 'shift_drugs.plantFemaleSeed'
        }
    },

    ['weed_seed_male'] = {
        label = 'Hannfrø',
        description = "Brukes til å bestøve en hunnplante - kan ikke plantes alene",
        weight = 5,
        stack = true,
        client = { image = 'weed_seed.png' },
    },

    ['weed_branch'] = {
        label = 'Hasj-bud',
        description = "Ferskt hasj-bud, klart for pakkebenken",
        weight = 15,
        stack = true,
    },

    ['weed_joint'] = {
        label = 'Marihuanarøyk',
        weight = 1,
        stack = true
    },

    ['cigarette_pack'] = {
        label = 'Sigarettpakke',
        weight = 60,
        stack = true,
        close = true,
        description = '20 sigaretter',
        image = 'cigs_redwood.png',
        client = {
            export = 'shift_drugs.openCigarettePack'
        }
    },

    ['cigarette'] = {
        label = 'Sigarett',
        weight = 5,
        stack = true,
        close = true,
        image = 'cig_redwood.png',
        client = {
            export = 'shift_drugs.useNicotine'
        }
    },

    ['cigar'] = {
        label = 'Sigar',
        weight = 15,
        stack = true,
        close = true,
        client = {
            export = 'shift_drugs.useNicotine'
        }
    },

    ['snus'] = {
        label = 'Snus',
        weight = 5,
        stack = false,
        close = true,
        client = {
            export = 'shift_drugs.useSnus'
        }
    },

    ['tyggis'] = {
        label = 'Tyggis',
        weight = 3,
        stack = true,
        close = true,
        image = 'gum_spearmint.png',
        client = {
            export = 'shift_drugs.useGum'
        }
    },

    ['weed_papers'] = {
        label = 'Rullepapir',
        weight = 1,
        stack = true
    },
    
    ['trowel'] = {
        label = 'Håndspade',
        weight = 200,
        stack = true
    },
    
    ['water_can'] = {
        label = 'Vannkanne',
        description = 'Begrenset ladning - fylles opp igjen ved vann',
        weight = 1000,
        stack = false,
        close = true,
        client = {
            export = 'shift_drugs.fillWaterCan'
        }
    },
    
    ['plastic_bag'] = {
        label = 'Plastpose',
        weight = 1,
        stack = true
    },
    
    ['meth_table'] = {
        label = 'Metamfetaminskrivebord',
        weight = 5000,
        stack = false
    },
    
    ['poppy_plant'] = {
        label = 'Valmueplante',
        weight = 100,
        stack = true
    },
    
    ['heroin_bag'] = {
        label = 'Pose med heroin',
        description = "1 gram heroin per pose",
        weight = 1,
        stack = true
    },
    

    -- MS Item clothes
    ["mask"] = {
		label = "Maske",
        description = "",
		weight = 100,
		stack = false,
	},

	["decals"] = {
		label = "Tilbehør",
        description = "",
		weight = 100,
		stack = false,
	},

	["hat"] = {
		label = "Hatt",
        description = "",
		weight = 100,
		stack = false,
	},

	["earrings"] = {
		label = "Øredobber",
        description = "",
		weight = 100,
		stack = false,
	},

	["glasses"] = {
		label = "Briller",
        description = "",
		weight = 100,
		stack = false,
	},

	["chain"] = {
		label = "Kjede",
        description = "",
		weight = 100,
		stack = false,
	},

	["bodyarmor"] = {
		label = "Vest",
        description = "",
		weight = 100,
		stack = false,
	},

	["bracelet"] = {
		label = "Armbond",
        description = "",
		weight = 100,
		stack = false,
	},

	["watch"] = {
		label = "Klokke",
        description = "",
		weight = 100,
		stack = true,
	},

	["bag"] = {
		label = "Bagg",
        description = "",
		weight = 100,
		stack = false,
	},

	["pants"] = {
		label = "Bukse",
        description = "",
		weight = 100,
		stack = false,
	},

	["shoes"] = {
		label = "Sko",
        description = "",
		weight = 100,
		stack = false,
	},

	["upper_body"] = {
		label = "Skjorte",
        description = "",
		weight = 100,
		stack = false,
	},

-- wasabi juvel ran

['rembrandt'] = {
    label = 'Rembrandt',
    weight = 5,
    stack = true,
    close = true,
    description = 'Rembrandt',
},
['ruby_diamond'] = {
    label = 'Rubin-diamant',
    weight = 5,
    stack = true,
    close = true,
    description = 'Rubin-diamant',
},
['van_gogh'] = {
    label = 'Van Gogh',
    weight = 5,
    stack = true,
    close = true,
    description = 'Van Gogh',
},
['safe_cracker'] = {
    label = 'Verdiskapbryter',
    weight = 25,
    stack = false,
    close = true,
    description = 'Verdiskapbryter',
},
['diamond_necklace'] = {
    label = 'Diamanthalskjede',
    weight = 5,
    stack = true,
    close = true,
    description = 'Diamanthalskjede',
},
['usb_stick'] = {
    label = 'USB',
    weight = 5,
    stack = true,
    close = true,
    description = 'USB for å rane juvelen',
},
['usb_varehus'] = {
    label = 'USB Varehus',
    weight = 1,
    stack = true,
    close = true,
    description = 'En USB for å rane varehus?'
}, 
['usb_blo'] = {
    label = 'USB',
    weight = 5,
    stack = true,
    close = true,
    description = 'Hva kan man lage med denne? Boosting?...',
},
['thermite_bomb'] = {
    label = 'Termittbombe',
    weight = 5,
    stack = true,
    close = true,
    description = 'Termittbombe',
},
['c4_bomb'] = {
    label = 'C4 Bombe',
    weight = 5,
    stack = true,
    close = true,
    description = 'C4 Bombe',
},

['diamond_watch'] = {
    label = 'Diamantklokke',
    weight = 20,
    stack = true,
    close = true,
    description = 'Diamantklokke',
},
['silver_watch'] = {
    label = 'Sølvklokke',
    weight = 20,
    stack = true,
    close = true,
    description = 'Sølvklokke',
},
['diamond_ring'] = {
    label = 'Diamantring',
    weight = 10,
    stack = true,
    close = true,
    description = 'Diamantring',
},
['golden_ring'] = {
    label = 'Gullring',
    weight = 10,
    stack = true,
    close = true,
    description = 'Gullring',
},
['silver_ring'] = {
    label = 'Sølvring',
    weight = 10,
    stack = true,
    close = true,
    description = 'Sølvring',
},

-- wasabi fleeca
['laptop'] = { label = 'Hacke', weight = 5, stack = true, close = true, description = 'Laptop', },

-- TGG Banking
['debitcard_personal'] = {
    label = 'Brukskort',
    stack = false,
    weight = 10,
    consume = 0,
    client = {
        export = "tgg-banking.UseCardOnAtm"
    }
},
['debitcard_shared'] = {
    label = 'Delings Kort',
    stack = false,
    weight = 10,
    consume = 0,
    client = {
        export = "tgg-banking.UseCardOnAtm"
    }
},
['debitcard_business'] = {
    label = 'Business Kort',
    stack = false,
    weight = 10,
    consume = 0,
    client = {
        export = "tgg-banking.UseCardOnAtm"
    }
},

-- shift_CATCAFE
["bmochi"] = { label = "Blå Mochi", weight = 200, stack = true, close = true, description = "",
    client = { image = "mochiblue.png",  event = "shift_catcafe:client:Consume", }
},
["pmochi"] = { label = "Rosa Mochi", weight = 200, stack = true, close = true, description = "",
    client = { image = "mochipink.png",  event = "shift_catcafe:client:Consume", }
},
["gmochi"] = { label = "Grønn Mochi", weight = 200, stack = true, close = true, description = "",
    client = { image = "mochigreen.png",  event = "shift_catcafe:client:Consume", }
},
["omochi"] = { label = "Oransje Mochi", weight = 200, stack = true, close = true, description = "",
    client = { image = "mochiorange.png",  event = "shift_catcafe:client:Consume", }
},

["bobatea"] = { label = "Boba Te", weight = 200, stack = true, close = true, description = "",
    client = { image = "bubbletea.png",  event = "shift_catcafe:client:Consume", }
},
["bbobatea"] = { label = "Blå Boba Te", weight = 200, stack = true, close = true, description = "",
    client = { image = "bubbleteablue.png",  event = "shift_catcafe:client:Consume", }
},
["gbobatea"] = { label = "Grønn Boba Te", weight = 200, stack = true, close = true, description = "",
    client = { image = "bubbleteagreen.png",  event = "shift_catcafe:client:Consume", }
},
["pbobatea"] = { label = "Rosa Boba Te", weight = 200, stack = true, close = true, description = "",
    client = { image = "bubbleteapink.png",  event = "shift_catcafe:client:Consume", }
},
["obobatea"] = { label = "Oransje Boba Te", weight = 200, stack = true, close = true, description = "",
    client = { image = "bubbleteaorange.png",  event = "shift_catcafe:client:Consume", }
},

["nekolatte"] = { label = "Neko Latte", weight = 200, stack = true, close = true, description = "",
    client = { image = "latte.png",  event = "shift_catcafe:client:Consume", }
},
["voodoo"] = { label = "Kattekaffe", weight = 200, stack = true, close = true, description = "",
    client = { image = "catcoffee.png",  event = "shift_catcafe:client:Consume", }
},
["catcoffee"] = { label = "Kattekaffe", weight = 200, stack = true, close = true, description = "",
    client = { image = "catcoffee.png",  event = "shift_catcafe:client:Consume", }
},

["sake"] = { label = "Sake", weight = 200, stack = true, close = true, description = "",
    client = { image = "sake.png",  event = "shift_catcafe:client:Consume", }
},

["miso"] = { label = "Miso Suppe", weight = 200, stack = true, close = true, description = "",
    client = { image = "miso.png",  event = "shift_catcafe:client:Consume", }
},
["cake"] = { label = "Jordbærkake", weight = 200, stack = true, close = true, description = "",
    client = { image = "cake.png",  event = "shift_catcafe:client:Consume", }
},
["bento"] = { label = "Bento Boks", weight = 200, stack = true, close = true, description = "",
    client = { image = "bento.png",  event = "shift_catcafe:client:Consume", }
},
["riceball"] = { label = "Neko Onigiri", weight = 200, stack = true, close = true, description = "",
    client = { image = "catrice.png",  event = "shift_catcafe:client:Consume", }
},

["nekocookie"] = { label = "Neko Kjeks", weight = 200, stack = true, close = true, description = "",
    client = { image = "catcookie.png",  event = "shift_catcafe:client:Consume", }
},
["nekodonut"] = { label = "Neko Smultring", weight = 200, stack = true, close = true, description = "",
    client = { image = "catdonut.png",  event = "shift_catcafe:client:Consume", }
},

["boba"] = { label = "Boba", weight = 200, stack = true, close = true, description = "",
    client = { image = "boba.png",  event = "shift_catcafe:client:Consume", }
},
["flour"] = { label = "Mel", weight = 200, stack = true, close = true, description = "",
    client = { image = "flour.png",  event = "shift_catcafe:client:Consume", }
},
["rice"] = { label = "Risskål", weight = 200, stack = true, close = true, description = "",
    client = { image = "rice.png",  event = "shift_catcafe:client:Consume", }
},
["sugar"] = { label = "Sukker", weight = 200, stack = true, close = true, description = "",
    client = { image = "sugar.png",  event = "shift_catcafe:client:Consume", }
},
["nori"] = { label = "Nori", weight = 200, stack = true, close = true, description = "",
    client = { image = "nori.png", }
},
["blueberry"] = { label = "Blåbær", weight = 200, stack = true, close = true, description = "",
    client = { image = "blueberry.png",  event = "shift_catcafe:client:Consume", }
},
["strawberry"] = { label = "Jordbær", weight = 200, stack = true, close = true, description = "",
    client = { image = "strawberry.png",  event = "shift_catcafe:client:Consume", }
},
["orange"] = { label = "Appelsin", weight = 200, stack = true, close = true, description = "",
    client = { image = "orange.png", }
},
["mint"] = { label = "Matcha", weight = 200, stack = true, close = true, description = "",
    client = { image = "matcha.png", }
},
["tofu"] = { label = "Tofu", weight = 200, stack = true, close = true, description = "",
    client = { image = "tofu.png",  event = "shift_catcafe:client:Consume", }
},

["mocha"] = { label = "Mocha Mjau", weight = 200, stack = true, close = true, description = "",
    client = { image = "mochameow.png",  event = "shift_catcafe:client:Consume", }
},
["cakepop"] = { label = "Katte Cake-Pop", weight = 200, stack = true, close = true, description = "",
    client = { image = "cakepop.png",  event = "shift_catcafe:client:Consume", }
},
["pancake"] = { label = "Pote-Pannekake", weight = 200, stack = true, close = true, description = "",
    client = { image = "pawcakes.png",  event = "shift_catcafe:client:Consume", }
},
["pizza"] = { label = "Kattepizza", weight = 200, stack = true, close = true, description = "",
    client = { image = "catpizza.png", event = "shift_catcafe:client:Consume", }
},
["purrito"] = { label = "Purrito", weight = 200, stack = true, close = true, description = "",
    client = { image = "purrito.png", event = "shift_catcafe:client:Consume", }
},

["noodlebowl"] = { label = "Nuddelbolle", weight = 200, stack = true, close = true, description = "",
    client = { image = "noodlebowl.png", event = "shift_catcafe:client:Consume", }
},
["noodles"] = { label = "Instant Nudler", weight = 200, stack = true, close = true, description = "",
    client = { image = "noodles.png", }
},
["ramen"] = { label = "Ramenbolle", weight = 200, stack = true, close = true, description = "",
    client = { image = "ramen.png", event = "shift_catcafe:client:Consume", }
},

["milk"] = { label = "Melk", weight = 200, stack = true, close = true, description = "",
    client = { image = "burger-milk.png", event = "shift_catcafe:client:Consume", }
},



['bt_c4'] = {
    label = 'Liten C4',
    weight = 500,
    stack = true,
    close = true,
    consume = 0,
    description = '',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},
['bt_hackdevice'] = {
    label = 'Hacking enhet',
    weight = 250,
    stack = true,
    close = true,
    consume = 0,
    description = '',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},
['bt_gastank'] = {
    label = 'Gas Tank',
    weight = 750,
    stack = true,
    close = true,
    consume = 0,
    description = '',
    client = {
        event = 'rm_banktruck:client:itemUsed',
    },
},
["stolen_micro_01"] = {
    label = "Klassisk Mikrobølgeovn",
    weight = 800,
    description = "En klassisk mikrobølgeovn med analoge kontroller"
},
["stolen_micro_02"] = {
    label = "Moderne Mikrobølgeovn",
    weight = 800,
    description = "En moderne mikrobølgeovn med digital skjerm"
},
["stolen_vcr_01"] = {
    label = "VCR-spiller",
    weight = 400,
    description = "En videospiller for avspilling av VHS-kassetter"
},
["stolen_tv_03"] = {
    label = "CRT-TV",
    weight = 1200,
    description = "En klassisk katodestrålerør-TV"
},
["stolen_tv_flat_03"] = {
    label = "LED-TV",
    weight = 900,
    description = "En moderne LED flatskjerm-TV"
},
["stolen_console_01"] = {
    label = "Spillkonsoll",
    weight = 300,
    description = "En neste-generasjons spillkonsoll"
},
["stolen_mp3_dock"] = {
    label = "Musikkdokkingstasjon",
    weight = 200,
    description = "En bærbar dokkingstasjon for musikk med innebygde høyttalere"
},
["stolen_kettle_01"] = {
    label = "Elektrisk Vannkoker",
    weight = 250,
    description = "En elektrisk vannkoker for koking av vann"
},
["stolen_toaster_01"] = {
    label = "Klassisk Brødrister",
    weight = 200,
    description = "En klassisk to-skivers brødrister med manuelle kontroller"
},
["stolen_toaster_02"] = {
    label = "Moderne Brødrister",
    weight = 200,
    description = "En moderne to-skivers brødrister med digitale kontroller"
},
["stolen_boombox_01"] = {
    label = "Bærbar Boombox",
    weight = 400,
    description = "En bærbar musikkanlegg med innebygde høyttalere"
},
["stolen_laptop_01a"] = {
    label = "Laptop",
    weight = 500,
    description = "En standard bærbar datamaskin"
},
["stolen_tv_flat_01"] = {
    label = "Smart-TV",
    weight = 900,
    description = "En smart-TV med internettilkobling"
},
["stolen_telescope_01"] = {
    label = "Astronomisk Teleskop",
    weight = 400,
    description = "Et profesjonelt teleskop for stjernekikking"
},
["stolen_mixer_01"] = {
    label = "Kjøkkenmaskin",
    weight = 300,
    description = "En profesjonell kjøkkenmaskin for baking"
},
["stolen_kscales_01"] = {
    label = "Digitale Kjøkkenvekter",
    weight = 200,
    description = "Presise digitale kjøkkenvekter"
},
["stolen_printer_01"] = {
    label = "Alt-i-ett Skriver",
    weight = 500,
    description = "En multifunksjonsskriver med skannefunksjon"
},
["stolen_monitor_01"] = {
    label = "LCD-Skjerm",
    weight = 400,
    description = "En standard LCD-skjerm for datamaskin"
},
["stolen_mmaudio_01"] = {
    label = "Lydsystem",
    weight = 300,
    description = "Et førsteklasses lydsystem med subwoofer"
},
["stolen_tapeplayer_01"] = {
    label = "Radio Kassettspiller",
    weight = 250,
    description = "En radio med kassettspiller og knapper"
},
["stolen_hairdryer_01"] = {
    label = "Profesjonell Hårføner",
    weight = 200,
    description = "En profesjonell hårføner av høy kvalitet"
},
["stolen_coffemac_02"] = {
    label = "Kaffetrakter",
    weight = 400,
    description = "En enkel drypp-kaffetrakter"
},


-- Taco jobb

-- Ingredienser
['raw_meat'] = { label = 'Rått kjøtt', weight = 500, stack = true, close = true, description = 'Rå kjøtt' },
['meat_deig'] = { label = 'Kjøtt (stekt)', weight = 450, stack = true, close = true, description = 'Stekt kjøtt'},


['chopped_lettuce'] = { label = 'Kuttet salat', weight = 150, stack = true, close = true, description = 'Kuttet salat' },

['cucumber'] = { label = 'Agurk', weight = 150, stack = true, close = true, description = 'Agurk' },
['chopped_cucumber'] = { label = 'Kuttet agurk', weight = 120, stack = true, close = true, description = 'Kuttet agurk' },

['avocado'] = { label = 'Avokado', weight = 150, stack = true, close = true, description = 'Avokado' },
['chopped_avocado'] = { label = 'Kuttet avokado', weight = 120, stack = true, close = true, description = 'Kuttet avokado' },

['dressing'] = { label = 'Dressing', weight = 100, stack = true, close = true, description = 'Dressing' },
['tortilla'] = { label = 'Lefse', weight = 100, stack = true, close = true, description = 'Lefse' },
['taco_shell'] = { label = 'Taco skjell', weight = 50, stack = true, close = true, description = 'Taco skjell' },
['cheese'] = { label = 'Ost', weight = 50, stack = true, close = true, description = 'Ost' },
['taco_chips'] = { label = 'Taco chips', weight = 100, stack = true, close = true, description = 'Taco chips' },

['chicken'] = { label = 'Kylling', weight = 500, stack = true, close = true, description = 'Kylling' },
['cooked_chicken'] = { label = 'Kylling (stekt)', weight = 450, stack = true, close = true, description = 'Stekt kylling' },



-- JIM-MINING --

bottle = { name = "bottle", label = "Tom flaske", weight = 10, stack = true,  description = "En glassflaske",
    client = { image = "bottle.png", }
},
can = { name = "can", label = "Tom boks", weight = 10, stack = true, description = "En tom boks, bra for resirkulering",
    client = { image = "can.png", }
},

-- Jim-mining stuff
stone = { label = "Stein", weight = 2000, stack = true, close = false, description = "Stein woo",
    client = { image = "stone.png", }
},

uncut_emerald = { label = "Uslipt smaragd", weight = 100, stack = true, close = false, description = "En grov smaragd",
    client = { image = "uncut_emerald.png", }
},
uncut_ruby = { label = "Uslipt rubin", weight = 100, stack = true, close = false, description = "En grov rubin",
    client = { image = "uncut_ruby.png", }
},
uncut_diamond = { label = "Uslipt diamant", weight = 100, stack = true, close = false, description = "En grov diamant",
    client = { image = "uncut_diamond.png", }
},
uncut_sapphire = { label = "Uslipt safir", weight = 100, stack = true, close = false, description = "En grov safir",
    client = { image = "uncut_sapphire.png", }
},




sapphire = { label = "Safir", weight = 150, stack = true, close = false, description = "En skinnende safir!",
    client = { image = "sapphire.png", }
},

gold_ring = { label = "Gullring", weight = 200, stack = true, close = false, description = "En diamantring høres ut som jackpot for meg!",
    client = { image = "gold_ring.png", }
},

ruby_ring = { label = "Rubinring", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_ring.png", }
},
sapphire_ring = { label = "Safirring", weight = 200, stack = true, close = false, description = "",
    client = { image = "sapphire_ring.png", }
},
emerald_ring = { label = "Smaragdring", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_ring.png", }
},

diamond_ring_silver = { label = "Sølv diamantring", weight = 200, stack = true, close = false, description = "",
    client = { image = "diamond_ring_silver.png", }
},
ruby_ring_silver = { label = "Sølv rubinring", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_ring_silver.png", }
},
sapphire_ring_silver = { label = "Sølv safirring", weight = 200, stack = true, close = false, description = "En glitrende ring av safir.",
    client = { image = "sapphire_ring_silver.png", }
},
emerald_ring_silver = { label = "Sølv smaragdring", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_ring_silver.png", }
},

goldchain = { label = "Gullkjede", weight = 200, stack = true, close = true, description = "Et gullkjede høres ut som jackpot for meg!",
    client = { image = "goldchain.png", }
},
ruby_necklace = { label = "Rubinkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_necklace.png", }
},
sapphire_necklace = { label = "Safirkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "sapphire_necklace.png", }
},
emerald_necklace = { label = "Smaragdkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_necklace.png", }
},

silverchain = { label = "Sølvkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "silverchain.png", }
},
diamond_necklace_silver = { label = "Sølv diamantkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "diamond_necklace_silver.png", }
},
ruby_necklace_silver = { label = "Sølv rubinkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_necklace_silver.png", }
},
sapphire_necklace_silver = { label = "Sølv safirkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "sapphire_necklace_silver.png", }
},
emerald_necklace_silver = { label = "Sølv smaragdkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_necklace_silver.png", }
},

goldearring = { label = "Gylne øredobber", weight = 200, stack = true, close = false, description = "Gylne øredobber til din Golden Girl",
    client = { image = "gold_earring.png", }
},
diamond_earring = { label = "Diamantøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "diamond_earring.png", }
},
ruby_earring = { label = "Rubinøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_earring.png", }
},
sapphire_earring = { label = "Safirøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "sapphire_earring.png", }
},
emerald_earring = { label = "Smaragdøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_earring.png", }
},

silverearring = { label = "Sølvøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "silver_earring.png", }
},
diamond_earring_silver = { label = "Sølv diamantøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "diamond_earring_silver.png", }
},
ruby_earring_silver = { label = "Sølv rubinøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "ruby_earring_silver.png", }
},
sapphire_earring_silver = { label = "Sølv safirøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "sapphire_earring_silver.png", }
},
emerald_earring_silver = { label = "Sølv smaragdøredobber", weight = 200, stack = true, close = false, description = "",
    client = { image = "emerald_earring_silver.png", }
},

carbon = { label = "Karbon", weight = 1000, stack = true, close = false, description = "Karbon, en basismalm.",
    client = { image = "carbon.png", }
},
ironore = { label = "Jernmalm", weight = 1000, stack = true, close = false, description = "Jern, en basismalm.",
    client = { image = "ironore.png", }
},
copperore = { label = "Kobbermalm", weight = 1000, stack = true, close = false, description = "Kobber, en basismalm.",
    client = { image = "copperore.png", }
},
goldore = { label = "Gullmalm", weight = 1000, stack = true, close = false, description = "Gullmalm",
    client = { image = "goldore.png", }
},
silverore = { label = "Sølvmalm", weight = 1000, stack = true, close = false, description = "Sølvmalm",
    client = { image = "silverore.png", }
},
goldingot = { label = "Gullbarre", weight = 1000, stack = true, close = false, description = "",
    client = { image = "goldingot.png", }
},
silveringot = { label = "Sølvbarre", weight = 1000, stack = true, close = false, description = "",
    client = { image = "silveringot.png", }
},
pickaxe = { label = "Hakke", weight = 1000, stack = false, close = false, description = "",
    client = { image = "pickaxe.png", }
},
miningdrill = { label = "Gruvebor", weight = 1000, stack = false, close = false, description = "",
    client = { image = "miningdrill.png", }
},
mininglaser = { label = "Gruvelaser", weight = 900, stack = false, close = false, description = "",
    client = { image = "mininglaser.png", }
},
drillbit = { label = "Borspiss", weight = 10, stack = true, close = false, description = "",
    client = { image = "drillbit.png", }
},
goldpan = { label = "Gullvaskepanne", weight = 10, stack = true, close = false, description = "Ikke bekymre deg, du finner gull til slutt!",
    client = { image = "goldpan.png", }
},
-- Rahe boosting
['boostingtablet'] = {
    label = 'Boosting‑nettbrett',
    weight = 0,
    description = "Ser ut som noe er installert på dette.",
    client = {
        export = 'rahe-boosting.boostingtablet',
    }
},
['hackingdevice'] = {
    label = 'Hacker‑enhet',
    weight = 0,
    description = 'Lar deg omgå kjøretøyets sikkerhetssystemer.',
    client = {
        export = 'rahe-boosting.hackingdevice',
    }
},
['gpshackingdevice'] = {
    label = 'GPS‑hacker‑enhet',
    weight = 0,
    description = 'Hvis du ønsker å deaktivere GPS‑systemer i kjøretøy.',
    client = {
        export = 'rahe-boosting.gpshackingdevice',
    }
},

-- Rahe racing
['racingtablet'] = {
    label = 'Racing tablet',
    weight = 500,
    description = 'Seems like something to do with cars.',
    stack = false,
    client = {
        export = 'rahe-racing.racingtablet',
    }
},

-- Rahe tablet
['app_tablet'] = {
    label = 'Tablet',
    weight = 0,
    description = '',
    stack = false,
    client = {
        export = 'rahe-tablet.tablet'
    }
},

-- USB sticks
['usb_racing'] = {
    label = 'Racing Pinne',
    weight = 1,
    stack = false,
    close = true,
    description = 'USB for å installere racing appen på tableten din.',
    client = {
        export = 'rahe-tablet.usb_install'
    }
},
['usb_boosting'] = {
    label = 'Boosting Pinne',
    weight = 1,
    stack = false,
    close = true,
    description = 'USB for å installere boosting appen på tableten din.',
    client = {
        export = 'rahe-tablet.usb_install'
    }
},

-- Salg
['battery_9v'] = {
    label = 'battery 9v',
    weight = 1,
    stack = true,
    close = true,
},

['drone'] = {
    label = 'drone',
    weight = 1,
    stack = true,
    close = true,
},

['datadrive'] = {
    label = 'datadrive',
    weight = 1,
    stack = true,
    close = true,
    description = 'datadrive'
},

['cryptostick'] = {
    label = 'cryptostick',
    weight = 1,
    stack = true,
    close = true,
    description = 'cryptostick'
},

['laptop5'] = {
    label = 'laptop',
    weight = 1,
    stack = true,
    close = true,
    description = 'laptop'
},

['vrheadset'] = {
    label = 'vrheadset',
    weight = 1,
    stack = true,
    close = true,
    description = 'vrheadset'
},

['antiquecoin'] = {
    label = 'antiquecoin',
    weight = 1,
    stack = true,
    close = true,
    description = 'antiquecoin'
},

['condon'] = {
    label = 'condon',
    weight = 1,
    stack = true,
    close = true,
    description = 'condon'
},

['goldchain2'] = {
    label = 'goldchain2',
    weight = 1,
    stack = true,
    close = true,
    description = 'goldchain2'
},

-- Teddy
['teddy'] = {
    label = 'teddy',
    weight = 1,
    stack = true,
    close = true,
    description = 'teddy'
},

-- Route 68 robbery
['goldbull'] = {
	label = 'Golden coins',
	weight = 100,
	stack = true,
	close = false,
	description = 'Some golden coins',
},
['gold_bar'] = {
	label = 'Gold Bar',
	weight = 100,
	stack = true,
	close = false,
	description = 'Bars made from gold',
},
['diamond'] = {
	label = 'Diamond',
	weight = 50,
	stack = true,
	close = false,
	description = 'Diamond',
},
['large_drill'] = {
	label = 'Drill',
	weight = 2050,
	stack = false,
	close = false,
	description = 'A large industrial drill',
},
['thermaldrill'] = {
	label = 'Thermal drill',
	weight = 2050,
	stack = false,
	close = false,
	description = 'A large industrial thermal drill',
},
['pinkdiamond'] = {
		label = 'Pink diamond',
		description = "Very expensive pink diamond",
		weight = 1000,
		stack = true,
		close = true
	},

['pbottle'] = {
		label = 'Bottle',
		description = "Very expensive bottle, covered with small diamonds",
		weight = 1000,
		stack = true,
		close = true
	},
['pnecklace'] = {
		label = 'Necklace',
		description = "Very expensive necklace, covered with expensive diamonds",
		weight = 1000,
		stack = true,
		close = true
	},
['pmonkey'] = {
		label = 'Monkey statue',
		description = "Very expensive statue of monkey, made of pure gold!",
		weight = 1000,
		stack = true,
		close = true
	},
['necklace'] = {
		label = 'Necklace',
		description = "Necklace made of pure gold",
		weight = 1000,
		stack = true,
		close = true
	},
['ring'] = {
		label = 'Ring',
		description = "Ring, made out of diamonds",
		weight = 1000,
		stack = true,
		close = true
	},
['rolex'] = {
		label = 'Rolex',
		description = "Special golden edition of Rolex watch",
		weight = 1000,
		stack = true,
		close = true
	},
['hack_usb'] = {
		label = 'Hacking USB',
		weight = 50,
		stack = false,
		close = false,
		description = 'En USB-enhet som brukes til hacking.',
	},


-- Shift: items til shift_dialog (Nicklas-jobbene)
["job_box"] = {
    label = "Eske",
    weight = 500,
    stack = false,
    close = true,
    description = "En pappeske. Bruk den for å legge ting oppi.",
    client = { image = 'job_box.png' },
},
["copper_coil"] = {
    label = "Kobberkveil",
    weight = 3000,
    stack = true,
    description = "Kobberkabler kuttet ut av et strømskap.",
    client = { image = 'copper_coil.png' },
},
["firework_crate"] = {
    label = "Fyrverkerikasse",
    weight = 3000,
    stack = true,
    description = "En kasse med fyrverkeri fra havna.",
    client = { image = 'firework_crate.png' },
},
["circuit_board"] = {
    label = "Kretskort",
    weight = 1500,
    stack = true,
    description = "Kretskort skrudd ut av en telefonkiosk.",
    client = { image = 'circuit_board.png' },
},

-- Juvelran (utility_jewelry)
["jewels"] = {
    label = "Smykker",
    weight = 50,
    stack = true,
    description = "En neve stjålne smykker.",
},
["ruby"] = {
    label = "Red Ruby",
    weight = 1,
},
["panther"] = {
    label = "Panter Statue",
    weight = 1,
},
["emerald"] = {
    label = "Emerald",
    weight = 1,
},
["golden_banana"] = {
    label = "Gylden Banan",
    weight = 1,
},

["cable_cutter"] = {
    label = "Kabel Kutter",
    weight = 1,
    stack = true,
    description = "Brukes til å kutte kabler. Men til hva?",
},
["glass_cutter"] = {
    label = "Glass Kutter",
    weight = 1,
    stack = true,
    description = "Brukes til å kutte glass. Har juvelen noe glass?",
},

["screwdriver"] = {
    label = "Skrutrekker",
    weight = 1,
    stack = true,
},

-- Stor bank ran

["lapis_panther"] = {
    label = "Skrutrekker",
    weight = 1,
    stack = true,
},
['antique_bottle'] = {
    label = 'Antique Bottle',
    weight = 5,
    stack = true,
    close = true,
    description = 'Antique Bottle',
},
['gold_monkey'] = {
    label = 'Gold Monkey',
    weight = 5,
    stack = true,
    close = true,
    description = 'Gold Monkey',
},
['platinum_bar'] = {
    label = 'Platinum Bar',
    weight = 5,
    stack = true,
    close = true,
    description = 'Platinum Bar',
},

-- Casino
['casino_beer'] = {
    label = 'Casino Beer',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_burger'] = {
    label = 'casino burger',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_chips'] = {
    label = 'casino chips',
    weight = 0,
    close = true,
    consume = 0,
    stack = true,
},

['casino_coffee'] = {
    label = 'casino coffee',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_coke'] = {
    label = 'casino coke',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_donut'] = {
    label = 'casino donut',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_ego_chaser'] = {
    label = 'casino ego chaser',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_luckypotion'] = {
    label = 'casino luckypotion',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_psqs'] = {
    label = 'Casino Ps & Qs',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_sandwitch'] = {
    label = 'casino sandwitch',
    weight = 0,
    close = true,
    consume = 0,
},

['casino_sprite'] = {
    label = 'casino sprite',
    weight = 0,
    close = true,
    consume = 0,
},

-- OX Inventory Items
['cable'] = {
    label = 'Kabler',
    weight = 1,
    stack = true,
    close = true,
    description = 'Han man koble dette til noe?'
},

['gunpowder'] = {
    label = 'Krutt',
    weight = 1,
    stack = true,
    close = true,
    description = 'Krutt. Hold det unna åpen flamme.'
},
['order_receipt'] = {
    label = 'Kvittering',
    weight = 0,
    stack = false,
    close = true,
    description = 'En kvittering fra et lokalt foretak.',
    client = {
        export = 'shift_payment.openReceiptNUI',
    },
},

-- =========================================================
-- UTILITY_KITCHEN – KEBAB (mangler i ox_inventory)
-- =========================================================
['doner_kebab_pita'] = {
    label = 'Pita Kebab',
    weight = 400,
    stack = false,
    close = true,
    description = 'Hjemmelaget doner kebab i pita.',
},
['doner_kebab_wrap'] = {
    label = 'Wrap Kebab',
    weight = 350,
    stack = false,
    close = true,
    description = 'Doner kebab rullet i wrap.',
},
['falafels'] = {
    label = 'Falafel',
    weight = 300,
    stack = false,
    close = true,
    description = 'Sprø falafelkuler av kikeerter.',
},

-- =========================================================
-- BURGERSHOT – Eksklusive drikker og dessert
-- =========================================================
['bs_milkshake'] = {
    label = 'BS Milkshake',
    weight = 400,
    stack = false,
    close = true,
    description = 'Burgershots signaturmilkshake.',
},
['bs_fruit_punch'] = {
    label = 'BS Fruit Punch',
    weight = 300,
    stack = false,
    close = true,
    description = 'Søt fruktpunch kun hos Burgershot.',
},
['bs_bubbletea'] = {
    label = 'BS Bubble Tea',
    weight = 350,
    stack = false,
    close = true,
    description = 'Burgershots bubble tea med tapioka.',
},
['bs_tropical'] = {
    label = 'BS Tropical Punch',
    weight = 300,
    stack = false,
    close = true,
    description = 'Tropikal punch med mango og ananas.',
},
['bs_cakepop'] = {
    label = 'Cake Pop',
    weight = 100,
    stack = false,
    close = true,
    description = 'En søt liten kake på pinne.',
},

-- =========================================================
-- PIZZATHIS – Eksklusive drikker og dessert
-- =========================================================
['pt_limonata'] = {
    label = 'Limonata',
    weight = 300,
    stack = false,
    close = true,
    description = 'Ekte italiensk sitronbrus.',
},
['pt_aranciata'] = {
    label = 'Aranciata',
    weight = 300,
    stack = false,
    close = true,
    description = 'Ekte italiensk appelsinbrus.',
},
['pt_succo_uva'] = {
    label = "Succo d'Uva",
    weight = 300,
    stack = false,
    close = true,
    description = 'Fersk druemost fra Italia.',
},
['pt_acqua'] = {
    label = 'Acqua Frizzante',
    weight = 300,
    stack = false,
    close = true,
    description = 'Kullsyreholdig mineralvann.',
},
['pt_tiramisu'] = {
    label = 'Tiramisu',
    weight = 200,
    stack = false,
    close = true,
    description = 'Klassisk italiensk mascarpone-dessert.',
},
['pt_mochi'] = {
    label = 'Mochi',
    weight = 100,
    stack = false,
    close = true,
    description = 'Japansk rispudding fylt med is.',
},

-- =========================================================
-- AMIR KEBAB – Eksklusive drikker og dessert
-- =========================================================
['ak_ayran'] = {
    label = 'Ayran',
    weight = 300,
    stack = false,
    close = true,
    description = 'Tyrkisk kjølt yogurtdrikke.',
},
['ak_cay'] = {
    label = 'Türk Çayı',
    weight = 200,
    stack = false,
    close = true,
    description = 'Sterk tyrkisk te servert i glass.',
},
['ak_pomegranate'] = {
    label = 'Nar Suyu',
    weight = 300,
    stack = false,
    close = true,
    description = 'Fersk granateeplejuice.',
},
['ak_peach_nectar'] = {
    label = 'Şeftali Nektarı',
    weight = 300,
    stack = false,
    close = true,
    description = 'Søt tyrkisk ferskenektar.',
},
['ak_baklava'] = {
    label = 'Baklava',
    weight = 150,
    stack = false,
    close = true,
    description = 'Tyrkisk baklava med valnøtter og honning.',
},

-- =========================================================
-- Vendingsmaskin – Eksklusive drikker og snacks
-- =========================================================

["coffee"] = {
	label = "Kaffe",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_c" },
		prop = {
			model = 'p_amb_coffeecup_01',
			bone = 28422,
			pos = vec3(0.0, 0.0, 0.0),
			rot = vec3(0.0, 0.0, 0.0)
		},
		usetime = 6500,
	}
},
["chips_cheese"] = {
	label = "Chips Big Cheese",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips1',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chips_paprika"] = {
	label = "Chips Paprika",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips2',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chips_ribs"] = {
	label = "Chips Sticky Ribs",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips3',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chips_salt"] = {
	label = "Chips: Salt & Saus",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips4',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chips_supersalt"] = {
	label = "Chips: Super Salt",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips5',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chips_habanero"] = {
	label = "Chips: Habanero",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_chips6',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 6500,
	}
},
["chocolate_meteorite"] = {
	label = "Sjokolade: Meteoritt",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "mp_player_inteat@burger", clip = "mp_player_int_eat_burger_fp" },
		prop = { 
			model = `mxc_vend_prop_item_chocolate1`, 
			bone = 18905,
			pos = vec3(0.12, 0.04, 0.01), 
			rot = vec3(51.55, -47.5, -4.65)
		},
		usetime = 2500,
	}
},
["chocolate_captain"] = {
	label = "Sjokolade: Captain's Log",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "mp_player_inteat@burger", clip = "mp_player_int_eat_burger_fp" },
		prop = { 
			model = `mxc_vend_prop_item_chocolate2`, 
			bone = 18905,
			pos = vec3(0.12, 0.04, 0.01), 
			rot = vec3(51.55, -47.5, -4.65)
		},
		usetime = 2500,
	}
},
["condom"] = {
	label = "Kondom: Soth Lags",
	weight = 1,
	stack = true,
},
["candy_zebra"] = {
	label = "Godteri: Zebrabar",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "mp_player_inteat@burger", clip = "mp_player_int_eat_burger_fp" },
		prop = { 
			model = `mxc_vend_prop_item_candybar1`, 
			bone = 18905,
			pos = vec3(0.12, 0.04, 0.01), 
			rot = vec3(51.55, -47.5, -4.65)
		},
		usetime = 2500,
	}
},
["candy_psqs"] = {
	label = "Godteri: P's & Q's",
	weight = 1,
	stack = true,
	client = {
		status = { hunger = 200000 },
		anim = { dict = "mp_player_inteat@pnq", clip = "loop" },
		prop = { 
			model = `mxc_vend_prop_item_candybar2`, 
			bone = 18905,
			pos = vec3(0.14, -0.02, 0.06), 
			rot = vec3(65.76, -57.6, 2.8)
		},
		usetime = 2500,
	}
},
["medicine_laxmax"] = {
	label = "Medisin: Lax to the Max",
	weight = 1,
	stack = true,
	client = {
		anim =  { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_medical1',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.07),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 1500,
	}
},
["medicine_alcopatch"] = {
	label = "Medisin: AlcoPatch",
	weight = 1,
	stack = true,
	client = {
		anim =  { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_medical2',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.07),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 1500,
	}
},
["medicine_mollis"] = {
	label = "Medisin: Mollis",
	weight = 1,
	stack = true,
	client = {
		anim =  { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_medical3',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.07),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 1500,
	}
},
["medicine_betta"] = {
	label = "Medisin: Betta",
	weight = 1,
	stack = true,
	client = {
		anim =  { dict = "amb@world_human_drinking@coffee@male@idle_a", clip = "idle_a" },
		prop = {
			model = 'mxc_vend_prop_item_medical4',
			bone = 57005,
			pos = vec3(0.16, 0.01, -0.07),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 1500,
	}
},
["gum_peppermint"] = {
	label = "Tyggegummi: Peppermynte",
	weight = 1,
	stack = true,
	client = {
		anim = { dict = "mp_player_inteat@pnq", clip = "loop" },
		prop = { 
			model = `mxc_vend_prop_item_gum1`, 
			bone = 18905,
			pos = vec3(0.14, -0.02, 0.06), 
			rot = vec3(65.76, -57.6, 2.8)
		},
		usetime = 2500,
	}
},
["gum_cinnamon"] = {
	label = "Tyggegummi: Kanel",
	weight = 1,
	stack = true,
	client = {
		anim = { dict = "mp_player_inteat@pnq", clip = "loop" },
		prop = { 
			model = `mxc_vend_prop_item_gum2`, 
			bone = 18905,
			pos = vec3(0.14, -0.02, 0.06), 
			rot = vec3(65.76, -57.6, 2.8)
		},
		usetime = 2500,
	}
},
["gum_spearmint"] = {
	label = "Tyggegummi: Grønnmynte",
	weight = 1,
	stack = true,
	client = {
		anim = { dict = "mp_player_inteat@pnq", clip = "loop" },
		prop = { 
			model = `mxc_vend_prop_item_gum3`, 
			bone = 18905,
			pos = vec3(0.14, -0.02, 0.06), 
			rot = vec3(65.76, -57.6, 2.8)
		},
		usetime = 2500,
	}
},
["bottle_cola"] = {
	label = "Cola",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle1`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0),
			bone = 18905
		},
		usetime = 2500,
	}
},
["bottle_junk"] = {
	label = "Junk",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle2`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0)
		},
		usetime = 2500,
	}
},
["bottle_orang"] = {
	label = "Orang Tang",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle3`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0)
		},
		usetime = 2500,
	}
},
["bottle_tonic"] = {
	label = "Tonic",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle4`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0)
		},
		usetime = 2500,
	}
},
["bottle_water"] = {
	label = "Vann",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle5`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0)
		},
		usetime = 2500,
	}
},
["bottle_sprunk"] = {
	label = "Sprunk",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = { 
			model = `mxc_vend_prop_item_bottle6`, 
			bone = 18905,
			pos = vec3(0.12, -0.03, 0.03),
			rot = vec3(-98.4, 0.0, -15.0)
		},
		usetime = 2500,
	}
},
["can_cola"] = {
	label = "Cola Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_cansoda1`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_orang"] = {
	label = "Orang Tang Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_cansoda2`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_junk"] = {
	label = "Junk Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_cansoda3`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_sprunk"] = {
	label = "Sprunk Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_cansoda4`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_logger"] = {
	label = "Logger Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_canbeer1`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_blarneys"] = {
	label = "Blarneys Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_canbeer2`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_hoplivion"] = {
	label = "Hoplivion Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_canbeer3`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["can_cerbeza"] = {
	label = "Cerbeza Boks",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 300000 },
		anim = { dict = 'amb@world_human_drinking@coffee@male@idle_a', clip = 'idle_a' },
		prop = { 
			model = `mxc_vend_prop_item_canbeer4`, 
			bone = 57005,
			pos = vec3(0.14, 0.01, -0.04),
			rot = vec3(-64.96, 36.0, -3.0)
		},
		usetime = 2500,
	}
},
["svapo_vaporglow1a"] = {
	label = "Vaporglow 2",
	weight = 1,
	stack = true
},
["svapo_vaporglow1b"] = {
	label = "Vaporglow 1",
	weight = 1,
	stack = true
},
["svapo_vaporglow1c"] = {
	label = "Vaporglow 1",
	weight = 1,
	stack = true
},
["svapo_vaporglow1d"] = {
	label = "Vaporglow 1",
	weight = 1,
	stack = true
},
["svapo_vaporglow1e"] = {
	label = "Vaporglow 1",
	weight = 1,
	stack = true
},
["svapo_vaporglow1f"] = {
	label = "Vaporglow 1",
	weight = 1,
	stack = true
},
["svapo_evape1a"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape1b"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape1c"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape1d"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape1e"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape1f"] = {
	label = "E-Vape 1",
	weight = 1,
	stack = true
},
["svapo_evape2a"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_evape2b"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_evape2c"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_evape2d"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_evape2e"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_evape2f"] = {
	label = "E-Vape 2",
	weight = 1,
	stack = true
},
["svapo_smoke1a"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_smoke1b"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_smoke1c"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_smoke1d"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_smoke1e"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_smoke1f"] = {
	label = "Smoke 1",
	weight = 1,
	stack = true
},
["svapo_evape_box"] = {
	label = "E-Vape Eske",
	weight = 1,
	stack = true
},
["svapo_evape2_box"] = {
	label = "E-Vape 2 Eske",
	weight = 1,
	stack = true
},
["svapo_smoke_box"] = {
	label = "Smoke Eske",
	weight = 1,
	stack = true
},
["svapo_sumo_box"] = {
	label = "Sumo Eske",
	weight = 1,
	stack = true
},
["svapo_vaporglow_box"] = {
	label = "Vaporglow Eske",
	weight = 1,
	stack = true
},

["w_cigarette"] = {
	label = "Cigarette",
	weight = 1,
	stack = true
},
["cigs_redwood"] = {
	label = "Sigaretter: Redwood",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_redwood2"] = {
	label = "Sigaretter: Redwood2",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_debonaireb"] = {
	label = "Sigaretter: Debonaire Blå",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_debonaireg"] = {
	label = "Sigaretter: Debonaire Grønn",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_cardiaque"] = {
	label = "Sigaretter: Cardiaque",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_69brand"] = {
	label = "Sigaretter: 69Brand",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_cok"] = {
	label = "Sigaretter: CoK",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},
["cigs_estancia"] = {
	label = "Sigarer: Estancia",
	weight = 1,
	stack = true,
	client = {
		--status = {},
		anim = { dict = 'amb@world_human_aa_smoke@male@idle_a', clip = 'idle_c' },
		prop = { 
			model = 'prop_cs_ciggy_01b',
			bone = 57005,
			pos = vec3(0.18, 0.02, 0.02), 
			rot = vec3(0, 103.42, 0)
		},
		usetime = 10000,
	}
},


-- =========================================================
-- Weapon crafting
-- =========================================================
["blueprint"] = {
    label = "Blueprint",
    weight = 1,
    stack = true,
    close = true
},
["combat_pistol_blueprint"] = {
    label = "Combat Pistol Blueprint",
    weight = 1,
    stack = true,
    close = true
},
["machine_pistol_blueprint"] = {
    label = "Machine Pistol Blueprint",
    weight = 1,
    stack = true,
    close = true
},
--["uzi_blueprint"] = {
--    label = "Uzi Blueprint",
--    weight = 1,
--    stack = true,
--    close = true
--},
["compact_rifle_blueprint"] = {
    label = "Compact Rifle Blueprint",
    weight = 1,
    stack = true,
    close = true
},
["weaponpart2"] = {
    label = "Weapon Parts2",
    weight = 1,
    stack = true,
    close = true
},
["weaponpart1"] = {
    label = "Weapon Parts1",
    weight = 1,
    stack = true,
    close = true
},

["pistolmold"] = {
    label = "Pistolmold",
    weight = 1,
    stack = true,
    close = true
},

["riflemold"] = {
    label = "Riflemold",
    weight = 1,
    stack = true,
    close = true
},

["bpdbshotgun"] = {
    label = "Bpdbshotgun",
    weight = 1,
    stack = true,
    close = true
},

["shotgunmold"] = {
    label = "Shotgunmold",
    weight = 1,
    stack = true,
    close = true
},

-- =========================================================
-- Belønninger (hus-ran / rød telefon)
-- =========================================================
["gold_watch"] = {
    label = "Gold Watch",
    weight = 200,
    stack = true,
    close = true,
    description = "En eksklusiv gullklokke. Kan nok selges for en fin sum."
},
["coke_brick"] = {
    label = "Kokainbrikk",
    weight = 5000,
    stack = true,
    close = true,
    description = "En pakket brikk med kokain."
},

-- =========================================================
-- shift_cryptomining
-- =========================================================

['card_2070'] = {
    label = 'LSX 2070',
    weight = 750,
    stack = true
},

['card_2080'] = {
    label = 'LSX 2080',
    weight = 750,
    stack = true
},

['card_3080'] = {
    label = 'LSX 3080',
    weight = 1000,
    stack = true
},

['card_3090'] = {
    label = 'LSX 3090',
    weight = 1000,
    stack = true
},

['card_4080'] = {
    label = 'LSX 4080',
    weight = 1500,
    stack = true
},

['card_4090'] = {
    label = 'LSX 4090',
    weight = 1500,
    stack = true
},

['warehouse_locator'] = {
    label = 'Warehouse locator',
    weight = 200,
    stack = true
},

['usb_drive'] = {
    label = 'USB drive',
    weight = 100,
    stack = true
},

-- shift_chop: skrallenøkkel (holdes i hånden for å skru av deler) og bildeler
['ratchet_wrench'] = {
    label = 'Skrallenøkkel',
    weight = 2000,
    stack = false,
    consume = 0,
    description = 'En skrallenøkkel som er perfekt for å skru av bildeler. Bruk den for å ta den fram.',
    client = { export = 'shift_chop.useWrench' }
},

-- Sjeldent funn i restene av en hogd bil (shift_chop). Skal senere kunne
-- fikses og brukes til å bestille airdrop.
['broken_phone'] = {
    label = 'Ødelagt telefon',
    weight = 250,
    stack = true,
    description = 'Skjermen er knust og den vil ikke starte. Kanskje noen kan fikse den …'
},

['welding_torch'] = {
    label = 'Sveiseapparat',
    weight = 3000,
    stack = false,
    description = 'Brukes til å sveise av bildeler på Svartverkstedet.'
},

['chop_wheel'] = { label = 'Hjul', weight = 9000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_door'] = { label = 'Bildør', weight = 12000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_hood'] = { label = 'Panser', weight = 10000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_trunk'] = { label = 'Bagasjelokk', weight = 8000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_battery'] = { label = 'Bilbatteri', weight = 6000, stack = true, description = 'Tatt ut av en bil. Leveres på Svartverkstedet.' },
['chop_catalytic'] = { label = 'Katalysator', weight = 4000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_exhaust'] = { label = 'Eksosanlegg', weight = 5000, stack = true, description = 'Skrudd av en bil. Leveres på Svartverkstedet.' },
['chop_radiator'] = { label = 'Radiator', weight = 5000, stack = true, description = 'Tatt ut av en bil. Leveres på Svartverkstedet.' },
['chop_engine'] = { label = 'Motor', weight = 40000, stack = true, description = 'Løftet ut av en bil. Leveres på Svartverkstedet.' },

['vehicle_key'] = {
    label = 'Bilnøkkel',
    weight = 100,
    stack = false,
    close = false,
    consume = 0,
    description = 'En nøkkel som er knyttet til ett bestemt kjøretøy.',
    client = { image = 'vehicle_key.png' },
    buttons = {
        { label = 'Shift-blå', group = 'Velg nøkkelfarge', action = function(slot) TriggerServerEvent('shift_vehiclekeys:server:setKeyColor', slot, '#2C9FE7') end },
        { label = 'Grønn', group = 'Velg nøkkelfarge', action = function(slot) TriggerServerEvent('shift_vehiclekeys:server:setKeyColor', slot, '#27A82B') end },
        { label = 'Gul', group = 'Velg nøkkelfarge', action = function(slot) TriggerServerEvent('shift_vehiclekeys:server:setKeyColor', slot, '#E7BB2C') end },
        { label = 'Rød', group = 'Velg nøkkelfarge', action = function(slot) TriggerServerEvent('shift_vehiclekeys:server:setKeyColor', slot, '#E7422C') end },
        { label = 'Lilla', group = 'Velg nøkkelfarge', action = function(slot) TriggerServerEvent('shift_vehiclekeys:server:setKeyColor', slot, '#8E4DAB') end },
    },
},
}
