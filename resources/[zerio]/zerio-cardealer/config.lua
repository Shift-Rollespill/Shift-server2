Config = {}

Config.Locale = "en"

Config.LoopIdleWait = 1000

Config.OrderTime = 10 -- seconds
Config.TestDriveTime = 5 -- seconds

-- playermoney - Pays through the players bank account
-- society - Pays through the businesses money, have a look at Config.JobScript
Config.PaymentType = "society"

Config.PayEmployeesPercentage = 0.07

Config.PlateFirstString = 4
Config.PlateLastString = 4
Config.PlateUseSpace = false

Config.TextShowCase = false

-- Max distance for players to show up in the testdrive list, -1 to disable distance check
Config.MaxDistanceForTestDrive = 25

-- Max distance for playersToBroadcastTo to show up in the vehicle sale list, -1 to disable distance check
Config.MaxDistanceForSale = 25

-- Only important if Config.PaymentType is set to "society"
-- Valid values: qb-management, qb-banking, qb-bossmenu, renewedbanking, 710-management, fd_banking or okokBanking
Config.JobScript = "renewedbanking"

-- main character identifier
Config.WhitelistedForAdminMenu = {
	"license:303b012167c575f588807c0e0d16a19009d1fbc2",
	"license2:1158812b33708f15ed2a0afa26752c0b560c0328",
	"license2:8cb9a6b9c906507e313bfff33674e96db737edde"
	
}

-- If set to true it will be possible for employees to give out discounts for cars.
Config.AllowDiscount = true

-- normal -> Will use a normal floating help text etc
-- target -> Will use a target system (make sure Config.TargetScript is valid)
-- proximity -> Will use zerio-proximityprompts
-- custom -> Will open the menu open the client event "zerio-cardealer:client:openMenu" being triggered. The event takes 1 argument, which is the index of the dealership (from Config.Positions)
Config.OpenType = "target"
Config.TargetScript = "ox_target"      -- ox_target, qb-target, qtarget -> ONLY NEEDED IF USING TARGET <-
Config.TargetPed = "a_m_y_business_02" -- Ped used in jobless dealerships -> ONLY NEEDED IF USING TARGET <-

-- If set to true, players will be warped into their purchased vehicles
Config.WarpPlayerIntoVehicle = false

Config.Positions = {
	{
		position = vec4(-1029.18, -1358.97, 10.57, 89.87),
		vehiclespawn = vec4(-1031.12, -1404.17, 4.9, 163.02),
		duty = vec4(-1029.08, -1359.16, 10.71, 93.29),
		job = "cardealer", -- Same as "cardealer" in the database tables.
		label = "PDM",

		showcase = {
			{
				menu = vec4(-1043.37, -1362.41, 6.91, 167.31),
				vehicle = vec4(-1047.83, -1369.67, 4.9, 36.68),
			},
			{
				menu = vec4(-1046.49, -1361.71, 6.91, 167.27),
				vehicle = vec4(-1046.1, -1364.74, 4.9, 32.66),
			},

		},

		catalogues = { vec4(-1036.42, -1373.27, 5.16, 223.57) },

		testdrive = {
			{
				menu = vec4(-1039.24, -1385.15, 6.08, 162.06),
				vehicle = vec4(-1031.12, -1404.17, 4.9, 163.02),
			},
		},

		blip = {
			position = vec3(-1033.21, -1371.9, 6.62),
			sprite = 326,
			color = 3,
			scale = 0.7,

			disabled = false,
		},

		marker = {
			sprite = 27,
			color = { 255, 255, 255, 255 },
			scale = 0.8,
			offsets = { 0.0, 0.0, -0.975 },
			rotate = true,

			disabled = false,
		},

		dists = { marker = 5.0, helptext = 2.0, usage = 1.25, showcase = 3.0 },

		helpTextDisabled = false,

		categories = {
			{ name = "Kjoretoy",  label = "Kjoretoy",   image = "sports.png" },
			{ name = "sports",  label = "Sport Cars",   image = "sports.png" },
			{ name = "offroad", label = "Offroad Cars", image = "offroad.png" },
			-- {
			-- 	name = "motorcycles",
			-- 	label = "Motorcycles",
			-- 	image = "motorcycles.png",
			-- },
			{ name = "compacts",       label = "Compact Cars", image = "compacts.png" },
			{ name = "coupes",         label = "Coupes",       image = "compacts.png" },
			{ name = "sedans",         label = "Offroad Cars", image = "sedan.png" },
			-- { name = "sportsclassics", label = "Boats",        image = "boats.png" },
			{ name = "vans",           label = "Trucks",       image = "truck.png" },
			-- { name = "cycles",         label = "Cycles",       image = "motorcycles.png" },
			{ name = "suvs",           label = "SUV Cars",     image = "suv.png" },
			{ name = "muscle",         label = "SUV Cars",     image = "suv.png" },
			-- { name = "super",          label = "Planes",       image = "compacts.png" },
		},
	},
	{
		position = vector4(-804.49, -206.21, 37.25, 51.07),
		vehiclespawn = vector4(-772.94, -235.37, 36.73, 205.46),
		duty = vec4(-805.13, -206.66, 36.47, 38.86),
		job = "cardealer2", -- Same as "cardealer" in the database tables.
		label = "Luxury Autos",

		showcase = {
			{
				menu = vector4(-793.93, -226.95, 37.25, 296.76),
				vehicle = vector4(-795.08, -229.17, 36.76, 91.43),
			},
			{
				menu = vector4(-790.22, -233.36, 37.25, 131.39),
				vehicle = vector4(-791.45, -235.81, 36.76, 92.97),
			},
			{
				menu = vector4(-786.18, -240.35, 37.25, 133.44),
				vehicle = vector4(-787.46, -243.06, 36.77, 95.77),
			},
			{
				menu = vec4(-801.09, -216.94, 37.25, 62.07),
				vehicle = vec4(-803.58, -215.15, 36.76, 83.78),
			},
			{
				menu = vec4(-793.19, -211.22, 37.25, 8.78),
				vehicle = vec4(-794.62, -208.78, 36.76, 151.85),
			},
			{
				menu = vec4(-793.43, -221.46, 37.25, 215.72),
				vehicle = vec4(-793.97, -218.69, 36.76, 252.79),
			},
			{
				menu = vec4(-788.61, -224.68, 37.25, 277.56),
				vehicle = vec4(-785.78, -223.9, 36.77, 55.37),
			},
		},

		catalogues = { vector4(-780.36, -238.32, 36.7, 318.05) },

		testdrive = {
			{
				menu = vec4(-798.09, -220.8, 37.24, 109.3),
				vehicle = vector4(-772.94, -235.37, 36.73, 205.46),
			},
		},

		blip = {
			position = vector3(-791.68, -224.63, 37.25),
			sprite = 326,
			color = 3,
			scale = 0.7,

			disabled = false,
		},

		marker = {
			sprite = 27,
			color = { 255, 255, 255, 255 },
			scale = 0.8,
			offsets = { 0.0, 0.0, -0.975 },
			rotate = true,

			disabled = false,
		},

		dists = { marker = 5.0, helptext = 2.0, usage = 1.25, showcase = 3.0 },

		helpTextDisabled = false,

		categories = {
			{ name = "sport",   label = "Sport Cars",   image = "sports.png" },
			{ name = "offroad", label = "Offroad Cars", image = "offroad.png" },
			{
				name = "motorcycles",
				label = "Motorcycles",
				image = "motorcycles.png",
			},
			{ name = "compact", label = "Compact Cars", image = "compacts.png" },
			{ name = "sedan",   label = "Offroad Cars", image = "sedan.png" },
			{ name = "boat",    label = "Boats",        image = "boats.png" },
			{ name = "truck",   label = "Trucks",       image = "truck.png" },
			{ name = "suv",     label = "SUV Cars",     image = "suv.png" },
			{ name = "plane",   label = "Planes",       image = "plane.png" },

		},
	},
}

Config.Events = {
	PlayerLoaded = "QBCore:Client:OnPlayerLoaded",
	JobChange = "QBCore:Client:OnJobUpdate",
	DutyChange = "QBCore:Player:SetPlayerData",
	Notify = "QBCore:Notify",
}
