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

Config.LicenseDescriptions = {
    id_card = "Et offisielt ID-kort som bekrefter din identitet.",
    weaponlicense = "En lisens for å bære våpen lovlig.",
    lawyerpass = "En spesialtillatelse for advokater som praktiserer loven."
}

Config.BossAccess = {
    job = "police"
}

Config.Terminals = {
    {
        coords = vec3(-590.94, -635.94, 33.37),
        prop = "prop_laptop_01a",
        heading = 155.45,
        label = "Terminalen"
    }
}

Config.Peds = {
    {
        model = 's_m_y_cop_01',
        coords = vec4(-585.98, -615.25, 32.56, 92.44),
        camOffset = vec3(-0.6, -0.4, 0.6),
        locationId = 'sentrum stasjon',
        label = "Snakk med Stian",
        introText = "Velkommen til politiet. Hva gjelder henvendelsen?"
    }
}
