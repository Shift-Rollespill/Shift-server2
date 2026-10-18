---Job names must be lower case (top level table key)
---@type table<string, Job>
-- Shift: payment er brutto lønn per lønning (qbx_core config money.paycheckTimeout = 30 min).
-- Lønna trekkes fra bedriftskontoen (shift_management/server/sv_economy.lua). Private bedrifter
-- har defaultDuty = false: bare de som stempler inn får lønn, ellers tømmer AFK-ansatte kontoen.
return {
    ['unemployed'] = {
        label = 'NAV',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Arbeidsledig',
                payment = 400
            },
        },
    },
    ['police'] = {
        label = 'Politiet',
        type = 'leo',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'PHS-student',
                payment = 1100
            },
			[1] = {
                name = 'Politibetjent 1',
                payment = 1300
            },
			[2] = {
                name = 'Politibetjent 2',
                payment = 1400
            },
			[3] = {
                name = 'Politibetjent 3',
                payment = 1500
            },
            [4] = {
                name = 'Politiførstebetjent',
                payment = 1650
            },
            [5] = {
                name = 'Politioverbetjent',
                payment = 1800
            },
            [6] = {
                name = 'Politistasjonssjef',
                isboss = true,
                payment = 2000
            },
            [7] = {
                name = 'Politifullmektig',
                payment = 1900
            },
            [8] = {
                name = 'Politiadvokat',
                payment = 2050
            },
            [9] = {
                name = 'Politiinspektør',
                isboss = true,
                payment = 2200
            },
            [10] = {
                name = 'Driftsenhetsleder',
                bankAuth = false,
                isboss = true,
                payment = 2350
            },
            [11] = {
                name = 'Visepolitimester',
                bankAuth = false,
                isboss = true,
                payment = 2500
            },
            [12] = {
                name = 'Politimester',
                bankAuth = false,
                isboss = true,
                payment = 2700
            },
            [13] = {
                name = 'Ass. politidirektør',
                isboss = true,
                bankAuth = false,
                payment = 2850
            },
            [14] = {
                name = 'Politidirektør',
                isboss = true,
                bankAuth = false,
                payment = 3000
            },
        },
    },
    ['ambulance'] = {
        label = 'Helsevesenet',
        type = 'ems',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Student',
                payment = 1100
            },
			[1] = {
                name = 'Lærling',
                payment = 1250
            },
            [2] = {
                name = 'Ambulansearbeider',
                payment = 1400
            },
            [3] = {
                name = 'Paramedic',
                payment = 1550
            },
            [4] = {
                name = 'Legestudent',
                payment = 1600
            },
            [5] = {
                name = 'Lege',
                payment = 1800
            },
            [6] = {
                name = 'Overlege',
                payment = 2050
            },
            [7] = {
                name = 'Avdelingsleder',
                payment = 2250,
                bankAuth = false,
                isboss = true
            },
            [8] = {
                name = 'Helseinspektør',
                payment = 2450,
                isboss = true,
                bankAuth = false,
            },
            [9] = {
                name = 'Ass. helsedirektør',
                isboss = true,
                bankAuth = false,
                payment = 2700
            },
            [10] = {
                name = 'Helsedirektør',
                bankAuth = false,
                isboss = true,
                payment = 3000
            },
        },
	},
--[[        ['casey'] = {
		label = 'Casey`s Diner',
		defaultDuty = true,
        offDutyPay = false,
		grades = {
            [0] = { 
                name = 'Lærling',
                payment = 1050 
            },
			[1] = { 
                name = 'Selger',
                payment = 1350
            },
			[2] = { 
                name = 'Dagligleder',
                isboss = true,
                payment = 1750 
            },
            [3] = { 
                name = 'Ass. butikksjef',
                isboss = true,
                payment = 2250 
            },
			[4] = { 
                name = 'Butikksjef',
                isboss = true,
                bankAuth = false,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3000 
            },
        },
	},]]
    ['pizzathis'] = {
		label = 'Pizzathis',
		defaultDuty = false,
        offDutyPay = false,
		grades = {
            [0] = { 
                name = 'Lærling',
                payment = 900 
            },
			[1] = { 
                name = 'Selger',
                payment = 1000
            },
			[2] = { 
                name = 'Dagligleder',
                isboss = true,
                payment = 1200 
            },
			[3] = { 
                name = 'Butikksjef',
                isboss = true,
                bankAuth = false,
                payment = 1500 
            },
            [4] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 1800 
            },
        },
	},
    ['kebab'] = {
		label = 'Amir Kebab',
		defaultDuty = false,
        offDutyPay = false,
		grades = {
            [0] = { 
                name = 'Lærling',
                payment = 900 
            },
			[1] = { 
                name = 'Selger',
                payment = 1000
            },
			[2] = { 
                name = 'Dagligleder',
                isboss = true,
                payment = 1200 
            },
			[3] = { 
                name = 'Butikksjef',
                isboss = true,
                bankAuth = false,
                payment = 1500 
            },
            [4] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 1800 
            },
        },
	},

    ['realestate'] = {
		label = 'Dynasty 8',
		defaultDuty = false,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 950
            },
			[1] = {
                name = 'Selger',
                payment = 1050
            },
			[2] = {
                name = 'Salgsleder',
                payment = 1250
            },
			[3] = {
                name = 'Eiendomsmegler',
                payment = 1450
            },
			[4] = {
                name = 'Daglig leder',
                bankAuth = false,
				isboss = true,
                payment = 1750
            },
            [5] = {
                name = 'Sjef',
                bankAuth = false,
				isboss = true,
                payment = 2100
                 },
        },
	},
    ['cardealer'] = {
        label = 'PDM',
        defaultDuty = false,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 900
            },
            [1] = {
                name = 'Ansatt',
                payment = 1050
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 1250
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1650
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 2000
            },
        },
    },
        ['cardealer3'] = {
        label = 'Route 68 Auto Sales',
        defaultDuty = false,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 900
            },
            [1] = {
                name = 'Ansatt',
                payment = 1050
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 1250
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1650
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 2000
            },
        },
    },
    ['mechanic'] = {
        label = 'Auto bodyshop',
        type = 'bodyshop',
		defaultDuty = false,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1000
            },
			[1] = {
                name = 'Mekaniker',
                payment = 1250
            },
			[2] = {
                name = 'Erfaren mekaniker',
                payment = 1500
            },
			[3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1850
            },
			[4] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 2200
            },
        },
	},
    ['mechanic2'] = {
        label = 'Auto Repairs',
        type = 'auto',
		defaultDuty = false,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1000
            },
			[1] = {
                name = 'Mekaniker',
                payment = 1250
            },
			[2] = {
                name = 'Erfaren mekaniker',
                payment = 1500
            },
			[3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1850
            },
			[4] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 2200
            },
        },
	},
        ['postman'] = {
        label = 'Postman',
        defaultDuty = false,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Postman',
                payment = 700
            },
        },
    },

        ['lawyer'] = {
		label = 'Paragrafen Advokatbyrå',
		defaultDuty = false,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 950
            },
            [1] = {
                name = 'Advokat',
                payment = 1200
            },
            [2] = {
                name = 'Advokatfullmektig',
                payment = 1400
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1800
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 2200
            },
        },
	},
        ['bergning'] = {
        label = 'Trygg Berging',
        type = 'bergning',
		defaultDuty = false,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1000
            },
			[1] = {
                name = 'Ansatt',
                payment = 1150
            },
			[2] = {
                name = 'Erfaren ansatt',
                payment = 1350
            },
            [3] = {
                name = 'Driftsleder',
                payment = 1550
            },
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 1800
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 2150
            },
        },
	},
}
