Config = {}


Config.Debug = false

Config.Growing = {
    plots = {
        { id = 'coca_bush_1', coords = vector3(3356.909, 2707.116, 6.049) },
        { id = 'coca_bush_2', coords = vector3(3354.356, 2709.62, 6.25) },
        { id = 'coca_bush_3', coords = vector3(3350.823, 2712.171, 6.499) },
        { id = 'coca_bush_4', coords = vector3(3347.831, 2712.66, 6.547) },
        { id = 'coca_bush_5', coords = vector3(3351.502, 2695.396, 14.109) },
        { id = 'coca_bush_6', coords = vector3(3348.758, 2696.584, 14.158) },
        { id = 'coca_bush_7', coords = vector3(3347.107, 2698.032, 14.182) },
        { id = 'coca_bush_8', coords = vector3(3344.593, 2698.659, 13.853) },
    },

    youngAfterSeconds = 2.5 * 60,  -- ca 2,5 min 
    matureAfterSeconds = 5 * 60,   -- ca 5 min
    youngPropModel = `prop_weed_02`,
    maturePropModel = `prop_weed_01`,

    yieldPerHarvestYoung = 1, 
    yieldPerHarvestMature = { min = 4, max = 10 }, 

    requiredTool = 'trimming_scissors', 
    harvestRange = 6.0,             -- serveren krever at du står så nær busken
    minHarvestGapSeconds = 8,       -- minste tid mellom to plukk per spiller


    depleteChancePerPick = 0.5,
    depleteChanceMax = 0.95,

    pickDurationYoungMs = 15000,  
    pickDurationMatureMs = 35000, 
    pickAnimScenario = 'PROP_HUMAN_PARKING_METER', 

    skillCheckChance = 0.35, 
    skillCheck = {
        segmentSpeed = 90,
        targetZoneSize = 10,
        hitsRequired = 3,
        minimalMode = false,
    },
}


Config.Coke = {
    stations = {
        vector3(-332.908, -2447.280, 7.100),
        vector3(-331.118, -2445.188, 7.100),
        vector3(-329.672, -2443.418, 7.100),
    },
    radius = 1.5,
    leafItem = 'coke_leaf',
    leafCount = 100,
    bakingSodaItem = 'baking_soda',
    bakingSodaCount = 50,
    outputItem = 'coke',
    outputCount = 100, 
    durationMs = 30000,
}


Config.Packing = {
    bagItem = 'empty_bag',
    looseItem = 'coke',
    looseCountPerBag = 1,
    outputItem = 'coke_bag',
    outputCount = 1,
    durationMs = 4000,
}



Config.Press = {
    stations = {
        vector4(-324.817, -2437.008, 7.358, 141.455),
        vector4(-323.619, -2437.908, 7.358, 141.455),
    },
    radius = 1.5,
    propModel = `bkr_prop_coke_press_01b`,
    propModelOptions = {
        `bkr_prop_coke_press_01aa`,
        `bkr_prop_coke_press_01b`,
    },
    smallBrick = {
        inputItem = 'coke',
        inputCount = 100,
        outputItem = 'coke_brick_small',
        outputCount = 1,
        durationMs = 15000,
    },
    largeBrick = {
        inputItem = 'coke_brick_small',
        inputCount = 10,
        outputItem = 'coke_brick_large',
        outputCount = 1,
        durationMs = 25000,
    },
}
