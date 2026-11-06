Config = {}

Config.Debug = false

Config.Jobs = {
    police = 'police'
}

Config.Dispatch = {
    enabled = true,
    resource = 'ps-dispatch',
    export = 'mrpdmessage',
    cooldownMinutes = 5
}

Config.PaymentMethods = {
    { value = 'cash', label = 'Kontanter' },
    { value = 'bank', label = 'Kort' }
}

-- licenseKey uses the same metadata names as lb-tablet qbox licenses.lua.
Config.LicenseProducts = {
    {
        item = 'id_card',
        label = 'ID-kort',
        description = 'Et offisielt ID-kort som bekrefter identiteten din.',
        price = 1500,
        licenseKey = 'id',
        requireApproval = false,
        denyIfHasItem = true
    },
    {
        item = 'weaponlicense',
        label = 'Vapenlisens',
        description = 'Fysisk bevis pa godkjent vapentillatelse.',
        price = 10000,
        licenseKey = 'weapon',
        requireApproval = true,
        denyIfHasItem = true
    },
    {
        item = 'lawyerpass',
        label = 'Advokatbevilling',
        description = 'Fysisk bevis pa advokatbevilling.',
        price = 2000,
        licenseKey = 'lawyer',
        requireApproval = true,
        denyIfHasItem = true,
        enabled = true
    }
}

Config.Peds = {
    {
        id = 'sentrum_stasjon',
        model = 'hm_pablo',
        coords = vec4(451.393, -983.386, 30.689, 91.765),
        camOffset = vec3(-0.6, -0.4, 0.6),
        label = 'Snakk med Stian',
        targetDistance = 6.0, -- ox_target-rekkevidde (meter)
        title = 'Politiets resepsjon',
        intro = 'Hei, velkommen til politiets resepsjon, hva kan jeg hjelpe deg med?'
    }
}

-- Resepsjonsterminalen (anmeldelser og intervjutider) er en app i FruitOS:
-- legg 'resepsjon' til apps i et maskinoppsett i shift_fruitos/config.lua.

Config.Report = {
    maxList = 25,
    minReasonLength = 10,
    maxReasonLength = 1500,
    printerScene = {
        enabled = true,
        duration = 2500,
        animDict = 'missheistdockssetup1clipboard@base',
        animClip = 'base',
        prop = 'prop_notepad_01',
        propBone = 18905,
        propOffset = vec3(0.10, 0.02, 0.05),
        propRotation = vec3(10.0, 0.0, 0.0)
    }
}

Config.Audio = {
    enabled = false,
    -- Placeholder for later: add xsound/interact-sound/custom NUI files here.
    intro = 'police_reception_intro',
    report = 'police_reception_report',
    licenses = 'police_reception_licenses',
    interviews = 'police_reception_interviews'
}
