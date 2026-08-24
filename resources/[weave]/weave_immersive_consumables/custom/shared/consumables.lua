Consumables = {

    w_burger = {
        label = {en = 'Burger', ru = 'Бургер', de = 'Burger', fr = 'Burger'},
        image = 'w_burger.png',
        description = '',
        qbWeight = 340,
        esxWeight = 1,
        bars = {'YJ','WW','BL'}, 
        model = 'prop_cs_burger_01',
        price = 3, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.01, -100.0, 0.0, -10.0}},
        number = 20,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 2.5,
        calories = 3,
        wait = 1500,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_sandwich = {
        label = {en = "Sandwich", ru = "Сэндвич", de = "Sandwich", fr = "Sandwich"},
        image = 'sandwich.png',
        description = '',
        qbWeight = 250,
        esxWeight = 1,
        model = 'prop_sandwich_01',
        price = 5, 
        bars = {'YJ','VU','TLL','LR','OR','BL'}, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.03, -30.0, 120.0, 90.0}},
        number = 15,
        dropWhenOver = false, 
        canThrowAway = true,
        wait = 1500,
        sobering = 1.5,
        calories = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_pq = {
        label = {en = "P's & Q's", ru = "Конфеты P's & Q's", de = "P's & Q's", fr = "P's & Q's"},
        image = 'w_pq.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1, 
        model = 'prop_choc_pq',
        price = 1, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        antistress = 2,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@pnq', anim = 'loop'},
        }
    },



    w_meteorite = {
        label = {en = "Meteorite Bar", ru = "Шоколадка Meteorite", de = "Meteorite Bar", fr = "Meteorite Bar"},
        image = 'w_meteorite.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = 'prop_choc_meto',
        price = 1, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 3,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_egochaser = {
        label = {en = "Ego Chaser Energy Bar", ru = "Шоколадка Ego Chaser", de = "Ego Chaser Müsliriegel", fr = "Barre de muesli EgoChaser"},
        image = 'twerks_candy.png',
        description = '',
        qbWeight = 70,
        esxWeight = 1,
        model = 'prop_choc_ego',
        price = 2, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 3,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_taco = {
        label = {en = "Taco", ru = "Тако", de = "Taco", fr = "Taco"},
        image = 'w_taco.png',
        description = '',
        qbWeight = 340,
        esxWeight = 1,
        bars = {'YJ','OR','BL'}, 
        model = 'prop_taco_01',
        price = 4, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.01, -100.0, -80.0, -10.0}},
        number = 20,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 2.5,
        calories = 3,
        wait = 1500,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },


    w_donut = {
        label = {en = "Donut", ru = "Пончик", de = "Krapfen", fr = "Beignet"},
        image = 'w_donut.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1, 
        model = 'prop_amb_donut',
        price = 1, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        antistress = 3,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        wait = 1500,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_donut_01 = {
        label = {en = "Sugar dusted Donut", ru = "Пончик с сахарной пудрой", de = "Mit Zucker bestäubter Donut", fr = "Beignet saupoudré de sucre"},
        image = 'w_donut_01.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1, 
        model = 'prop_donut_01',
        price = 1, 
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        antistress = 3,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        wait = 1500,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    w_donut_02 = {
        label = {en = "Chocolate glazed Donut", ru = "Пончик шоколадный", de = "Donut mit Schokoladenglasur", fr = "Beignet glacé au Chocolat"},
        image = 'w_donut_02.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = 'prop_donut_02',
        price = 1,  
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        antistress = 3,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        wait = 1500,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },


    w_hotdog = {
        label = {en = "Hotdog", ru = "Хотдог", de = "Hotdog", fr = "Hot-Dog"},
        image = 'w_hotdog.png',
        description = '',
        qbWeight = 400,
        esxWeight = 1,
        model = 'prop_cs_hotdog_01',
        price = 5, 
        bars = {'WW','OR','BL'},
        type = 'food', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.06, -0.05, 0.01, -100.0, 0.0, -10.0}},
        number = 20,
        dropWhenOver = false, 
        canThrowAway = true,
        sobering = 2.0,
        calories = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].take_a_bite,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'},
        }
    },

    --------- DRINKS ---------

    w_coffeecup = {
        label = {en = "Coffee to go", ru = "Стаканчик кофе", de = "Kaffee zum Mitnehmen", fr = "Café à emporter"},
        image = 'coffee.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'p_amb_coffeecup_01',
        price = 2,  
        bars = {'WW','OR','BL'},
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.04, -0.048, 0.011, 0.0, 5.0, .0}},
        number = 15,
        actionSet = 'extra', 
        dropWhenOver = true,
        water = 1,
        parent = 'w_kettle',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = 'k_key',
                action = 'drink1'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}},
        }
    },

   w_bscup = {
        label = {en = "Burger Shot Soft Drink", ru = "Газировка Burger Shot", de = "Burger Shot Erfrischungsgetränk", fr = "Boisson gazeuse Burger King"},
        image = 'w_bscup.png',
        description = '',
        qbWeight = 500,
        esxWeight = 1,
        model = 'prop_cs_bs_cup',
        price = 2, 
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.04, -0.06, -0.02, 5.0, 0.0, 160.0}},
        number = 15,
        actionSet = 'extra', 
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = 'k_key',
                action = 'drink1'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, -0.01, -0.05, 0.0, 0.0, -90.0}},
        }
    },

    w_ecolabottle = {
        label = {en = "eCola bottle", ru = "Бутылка eCola", de = "eCola-Flasche", fr = "Bouteille de eCola"},
        image = 'w_ecolabottle.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1, 
        model = 'ng_proc_sodabot_01a',
        price = 2, 
        bars = {'WW'},
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 25,
        --actionSet = 'extra', 
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }
    },

    w_ecola = {
        label = {en = "eCola can", ru = "Баночка eCola", de = "eCola-Dose", fr = "Canette de eCola"},
        image = 'cola.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'prop_ecola_can',
        price = 1, 
        bars = {'WW','OR','BL'},
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        actionSet = 'extra', 
        dropWhenOver = true,
        water = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = 'k_key',
                action = 'drink1'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 135.0}},
        }
    },

    w_sprunk = {
        label = {en = "Sprunk can", ru = "Баночка Sprunk", de = "Sprunk-Dose", fr = "Canette de Sprunk"},
        image = 'w_sprunk.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'prop_ld_can_01b',
        price = 1, 
        bars = {'WW','OR','BL'},
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        actionSet = 'extra', 
        dropWhenOver = true,
        water = 2,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = 'k_key',
                action = 'drink1'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 135.0}},
        }
    },

    w_water_bottle = {
        label = {en = "Water", ru = "Бутылка воды", de = "Wasser", fr = "Eau"},
        image = 'water_bottle.png',
        description = '',
        qbWeight = 500,
        esxWeight = 1,
        model = 'ba_prop_club_water_bottle',
        price = 1, 
        bars = {'WW','OR'},
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        --actionSet = 'extra', 
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }
    },


    ------- STANDARD GTA DRINKS (ox_inventory items) -------
    ecola = {
        label = {en = "eCola", ru = "eCola", de = "eCola", fr = "eCola"},
        image = 'ecola.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'prop_ecola_can',
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key', action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key', action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
    },

    sprunk = {
        label = {en = "Sprunk", ru = "Sprunk", de = "Sprunk", fr = "Sprunk"},
        image = 'sprunk.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'prop_ld_can_01b',
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key', action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key', action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
    },

    water = {
        label = {en = "Imsdal", ru = "Imsdal", de = "Imsdal", fr = "Imsdal"},
        image = 'water.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'vw_prop_casino_water_bottle_01a',
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key', action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key', action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    ejunk = {
        label = {en = "Junk Energy", ru = "Junk Energy", de = "Junk Energy", fr = "Junk Energy"},
        image = 'ejunk.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'sf_prop_sf_can_01a',
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.025, 0.010, 0.05, 5.0, 5.0, -180.5}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key', action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key', action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
    },

    ------- BOTTLES WITH SPIRIT DRINKS -------
    beer_pisswasser = {
        label = {en = "Pisswasser Beer", ru = "Пиво Pisswasser", de = "Pisswasser Bier", fr = "Bière Pisswasser"},
        image = 'beer.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        bars = {'YJ','VU','TLL','THB','OR','BL'},
        model = 'prop_amb_beer_bottle',
        price = 2, 
        type = 'drink', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.047, -0.05, -10.0, 15.0, 0.0}},
        number = 25, 
        alcohol = 4,
        dropWhenOver = true,
        wait = 1500,
        water = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }
    },

   whiskey_mount = {
        label = {en = "The Mount Whiskey", ru = "Виски The Mount", de = "The Mount Whiskey", fr = "The Mount Whiskey"},
        image = 'whiskey_mount.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1,
        model = 'p_whiskey_notop',
        price = 15, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.047, -0.05, -10.0, 15.0, 0.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = true,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },
    
        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'whisky_glass',
            model = 'prop_drink_whisky',
            b_attach = {bone = 58868, placement = {0.05, 0.071, 0.05, -10.0, 15.0, 0.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.08, -0.05, -10.0, 15.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.05, 0.030, -0.08, -10.0, 15.0, 0.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    w_tequila = {
        label = {en = "Tequilya Tequila", ru = "Текила Tequilya", de = "Tequilya Tequila", fr = "Tequila Tequilya"},
        image = 'w_tequila.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_tequila_bottle',
        price = 17, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.25, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'tequila_shot_glass',
            model = 'ba_prop_battle_shot_glass_01',
            b_attach = {bone = 58868, placement = {0.0, 0.015, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 0.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    w_cognac = {
        label = {en = "Bourgeoix Cognac", ru = "Коньяк Bourgeoix", de = "Bourgeoix Cognac", fr = "Cognac Bourgeoix"},
        image = 'w_cognac.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_bottle_cognac',
        price = 14,  
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.0, -0.09, -0.25, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'cognac_glass',
            model = 'prop_drink_whisky',
            b_attach = {bone = 58868, placement = {0.0, 0.015, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.04, -0.09, 0.0, 0.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.25, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },
 

    wine_costa = {
        label = {en = "Costa del Perro Wine", ru = "Вино Costa del Perro", de = "Wein Costa del Perro", fr = "Vin Costa del Perro"},
        image = 'wine_costa.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_wine_bot_01',
        price = 24, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.3, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 15,
        dropWhenOver = false,
        water = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'wine_glass',
            model = 'prop_drink_redwine',
            b_attach = {bone = 58868, placement = {0.0, 0.015, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.04, -0.09, 0.0, 0.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    vodka_cherenkov = {
        label = {en = "Cherenkov Vodka", ru = "Водка Cherenkov", de = "Wodka Cherenkov", fr = "Vodka Cherenkov"},
        image = 'vodka.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_cherenkov_01',
        price = 13, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.32, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'shot_glass',
            model = 'ba_prop_battle_shot_glass_01',
            b_attach = {bone = 58868, placement = {0.0, 0.015, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 0.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },


    w_champ = {
        label = {en = "Bleutered Champagne", ru = "Шампанское Bleutered", de = "Champagner Bleutered", fr = "Champagne Bleutered"},
        image = 'w_champ.png',
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_champ_01a',
        price = 45, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.3, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 15,
        dropWhenOver = false,
        water = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
            {
                label = Config.Translation[Config.Language].putback,
                button = 'f7',
                action = 'putback'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'champ_glass',
            model = 'prop_drink_champ',
            b_attach = {bone = 58868, placement = {0.0, 0.015, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.04, -0.21, 0.0, 0.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    margarita_shaker = {
        label = {en = "Margarita Shaker", ru = "Шейкер с Маргаритой", de = "Margarita Schüttler", fr = "Margarita Shaker"},
        image = 'w_shaker.png',
        --itemlist_ignore = true,
        description = '',
        qbWeight = 1000,
        esxWeight = 1,  
        model = 'prop_bar_cockshaker',
        price = 30,  
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.25, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        actionSet = 'extra',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].shake,
                button = 'k_key',
                action = 'shake',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        shake = {
            animation = {lib = "anim@mp_player_intupperwank", anim = "idle_a"},
        },
        pour = {
            item = 'margarita_glass',
            model = 'prop_tequila',
            b_attach = {bone = 58868, placement = {0.0, 0.03, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.02, -0.025, -0.11, 0.0, 10.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    daiquiri_shaker = {
        label = {en = "Daiquiri Shaker", ru = "Шейкер Дайкири", de = "Daiquiri Schüttler", fr = "Shaker à Daiquiri"},
        image = 'w_shaker.png',
        --itemlist_ignore = true,
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_bar_cockshaker',
        price = 30, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.25, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        actionSet = 'extra',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].shake,
                button = 'k_key',
                action = 'shake',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        shake = {
            animation = {lib = "anim@mp_player_intupperwank", anim = "idle_a"},
        },
        pour = {
            item = 'daiquiri',
            model = 'prop_daiquiri',
            b_attach = {bone = 58868, placement = {0.0, 0.03, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.02, -0.025, -0.11, 0.0, 10.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    tequila_shaker = {
        label = {en = "Tequila Sunrise Shaker", ru = "Шейкер Текилы Санрайз", de = "Tequila Sunrise Schüttler", fr = "Shaker à Tequila Sunrise"},
        image = 'w_shaker.png',
        --itemlist_ignore = true,
        description = '',
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'prop_bar_cockshaker',
        price = 30, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {-0.01, -0.1, -0.25, 10.0, -10.0, 180.0}},
        number = 35,
        alcohol = 40,
        dropWhenOver = false,
        actionSet = 'extra',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].shake,
                button = 'k_key',
                action = 'shake',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },

        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        shake = {
            animation = {lib = "anim@mp_player_intupperwank", anim = "idle_a"},
        },
        pour = {
            item = 'tequsunrise',
            model = 'prop_tequsunrise',
            b_attach = {bone = 58868, placement = {0.0, 0.03, -0.25, 10.0, -10.0, 180.0}},
            g_attach = {bone = 26612, placement = {0.02, -0.06, -0.1, 0.0, 10.0, 45.0}},
            bar_b_attach = {bone = 58868, placement = {0.0, -0.005, -0.32, 10.0, -10.0, 180.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },

    w_cigarette = {
        label = {en = "Cigarette", ru = "Сигарета", de = "Zigarette", fr = "Cigarette"},
        image = 'w_cigarette.png',
        description = '',
        qbWeight = 1,
        esxWeight = 1, 
        model = 'prop_cs_ciggy_01',
        price = 3, 
        type = 'cigarette',
        actionSet = 'extra', 
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {
                label = Config.Translation[Config.Language].smoke,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].smoke_stand,
                button = "num7",
                action = 'scenario',
            },
            {
                label = Config.Translation[Config.Language].smoke1,
                button = "k_key",
                action = 'smoke1',
            },        
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },    
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },
        },

        consume = {
            animation = {lib = 'mp_player_int_uppersmoke', anim = 'mp_player_int_smoke'},
            vehAnimation = {
                driver = {lib = 'amb@code_human_in_car_mp_actions@smoke@std@ds@base', anim = 'idle_a'},
                pass = {lib = 'amb@code_human_in_car_mp_actions@smoke@std@ps@base', anim = 'idle_a'},
                attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}},
            }
            
        }, 
        scenario = {
            scenario = 'WORLD_HUMAN_SMOKING'
        },
        smoke1 = {
            animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0}},
        },
        ptfxEffect = {
            ptfxLib = "core",
            ptfxName = "ent_anim_cig_smoke",
            ptfxPlacement = {-0.08, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0},
            useProp = true,            
        }     
    },

    w_cigarettes = {
        label = {en = "Redwood Cigarettes", ru = "Сигареты Redwood", de = "Redwood-Zigaretten", fr = "Cigarettes Redwood"},
        image = 'w_cigarettes.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,  
        price = 3   
    },

    w_alcotester = {
        label = {en = "Breathalyzer", ru = "Алкотестер", de = "Breathalyzer", fr = "Breathalyzer"},
        image = 'w_alcotester.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,  
        price = 100    
    },

    wine_glass = {
        label = {en = "A glass of wine", ru = "Бокал вина", de = "Ein Becher Wein", fr = "Vin d'honneur"},
        itemlist_ignore = true,
        price = 15, 
        model = 'prop_drink_redwine',
        bars = {'YJ','VU','TLL','LR','THB','OR','BL'}, 
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.02, -0.02, -0.07, 5.0, 5.0, 0.0}},
        number = 10,
        --actionSet = 'extra', 
        alcohol = 15,
        dropWhenOver = false,
        wait = 5000,
        parent = 'wine_costa',
        water = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },          
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    },

    champ_glass = {
        label = {en = "A glass of champagne", ru = "Бокал шампанского", de = "Glas Champagner", fr = "Verre de champagne"},
        itemlist_ignore = true,
        price = 40, 
        model = 'prop_drink_champ',
        bars = {'VU','TLL','LR','THB','OR'}, 
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.02, -0.02, -0.21, 5.0, 5.0, 0.0}},
        number = 10,
        alcohol = 15,
        dropWhenOver = false,
        wait = 5000,
        parent = 'w_champ',
        water = 1,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },              
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    },

    margarita_glass = {
        label = {en = "Margarita", ru = "Маргарита", de = "Margarita", fr = "Margarita"},
        itemlist_ignore = true,
        price = 25, 
        model = 'prop_tequila',
        bars = {'VU','TLL','LR','THB','OR'}, 
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.02, -0.025, -0.11, 0.0, 10.0, 0.0}},
        number = 10,
        alcohol = 25,
        dropWhenOver = false,
        wait = 5000,
        parent = 'margarita_shaker',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },            
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    },

    daiquiri = {
        label = {en = "Daiquiri", ru = "Дайкири", de = "Daiquiri", fr = "Daïquiri"},
        itemlist_ignore = true,
        price = 25, 
        model = 'prop_daiquiri',
        bars = {'VU','TLL','LR','THB','OR'},
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.02, -0.025, -0.11, 0.0, 10.0, 0.0}},
        number = 10,
        alcohol = 25,
        dropWhenOver = false,
        wait = 5000,
        parent = 'daiquiri_shaker',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },          
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    },

    tequsunrise = {
        label = {en = "Tequila Sunrise", ru = "Текила Санрайз", de = "Tequila Sunrise", fr = "Tequila Sunrise"},
        itemlist_ignore = true,
        price = 25, 
        model = 'prop_tequsunrise',
        bars = {'VU','TLL','LR','THB','OR'},
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.02, -0.06, -0.1, 0.0, 10.0, 45.0}},
        number = 20,
        alcohol = 25,
        dropWhenOver = false,
        wait = 5000,
        parent = 'tequila_shaker',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },              
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    },

    tequila_shot_glass = {
        label = {en = "Shot of tequila", ru = "Рюмка текилы", de = "Ein Glas Tequila", fr = "Shot de tequila"},
        itemlist_ignore = true,
        price = 10, 
        model = 'ba_prop_battle_shot_glass_01',
        bars = {'YJ','VU','TLL','LR','THB','OR','BL'}, 
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.04, 0.01, 0.0, 0.0, 0.0}},
        number = 4,
        alcohol = 40,
        dropWhenOver = false,
        wait = 5000,
        parent = 'w_tequila',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },              
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    }, 

    shot_glass = {
        label = {en = "Shot of vodka", ru = "Рюмка водки", de = "Schnaps", fr = "Un verre de vodka"},
        itemlist_ignore = true,
        price = 5, 
        model = 'ba_prop_battle_shot_glass_01',
        bars = {'YJ','VU','TLL','LR','THB','OR','BL'}, 
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.04, 0.01, 0.0, 0.0, 0.0}},
        number = 4, 
        alcohol = 40,
        dropWhenOver = false,
        wait = 5000,
        parent = 'vodka_cherenkov',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },            
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        }
    }, 

    whisky_glass = {
        label = {en = "A glass of whiskey", ru = "Бокал виски", de = "Ein Glas Whisky", fr = "Un verre de whisky"},
        itemlist_ignore = true,
        price = 20, 
        model = 'prop_drink_whisky',
        bars = {'YJ','VU','TLL','LR','THB','OR','BL'},
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.08, -0.05, -10.0, 15.0, 0.0}},
        number = 5,
        actionSet = 'extra', 
        alcohol = 40,
        dropWhenOver = false,
        wait = 5000,
        parent = 'whiskey_mount',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = "k_key",
                action = 'drink1',
            }, 
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },           
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.01, -0.01, -0.04, 0.0, 0.0, 0.0}},
        }
    }, 

    cognac_glass = {
        label = {en = "A glass of cognac", ru = "Бокал коньяка", de = "Ein Glas Cognac", fr = "Verre de cognac"},
        itemlist_ignore = true,
        price = 30, 
        model = 'prop_drink_whisky',
        bars = {'YJ','VU','TLL','LR','THB','OR'},
        type = 'serving', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.08, -0.05, -10.0, 15.0, 0.0}},
        number = 5,
        actionSet = 'extra', 
        alcohol = 40,
        dropWhenOver = false,
        wait = 5000,
        parent = 'w_cognac',
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = "left_mouse",
                action = 'consume',
            },
            {
                label = Config.Translation[Config.Language].drink1,
                button = "k_key",
                action = 'drink1',
            }, 
            {
                label = Config.Translation[Config.Language].drop,
                button = "g_key",
                action = 'drop',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = "q_key",
                action = 'give',
            },              
        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop'},
        },
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.01, -0.01, -0.04, 0.0, 0.0, 0.0}},
        }
    }, 

-- =============================================================
--  KEBAB – Amir Kebab
-- =============================================================

    -- Restaurantmat – gir svært høy ernæringsverdi (varer i flere timer)
    doner_kebab_pita = {
        label = {en = 'Pita Kebab', ru = 'Пита Кебаб', de = 'Pita Kebab', fr = 'Kebab Pita'},
        image = 'doner_kebab_pita.png',
        description = '',
        qbWeight = 400,
        esxWeight = 1,
        model = 'prop_cs_hotdog_01',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.01, -100.0, 0.0, -10.0}},
        number = 20,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 5,
        calories = 30,
        wait = 1500,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

    doner_kebab_wrap = {
        label = {en = 'Wrap Kebab', ru = 'Рап Кебаб', de = 'Wrap Kebab', fr = 'Kebab Wrap'},
        image = 'doner_kebab_wrap.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'prop_cs_hotdog_01',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.01, -100.0, 0.0, -10.0}},
        number = 20,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 5,
        calories = 28,
        wait = 1500,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

    falafels = {
        label = {en = 'Falafel', ru = 'Фалафель', de = 'Falafel', fr = 'Falafel'},
        image = 'falafels.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'prop_amb_donut',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 20,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 4,
        calories = 22,
        wait = 1500,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

-- =============================================================
--  BURGERSHOT – (drikker og dessert fjernet – bruker standard eCola/Sprunk/BS-kopp)
-- =============================================================

    bs_milkshake = {
        label = {en = 'BS Milkshake', ru = 'Б.Шот Милкшейк', de = 'BS Milchshake', fr = 'BS Milkshake'},
        image = 'bs_milkshake.png',
        description = '',
        qbWeight = 400,
        esxWeight = 1,
        model = 'prop_cs_bs_cup',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.04, -0.06, -0.02, 5.0, 0.0, 160.0}},
        number = 15,
        actionSet = 'extra',
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {label = Config.Translation[Config.Language].drink,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drink1, button = 'k_key',      action = 'drink1'},
            {label = Config.Translation[Config.Language].drop,   button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,   button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, -0.01, -0.05, 0.0, 0.0, -90.0}},
        },
    },

    bs_fruit_punch = {
        label = {en = 'BS Fruit Punch', ru = 'Б.Шот Фруктовый Пунш', de = 'BS Fruchtsaft', fr = 'BS Punch Fruits'},
        image = 'bs_fruit_punch.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'prop_cs_bs_cup',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.04, -0.06, -0.02, 5.0, 0.0, 160.0}},
        number = 15,
        actionSet = 'extra',
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drink1, button = 'k_key',      action = 'drink1'},
            {label = Config.Translation[Config.Language].drop,   button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,   button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, -0.01, -0.05, 0.0, 0.0, -90.0}},
        },
    },

    bs_bubbletea = {
        label = {en = 'BS Bubble Tea', ru = 'Б.Шот Баббл Ти', de = 'BS Bubble Tea', fr = 'BS Bubble Tea'},
        image = 'bs_bubbletea.png',
        description = '',
        qbWeight = 350,
        esxWeight = 1,
        model = 'prop_cs_bs_cup',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.04, -0.06, -0.02, 5.0, 0.0, 160.0}},
        number = 15,
        actionSet = 'extra',
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drink1, button = 'k_key',      action = 'drink1'},
            {label = Config.Translation[Config.Language].drop,   button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,   button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, -0.01, -0.05, 0.0, 0.0, -90.0}},
        },
    },

    bs_tropical = {
        label = {en = 'BS Tropical Punch', ru = 'Б.Шот Тропикал', de = 'BS Tropical Punch', fr = 'BS Punch Tropical'},
        image = 'bs_tropical.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'prop_cs_bs_cup',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.04, -0.06, -0.02, 5.0, 0.0, 160.0}},
        number = 15,
        actionSet = 'extra',
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drink1, button = 'k_key',      action = 'drink1'},
            {label = Config.Translation[Config.Language].drop,   button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,   button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.0, -0.01, -0.05, 0.0, 0.0, -90.0}},
        },
    },

    bs_cakepop = {
        label = {en = 'Cake Pop', ru = 'Кейк Поп', de = 'Cake Pop', fr = 'Cake Pop'},
        image = 'bs_cakepop.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = 'prop_choc_meto',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 2,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

-- =============================================================
--  PIZZATHIS – Eksklusive drikker og dessert
-- =============================================================

    pt_limonata = {
        label = {en = 'Limonata', ru = 'Лимонад', de = 'Limonata', fr = 'Limonata'},
        image = 'pt_limonata.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ng_proc_sodabot_01a',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    pt_aranciata = {
        label = {en = 'Aranciata', ru = 'Аранчиата', de = 'Aranciata', fr = 'Aranciata'},
        image = 'pt_aranciata.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ng_proc_sodabot_01a',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    pt_succo_uva = {
        label = {en = "Succo d'Uva", ru = 'Виноградный Сок', de = "Succo d'Uva", fr = "Succo d'Uva"},
        image = 'pt_succo_uva.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ng_proc_sodabot_01a',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    pt_acqua = {
        label = {en = 'Acqua Frizzante', ru = 'Минеральная Вода', de = 'Acqua Frizzante', fr = 'Acqua Frizzante'},
        image = 'pt_acqua.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ba_prop_club_water_bottle',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    pt_tiramisu = {
        label = {en = 'Tiramisu', ru = 'Тирамису', de = 'Tiramisu', fr = 'Tiramisu'},
        image = 'pt_tiramisu.png',
        description = '',
        qbWeight = 200,
        esxWeight = 1,
        model = 'prop_amb_donut',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 12,
        antistress = 2,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.5,
        calories = 3,
        wait = 1500,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

    pt_mochi = {
        label = {en = 'Mochi', ru = 'Мочи', de = 'Mochi', fr = 'Mochi'},
        image = 'pt_mochi.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = 'prop_choc_meto',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 2,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

-- =============================================================
--  AMIR KEBAB – Eksklusive drikker og dessert
-- =============================================================

    ak_ayran = {
        label = {en = 'Ayran', ru = 'Айран', de = 'Ayran', fr = 'Ayran'},
        image = 'ak_ayran.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ba_prop_club_water_bottle',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    ak_cay = {
        label = {en = 'Turk Cayi', ru = 'Турецкий Чай', de = 'Türkischer Tee', fr = 'Thé Turc'},
        image = 'ak_cay.png',
        description = '',
        qbWeight = 200,
        esxWeight = 1,
        model = 'prop_drink_whisky',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.08, -0.05, -10.0, 15.0, 0.0}},
        number = 10,
        actionSet = 'extra',
        dropWhenOver = false,
        water = 2,
        wait = 5000,
        buttons = {
            {label = Config.Translation[Config.Language].drink,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drink1, button = 'k_key',      action = 'drink1'},
            {label = Config.Translation[Config.Language].drop,   button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,   button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop'}},
        drink1 = {
            animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_c'},
            attach = {bone = 28422, placement = {0.01, -0.01, -0.04, 0.0, 0.0, 0.0}},
        },
    },

    ak_pomegranate = {
        label = {en = 'Nar Suyu', ru = 'Гранатовый Сок', de = 'Granatapfelsaft', fr = 'Jus de Grenade'},
        image = 'ak_pomegranate.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ng_proc_sodabot_01a',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    ak_peach_nectar = {
        label = {en = 'Seftali Nektari', ru = 'Персиковый Нектар', de = 'Pfirsichnektar', fr = 'Nectar de Pêche'},
        image = 'ak_peach_nectar.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = 'ng_proc_sodabot_01a',
        price = 0,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {-0.01, -0.07, -0.2, 15.0, -5.0, 135.0}},
        number = 20,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink,   button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,    button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,    button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].putback, button = 'f7',         action = 'putback'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    ak_baklava = {
        label = {en = 'Baklava', ru = 'Баклава', de = 'Baklava', fr = 'Baklava'},
        image = 'ak_baklava.png',
        description = '',
        qbWeight = 150,
        esxWeight = 1,
        model = 'prop_choc_meto',
        price = 0,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 10,
        antistress = 3,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 3,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger'}},
    },

    --------- MXC VENDING MACHINE ITEMS (konvertert fra qb-smallresources) ---------

    coffee = {
        label = {en = "Coffee", no = "Kaffe"},
        image = 'coffee.png',
        description = '',
        qbWeight = 300,
        esxWeight = 1,
        model = "v_res_mcofcup",
        price = 2,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.04, -0.048, 0.011, 0.0, 5.0, 0.0}},
        number = 15,
        dropWhenOver = true,
        water = 1,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    chips_cheese = {
        label = {en = "Chips Big Cheese", no = "Chips: Big Cheese"},
        image = 'chips_cheese.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips1",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chips_paprika = {
        label = {en = "Chips Paprika", no = "Chips: Paprika"},
        image = 'chips_paprika.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips2",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chips_ribs = {
        label = {en = "Chips Sticky Ribs", no = "Chips: Sticky Ribs"},
        image = 'chips_ribs.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips3",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chips_salt = {
        label = {en = "Chips: Salt & Sauce", no = "Chips: Salt & Saus"},
        image = 'chips_salt.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips4",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chips_supersalt = {
        label = {en = "Chips: Super Salt", no = "Chips: Super Salt"},
        image = 'chips_supersalt.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips5",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chips_habanero = {
        label = {en = "Chips: Habanero", no = "Chips: Habanero"},
        image = 'chips_habanero.png',
        description = '',
        qbWeight = 100,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chips6",
        price = 2,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.06, -0.05, 0.02, -100.0, 0.0, -10.0}},
        number = 10,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 1.0,
        calories = 2,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    chocolate_meteorite = {
        label = {en = "Chocolate: Meteorite", no = "Sjokolade: Meteoritt"},
        image = 'chocolate_meteorite.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chocolate1",
        price = 1,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 3,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger_fp'}},
    },

    chocolate_captain = {
        label = {en = "Chocolate: Captain's Log", no = "Sjokolade: Captain's Log"},
        image = 'chocolate_captain.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = "mxc_vend_prop_item_chocolate2",
        price = 1,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 3,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger_fp'}},
    },

    candy_zebra = {
        label = {en = "Candy: Zebrabar", no = "Godteri: Zebrabar"},
        image = 'candy_zebra.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = "mxc_vend_prop_item_candybar1",
        price = 1,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.06, 15.0, 100.0, 90.0}},
        number = 8,
        antistress = 3,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger_fp'}},
    },

    candy_psqs = {
        label = {en = "Candy: P's & Q's", no = "Godteri: P's & Q's"},
        image = 'candy_psqs.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = "mxc_vend_prop_item_candybar2",
        price = 1,
        type = 'food',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        antistress = 2,
        dropWhenOver = false,
        canThrowAway = true,
        sobering = 0.5,
        calories = 1,
        buttons = {
            {label = Config.Translation[Config.Language].take_a_bite, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,        button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,        button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@pnq', anim = 'loop'}},
    },

    medicine_laxmax = {
        label = {en = "Medicine: Lax to the Max", no = "Medisin: Lax to the Max"},
        image = 'medicine_laxmax.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_medical1',
        price = 3,
        type = 'medicine',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    medicine_alcopatch = {
        label = {en = "Medicine: AlcoPatch", no = "Medisin: AlcoPatch"},
        image = 'medicine_alcopatch.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_medical2',
        price = 3,
        type = 'medicine',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    medicine_mollis = {
        label = {en = "Medicine: Mollis", no = "Medisin: Mollis"},
        image = 'medicine_mollis.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_medical3',
        price = 3,
        type = 'medicine',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    medicine_betta = {
        label = {en = "Medicine: Betta", no = "Medisin: Betta"},
        image = 'medicine_betta.png',
        description = '',
        qbWeight = 50,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_medical4',
        price = 3,
        type = 'medicine',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    gum_peppermint = {
        label = {en = "Gum: Peppermint", no = "Tyggegummi: Peppermynte"},
        image = 'gum_peppermint.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = "mxc_vend_prop_item_gum1",
        price = 1,
        type = 'gum',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@pnq', anim = 'loop'}},
    },

    gum_cinnamon = {
        label = {en = "Gum: Cinnamon", no = "Tyggegummi: Kanel"},
        image = 'gum_cinnamon.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_gum2',
        price = 1,
        type = 'gum',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@pnq', anim = 'loop'}},
    },

    gum_spearmint = {
        label = {en = "Gum: Spearmint", no = "Tyggegummi: Grønnmynte"},
        image = 'gum_spearmint.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_gum3',
        price = 1,
        type = 'gum',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.05, 0.0, 15.0, 100.0, 50.0}},
        number = 8,
        dropWhenOver = false,
        canThrowAway = true,
        buttons = {
            {label = Config.Translation[Config.Language].eat,  button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop, button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give, button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_inteat@pnq', anim = 'loop'}},
    },

    bottle_cola = {
        label = {en = "Cola", no = "Cola"},
        image = 'bottle_cola.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle1',
        price = 2,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    bottle_junk = {
        label = {en = "Junk", no = "Junk"},
        image = 'bottle_junk.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle2',
        price = 2,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    bottle_orang = {
        label = {en = "Orang Tang", no = "Orang Tang"},
        image = 'bottle_orang.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle3',
        price = 2,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    bottle_tonic = {
        label = {en = "Tonic", no = "Tonic"},
        image = 'bottle_tonic.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle4',
        price = 2,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    bottle_water = {
        label = {en = "Water", no = "Vann"},
        image = 'bottle_water.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle5',
        price = 1,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 3,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    bottle_sprunk = {
        label = {en = "Sprunk", no = "Sprunk"},
        image = 'bottle_sprunk.png',
        description = '',
        qbWeight = 450,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_bottle6',
        price = 2,
        type = 'bottle',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.01, -0.035, -0.12, 0.0, 10.0, 0.0}},
        number = 25,
        dropWhenOver = true,
        canThrowAway = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'}},
    },

    can_cola = {
        label = {en = "Cola Can", no = "Cola Boks"},
        image = 'can_cola.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_cansoda1',
        price = 1,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_orang = {
        label = {en = "Orang Tang Can", no = "Orang Tang Boks"},
        image = 'can_orang.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_cansoda2',
        price = 1,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_junk = {
        label = {en = "Junk Can", no = "Junk Boks"},
        image = 'can_junk.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_cansoda3',
        price = 1,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_sprunk = {
        label = {en = "Sprunk Can", no = "Sprunk Boks"},
        image = 'can_sprunk.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_cansoda4',
        price = 1,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_logger = {
        label = {en = "Logger Can", no = "Logger Boks"},
        image = 'can_logger.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_canbeer1',
        price = 2,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        alcohol = 4,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_blarneys = {
        label = {en = "Blarneys Can", no = "Blarneys Boks"},
        image = 'can_blarneys.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_canbeer2',
        price = 2,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        alcohol = 4,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_hoplivion = {
        label = {en = "Hoplivion Can", no = "Hoplivion Boks"},
        image = 'can_hoplivion.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_canbeer3',
        price = 2,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        alcohol = 4,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    can_cerbeza = {
        label = {en = "Cerbeza Can", no = "Cerbeza Boks"},
        image = 'can_cerbeza.png',
        description = '',
        qbWeight = 368,
        esxWeight = 1,
        model = 'mxc_vend_prop_item_canbeer4',
        price = 2,
        type = 'drink',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.03, -0.04, 0.0, 0.0, 10.0, 0.0}},
        number = 12,
        alcohol = 4,
        dropWhenOver = true,
        water = 2,
        buttons = {
            {label = Config.Translation[Config.Language].drink, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
        },
        consume = {animation = {lib = 'amb@world_human_drinking@coffee@male@idle_a', anim = 'idle_a'}},
    },

    cigs_redwood = {
        label = {en = "Cigarettes: Redwood", no = "Sigaretter: Redwood"},
        image = 'cigs_redwood.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_redwood2 = {
        label = {en = "Cigarettes: Redwood2", no = "Sigaretter: Redwood2"},
        image = 'cigs_redwood2.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_debonaireb = {
        label = {en = "Cigarettes: Debonaire Blue", no = "Sigaretter: Debonaire Blå"},
        image = 'cigs_debonaireb.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_debonaireg = {
        label = {en = "Cigarettes: Debonaire Green", no = "Sigaretter: Debonaire Grønn"},
        image = 'cigs_debonaireg.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_cardiaque = {
        label = {en = "Cigarettes: Cardiaque", no = "Sigaretter: Cardiaque"},
        image = 'cigs_cardiaque.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_69brand = {
        label = {en = "Cigarettes: 69Brand", no = "Sigaretter: 69Brand"},
        image = 'cigs_69brand.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_cok = {
        label = {en = "Cigarettes: CoK", no = "Sigaretter: CoK"},
        image = 'cigs_cok.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 3,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

    cigs_estancia = {
        label = {en = "Cigars: Estancia", no = "Sigarer: Estancia"},
        image = 'cigs_estancia.png',
        description = '',
        qbWeight = 20,
        esxWeight = 1,
        model = 'prop_cs_ciggy_01b',
        price = 5,
        type = 'cigarette',
        actionSet = 'extra',
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'},
        attach = {bone = 26612, placement = {0.05, -0.03, 0.003, 0.0, 20.0, -90.0}},
        number = 35,
        antistress = 0.5,
        dropWhenOver = true,
        buttons = {
            {label = Config.Translation[Config.Language].smoke, button = 'left_mouse', action = 'consume'},
            {label = Config.Translation[Config.Language].give,  button = 'q_key',      action = 'give'},
            {label = Config.Translation[Config.Language].drop,  button = 'g_key',      action = 'drop'},
        },
        consume = {animation = {lib = 'amb@world_human_aa_smoke@male@idle_a', anim = 'idle_c'}},
    },

-- Uncomment this if you want to use the kettle to make coffee.
--[[
    w_kettle = {
        label = {en = "Kettle", ru = "Чайник", de = "Wasserkocher", fr = "Bouilloire"},
        itemlist_ignore = true,
        qbWeight = 1000,
        esxWeight = 1, 
        model = 'xm_prop_x17_coffee_jug',
        price = 3, 
        type = 'bottle', 
        hold = {lib = 'anim@amb@casino@hangout@ped_male@stand_withdrink@01a@base', anim = 'base'}, 
        attach = {bone = 26612, placement = {0.03, -0.047, -0.05, -10.0, 15.0, 0.0}},
        number = 35,
        dropWhenOver = true,
        buttons = {
            {
                label = Config.Translation[Config.Language].drink,
                button = 'left_mouse',
                action = 'consume'
            },
            {
                label = Config.Translation[Config.Language].pour,
                button = 'tilda',
                action = 'pour',
            },
            {
                label = Config.Translation[Config.Language].give,
                button = 'q_key',
                action = 'give'
            },
            {
                label = Config.Translation[Config.Language].drop,
                button = 'g_key',
                action = 'drop'
            },

        },

        consume = {
            animation = {lib = 'mp_player_intdrink', anim = 'loop_bottle'},
        }, 
        pour = {
            item = 'w_coffeecup',
            model = 'p_amb_coffeecup_01',
            b_attach = {bone = 58868, placement = {0.05, 0.071, 0.05, -10.0, 15.0, 0.0}},
            g_attach = {bone = 26612, placement = {0.03, -0.08, -0.05, -10.0, 15.0, 0.0}},
            bar_b_attach = {bone = 58868, placement = {0.05, 0.030, -0.08, 0.0, 0.0, 0.0}}, 
            animation = {lib = 'safe@franklin@ig_11', anim = 'drinking_wine'},
            duration = 9000
        }
    },]]
}