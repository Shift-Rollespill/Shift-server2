return {

    useQBCore = true,

	useTarget = true, -- true uses ox_target, false uses 3dtext
	targeticon = 'fa-solid fa-arrow-up-right-from-square', -- FontAwesome https://fontawesome.com/search?o=r&m=free
	
	text = '~g~[E] ~w~Bruk Heis', -- text for 3dtext
	viewdistance = 5.0, -- for 3dtext
	textSize = 0.35, -- 0.35 is standard

	journeytime = 2000, -- 1000 is 1 second
	animation = 'e atm', -- animation after selecting floor

	interactSound = 'doorbell', -- interact-sound/client/html/sounds

	elevators = {
		['Sentrum Politihus'] = {
			{
				floortitle = 'Level 0', 
				label = 'Hovedinngang og resepsjon.',				
				coords = vector3(-564.5, -632.28, 31.56), 
				heading = 358.82,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
			},
			{
				floortitle = 'Level U', 
				label = 'Garasje og arrest.',				
				coords = vector3(-564.64, -632.37, 26.47), 
				heading = 91.48,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
			},
			{
				floortitle = 'Level 1', 
				label = 'Kontorer og møterom.',				
				coords = vector3(-564.41, -632.55, 35.63), 
				heading = 91.48,
				joblock = { 
					["police"] = 0,
				},
				itemlock = nil,
			},
		},
		['Sykehus'] = {
            {
				floortitle = 'Level H', 
				label = 'Helikopterlandingsplass.',				
				coords = vector3(-302.32, -593.54, 46.98), 
				heading = 357.99,
				joblock = { 
					["police"] = 0,
                    ["ambulance"] = 0,
				},
				itemlock = nil,
			},
            {
				floortitle = 'Level 2', 
				label = 'Intensivavdeling og operasjonsrom.',				
				coords = vector3(-304.56, -590.72, 36.34), 
				heading = 38.2,
				joblock = nil,
				
				itemlock = nil,
			},
			{ 
				floortitle = 'Level 0', 
				label = 'Hovedinngang og resepsjon.',				
				coords = vector3(-304.49, -590.72, 31.78), 
				heading = 34.04,
				joblock = nil,
				
				itemlock = nil,
			},
			{
				floortitle = 'Level U ', 
				label = 'Garasje og krematorium',				
				coords = vector3(-295.02, -591.39, 26.78), 
				heading = 2.07,
				joblock = { 
					["police"] = 0,
                    ["ambulance"] = 0,
				},
				
				itemlock = nil,
			},
		},
				['Sykehus2'] = {
            {
				floortitle = 'Level H', 
				label = 'Helikopterlandingsplass.',				
				coords = vec3(-329.98, -611.38, 47.98), 
				heading = 357.99,
				joblock = { 
					["police"] = 0,
                    ["ambulance"] = 0,
				},
				itemlock = nil,
			},
            {
				floortitle = 'Level 2', 
				label = 'Intensivavdeling og operasjonsrom.',				
				coords = vec3(-331.75, -608.81, 37.34), 
				heading = 38.2,
				joblock = nil,
				
				itemlock = nil,
			},
			{ 
				floortitle = 'Level 0', 
				label = 'Hovedinngang og resepsjon.',				
				coords = vec3(-331.64, -608.97, 32.78), 
				heading = 33.67,
				joblock = nil,
				
				itemlock = nil,
			},
		},
	}
}
