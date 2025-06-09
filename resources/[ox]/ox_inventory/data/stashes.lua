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
}
