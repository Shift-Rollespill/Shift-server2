Config = {}

Config.LicensePrices = {      
    id_card = 1500,              
    weaponlicense = 10000,
    lawyerpass = 2000,       
}

Config.AllowedPaymentMethods = {
    "cash",   
    "bank"    
}

Config.LicenseLabels = {
    id_card = "ID-kort",
    weaponlicense = "Våpenlisens",
    lawyerpass = "Advokatlisens"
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
