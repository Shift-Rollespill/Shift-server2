return {
	{
		coords = vec3(461.73, -1004.87, 30.69),
		target = {
			loc = vec3(461.73, -1004.87, 30.69),
			length = 4.2,
			width = 0.2,
			heading = 0,
  minZ = 27.69,
  maxZ = 31.69,
			label = 'Åpne personlig lager'
		},
		name = 'policelocker',
		label = 'Personlig lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = shared.police
	},
	{
		coords = vec3(844.98, -1286.56, 28.24),
		target = {
			loc = vec3(844.98, -1286.56, 28.24),
			length = 2.0,
			width = 0.2,
			heading = 1,
  minZ = 25.24,
  maxZ = 29.24,
			label = 'Åpne personlig lager'
		},
		name = 'policelocker',
		label = 'Personlig lager',
		owner = true,
		slots = 70,
		weight = 70000,
		groups = {['kripos'] = 0}
	},

	{
		coords = vec3(301.3, -600.23, 43.28),
		target = {
			loc = vec3(301.82, -600.99, 43.29),
			length = 0.6,
			width = 1.8,
			heading = 340,
			minZ = 43.34,
			maxZ = 44.74,
			label = 'Open personal locker'
		},
		name = 'emslocker',
		label = 'Personal Locker',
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
	weight = 800000,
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
	name = 'Burgershot',
	label = 'Hylle 2 - Burgershot',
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
	name = 'Burgershot',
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
	name = 'Burgershot',
	label = 'Brett 2 - Burgershot',
	owner = false,
	slots = 5,
	weight = 10000,
},
}
