return {
['sandwich'] = {
    label = 'Smørbrød',
    weight = 350,
    stack = true,
    close = true,
    description = "Et enkelt smørbrød for en enkel dag",
    client = {
        status = { hunger = 200000 },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_cs_hotdog_01',
        pos = vec3(0.06, -0.01, -0.03), rot = vec3(60.0, -90.0, 0.0) },
        usetime = 7500,
    },
},

['noodles'] = {
    label = 'Thainudler',
    weight = 350,
    stack = true,
    close = true,
    description = "", -- Oversatt: "Dette er nudler"
    client = {
        status = { hunger = 230000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_ret_fh_noodle',
        pos = vec3(-0.03, 0.01, 0.05),
        rot = vec3(0.0, 0.0, -40.0) },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'knjgh_pizzaslice5',
        pos = vec3(0.0500, -0.0300, -0.0700),
        rot = vec3(300.0, -10.0, 160.0),
        bone = 60309 },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'knjgh_pizzaslice4',
        pos = vec3(0.0500, -0.0300, -0.0700),
        rot = vec3(300.0, -10.0, 160.0),
        bone = 60309 },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'knjgh_pizzaslice3',
        pos = vec3(0.0500, -0.0300, -0.0700),
        rot = vec3(300.0, -10.0, 160.0),
        bone = 60309 },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'knjgh_pizzaslice2',
        pos = vec3(0.0500, -0.0300, -0.0700),
        rot = vec3(300.0, -10.0, 160.0),
        bone = 60309 },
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
        status = { hunger = 330000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'knjgh_pizzaslice1',
        pos = vec3(0.0500, -0.0300, -0.0700),
        rot = vec3(300.0, -10.0, 160.0),
        bone = 60309 },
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
        status = { hunger = 100000 },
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
        status = { hunger = 150000 },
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
        status = { hunger = 150000 },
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
        status = { thirst = 330000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'vw_prop_casino_water_bottle_01a', 
        pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
        usetime = 7500,
    },
},

['milk'] = { -- melk, melk, melk
    label = 'Melkekartong',
    weight = 350,
    stack = true,
    close = true,
    description = "Du trenger sterke bein for kriminalitet",
    client = {
        status = { thirst = 330000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'v_res_tt_milk', 
        bone = 18905,
        pos = vec3(0.10, 0.008, 0.070), 
        rot = vec3(240.0, -60.0, 0.0) },
        usetime = 7500,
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
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_coffee_01a', 
        pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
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
        status = { thirst = 280000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_coffee_01a', 
        pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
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
        status = { thirst = 280000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_coffee_01a', 
        pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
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
        status = { thirst = 280000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'ng_proc_coffee_01a', 
        pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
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
        prop = { model = 'prop_ecola_can', 
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 130.0) },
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
        prop = { model = 'ng_proc_sodacan_01b', 
        pos = vec3(0.005, -0.001, 0.08), rot = vec3(0.0, 0.0, 160.0) },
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
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_orang_can_01', 
        pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 130.0) },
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
        status = { thirst = 210000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'sf_prop_sf_can_01a', 
        pos = vec3(0.025, 0.010, 0.05), rot = vec3(5.0, 5.0, -180.5) },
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

['blarny_beer'] = { -- Godt gammelt importert stout fra Irland
    label = 'Blarny\'s Stout',
    weight = 290,
    stack = true,
    close = true,
    description = "Godt gammelt importert stout fra Irland",
    client = {
        status = { drunk = 120000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_beer_blr', 
        pos = vec3(0.01, -0.02, -0.15), rot = vec3(5.0, 5.0, -180.5) },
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

['ts_tequilya'] = {
    label = 'Shot med Tequilya',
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

['wg_richards'] = {
    label = 'Glass med Richard\'s Whiskey',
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

['box_blarny_beer'] = {
    label = 'Eske med Blarny\'s Stout',
    weight = 8500,
    description = "Åh, jeg elsker øl",
},

['box_patriot_beer'] = {
    label = 'Eske med Patriot Beer',
    weight = 8500,
    description = "Åh, jeg elsker øl",
},

['box_bourgeoix_liquor'] = {
    label = 'Eske med Bourgeoix Cognac',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_cariaque_liquor'] = {
    label = 'Eske med Cariaque Bourbon',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_bleuterd_liquor'] = {
    label = 'Eske med Bleuter\'d Champagne',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_ragga_liquor'] = {
    label = 'Eske med Ragga Rum',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_tequilya_liquor'] = {
    label = 'Eske med Tequilya Tequila',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_nogo_liquor'] = {
    label = 'Eske med Nogo Vodka',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_mount_liquor'] = {
    label = 'Eske med Mount Whiskey',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},

['box_richards_liquor'] = {
    label = 'Eske med Richard\'s Whiskey',
    weight = 8500,
    description = "Åh, jeg elsker sprit",
},









----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- USABLES: Pizza boxes
['box_pizza_chs'] = {
    label = 'Ostepizzaboks',
    weight = 3500,
    description = "En boks full av osteaktig godhet, kompis",
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'bzzz_pizzahut_box_a',
        pos = vec3(0.010, -0.100, -0.159),
        rot = vec3(20.000, 0.000, 0.000),
        bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['box_pizza_pep'] = {
    label = 'Pepperonipizzaboks',
    weight = 3500,
    description = "En boks full av osteaktig godhet, kompis",
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'bzzz_pizzahut_box_a',
        pos = vec3(0.010, -0.100, -0.159),
        rot = vec3(20.000, 0.000, 0.000),
        bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['box_pizza_msh'] = {
    label = 'Sopp-pizzaboks',
    weight = 3500,
    description = "En boks full av osteaktig godhet, kompis",
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'bzzz_pizzahut_box_a',
        pos = vec3(0.010, -0.100, -0.159),
        rot = vec3(20.000, 0.000, 0.000),
        bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['box_pizza_mgt'] = {
    label = 'Margherita-pizzaboks',
    weight = 3500,
    description = "En boks full av osteaktig godhet, kompis",
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'bzzz_pizzahut_box_a',
        pos = vec3(0.010, -0.100, -0.159),
        rot = vec3(20.000, 0.000, 0.000),
        bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

['box_pizza_dmt'] = {
    label = 'Dobbel kjøttpizzaboks',
    weight = 3500,
    description = "En boks full av osteaktig godhet, kompis",
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'bzzz_pizzahut_box_a',
        pos = vec3(0.010, -0.100, -0.159),
        rot = vec3(20.000, 0.000, 0.000),
        bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
    }
},

----------------------------------------------------------------------------------------------------

['box_ammo_22'] = {
    label = 'Ammunisjonskasse: 5.56x45 (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_38'] = {
    label = 'Ammunisjonskasse: 7.62x39 (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_44'] = {
    label = 'Ammunisjonskasse: 12 Gauge (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_45'] = {
    label = 'Ammunisjonskasse: 7.62x51 (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_50'] = {
    label = 'Ammunisjonskasse: 5.56x45 (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_9'] = {
    label = 'Ammunisjonskasse: 7.62x39 (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_556m'] = {
    label = 'Ammunisjonskasse: 5.56x45 (x60)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_762m'] = {
    label = 'Ammunisjonskasse: 7.62x39 (x60)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_12g'] = {
    label = 'Ammunisjonskasse: 12 Gauge (x30)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

['box_ammo_76251m'] = {
    label = 'Ammunisjonskasse: 7.62x51 (x20)',
    weight = 5000,
    consume = 0,
    description = "En eske med ting som gjør problemer borte",
},

----------------------------------------------------------------------------------------------------

['dingus'] = {
    label = 'Dingus',
    weight = 6969,
    consume = 0,
    description = "Åh mann, for en dingus, bare se på den",
},

['phone'] = {
    label = 'Telefon',
    weight = 190,
    stack = false,
    consume = 0,
    client = {
        add = function(total)
            if total > 0 then
                pcall(function() return exports.npwd:setPhoneDisabled(false) end)
            end
        end,

        remove = function(total)
            if total < 1 then
                pcall(function() return exports.npwd:setPhoneDisabled(true) end)
            end
        end
    }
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

['armor_l1'] = {
    label = 'Lett ballistisk vest',
    weight = 3000,
    stack = false,
    description = "Kuler gjør litt mindre vondt med denne",
},

['armor_l2'] = {
    label = 'Medium ballistisk vest',
    weight = 4000,
    stack = false,
    description = "Kuler gjør mye mindre vondt med denne",
},

['armor_l3'] = {
    label = 'Tung ballistisk vest',
    weight = 4500,
    stack = false,
    description = "Behold de ekstra kulene for personlig vest-stil",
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
    durability = 100,
    degrade = 20,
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












----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------- 
-- LEO: Tools
['armor_leo'] = { 
    label = 'LEO Kulevest',
    weight = 4500,
    stack = false,
    description = "Den er ikke blå eller fancy, men den er bedre enn standardutgaven",
},

['handcuffs'] = { 
    label = 'håndjern',
    weight = 2000,
    stack = true,
    description = "Ikke engang en magiker kan slå stål",
},

['riotshield'] = { 
    label = 'LEO Riot Shield',
    weight = 4500,
    stack = false,
    description = "Jeg tror den stopper kuler, men jeg vet den ser kul ut",
},

['bomb_exps'] = {
    label = 'I.E.D.',
    weight = 8500,
    description = "En improvisert eksplosiv enhet. I en pose",
    consume = 1,
    stack = false,
    close = true,
},

['bomb_gas'] = {
    label = 'I.G.D.',
    weight = 8500,
    description = "En improvisert eksplosiv gassenhet. I en pose",
    consume = 1,
    stack = false,
    close = true,
},

['vehkit_repair'] = { 
    label = 'Bilreparasjonssett',
    weight = 2500,
    consume = 1,
    description = "Et pålitelig sett for å fikse selv de verste bulkene",
},

['vehkit_clean'] = { 
    label = 'Bilrensesett',
    weight = 2500,
    consume = 1,
    description = "Et pålitelig sett for å fikse selv de verste bulkene",
},

['divegear'] = { 
    label = 'Dykkingsutstyr',
    weight = 1500,
    consume = 0,
    description = "Jeg kan holde pusten lenger enn deg",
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

['crack_cocaine'] = {
    label = 'Kokain',
    consume = 0.267,
    weight = 85,
    description = "Visste du at kokain også kan være piller? Det visste du nok ikke",
},

['crack_rocks'] = {
    label = 'Crack',
    consume = 0.267,
    weight = 85,
    description = "Den er ikke så blå som vi liker, men den funker",
},

['pill_ecstasy'] = {
    label = 'Ecstasy',
    consume = 0.267,
    weight = 85,
    description = "Er jeg den eneste som ser hattmannen?",
},

['pill_molly'] = {
    label = 'Molly',
    consume = 0.267,
    weight = 85,
    description = "Hvis jeg noen gang tok narkotika, ville ikke molly vært på lista",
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
    weight = 1000,
    allowArmed = true,
    consume = 0,
    client = {
        event = 'mm_radio:client:use'
    }
},

['jammer'] = {
    label = 'Radio Jammer',
    weight = 10000,
    allowArmed = true,
    client = {
        event = 'mm_radio:client:usejammer'
    }
},

['radiocell'] = {
    label = 'AAA Cells',
    weight = 1000,
    stack = true,
    allowArmed = true,
    client = {
        event = 'mm_radio:client:recharge'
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

['lstradingcard'] = {
    label = 'L.S. Lore-kort',
    weight = 10,
    consume = 0,
    server = {
        export = 'mi_utils.lstradingcard',
    }
},

['lscardbook_black'] = {
    label = 'Svart kortholder',
    weight = 500,
    consume = 0,
},

['lscardbook_blue'] = {
    label = 'Blå kortholder',
    weight = 500,
    consume = 0,
},

['lscardbook_green'] = {
    label = 'Grønn kortholder',
    weight = 500,
    consume = 0,
},

['lscardbook_yellow'] = {
    label = 'Gul kortholder',
    weight = 500,
    consume = 0,
},

['joint'] = {
    label = 'Joint',
    weight = 200,
},

['rolling_paper'] = {
    label = 'Rullingspapir',
    weight = 0,
},

['empty_weed_bag'] = {
    label = 'Tom weed-pose',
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

['aluminium'] = {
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


['trojan_usb'] = {
    label = 'Trojan USB',
    weight = 100,
},

['toaster'] = {
    label = 'Brødrister',
    weight = 5000,
},

['small_tv'] = {
    label = 'Liten TV',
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

['jerry_can'] = {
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

['coffee'] = {
    label = 'Kaffe',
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

    ['walking_stick'] = {
        label = 'Gåstav',
        weight = 1000,
    },
    
    ['lighter'] = {
        label = 'Lighter',
        weight = 200,
    },
    
    ['binoculars'] = {
        label = 'Kikkert',
        weight = 800,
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
      event = "jg-mechanic:client:repair-vehicle",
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
  
-- yseries

  ["usb_cable"] = {
    label = "USB-C kabel",
    weight = 1000,
  },

  ["phone"] = {
    label = "Phone",
    weight = 100,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    }
},
["yphone"] = {
    label = "YPhone",
    weight = 100,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    }
},
['yflip_gold'] = {
    label = 'yFlip (gull)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yflip_graphite'] = {
    label = 'yFlip (grafitt)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yflip_lavender'] = {
    label = 'yFlip (lavendel)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yflip_mint'] = {
    label = 'yFlip (mint)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},

['y24_black'] = {
    label = 'Y24 (sort)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['y24_silver'] = {
    label = 'Y24 (sølv)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['y24_violet'] = {
    label = 'Y24 (fiolett)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['y24_yellow'] = {
    label = 'Y24 (gul)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},

["yfold_black"] = {
    label = "YFold (sort)",
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},

["yphone_fold_black"] = {
    label = "YPhone Fold (sort)",
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},

['yphone_black'] = {
    label = 'yPhone (sort)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yphone_blue'] = {
    label = 'yPhone (blå)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yphone_natural'] = {
    label = 'yPhone (nøytral)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},
['yphone_white'] = {
    label = 'yPhone (hvit)',
    weight = 200,
    stack = false,
    consume = 0,
    client = {
        export = "yseries.UsePhoneItem",
        remove = function()
            TriggerEvent("yseries:phone-item-removed")
        end,
        add = function()
            TriggerEvent("yseries:phone-item-added")
        end
    },
},

['ys_sim_card'] = {
    label = 'Sim kort',
    stack = false,
    weight = 10,
    consume = 0,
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
    
    ['recoveredbullet'] = {
        label = 'Recovered Bullet',
        weight = 1,
        stack = true,
        close = false,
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
    ['driver_license'] = {
        label = 'Førerkort',
        weight = 0,
        stack = false,
        close = true,
        description = "",
        client = {image = 'driver_license.png'}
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
        weight = 1,
        stack = true
    },
    
    ['coke'] = {
        label = 'Kokain',
        description = "Rent kokain",
        weight = 1,
        stack = true
    },
    
    ['coke_leaf'] = {
        label = 'Kokablad',
        weight = 1,
        stack = true
    },
    
    ['empty_bag'] = {
        label = 'Tom pose',
        description = "Kanskje nyttig for å pakke ting?",
        weight = 1,
        stack = true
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
        label = 'Marihuanafrø',
        description = "Frø til marihuanaplante",
        weight = 5,
        stack = true
    },
    
    ['weed'] = {
        label = 'Marihuana',
        description = "Marihuana",
        weight = 1,
        stack = true
    },
    
    ['weed_joint'] = {
        label = 'Marihuanarøyk',
        weight = 1,
        stack = true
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
        weight = 1000,
        stack = true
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
		stack = false,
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
['usb_stick2'] = {
    label = 'USB',
    weight = 5,
    stack = true,
    close = true,
    description = 'USB for å rane fleeca bank',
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
['drill'] = {
    label = 'Bor',
    weight = 5,
    stack = true,
    close = true,
    description = 'Fin drill',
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
['gold_bar'] = { label = 'Gold Bar', weight = 5, stack = true, close = true, description = 'Gold Bar', },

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

-- kq scripts

["kq_outfitbag"] = {
    label = "Klessbag",
    weight = 4,
    stack = true,
    close = true,
    consume = 0,
    server = {
        export = 'kq_outfitbag2.UseBag',
    },
},
["kq_tow_rope"] = {
    label = "Tau",
    weight = 2000,
    stack = true,
    close = true,
    consume = 0,
    server = {
        export = 'kq_towing2.UseTowRope',
    },
},

["kq_winch"] = {
    label = "Bil vinsj",
    weight = 4000,
    stack = true,
    close = true,
    consume = 0,
    server = {
        export = 'kq_towing2.UseWinch',
    },
},

["receipt"] = {
    label = "Kvittering",
    weight = 4000,
    stack = true,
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
["onion"] = { label = "Løk", weight = 200, stack = true, close = true, description = "",
    client = { image = "burger-onion.png", }
},

-- shift_VANILLAUNICORN
['cubasil'] = { label = "Agurk & Basilikum", weight = 200, stack = true, close = false, description = "Håndfull med agurk og basilikum",
    client = { image = "cubasil.png", event = "shift_vanillaunicorn:client:Consume", }
},
['mintleaf'] = { label = "Mynte", weight = 200, stack = true, close = false, description = "Ferske mynteblader",
    client = { image = "mint.png", event = "shift_vanillaunicorn:client:Consume", }
},
['peach'] = { label = "Fersken", weight = 200, stack = true, close = true, description = "En saftig fersken",
    client = { image = "peach.png", event = "shift_vanillaunicorn:client:Consume", }
},
['strawberry'] = { label = "Jordbær", weight = 200, stack = true, close = true, description = "Ferske jordbær",
    client = { image = "strawberry.png", event = "shift_vanillaunicorn:client:Consume", }
},
['orange'] = { label = "Appelsin", weight = 200, stack = true, close = true, description = "En moden appelsin",
    client = { image = "orange.png", event = "shift_vanillaunicorn:client:Consume", }
},
['lime'] = { label = "Lime", weight = 200, stack = true, close = true, description = "En fersk lime",
    client = { image = "lime.png", event = "shift_vanillaunicorn:client:Consume", }
},
['lemon'] = { label = "Sitron", weight = 200, stack = true, close = true, description = "En syrlig sitron",
    client = { image = "lemon.png", event = "shift_vanillaunicorn:client:Consume", }
},
['chocolate'] = { label = "Sjokolade", weight = 200, stack = true, close = true, description = "En søt sjokoladebit",
    client = { image = "chocolate.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Juicer & Mixer
['cranberry'] = { label = "Tranebærjuice", weight = 200, stack = true, close = true, description = "Syrlig tranebærjuice",
    client = { image = "cranberry.png", event = "shift_vanillaunicorn:client:Consume", }
},
['pinejuice'] = { label = "Ananasjuice", weight = 200, stack = true, close = true, description = "Saftig ananasjuice",
    client = { image = "pinejuice.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Brennevin
['gin'] = { label = "Gin", weight = 200, stack = true, close = true, description = "En flaske gin",
    client = { image = "gin.png", event = "shift_vanillaunicorn:client:Consume", }
},
['rum'] = { label = "Rom", weight = 200, stack = true, close = true, description = "Lys eller mørk rom",
    client = { image = "rum.png", event = "shift_vanillaunicorn:client:Consume", }
},
['tequila'] = { label = "Tequila", weight = 200, stack = true, close = true, description = "Et shot tequila",
    client = { image = "tequila.png", event = "shift_vanillaunicorn:client:Consume", }
},
['triplsec'] = { label = "Triple Sec", weight = 200, stack = true, close = true, description = "Sitruslikør",
    client = { image = "triplesec.png", event = "shift_vanillaunicorn:client:Consume", }
},
['midori'] = { label = "Midori", weight = 200, stack = true, close = true, description = "Melonlikør",
    client = { image = "midori.png", event = "shift_vanillaunicorn:client:Consume", }
},
['prosecco'] = { label = "Prosecco", weight = 200, stack = true, close = true, description = "Musserende prosecco",
    client = { image = "prosecco.png", event = "shift_vanillaunicorn:client:Consume", }
},
['amaretto'] = { label = "Amaretto", weight = 200, stack = true, close = true, description = "Søt mandellikør",
    client = { image = "amaretto.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Cocktails
['amarettosour'] = { label = "Amaretto Sour", weight = 200, stack = true, close = true, description = "Søt og sur cocktail",
    client = { image = "amarettosour.png", event = "shift_vanillaunicorn:client:Consume", }
},
['bellini'] = { label = "Bellini", weight = 200, stack = true, close = true, description = "Fersken & prosecco",
    client = { image = "bellini.png", event = "shift_vanillaunicorn:client:Consume", }
},
['cosmopolitan'] = { label = "Cosmopolitan", weight = 200, stack = true, close = true, description = "Tranebær og vodka",
    client = { image = "cosmopolitan.png", event = "shift_vanillaunicorn:client:Consume", }
},
['longisland'] = { label = "Long Island Ice Tea", weight = 200, stack = true, close = true, description = "Sterk cocktailblanding",
    client = { image = "longisland.png", event = "shift_vanillaunicorn:client:Consume", }
},
['margarita'] = { label = "Margarita", weight = 200, stack = true, close = true, description = "Klassisk lime margarita",
    client = { image = "margarita.png", event = "shift_vanillaunicorn:client:Consume", }
},
['pinacolada'] = { label = "Pina Colada", weight = 200, stack = true, close = true, description = "Ananas og kokosdrink",
    client = { image = "pinacolada.png", event = "shift_vanillaunicorn:client:Consume", }
},
['sangria'] = { label = "Sangria", weight = 200, stack = true, close = true, description = "Fruktig vinpunsj",
    client = { image = "sangria.png", event = "shift_vanillaunicorn:client:Consume", }
},
['strawdaquiri'] = { label = "Jordbær Daquiri", weight = 200, stack = true, close = true, description = "Frossen jordbær-cocktail",
    client = { image = "strawdaquiri.png", event = "shift_vanillaunicorn:client:Consume", }
},
['strawmargarita'] = { label = "Jordbær Margarita", weight = 200, stack = true, close = true, description = "Margarita med jordbær",
    client = { image = "strawmargarita.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Øl
['ambeer'] = { label = "AM Øl", weight = 100, stack = true, close = true, description = "En lett øl",
    client = { image = "ambeer.png", event = "shift_vanillaunicorn:client:Consume", }
},
['dusche'] = { label = "Dusche Gold", weight = 100, stack = true, close = true, description = "Premium pils",
    client = { image = "dusche.png", event = "shift_vanillaunicorn:client:Consume", }
},
['logger'] = { label = "Logger Øl", weight = 100, stack = true, close = true, description = "Fyldig øl",
    client = { image = "logger.png", event = "shift_vanillaunicorn:client:Consume", }
},
['pisswasser'] = { label = "Pißwasser", weight = 100, stack = true, close = true, description = "Billig pils",
    client = { image = "pisswaser1.png", event = "shift_vanillaunicorn:client:Consume", }
},
['pisswasser2'] = { label = "Pißwasser Stout", weight = 100, stack = true, close = true, description = "Mørk og rik",
    client = { image = "pisswaser2.png", event = "shift_vanillaunicorn:client:Consume", }
},
['pisswasser3'] = { label = "Pißwasser Pale Ale", weight = 100, stack = true, close = true, description = "Frisk pale ale",
    client = { image = "pisswaser3.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Brus
['sprunk'] = { label = "Sprunk", weight = 100, stack = true, close = true, description = "Kullsyreholdig grønn brus",
    client = { image = "sprunk.png", event = "shift_vanillaunicorn:client:Consume", }
},
['sprunklight'] = { label = "Sprunk Light", weight = 100, stack = true, close = true, description = "Lettversjon av Sprunk",
    client = { image = "sprunklight.png", event = "shift_vanillaunicorn:client:Consume", }
},
['ecola'] = { label = "eCola", weight = 100, stack = true, close = true, description = "Kullsyreholdig cola",
    client = { image = "ecola.png", event = "shift_vanillaunicorn:client:Consume", }
},
['ecolalight'] = { label = "eCola Light", weight = 100, stack = true, close = true, description = "Lett cola",
    client = { image = "ecolalight.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Snacks
['crisps'] = { label = "Potetgull", weight = 100, stack = true, close = true, description = "En pose potetgull",
    client = { image = "chips.png", event = "shift_vanillaunicorn:client:Consume", }
},
['tots'] = { label = "Tits or Tots", weight = 200, stack = true, close = true, description = "Gylne sprø småbiter",
    client = { image = "tots.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Retter
['nplate'] = { label = "Nachos Talerken", weight = 200, stack = true, close = true, description = "Nachos med ost",
    client = { image = "nplate.png", event = "shift_vanillaunicorn:client:Consume", }
},
['vusliders'] = { label = "Sliders", weight = 200, stack = true, close = true, description = "Mini-burgere",
    client = { image = "sliders.png", event = "shift_vanillaunicorn:client:Consume", }
},
['vutacos'] = { label = "Tacos", weight = 200, stack = true, close = true, description = "Smakfulle tacos",
    client = { image = "tacos.png", event = "shift_vanillaunicorn:client:Consume", }
},
['nachos'] = { label = "Nachos", weight = 200, stack = true, close = true, description = "Sprø nachochips",
    client = { image = "nachos.png", event = "shift_vanillaunicorn:client:Consume", }
},

-- Råvarer
['meat'] = { label = "Kjøtt", weight = 200, stack = true, close = true, description = "Et kjøttstykke",
    client = { image = "meat.png", event = "shift_vanillaunicorn:client:Consume", }
},
['lettuce'] = { label = "Salat", weight = 100, stack = true, close = false, description = "Frisk grønn salat",
    client = { image = "lettuce.png", event = "shift_vanillaunicorn:client:Consume", }
},
['cheddar'] = { label = "Cheddarskive", weight = 500, stack = true, close = false, description = "Skive med cheddar",
    client = { image = "cheddar.png", event = "shift_vanillaunicorn:client:Consume", }
},
['potato'] = { label = "Poteter", weight = 500, stack = true, close = false, description = "Rå poteter",
    client = { image = "potatoes.png", event = "shift_vanillaunicorn:client:Consume", }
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

['lettuce'] = { label = 'Salat', weight = 200, stack = true, close = true, description = 'Salat' },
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

['raw_meat_box'] = {
    label = 'Boks med rått kjøtt',
    weight = 5000,
    description = "En kald boks med rått kjøtt.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 4000,
        server = {
            remove = true,
            give = {
                { item = 'raw_meat', count = 10 },
            }
        }
    }
},


['lettuce_box'] = {
    label = 'Salatboks',
    weight = 4000,
    description = "En boks fylt med fersk salat.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3000,
        server = {
            remove = true,
            give = {
                { item = 'lettuce', count = 10 },
            }
        }
    }
},

['cucumber_box'] = {
    label = 'Agurk-boks',
    weight = 4000,
    description = "En boks med ferske agurker.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3000,
        server = {
            remove = true,
            give = {
                { item = 'cucumber', count = 10 },
            }
        }
    }
},

['avocado_box'] = {
    label = 'Avokado-boks',
    weight = 4500,
    description = "En boks fylt med modne avokadoer.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3500,
        server = {
            remove = true,
            give = {
                { item = 'avocado', count = 10 },
            }
        }
    }
},

['dressing_box'] = {
    label = 'Dressing-boks',
    weight = 3000,
    description = "En boks med dressingflasker.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 2500,
        server = {
            remove = true,
            give = {
                { item = 'dressing', count = 10 },
            }
        }
    }
},

['tortilla_box'] = {
    label = 'Tortilla-boks',
    weight = 3500,
    description = "En boks med ferske tortillaer.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3000,
        server = {
            remove = true,
            give = {
                { item = 'tortilla', count = 10 },
            }
        }
    }
},

['taco_shell_box'] = {
    label = 'Taco-skjell boks',
    weight = 3500,
    description = "En eske med sprø tacoskjell.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3000,
        server = {
            remove = true,
            give = {
                { item = 'taco_shell', count = 10 },
            }
        }
    }
},

['cheese_box'] = {
    label = 'Osteboks',
    weight = 4000,
    description = "En boks fylt med ost.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3000,
        server = {
            remove = true,
            give = {
                { item = 'cheese', count = 10 },
            }
        }
    }
},

['taco_chips_box'] = {
    label = 'Taco chips boks',
    weight = 3500,
    description = "En boks med taco-chips.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 2500,
        server = {
            remove = true,
            give = {
                { item = 'taco_chips', count = 10 },
            }
        }
    }
},

['chicken_box'] = {
    label = 'Kyllingboks',
    weight = 5000,
    description = "En boks med rå kylling.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 3500,
        server = {
            remove = true,
            give = {
                { item = 'chicken', count = 10 },
            }
        }
    }
},


['slush'] = {
    label = 'Slush',
    weight = 300,
    stack = true,
    close = true,
    description = 'Kald slush',
    client = {
        status = { thirst = 300000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_cs_bs_cup', pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
        usetime = 7000,
    },
},

['milkshake'] = {
    label = 'Milkshake',
    weight = 350,
    stack = true,
    close = true,
    description = 'Kremet milkshake',
    client = {
        status = { thirst = 320000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_cs_milk_01', pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
        usetime = 7500,
    },
},

['cola_15l'] = {
    label = 'Cola 1.5L',
    weight = 800,
    stack = true,
    close = true,
    description = 'Iskald cola 1.5L',
    client = {
        status = { thirst = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_ecola_can', pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
        usetime = 9000,
    },
},

['pepsi_15l'] = {
    label = 'Pepsi 1.5L',
    weight = 800,
    stack = true,
    close = true,
    description = 'Kald pepsi 1.5L',
    client = {
        status = { thirst = 450000 },
        anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
        prop = { model = 'prop_ld_flow_bottle', pos = vec3(0.008, 0.0, -0.05), rot = vec3(0.0, 0.0, -40.0) },
        usetime = 9000,
    },
},

['taco_lefse'] = {
    label = 'Taco i lefse',
    weight = 500,
    stack = true,
    close = true,
    description = 'Taco servert i lefse',
    client = {
        status = { hunger = 400000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_taco_01', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['taco_shell_2'] = {
    label = 'Taco i skjell',
    weight = 400,
    stack = true,
    close = true,
    description = 'Klassisk tacoskjell med kjøtt',
    client = {
        status = { hunger = 380000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_taco_01', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['nachos'] = {
    label = 'Nachos',
    weight = 400,
    stack = true,
    close = true,
    description = 'Sprø nachos med ost og dressing',
    client = {
        status = { hunger = 350000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_food_bs_chips', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['taco_salad'] = {
    label = 'Taco salat',
    weight = 400,
    stack = true,
    close = true,
    description = 'Frisk salat med tacoingredienser',
    client = {
        status = { hunger = 350000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_food_bs_chips', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['crispy_taco'] = {
    label = 'Crispy taco',
    weight = 420,
    stack = true,
    close = true,
    description = 'Crispy taco i lefse',
    client = {
        status = { hunger = 380000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_taco_01', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['taco_chicken'] = {
    label = 'Taco (kylling)',
    weight = 450,
    stack = true,
    close = true,
    description = 'Taco med kyllingkjøtt',
    client = {
        status = { hunger = 400000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_taco_01', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

['taco_shell_chicken'] = {
    label = 'Taco skjell (kylling)',
    weight = 450,
    stack = true,
    close = true,
    description = 'Taco med kyllingkjøtt',
    client = {
        status = { hunger = 400000 },
        anim = { dict = 'mp_player_inteat@burger', clip = 'mp_player_int_eat_burger_fp' },
        prop = { model = 'prop_taco_01', bone = 18905, pos = vec3(0.13, 0.03, 0.02), rot = vec3(85.0, 70.0, -203.0) },
        usetime = 8000,
    },
},

    ['sunflower_oil_box'] = {
        label = 'Solsolje-boks',
        weight = 5000,
        description = "En kasse med solsikkeolje.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'sunflower_oil', count = 10 } }
        }
    },

    ['frozen_fries_box'] = {
        label = 'Fryst pommes-boks',
        weight = 5000,
        description = "En kasse med fryste pommes frites.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'frozen_fries', count = 10 } }
        }
    },

    ['ham_box'] = {
        label = 'Skinke-boks',
        weight = 5000,
        description = "En kasse med skinke.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'ham', count = 10 } }
        }
    },

    ['rucola_box'] = {
        label = 'Ruccola-boks',
        weight = 5000,
        description = "En kasse med ruccola.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'rucola', count = 10 } }
        }
    },

    ['sausage_box'] = {
        label = 'Pølse-boks',
        weight = 5000,
        description = "En kasse med pølser.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'sausage', count = 10 } }
        }
    },

    ['tomato_box'] = {
        label = 'Tomat-boks',
        weight = 5000,
        description = "En kasse med tomater.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'tomato', count = 10 } }
        }
    },

    ['tuna_box'] = {
        label = 'Tunfisk-boks',
        weight = 5000,
        description = "En kasse med tunfisk.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'tuna', count = 10 } }
        }
    },

    ['wurstel_box'] = {
        label = 'Wurstel-boks',
        weight = 5000,
        description = "En kasse med wurstel.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'wurstel', count = 10 } }
        }
    },

    ['artichoke_box'] = {
        label = 'Artisjokk-boks',
        weight = 5000,
        description = "En kasse med artisjokker.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'artichoke', count = 10 } }
        }
    },

    ['basil_box'] = {
        label = 'Basilikum-boks',
        weight = 5000,
        description = "En kasse med basilikum.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'basil', count = 10 } }
        }
    },

    ['cheddar_box'] = {
        label = 'Cheddar-boks',
        weight = 5000,
        description = "En kasse med cheddar.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'cheddar', count = 10 } }
        }
    },

    ['tomatos_box'] = {
        label = 'Tomater-boks',
        weight = 5000,
        description = "En kasse med tomater.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'tomato', count = 10 } }
        }
    },

    ['dough_box'] = {
        label = 'Deig-boks',
        weight = 5000,
        description = "En kasse med pizzadeig.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'dough', count = 10 } }
        }
    },

    ['fries_pizza_box'] = {
        label = 'Pommes-pizza-boks',
        weight = 5000,
        description = "En kasse med fries-pizza topping.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'fries_pizza', count = 10 } }
        }
    },

    ['lettuce_box'] = {
        label = 'Salat-boks',
        weight = 5000,
        description = "En kasse med frisk salat.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'lettuce', count = 10 } }
        }
    },

    ['mushroom_box'] = {
        label = 'Sopp-boks',
        weight = 5000,
        description = "En kasse med sopp.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'mushroom', count = 10 } }
        }
    },

    ['olive_box'] = {
        label = 'Oliven-boks',
        weight = 5000,
        description = "En kasse med oliven.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'olive', count = 10 } }
        }
    },

    ['onion_box'] = {
        label = 'Løk-boks',
        weight = 5000,
        description = "En kasse med løk.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'onion', count = 10 } }
        }
    },

    ['patty_box'] = {
        label = 'Burgerpatty-boks',
        weight = 5000,
        description = "En kasse med burgerpattys.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'patty', count = 10 } }
        }
    },

    ['pepper_box'] = {
        label = 'Paprika-boks',
        weight = 5000,
        description = "En kasse med paprika.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'pepper', count = 10 } }
        }
    },

    ['pepperoni_box'] = {
        label = 'Pepperoni-boks',
        weight = 5000,
        description = "En kasse med pepperoni.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'pepperoni', count = 10 } }
        }
    },

    ['bacon_box'] = {
        label = 'Bacon-boks',
        weight = 5000,
        description = "En kasse med bacon.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'bacon', count = 10 } }
        }
    },

    ['pickle_box'] = {
        label = 'Pickles-boks',
        weight = 5000,
        description = "En kasse med pickles.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'pickle', count = 10 } }
        }
    },

    ['cheddar_box'] = {
    label = 'Cheddar-boks',
    weight = 5000,
    description = "En kasse med cheddar.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'cheddar', count = 10 } }
    }
},

['chips_box'] = {
    label = 'Chips-boks',
    weight = 5000,
    description = "En kasse med chips.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'chips', count = 10 } }
    }
},

['chocolate_box'] = {
    label = 'Sjokolade-boks',
    weight = 5000,
    description = "En kasse med sjokolade.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'chocolate', count = 10 } }
    }
},

['cubasil_box'] = {
    label = 'Cubasil-boks',
    weight = 5000,
    description = "En kasse med cubasil.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'cubasil', count = 10 } }
    }
},

['lemon_box'] = {
    label = 'Sitron-boks',
    weight = 5000,
    description = "En kasse med sitroner.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'lemon', count = 10 } }
    }
},

['lettuce_box_2'] = {
    label = 'Salat-boks 2',
    weight = 5000,
    description = "En kasse med salat (variant 2).",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'lettuce_2', count = 10 } }
    }
},

['lime_box'] = {
    label = 'Lime-boks',
    weight = 5000,
    description = "En kasse med lime.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'lime', count = 10 } }
    }
},

['meat_box'] = {
    label = 'Kjøtt-boks',
    weight = 5000,
    description = "En kasse med kjøtt.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'meat', count = 10 } }
    }
},

['mint_box'] = {
    label = 'Mint-boks',
    weight = 5000,
    description = "En kasse med mint.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'mint', count = 10 } }
    }
},

['nachos_box'] = {
    label = 'Nachos-boks',
    weight = 5000,
    description = "En kasse med nachos.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'nachos', count = 10 } }
    }
},

['orange_box'] = {
    label = 'Appelsin-boks',
    weight = 5000,
    description = "En kasse med appelsiner.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'orange', count = 10 } }
    }
},

['peach_box'] = {
    label = 'Fersken-boks',
    weight = 5000,
    description = "En kasse med ferskener.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'peach', count = 10 } }
    }
},

['potatoes_box'] = {
    label = 'Potet-boks',
    weight = 5000,
    description = "En kasse med poteter.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'potatoes', count = 10 } }
    }
},

['strawberry_box'] = {
    label = 'Jordbær-boks',
    weight = 5000,
    description = "En kasse med jordbær.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'strawberry', count = 10 } }
    }
},

['blueberry_box'] = {
    label = 'Blåbær-boks',
    weight = 5000,
    description = "En kasse med blåbær.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'blueberry', count = 10 } }
    }
},

['boba_box'] = {
    label = 'Boba-boks',
    weight = 5000,
    description = "En kasse med boba.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'boba', count = 10 } }
    }
},

['burger-milk_box'] = {
    label = 'Burger-melk-boks',
    weight = 5000,
    description = "En kasse med burger-melk.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'milk', count = 10 } }
    }
},

['burger-onion_box'] = {
    label = 'Burger-løk-boks',
    weight = 5000,
    description = "En kasse med burger-løk.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'burger-onion', count = 10 } }
    }
},

['flour_box'] = {
    label = 'Mel-boks',
    weight = 5000,
    description = "En kasse med mel.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'flour', count = 10 } }
    }
},

['matcha_box'] = {
    label = 'Matcha-boks',
    weight = 5000,
    description = "En kasse med matcha.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'matcha', count = 10 } }
    }
},

['noodles_box'] = {
    label = 'Nudler-boks',
    weight = 5000,
    description = "En kasse med nudler.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'noodles', count = 10 } }
    }
},

['nori_box'] = {
    label = 'Nori-boks',
    weight = 5000,
    description = "En kasse med nori.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'nori', count = 10 } }
    }
},

['orange_cat_box'] = {
    label = 'Oransje katt-boks',
    weight = 5000,
    description = "En kasse med oransje katt.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'orange_cat', count = 10 } }
    }
},

['rice_box'] = {
    label = 'Ris-boks',
    weight = 5000,
    description = "En kasse med ris.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'rice', count = 10 } }
    }
},

['sake_box'] = {
    label = 'Sake-boks',
    weight = 5000,
    description = "En kasse med sake.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'sake', count = 10 } }
    }
},

['strawberry_cat_box'] = {
    label = 'Jordbær-katt-boks',
    weight = 5000,
    description = "En kasse med jordbær-katt.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'strawberry_cat', count = 10 } }
    }
},

['sugar_box'] = {
    label = 'Sukker-boks',
    weight = 5000,
    description = "En kasse med sukker.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'sugar', count = 10 } }
    }
},

['tofu_box'] = {
    label = 'Tofu-boks',
    weight = 5000,
    description = "En kasse med tofu.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = { remove = true, give = { item = 'tofu', count = 10 } }
    }
},
        ['mintleaf_box'] = {
        label = 'Mint-boks',
        weight = 5000,
        description = "En kasse med mint blader.",
        stack = false,
        close = true,
        client = {
            anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
            prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20,0,0), bone = 28422 },
            disable = { move = false, car = false, combat = false },
            usetime = 5000,
            server = { remove = true, give = { item = 'mintleaf', count = 10 } }
        }
    },

['motor_box'] = {
    label = 'Motorboks',
    weight = 50000,
    description = "Inneholder motorer og girkasser.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'i4_engine', count = 10 },
                { item = 'v6_engine', count = 10 },
                { item = 'v8_engine', count = 10 },
                { item = 'v12_engine', count = 10 },
                { item = 'manual_gearbox', count = 10 },
            }
        }
    }
},

['motor_box'] = {
    label = 'Motorboks',
    weight = 50000,
    description = "Inneholder motorer og girkasser.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'i4_engine', count = 10 },
                { item = 'v6_engine', count = 10 },
                { item = 'v8_engine', count = 10 },
                { item = 'v12_engine', count = 10 },
                { item = 'manual_gearbox', count = 10 },
            }
        }
    }
},

['drivetrain_box'] = {
    label = 'Drivlinje-boks',
    weight = 50000,
    description = "Inneholder AWD, RWD, FWD og hjul.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'awd_drivetrain', count = 10 },
                { item = 'rwd_drivetrain', count = 10 },
                { item = 'fwd_drivetrain', count = 10 },

                { item = 'slick_tyres', count = 10 },
                { item = 'semi_slick_tyres', count = 10 },
                { item = 'offroad_tyres', count = 10 },
                { item = 'bulletproof_tyres', count = 10 },

                { item = 'vehicle_wheels', count = 10 },
            }
        }
    }
},

['ev_box'] = {
    label = 'Elbil-boks',
    weight = 50000,
    description = "Inneholder EV-motor, batteri og coolant.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'ev_motor', count = 10 },
                { item = 'ev_battery', count = 10 },
                { item = 'ev_coolant', count = 10 },
            }
        }
    }
},

['tuning_box'] = {
    label = 'Tuning-boks',
    weight = 50000,
    description = "Inneholder turbo, nitro og tuningdeler.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'turbocharger', count = 10 },
                { item = 'drift_tuning_kit', count = 10 },
                { item = 'performance_part', count = 10 },

                { item = 'nitrous_bottle', count = 10 },
                { item = 'empty_nitrous_bottle', count = 10 },
                { item = 'nitrous_install_kit', count = 10 },
            }
        }
    }
},

['service_box'] = {
    label = 'Serviceboks',
    weight = 50000,
    description = "Inneholder service- og reparasjonsdeler.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'engine_oil', count = 10 },
                { item = 'air_filter', count = 10 },
                { item = 'spark_plug', count = 10 },
                { item = 'brakepad_replacement', count = 10 },
                { item = 'suspension_parts', count = 10 },
                { item = 'clutch_replacement', count = 10 },

                { item = 'cleaning_kit', count = 10 },
                { item = 'repair_kit', count = 10 },
                { item = 'duct_tape', count = 10 },
            }
        }
    }
},

['cosmetic_box'] = {
    label = 'Kosmetikk-boks',
    weight = 50000,
    description = "Inneholder styling, lakkering og kosmetiske oppgraderinger.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'cosmetic_part', count = 10 },
                { item = 'respray_kit', count = 10 },
                { item = 'stancing_kit', count = 10 },
                { item = 'lighting_controller', count = 10 },
                { item = 'extras_kit', count = 10 },
                { item = 'tyre_smoke_kit', count = 10 },
            }
        }
    }
},

['kontroll_box'] = {
    label = 'Kontroll-boks',
    weight = 50000,
    description = "Inneholder kontroller til mekanikere.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'mechanic_tablet', count = 10 },
            }
        }
    }
},

['pizza_box_box'] = {
    label = 'Pizza-boks',
    weight = 50000,
    description = "Inneholder pizza bokser.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'pizza_box_box', count = 10 },
            }
        }
    }
},

['box_racing'] = {
    label = 'Racing boks',
    weight = 50000,
    description = "Inneholder flere usb-er for racing.",
    stack = false,
    close = true,
    client = {
        anim = { dict = 'anim@heists@box_carry@', clip = 'idle', flag = 49 },
        prop = { model = 'prop_cs_cardbox_01', pos = vec3(0.010,-0.100,-0.159), rot = vec3(20.0,0.0,0.0), bone = 28422 },
        disable = { move = false, car = false, combat = false },
        usetime = 5000,
        server = {
            remove = true,
            give = {
                { item = 'box_racing', count = 10 },
            }
        }
    }
},

-- DRC storerobbery
['apple_juice'] = {label = 'Apple Juice', description = '', weight = 5, stack = true},
['beer_box'] = {label = 'Beer Box', description = '', weight = 20, stack = true},
['cig_pack'] = {label = 'Cigarette Pack', description = '', weight = 5, stack = true},
['coke'] = {label = 'Coke', description = '', weight = 5, stack = true},
['diamond'] = {label = 'Diamond', description = '', weight = 1, stack = true},
['drill'] = {label = 'Drill', description = '', weight = 10, stack = true},
['ecola_big'] = {label = 'E-Cola Bottle', description = '', weight = 10, stack = true},
['ecola_small'] = {label = 'E-Cola Can', description = '', weight = 5, stack = true},
['fishsticks'] = {label = 'Fish Sticks', description = '', weight = 5, stack = true},
['flour'] = {label = 'Flour Bag', description = '', weight = 5, stack = true},
['gold'] = {label = 'Gold Bar', description = '', weight = 5, stack = true},
['champ'] = {label = 'Champagne', description = '', weight = 5, stack = true},
['chips'] = {label = 'Potato Chips', description = '', weight = 5, stack = true},
['jewels'] = {label = 'Jewels', description = '', weight = 5, stack = true},
['mayo'] = {label = 'Mayonnaise Jar', description = '', weight = 5, stack = true},
['milk'] = {label = 'Milk Bottle', description = '', weight = 10, stack = true},
['mustard'] = {label = 'Mustard', description = '', weight = 5, stack = true},
['orange_big'] = {label = 'Large Orange', description = '', weight = 5, stack = true},
['seafood'] = {label = 'Seafood Package', description = '', weight = 10, stack = true},
['sprunk_big'] = {label = 'Sprunk Bottle', description = '', weight = 10, stack = true},
['sweetcorn'] = {label = 'Sweet Corn', description = '', weight = 5, stack = true},
['tablet'] = {label = 'Tablet', description = '', weight = 5, stack = true},
['weld_set'] = {label = 'Welding Set', description = '', weight = 15, stack = true},
['hack_set'] = {label = 'Hacking Set', description = '', weight = 15, stack = true},
['crowbar'] = {label = 'Crowbar', description = '', weight = 15, stack = true},
['fingerprint_tape'] = {label = 'Fingerprint collector', description = '', weight = 15, stack = true},
['plan'] = {label = 'Plan', description = '', weight = 15, stack = true},

-- Ipad
['smartpad'] = {
    label = 'Tablet',
    weight = 2000,
    stack = false,
    consume = 0,
    unique = true,
    close = true,
    description = 'En smart tablet som lar deg gjøre mye ting',
    server = {
        export = 'kibra-smartpad.useTablet'
    },
    image = 'tablet.png'
},
    
['powerbank'] = {
    label = 'Powerbank',
    weight = 200,
    stack = false,
    close = true,
    description = 'Kapasitet: 10000mAh | Output: 5V/2.1A | USB Type-C.',
    server = {
        export = 'kibra-smartpad.usePowerbank'
    },
    image = 'powerbank.png'
},
-- JIM-MINING --
iron = { label = 'Jern', weight = 100, stack = true, description = "Et nyttig stykke metall du sikkert kan bruke til noe",
    client = { image = 'iron.png', }
},
aluminum = { label = 'Aluminium', weight = 100, stack = true, description = "Et fint stykke metall du sikkert kan bruke til noe",
    client = { image = 'aluminum.png', }
},
rubber = { label = 'Gummi', weight = 100, stack = true, description = "Gummi, du kan sikkert lage din egen badeand :D",
    client = { image = 'rubber.png', }
},
glass = { label = 'Glass', weight = 100, stack = true, description = "Det er veldig skjørt, pass på",
    client = { image = 'glass.png', }
},
copper = { label = 'Kobber', weight = 100, stack = true, description = "Et fint stykke metall du sikkert kan bruke til noe",
    client = { image = 'copper.png', }
},
steel = { label = 'Stål', weight = 100, stack = true, description = "Et fint stykke metall du sikkert kan bruke til noe",
    client = { image = 'steel.png', }
},
plastic = { label = 'Plast', weight = 100, stack = true, description = "RESIRKULER! - Greta Thunberg 2019",
    client = { image = 'plastic.png', }
},
metalscrap = { label = 'Metallskrap', weight = 100, stack = true, description = "Du kan sikkert lage noe fint av dette",
    client = { image = 'metalscrap.png', }
},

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

emerald = { label = "Smaragd", weight = 150, stack = true, close = false, description = "En skinnende smaragd!",
    client = { image = "emerald.png", }
},
ruby = { label = "Rubin", weight = 150, stack = true, close = false, description = "En skinnende rubin!",
    client = { image = "ruby.png", }
},
diamond = { label = "Diamant", weight = 150, stack = true, close = false, description = "En skinnende diamant!",
    client = { image = "diamond.png", }
},
sapphire = { label = "Safir", weight = 150, stack = true, close = false, description = "En skinnende safir!",
    client = { image = "sapphire.png", }
},

gold_ring = { label = "Gullring", weight = 200, stack = true, close = false, description = "En diamantring høres ut som jackpot for meg!",
    client = { image = "gold_ring.png", }
},
diamond_ring = { label = "Diamantring", weight = 200, stack = true, close = true, description = "En diamantring høres ut som jackpot for meg!",
    client = { image = "diamond_ring.png", }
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

silver_ring = { label = "Sølvring", weight = 200, stack = true, close = false, description = "",
    client = { image = "silver_ring.png", }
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
diamond_necklace = { label = "Diamantkjede", weight = 200, stack = true, close = false, description = "",
    client = { image = "diamond_necklace.png", }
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
['panther'] = {
		label = 'Panther statue',
		description = "Very expensive panther statue",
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
    label = 'gunpowder',
    weight = 1,
    stack = true,
    close = true,
    description = 'gunpowder'
},

}