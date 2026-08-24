["coffee"] = {
	label = "Coffee",
	weight = 1,
	stack = true,
	client = {
		status = { thirst = 200000 },
		anim = { dict = "mp_player_intdrink", clip = "loop_bottle" },
		prop = {
			model = 'v_res_mcofcup',
			bone = 18905,
			pos = vec3(0.14, 0.0, 0.07),
			rot = vec3(-119.7, -54.56, 7.22)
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
	label = "Chips: Salt & Sauce",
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
	label = "Chocolate: Meteorite",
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
	label = "Chocolate: Captain's Log",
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
	label = "Condom: Soth Lags",
	weight = 1,
	stack = true,
},
["candy_zebra"] = {
	label = "Candy: Zebrabar",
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
	label = "Candy: P's & Q's",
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
	label = "Medicine: Lax to the Max",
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
	label = "Medicine: AlcoPatch",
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
	label = "Medicine: Mollis",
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
	label = "Medicine: Betta",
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
	label = "Gum: Peppermint",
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
	label = "Gum: Cinnamon",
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
	label = "Gum: Spearmint",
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
	label = "Water",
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
	label = "Cola Can",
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
	label = "Orang Tang Can",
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
	label = "Junk Can",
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
	label = "Sprunk Can",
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
	label = "Logger Can",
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
	label = "Blarneys Can",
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
	label = "Hoplivion Can",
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
	label = "Cerbeza Can",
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
	label = "E-Vape Box",
	weight = 1,
	stack = true
},
["svapo_evape2_box"] = {
	label = "E-Vape 2 Box",
	weight = 1,
	stack = true
},
["svapo_smoke_box"] = {
	label = "Smoke Box",
	weight = 1,
	stack = true
},
["svapo_sumo_box"] = {
	label = "Sumo Box",
	weight = 1,
	stack = true
},
["svapo_vaporglow_box"] = {
	label = "Vaporglow Box",
	weight = 1,
	stack = true
},
["cigs_redwood"] = {
	label = "Cigarettes: Redwood",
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
	label = "Cigarettes: Redwood2",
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
	label = "Cigarettes: Debonaire Blue",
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
	label = "Cigarettes: Debonaire Green",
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
	label = "Cigarettes: Cardiaque",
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
	label = "Cigarettes: 69Brand",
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
	label = "Cigarettes: CoK",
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
	label = "Cigars: Estancia",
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