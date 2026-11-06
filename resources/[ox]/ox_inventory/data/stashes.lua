return {
	{
		coords = vector3(-557.9, -632.63, 32.56),
		target = {
			loc = vector3(-557.9, -632.63, 32.56),
			length = 1,
			width = 4.6,
			heading = 270,
  minZ = 31.16,
  maxZ = 35.16,
			label = 'Åpne personlig lager'
		},
		name = 'policelocker',
		label = 'Personlig lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = shared.police
	},
	-- MRPD (NoPixel 4): samme personlige skap som over, to steder i stasjonen
	{
		coords = vec3(483.36, -1008.47, 30.69),
		target = { loc = vec3(483.36, -1008.47, 30.69), length = 1.2, width = 1.2, heading = 0, minZ = 29.69, maxZ = 32.19, label = 'Åpne personlig lager' },
		name = 'policelocker',
		label = 'Personlig lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = shared.police
	},
	{
		coords = vec3(473.14, -994.74, 30.69),
		target = { loc = vec3(473.14, -994.74, 30.69), length = 1.2, width = 1.2, heading = 0, minZ = 29.69, maxZ = 32.19, label = 'Åpne personlig lager' },
		name = 'policelocker',
		label = 'Personlig lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = shared.police
	},
-- 	{
-- 		coords = vec3(844.98, -1286.56, 28.24),
-- 		target = {
-- 			loc = vec3(844.98, -1286.56, 28.24),
-- 			length = 2.0,
-- 			width = 0.2,
-- 			heading = 1,
--   minZ = 25.24,
--   maxZ = 29.24,
-- 			label = 'Åpne personlig lager'
-- 		},
-- 		name = 'policelocker',
-- 		label = 'Personlig lager',
-- 		owner = true,
-- 		slots = 70,
-- 		weight = 70000,
-- 		groups = {['kripos'] = 0}
-- 	},

	{
		coords = vec3(320.19, -601.46, 43.26),
		target = {
			loc = vec3(320.19, -601.46, 43.26),
			length = 0.4,
			width = 1.0,
			heading = 160,
			minZ = 40.36,
            maxZ = 44.36,
			label = 'Personlig lager'
		},
		name = 'emslocker',
		label = 'Personal Lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = {['ambulance'] = 0}
	},
	-- Burgershot
{
	coords = vec3(-1187.69, -896.99, 13.8),
	target = {
		loc = vec3(-1187.69, -896.99, 13.8),
		length = 1.6,
		width = 0.8,
		heading = 305,
		minZ = 11.0,
		maxZ = 15.0,
		label = 'Hylle'
	},
	name = 'Burgershot',
	label = 'Hylle - Burgershot',
	owner = false,
	slots = 80,
	weight = 80000,
	groups = {['burgershot'] = 0}
},
{
	coords = vec3(-1191.12, -903.73, 13.8),
	target = {
		loc = vec3(-1191.12, -903.73, 13.8),
		length = 1.0,
		width = 1.4,
		heading = 125,
		minZ = 11.0,
		maxZ = 15.0,
		label = 'Hylle'
	},
	name = 'Burgershot2',
	label = 'Hylle 2 - Burgershot',
	owner = false,
	slots = 80,
	weight = 80000,
	groups = {['burgershot'] = 0}
},
{
	coords = vec3(-1183.46, -900.64, 13.8),
	target = {
		loc = vec3(-1183.46, -900.64, 13.8),
		length = 0.2,
		width = 2.6,
		heading = 212.85,
  minZ = 10.6,
  maxZ = 15.0,
		label = 'Matlager'
	},
	name = 'Burgershot3',
	label = 'Matlager - Burgershot',
	owner = false,
	slots = 80,
	weight = 800000,
	groups = {['burgershot'] = 0}
},

-- Burgershot
{
	coords = vec3(-1188.52, -894.26, 13.8),
	target = {
		loc = vec3(-1188.52, -894.26, 13.8),
		length = 0.5,
		width = 0.3,
		heading = 305,
		minZ = 10.0,
		maxZ = 14.0,
		label = 'Brett'
	},
	name = 'Burgershot4',
	label = 'Brett 1 - Burgershot',
	owner = false,
	slots = 5,
	weight = 10000,
},
{
	coords = vec3(-1189.58, -894.99, 13.8),
	target = {
		loc = vec3(-1189.58, -894.99, 13.8),
		length = 0.5,
		width = 0.3,
		heading = 305,
		minZ = 10.0,
		maxZ = 14.0,
		label = 'Brett'
	},
	name = 'Burgershot5',
	label = 'Brett 2 - Burgershot',
	owner = false,
	slots = 5,
	weight = 10000,
},


-- Taco

{
	coords = vec3(14.43, -1600.45, 27.39),
	target = {
		loc = vec3(14.43, -1600.45, 27.39),
		length = 0.5,
		width = 0.3,
		heading = 227.87,
  minZ = 25.44,
  maxZ = 29.44,
		label = 'Åpne taco Brett'
	},
	name = 'Brett',
	label = 'Brett',
	owner = false,
	slots = 5,
	weight = 50000,
},
{
	coords = vec3(12.62, -1602.32, 27.39),
	target = {
		loc = vec3(12.62, -1602.32, 27.39),
		length = 0.5,
		width = 0.3,
		heading = 227.87,
  minZ = 25.44,
  maxZ = 29.44,
		label = 'Åpne taco Brett'
	},
	name = 'Brett2',
	label = 'Brett',
	owner = true,
	slots = 5,
	weight = 50000,
},
{
	coords = vec3(13.82, -1596.31, 28.39),
	target = {
		loc = vec3(13.82, -1596.31, 28.39),
		length = 1.4,
		width = 5.5,
		heading = 49.63,
  minZ = 26.59,
  maxZ = 30.59,
		label = 'Åpne lagring'
	},
	name = 'Matlager',
	label = 'Matlager',
	owner = false,
	slots = 50,
	weight = 500000,
	groups = {['taco'] = 0}
},
--blackout mc
{
	coords = vec3(264.32, 3037.45, 43.15),
	target = {
		loc = vec3(264.32, 3037.45, 43.15),
		length = 0.8,
		width = 0.8,
		heading = 123.4,
  minZ = 25.32,
  maxZ = 29.32,
		label = 'Safe'
	},
	name = 'Safe2',
	label = 'Safe',
	owner = false,
	slots = 50,
	weight = 500000,
	groups = {['blackouts'] = 0},
},
{
	coords = vec3(275.7, 2985.26, 46.37),
	target = {
		loc = vec3(275.7, 2985.26, 46.37),
		length = 0.8,
		width = 0.8,
		heading = 123.4,
  minZ = 25.32,
  maxZ = 29.32,
		label = 'Safe sjef'
	},
	name = 'Safe_sjef',
	label = 'Safe sjef',
	owner = false,
	slots = 100,
	weight = 5000000,
	groups = {['blackouts'] = 6},
},


--JOKERS
{
	coords = vec3(-256.84, 6152.37, 35.71),
	target = {
		loc = vec3(-256.84, 6152.37, 35.71),
		length = 0.8,
		width = 0.8,
		heading = 123.4,
  minZ = 25.32,
  maxZ = 29.32,
		label = 'Safe'
	},
	name = 'Safe2',
	label = 'Safe',
	owner = false,
	slots = 50,
	weight = 500000,
	groups = {['jokers'] = 2},
},
{
	coords = vec3(-263.88, 6141.84, 35.71),
	target = {
		loc = vec3(-263.88, 6141.84, 35.71),
		length = 0.8,
		width = 0.8,
		heading = 123.4,
  minZ = 25.32,
  maxZ = 29.32,
		label = 'Safe'
	},
	name = 'safe',
	label = 'Safe',
	owner = false,
	slots = 50,
	weight = 5000,
	groups = {['jokers'] = 6},
},

-- Vanilla Unicorn
{
	coords = vec3(127.86, -1281.95, 29.27),
	target = {
		loc = vec3(127.86, -1281.95, 29.27),
		length = 0.8,
		width = 0.8,
		heading = 123.4,
  minZ = 25.32,
  maxZ = 29.32,
		label = 'Mat lager'
	},
	name = 'Mat lager',
	label = 'Mat lager',
	owner = false,
	slots = 50,
	weight = 500000,
	groups = {['vanilla'] = 0},
},

-- Rex diner
{
	coords = vec3(2529.24, 2583.22, 37.5),
	target = {
		loc = vec3(2529.24, 2583.22, 37.5),
		length = 0.4,
		width = 2.2,
		heading = 0.59,
  minZ = 35.9,
  maxZ = 39.9,
		label = 'Mat lager'
	},
	name = 'Mat lager',
	label = 'Mat lager',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['mechanic3'] = 0},
},

-- Rex auto	
{
	coords = vec3(2518.11, 2619.69, 36.43),
	target = {
		loc = vec3(2518.11, 2630.69, 36.43),
		length = 4.05,
		width = 1.0,
		heading = 92.52,
		minZ = 35.2,
		maxZ = 39.2,
		label = 'Mekanikkutstyr'
	},
	name = 'mekanikkutsyr',
	label = 'Mekanikkutsyr - Auto',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['mechanic3'] = 0}
},

-- Auto exotic
{
	coords = vec3(559.0, -171.55, 52.21),
	target = {
		loc = vec3(559.0, -171.55, 52.21),
		length = 0.8,
		width = 3.2,
		heading = 2.37,
  minZ = 51.46,
  maxZ = 55.46,
		label = 'Mekanikkutstyr'
	},
	name = 'mekanikkutsyr2',
	label = 'Mekanikkutsyr - Auto exotic',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['mechanic'] = 0}
},

-- Hayes auto

{
	coords = vec3(269.63, -1802.34, 25.85),
	target = {
		loc = vec3(269.63, -1802.34, 25.85),
		length = 2.6,
		width = 1,
		heading = 326.13,
  minZ = 26.05,
  maxZ = 27.85,
		label = 'Mekanikkutstyr'
	},
	name = 'mekanikkutsyr3',
	label = 'Mekanikkutsyr - Auto exotic',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['mechanic2'] = 0}
},

-- Auto repairs

{
	coords = vec3(1175.22, 2635.43, 37.83),
	target = {
		loc = vec3(1175.22, 2635.43, 37.83),
		length = 0.4,
		width = 1.4,
		heading = 180.81,
  minZ = 34.63,
  maxZ = 38.63,
		label = 'Mekanikkutstyr'
	},
	name = 'Mekanikkutsyr',
	label = 'Mekanikkutsyr - Auto repairs',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['mechanic3'] = 0}
}, 
{
	coords = vec3(-1519.59, -902.35, 10.18),
	target = {
		loc = vec3(-1519.59, -902.35, 10.18),
		length = 2.2,
		width = 0.2,
		heading = 46.61,
  minZ = 3.58,
  maxZ = 11.18,
		label = 'Matlager'
	},
	name = 'pizzathis',
	label = 'Matlager - Pizzathis',
	owner = false,
	slots = 80,
	weight = 800000,
	groups = {['pizzathis'] = 0}
},
-- Behrams Eindomsmegler
	{
		coords = vector3(81.43, -267.86, 48.2),
		target = {
			loc = vector3(81.43, -267.86, 47.2),
			length = 1,
			width = 1,
			heading = 340,
  minZ = 47.2,
  maxZ = 48.8,
			label = 'Åpne safe'
		},
		name = 'Safe',
		label = 'Safe',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = {['realestate'] = 0}
	},

-- race & auto
{
	coords = vec3(128.58, -3008.09, 6.04),
	target = {
		loc = vec3(128.58, -3008.09, 6.04),
		length = 1,
		width = 2.2,
		heading = 357.59,
  minZ = 4.84,
  maxZ = 8.84,
		label = 'Mekanikkutstyr'
	},
	name = 'race',
	label = 'Mekanikkutstyr - Race & auto',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['raceauto'] = 0}
},
 -- Tangen
{
	coords = vec3(-1790.7, 445.59, 132.37),
	target = {
		loc = vec3(-1790.7, 445.59, 132.37),
		length = 0.4,
		width = 1.6,
		heading = 173.94,
  minZ = 131.37,
  maxZ = 133.57,
		label = 'Stash'
	},
	name = 'tangen',
	label = 'Tangen - Stash',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['tangen'] = 4}
},

-- Unit k02
{
	coords = vec3(-1562.09, 7.66, 58.86),
	target = {
		loc = vec3(-1562.09, 7.66, 58.86),
		length = 2.6,
		width = 0.6,
		heading = 350,
  minZ = 56.26,
  maxZ = 60.26,
		label = 'Stash'
	},
	name = 'unitk02',
	label = 'Stash Ledere - Unit k02',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['unitk02'] = 0}

},
{
	coords = vec3(-1567.93, 19.23, 64.44),
	target = {
		loc = vec3(-1567.93, 19.23, 64.44),
		length = 0.6,
		width = 3.0,
		heading = 261,
  minZ = 62.04,
  maxZ = 66.04,
		label = 'Stash'
	},
	name = 'unitk02',
	label = 'Stash - Unit k02',
	owner = false,
	slots = 100,
	weight = 10000000,
	groups = {['unitk02'] = 0}

}
}
