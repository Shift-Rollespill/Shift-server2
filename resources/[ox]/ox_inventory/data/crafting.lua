return {
--[[	{
        name = 'debug_crafting',
		items = {
			{
				name = 'lockpick',
				ingredients = {
					scrapmetal = 5,
					WEAPON_HAMMER = 0.05
				},
				duration = 5000,
				count = 2,
			},
		},
		points = {
			vec3(-1147.083008, -2002.662109, 13.180260),
			vec3(-345.374969, -130.687088, 39.009613)
		},
		zones = {
			{
				coords = vec3(-1146.2, -2002.05, 13.2),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 315.0,
			},
			{
				coords = vec3(-346.1, -130.45, 39.0),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 70.0,
			},
		},
		blip = { id = 566, colour = 31, scale = 0.8 },
	},]]
	{
        name = 'Boosting',
		items = {
			{
				name = 'usb_boosting',
				ingredients = {
					usb_blo = 10,
					
				},
				duration = 9000,
				count = 1,
			},
		},
		points = {
			vec3(266.01, 2598.28, 44.83),
		},
		zones = {
			{
				coords = vec3(266.01, 2598.28, 44.83),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 315.0,
			},
		},
	},
	{
     name = 'Ran',
		items = {
			{
				name = 'c4_bomb',
				ingredients = {
					cable = 250,
					gunpowder = 550,
					
				},
				duration = 200000,
				count = 1,
			},
			{
				name = 'glass_cutter',
				ingredients = {
					money = 250000,
				},
				duration = 8000,
				count = 1,
			},
			{
				name = 'hack_usb',
				ingredients = {
					usb_blo = 50,
					money = 285000,
				},
				duration = 12000,
				count = 1,
			},
		},
		points = {
			vec3(1738.72, 3029.34, 63.15),
		},
		zones = {
			{
				coords = vec3(1738.72, 3029.34, 63.15),
				size = vec3(3.8, 1.05, 0.15),
				distance = 1.5,
				rotation = 315.0,
			},
		},
	},

		    {
        name = 'Våpencrafting',
        items = {
            {
                name = 'WEAPON_CERAMICPISTOL', -- Combat Pistol
                ingredients = {
                    weaponpart1 = 564,
					weaponpart2 = 374,
					iron = 193,
					combat_pistol_blueprint = 1,
					pistolmold = 0.34, -- moldet varer 3 crafts (1/3 forbruk per gang)
                },
                duration = 15000,
                count = 1,
            },
			{
				name = 'WEAPON_MACHINEPISTOL',
				ingredients = {
					weaponpart1 = 759,
					weaponpart2 = 592,
					iron = 366,
					machine_pistol_blueprint = 1,
					blueprint = 2,
					pistolmold = 0.34, -- moldet varer 3 crafts
				},
				duration = 20000,
				count = 1,
			},
			{
				name = 'WEAPON_COMPACTRIFLE',
				ingredients = {
					weaponpart1 = 1345,
					weaponpart2 = 965,
					iron = 355,
					compact_rifle_blueprint = 2,
					blueprint = 3,
					riflemold = 0.34, -- moldet varer 3 crafts
				},
				duration = 30000,
				count = 1,
			},
			{
				name = 'WEAPON_SAWNOFFSHOTGUN', -- Avsagd hagle
				ingredients = {
					weaponpart1 = 1500,
					weaponpart2 = 1100,
					iron = 400,
					bpdbshotgun = 4,
					blueprint = 2,
					shotgunmold = 0.34, -- moldet varer 3 crafts
				},
				duration = 35000,
				count = 1,
			},
			{
                name = 'burner_phone', -- fikser ødelagt telefon (shift_airdrop)
                ingredients = {
                    broken_phone = 1,
                    weaponpart2 = 15,
                    cable = 10,
                    plastic = 10,
                    copper = 5,
                },
                duration = 10000,
                count = 1,
            },
            {
                name = 'WEAPON_SNSPISTOL', -- startpistol: billig, ingen blueprint
                ingredients = {
                    weaponpart1 = 50,
                    weaponpart2 = 30,
                    iron = 30,
                },
                duration = 12000,
                count = 1,
            },
            {
                name = 'ammo-9',
                ingredients = {
                    steel = 183,
					copper = 153,
					gunpowder = 253,
					weaponpart1 = 126,
					-- blueprint = 1, -- fjern kommentar om ammo også skal kreve en vanlig blueprint
                },
                duration = 5000,
                count = 10,
            },
        },
        points = {
            vec3(850.38, -2502.23, 40.69)
        },
        zones = {
            {
	coords = vec3(850.35, -2502.15, 40.5),
	size = vec3(0.60000000000001, 1.65, 0.10000000000001),
	rotation = 358.0,
                distance = 1.5,
            },
        },
    },
}