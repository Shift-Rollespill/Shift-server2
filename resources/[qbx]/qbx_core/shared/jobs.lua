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
                bankAuth = true,
                isboss = true,
                payment = 4200
            },
            [11] = {
                name = 'Visepolitimester',
                bankAuth = true,
                isboss = true,
                payment = 4500
            },
            [12] = {
                name = 'Politimester',
                bankAuth = true,
                isboss = true,
                payment = 5100
            },
            [13] = {
                name = 'Ass. politidirektør',
                isboss = true,
                bankAuth = true,
                payment = 5350
            },
            [14] = {
                name = 'Politidirektør',
                isboss = true,
                bankAuth = true,
                payment = 5600
            },
            [15] = {
                name = 'Spesialenheten',
                isboss = true,
                payment = 5100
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
                name = 'Lærling 2',
                payment = 2200
            },
            [3] = {
                name = 'Ambulansearbeider',
                payment = 2750
            },
            [4] = {
                name = 'Paramedic',
                payment = 3000
            },
            [5] = {
                name = 'Legestudent',
                payment = 3200
            },
            [6] = {
                name = 'Lege',
                payment = 3400
            },
            [7] = {
                name = 'Overlege',
                payment = 3750
            },
            [8] = {
                name = 'Avdelingsleder',
                payment = 4000,
                bankAuth = true,
                isboss = true
            },
            [9] = {
                name = 'Helseinspektør',
                payment = 4250,
                isboss = true,
                bankAuth = true,
            },
            [10] = {
                name = 'Ass. helsedirektør',
                isboss = true,
                bankAuth = true,
                payment = 4500
            },
            [11] = {
                name = 'Helsedirektør',
                bankAuth = true,
                isboss = true,
                payment = 5000
            },
        },
	},
    ['catcafe'] = {
		label = 'UwU Kafé',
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
                bankAuth = true,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000 
            },
        },
	},
    ['burgershot'] = {
		label = 'Burgershot',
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
                bankAuth = true,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000 
            },
        },
	},
        ['casey'] = {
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
                bankAuth = true,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000 
            },
        },
	},
        ['taco'] = {
		label = 'Taco Farmer',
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
                bankAuth = true,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000 
            },
        },
	},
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
                name = 'Ass. butikksjef',
                isboss = true,
                payment = 2250 
            },
			[4] = { 
                name = 'Butikksjef',
                isboss = true,
                bankAuth = true,
                payment = 2500 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000 
            },
        },
	},
    ['vanilla'] = {
		label = 'Vanilla Unicorn',
		defaultDuty = true,
        offDutyPay = false,
		grades = {
            [0] = { 
                name = 'Lærling',
                payment = 750 
            },
			[1] = { 
                name = 'Ansatt',
                payment = 1250
            },
            [2] = { 
                name = 'Vakt',
                payment = 2250
            },
			[3] = { 
                name = 'Stripper',
                isboss = true,
                payment = 2750 
            },
			[4] = { 
                name = 'Dagligleder',
                isboss = true,
                bankAuth = true,
                payment = 3350 
            },
            [5] = { 
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3500 
            },
        },
	},

    ['realestate'] = {
		label = 'Behram’S',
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
                bankAuth = true,
				isboss = true,
                payment = 3000
            },
            [5] = {
                name = 'Sjef',
                bankAuth = true,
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
                payment = 1400
            },
            [1] = {
                name = 'Ansatt',
                payment = 1700
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2250
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 2500
             },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
        },
    },
    ['cardealer2'] = {
        label = 'Luxury Autos',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1400
            },
            [1] = {
                name = 'Ansatt',
                payment = 1700
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2250
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 2500
            },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
        },
    },
        ['outlaw'] = {
        label = 'Outlaw Motor',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1400
            },
            [1] = {
                name = 'Ansatt',
                payment = 1700
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2250
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 2500
             },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
        },
    },
        ['cardealer3'] = {
        label = 'Larry\'s Cars',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1400
            },
            [1] = {
                name = 'Ansatt',
                payment = 1700
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2250
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 2500
             },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
        },
    },
    ['mechanic'] = {
        label = 'Auto Exotic',
        type = 'exotic',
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
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 3600
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = true,
                payment = 4000
            },
        },
	},
    ['mechanic2'] = {
        label = 'Hayes Auto',
        type = 'hayes',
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
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 3600
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = true,
                payment = 4000
            },
        },
	},
    ['mechanic3'] = {
        label = 'Rex Diner & Auto',
        type = 'rexdinner',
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
                name = 'kokk',
                isboss = true,
                bankAuth = true,
                payment = 2800
            },
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 3600
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = true,
                payment = 4000
            },
        },
	},

        ['mechanic4'] = {
        label = 'Auto Repairs',
        type = 'Autorepairs',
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
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 3600
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = true,
                payment = 4000
            },
        },
	},

        ['raceauto'] = {
        label = 'Race & Auto',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1400
            },
            [1] = {
                name = 'Ansatt',
                payment = 1700
            },
            [2] = {
                name = 'Erfaren bilselger',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2250
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 2500
            },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
        },
    },
    ['lienlink'] = {
        label = 'Lien Link',
        type = 'lienlink',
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
                payment = 2800
            },
			[4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 3600
            },
			[5] = {
                name = 'Eier',
				isboss = true,
                bankAuth = true,
                payment = 4000
            },
        },
	},

    ['news'] = {
        label = 'Oslo live',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Lærling',
                payment = 1000
            },
            [1] = {
                name = 'Jornalist',
                payment = 1500
            },
            [2] = {
                name = 'Erfaren Ansatt',
                payment = 2000
            },
            [3] = {
                name = 'Daglig leder',
                isboss = true,
                payment = 2500
            },
            [4] = {
                name = 'Sjef',
                isboss = true,
                bankAuth = true,
                payment = 3000
             },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 3500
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
		label = 'Bredesen Advokatbyrå',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Lærling',
                payment = 750
            },
            [1] = {
                name = 'Advokat',
                payment = 1000
            },
            [2] = {
                name = 'Advokatfullmektig',
                payment = 1250
            },
            [3] = {
                name = 'Ass. daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2000
            },
            [4] = {
                name = 'Daglig leder',
                isboss = true,
                bankAuth = true,
                payment = 2700
            },
            [5] = {
                name = 'Eier',
                isboss = true,
                bankAuth = true,
                payment = 2900
            },
        },
	},
}
