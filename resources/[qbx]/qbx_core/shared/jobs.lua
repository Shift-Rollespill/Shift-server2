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
                payment = 250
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
                payment = 750
            },
			[1] = {
                name = 'Politibetjent 1',
                payment = 1000
            },
			[2] = {
                name = 'Politibetjent 2',
                payment = 1250
            },
			[3] = {
                name = 'Politibetjent 3',
                payment = 1500
            },
            [4] = {
                name = 'Politiførstebetjent',
                payment = 1750
            },
            [5] = {
                name = 'Politioverbetjent',
                payment = 2000
            },
            [6] = {
                name = 'Politistasjonssjef',
                isboss = true,
                payment = 2250
            },
            [7] = {
                name = 'Politifullmektig',
                payment = 2500
            },
            [8] = {
                name = 'Politiadvokat',
                payment = 2750
            },
            [9] = {
                name = 'Politiinspektør',
                isboss = true,
                payment = 2900
            },
            [10] = {
                name = 'Driftsenhetsleder',
                bankAuth = true,
                isboss = true,
                payment = 3000
            },
            [11] = {
                name = 'Visepolitimester',
                bankAuth = true,
                isboss = true,
                payment = 3100
            },
            [12] = {
                name = 'Politimester',
                bankAuth = true,
                isboss = true,
                payment = 3200
            },
            [13] = {
                name = 'Ass. politidirektør',
                isboss = true,
                bankAuth = true,
                payment = 3350
            },
            [14] = {
                name = 'Politidirektør',
                isboss = true,
                bankAuth = true,
                payment = 3400
            },
            [15] = {
                name = 'Spesialenheten',
                isboss = true,
                payment = 3200
            },
        },
    },
    -- ['bcso'] = {
    --     label = 'BCSO',
    --     type = 'leo',
    --     defaultDuty = true,
    --     offDutyPay = false,
    --     grades = {
    --         [0] = {
    --             name = 'Recruit',
    --             payment = 50
    --         },
    --         [1] = {
    --             name = 'Officer',
    --             payment = 75
    --         },
    --         [2] = {
    --             name = 'Sergeant',
    --             payment = 100
    --         },
    --         [3] = {
    --             name = 'Lieutenant',
    --             payment = 125
    --         },
    --         [4] = {
    --             name = 'Chief',
    --             isboss = true,
    --             bankAuth = true,
    --             payment = 150
    --         },
    --     },
    -- },
    -- ['sasp'] = {
    --     label = 'SASP',
    --     type = 'leo',
    --     defaultDuty = true,
    --     offDutyPay = false,
    --     grades = {
    --         [0] = {
    --             name = 'Recruit',
    --             payment = 50
    --         },
    --         [1] = {
    --             name = 'Officer',
    --             payment = 75
    --         },
    --         [2] = {
    --             name = 'Sergeant',
    --             payment = 100
    --         },
    --         [3] = {
    --             name = 'Lieutenant',
    --             payment = 125
    --         },
    --         [4] = {
    --             name = 'Chief',
    --             isboss = true,
    --             bankAuth = true,
    --             payment = 150
    --         },
    --     },
    -- },
    ['ambulance'] = {
        label = 'Helsevesenet',
        type = 'ems',
		defaultDuty = true,
		offDutyPay = false,
		grades = {
            [0] = {
                name = 'Student',
                payment = 1000
            },
			[1] = {
                name = 'Lærling',
                payment = 1250
            },
			[2] = {
                name = 'Lærling 2',
                payment = 1500
            },
            [3] = {
                name = 'Ambulansearbeider',
                payment = 1750
            },
            [4] = {
                name = 'Paramedic',
                payment = 2000
            },
            [5] = {
                name = 'Legestudent',
                payment = 2100
            },
            [6] = {
                name = 'Lege',
                payment = 2200
            },
            [7] = {
                name = 'Overlege',
                payment = 2350
            },
            [8] = {
                name = 'Avdelingsleder',
                payment = 2500,
                bankAuth = true,
                isboss = true
            },
            [9] = {
                name = 'Helseinspektør',
                payment = 2750,
                isboss = true,
                bankAuth = true,
            },
            [10] = {
                name = 'Ass. helsedirektør',
                isboss = true,
                bankAuth = true,
                payment = 3000
            },
            [11] = {
                name = 'Helsedirektør',
                bankAuth = true,
                isboss = true,
                payment = 3250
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
                payment = 1200
            },
			[1] = {
                name = 'Selger',
                payment = 1500
            },
			[2] = {
                name = 'Salgsleder',
                payment = 1750
            },
			[3] = {
                name = 'Eiendomsmegler',
                payment = 2000
            },
			[4] = {
                name = 'Daglig leder',
                bankAuth = true,
				isboss = true,
                payment = 2500
            },
            [5] = {
                name = 'Sjef',
                bankAuth = true,
				isboss = true,
                payment = 2800
            },
        },
	},
    ['taxi'] = {
        label = 'Taxi',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Driver',
                payment = 75
            },
            [2] = {
                name = 'Event Driver',
                payment = 100
            },
            [3] = {
                name = 'Sales',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['bus'] = {
        label = 'Bus',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['cardealer'] = {
        label = 'PDM',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Showroom Sales',
                payment = 75
            },
            [2] = {
                name = 'Business Sales',
                payment = 100
            },
            [3] = {
                name = 'Finance',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['cardealer2'] = {
        label = 'Luxury Autos',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Recruit',
                payment = 50
            },
            [1] = {
                name = 'Showroom Sales',
                payment = 75
            },
            [2] = {
                name = 'Business Sales',
                payment = 100
            },
            [3] = {
                name = 'Finance',
                payment = 125
            },
            [4] = {
                name = 'Manager',
                isboss = true,
                bankAuth = true,
                payment = 150
            },
        },
    },
    ['mechanic'] = {
        label = 'Auto Exotic',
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
    ['judge'] = {
        label = 'Honorary',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Judge',
                payment = 100
            },
        },
    },
    ['lawyer'] = {
        label = 'Law Firm',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Associate',
                payment = 50
            },
        },
    },
    ['reporter'] = {
        label = 'Reporter',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Journalist',
                payment = 50
            },
        },
    },
    ['trucker'] = {
        label = 'Trucker',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['tow'] = {
        label = 'Towing',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Driver',
                payment = 50
            },
        },
    },
    ['garbage'] = {
        label = 'Garbage',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Collector',
                payment = 50
            },
        },
    },
    ['vineyard'] = {
        label = 'Vineyard',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Picker',
                payment = 50
            },
        },
    },
    ['hotdog'] = {
        label = 'Hotdog',
        defaultDuty = true,
        offDutyPay = false,
        grades = {
            [0] = {
                name = 'Sales',
                payment = 50
            },
        },
    },
}
