Config = {}

Config.Language = "en"

Config.MenuPosition = "left"
Config.MenuPositions = {
	right = {x = 1450, y = 80},
	left = {x = 0, y = 80}--{x = 0, y = 200}
}

Config.Translation = {
    en = {
        back = "Back",
        select = "Select",
        none = "Nothing",
        menu_header = "Elevator",
        menu_title = "CHOOSE FLOOR",
        notification = "Press ~INPUT_CONTEXT~ to use elevator",
        same_floor = "You're already on this floor"
    }
}

Config.Elevators = {
	{
		label = 'Pillbox: Sector A',
		floors = {
			{coords = vector4(329.54986572266,-567.99822998047,43.261310577393, 158.69), label = 'Floor 3'},
			{coords = vector4(314.47470092773,-562.09912109375,28.780282974243, 158.69), label = 'Floor 1'},
			{coords = vector4(322.62310791016,-572.92620849609,74.162544250488, 158.69), label = 'Floor 11'},									
		}
	},
	{
		label = 'Pillbox: Sector B',
		floors = {
			{coords = vector4(344.69702148438,-574.10638427734,43.261211395264, 158.69), label = 'Floor 3'},
			{coords = vector4(352.45660400391,-574.17767333984,28.780317306519, 158.69), label = 'Floor 1'},
			{coords = vector4(327.75451660156,-575.00543212891,74.162521362305, 187.69), label = 'Floor 11'},								
		}
	},

}

Config.ActivateRadius = 2.5
