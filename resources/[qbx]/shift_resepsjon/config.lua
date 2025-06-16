Config = {}

Config.LicensePrices = {
    drivers_license = 2500,      
    id_card = 1500,              
    weapon_license = 10000       
}

Config.AllowedPaymentMethods = {
    "cash",   
    "bank"    
}

Config.LicenseLabels = {
    drivers_license = "Førerkort",
    id_card = "ID-kort",
    weapon_license = "Våpenlisens"
}

Config.BossAccess = {
    job = "police"
}

Config.Terminals = {
    {
        coords = vec3(445.35, -975.49, 31.48),
        prop = "prop_laptop_01a",
        heading = 4.26,
        label = "Terminalen"
    }
}

Config.Peds = {
    {
        model = 's_m_y_cop_01',
        coords = vec4(441.77, -983.02, 30.69, 106.26),
        camOffset = vec3(-0.6, -0.4, 0.6),
        locationId = 'sentrum stasjon',
        label = "Snakk med Stian",
        introText = "Velkommen til politiet. Hva gjelder henvendelsen?"
    }
}
