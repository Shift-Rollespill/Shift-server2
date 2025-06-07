cfg = {}

cfg.ipl = {

	["facility1"] = {
		enable = true,
		ymap = "qnx_fib_milo_",
		name = "qnx_fib",
		coords = vector3(2517.181, -419.729, 94.581),
		color = false,
		colorSet = 1,
		ipl = {
			["2fbi_logo"] = true,
			["2mw_logo"] = false,
			["2g6_logo"] = false,
			["2iaa_logo"] = false,
			["2ch_logo"] = false,
			["2ns_logo"] = false,
		}
	},
	["facility2"] = {
		enable = true,
		ymap = "qnx_fib2_milo_",
		name = "qnx_fib2",
		coords = vector3(2515.880, -345.397, 94.092),
		color = false,
		colorSet = 1,
		ipl = {
			["fbi_logo"] = true,
			["mw_logo"] = false,
			["g6_logo"] = false,
			["iaa_logo"] = false,
			["ch_logo"] = false,
			["ns_logo"] = false,
		}
	},
	["fbi_logo"] = {
		enable = true,
		ymap = "street_logo_fib",
	},
	["mw_logo"] = {
		enable = false,
		ymap = "street_logo_nw",
	},
	["g6_logo"] = {
		enable = false,
		ymap = "street_logo_g6",
	},
	["iaa_logo"] = {
		enable = false,
		ymap = "street_logo_iaa",
	},
	["ch_logo"] = {
		enable = false,
		ymap = "street_logo_ch",
	},
	["ns_logo"] = {
		enable = false,
		ymap = "street_logo_ns",
	},
}

return cfg