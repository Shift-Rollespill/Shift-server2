---Job names must be lower case (top level table key)
---@type table<string, Job>
return {
    ['unemployed'] = {
        label = 'NAV',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Arbeidsledig',
                payment = 500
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
                payment = 1250
            },
			[1] = {
                name = 'Politibetjent 1',
                payment = 1700
            },
			[2] = {
                name = 'Politibetjent 2',
                payment = 2250
            },
			[3] = {
                name = 'Politibetjent 3',
                payment = 2700
            },
            [4] = {
                name = 'Politiførstebetjent',
                payment = 3000
            },
            [5] = {
                name = 'Politioverbetjent',
                payment = 3250
            },
            [6] = {
                name = 'Politistasjonssjef',
                isboss = true,
                payment = 3500
            },
            [7] = {
                name = 'Politifullmektig',
                payment = 3800
            },
            [8] = {
                name = 'Politiadvokat',
                payment = 2750
            },
            [9] = {
                name = 'Politiinspektør',
                isboss = true,
                payment = 4000
            },
            [10] = {
                name = 'Driftsenhetsleder',
                bankAuth = false,
                isboss = true,
                payment = 4200
            },
            [11] = {
                name = 'Visepolitimester',
                bankAuth = false,
                isboss = true,
                payment = 4500
            },
            [12] = {
                name = 'Politimester',
                bankAuth = false,
                isboss = true,
                payment = 5100
            },
            [13] = {
                name = 'Ass. politidirektør',
                isboss = true,
                bankAuth = false,
                payment = 5350
            },
            [14] = {
                name = 'Politidirektør',
                isboss = true,
                bankAuth = false,
                payment = 5600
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
                payment = 1200
            },
			[1] = {
                name = 'Lærling',
                payment = 1750
            },
            [2] = {
                name = 'Ambulansearbeider',
                payment = 2750
            },
            [3] = {
                name = 'Paramedic',
                payment = 3000
            },
            [4] = {
                name = 'Legestudent',
                payment = 3200
            },
            [5] = {
                name = 'Lege',
                payment = 3400
            },
            [6] = {
                name = 'Overlege',
                payment = 3750
            },
            [7] = {
                name = 'Avdelingsleder',
                payment = 4000,
                bankAuth = false,
                isboss = true
            },
            [8] = {
                name = 'Helseinspektør',
                payment = 4250,
                isboss = true,
                bankAuth = false,
            },
            [9] = {
                name = 'Ass. helsedirektør',
                isboss = true,
                bankAuth = false,
                payment = 4500
            },
            [10] = {
                name = 'Helsedirektør',
                bankAuth = false,
                isboss = true,
                payment = 5000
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
                name = 'Butikksjef',
                isboss = true,
                bankAuth = false,
                payment = 2700 
            },
            [4] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3200 
            },
        },
	},
    ['kebab'] = {
		label = 'Amir Kebab',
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
                name = 'Butikksjef',
                isboss = true,
                bankAuth = false,
                payment = 2700 
            },
            [4] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3200 
            },
        },
	},

    ['realestate'] = {
		label = 'Dynasty 8',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1500
            },
			[1] = {
                name = 'Selger',
                payment = 1800
            },
			[2] = {
                name = 'Salgsleder',
                payment = 2250
            },
			[3] = {
                name = 'Eiendomsmegler',
                payment = 2700
            },
			[4] = {
                name = 'Daglig leder',
                bankAuth = false,
				isboss = true,
                payment = 3000
            },
            [5] = {
                name = 'Sjef',
                bankAuth = false,
				isboss = true,
                payment = 3800
                 },
        },
	},
    ['cardealer'] = {
        label = 'PDM',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1450
            },
            [1] = {
                name = 'Ansatt',
                payment = 1900
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2370
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 2950
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3500
            },
        },
    },
        ['cardealer3'] = {
        label = 'Route 68 Auto Sales',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1450
            },
            [1] = {
                name = 'Ansatt',
                payment = 1900
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2370
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 2950
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3500
            },
        },
    },
    ['mechanic'] = {
        label = 'Auto bodyshop',
        type = 'bodyshop',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1575
            },
			[1] = {
                name = 'Mekaniker',
                payment = 2250
            },
			[2] = {
                name = 'Erfaren mekaniker',
                payment = 2800
            },
			[3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 3600
            },
			[4] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 4000
            },
        },
	},
    ['mechanic2'] = {
        label = 'Auto Repairs',
        type = 'auto',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1575
            },
			[1] = {
                name = 'Mekaniker',
                payment = 2250
            },
			[2] = {
                name = 'Erfaren mekaniker',
                payment = 2800
            },
			[3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 3600
            },
			[4] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 4000
            },
        },
	},
        ['postman'] = {
        label = 'Postman',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Postman',
                payment = 1000
            },
        },
    },

        ['lawyer'] = {
		label = 'Paragrafen Advokatbyrå',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1250
            },
            [1] = {
                name = 'Advokat',
                payment = 1800
            },
            [2] = {
                name = 'Advokatfullmektig',
                payment = 2250
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 2700
            },
            [4] = {
                name = 'Eier',
                isboss = true,
                bankAuth = false,
                payment = 3900
            },
        },
	},
        ['bergning'] = {
        label = 'Trygg Berging',
        type = 'bergning',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 1575
            },
			[1] = {
                name = 'Ansatt',
                payment = 2250
            },
			[2] = {
                name = 'Erfaren ansatt',
                payment = 2850
            },
            [3] = {
                name = 'Driftsleder',
                payment = 3270
            },
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = false,
                payment = 3400
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = false,
                payment = 4000
            },
        },
	},
}
