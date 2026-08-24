-- Marihuana: plantes hvor som helst på gyldig bakke (ikke faste flekker som
-- coca). Hann-/hunnfrø med bestøvning, full vann/næring/helse-simulering
-- (regnes ut når noen faktisk ser på/samhandler med planten - ingen løkke som
-- går gjennom alle planter på tvers av kartet).

Config.WeedGrowing = {
    femaleSeedItem = 'weed_seed',
    maleSeedItem = 'weed_seed_male',
    branchItem = 'weed_branch',

    -- Plassering
    searchRadius = 3.0,              -- hvor langt fra spilleren en ledig flekk letes etter
    minDistanceBetweenPlants = 3.0,  -- ingen to planter kan stå nærmere hverandre enn dette
    maxActivePlantsPerPlayer = 3,    -- hvor mange planter man kan ha i live samtidig
    validGroundMaterials = {
        `MATERIAL_GRASS`,
        `MATERIAL_GRASS_SHORT`,
        `MATERIAL_MUD`,
        `MATERIAL_MUD_SOFT`,
        `MATERIAL_DIRT`,
        `MATERIAL_DIRT_TRACK`,
        `MATERIAL_SAND_LOOSE`,
        `MATERIAL_SAND_COMPACT`,
    },

    -- Vekst: 4 stadier fordelt over totalGrowMinutes. untilPercent er hvor
    -- stor andel av total vekst som må være nådd før stadiet vises.
    totalGrowMinutes = 60,
    stages = {
        { model = `bkr_prop_weed_01_small_01a`, untilPercent = 25 },
        { model = `bkr_prop_weed_med_01a`,       untilPercent = 60 },
        { model = `bkr_prop_weed_lrg_01a`,       untilPercent = 90 },
        { model = `bkr_prop_weed_bud_01a`,       untilPercent = 100 }, -- moden, kan høstes
    },

    -- Vann/næring/helse. Regnes ut ut fra tid siden sist vannet/gjødslet,
    -- ikke en tikkende løkke. Helse "fanges opp" (regnes ferdig) neste gang
    -- noen samhandler med eller synker planten.
    waterDecayPerMinute = 0.5,
    waterThreshold = 40,
    nutritionDecayPerMinute = 0.3,
    nutritionThreshold = 40,
    healthCheckIntervalMinutes = 15, -- hvor ofte helseskade "tikker" når under terskel
    healthDecayPerTick = 12,
    waterDurationMs = 6000,
    fertilizeDurationMs = 6000,
    waterCanItem = 'water_can',       -- verktøy, forbrukes ikke
    fertilizerItem = 'fertilizer',    -- forbrukes per gjødsling

    -- Bestøvning: legg hannfrø i en voksende hunnplante. Gir noen frø
    -- tilbake ved høsting, men reduserer grenutbyttet (kvalitet ned).
    pollinationBonusSeeds = { min = 2, max = 4 },
    pollinationBranchPenaltyPercent = 25,

    yieldBranchesFemale = { min = 4, max = 7 },
    yieldSeedsMale = { min = 2, max = 4 }, -- utbytte av å høste en hannplante

    pickAnimScenario = 'PROP_HUMAN_PARKING_METER',
    plantDurationMs = 4000,
    harvestDurationMs = 8000,

    -- Hvor ofte klienten sjekker hvilke planter som er i nærheten (sekunder).
    proximitySyncSeconds = 15,
    proximityRadius = 60.0,
}

-- ---------------------------------------------------------------------------
-- Pakkebenk: hasj-bud (weed_branch) + tomme poser (empty_bag) -> weed_bag.
-- Ingen tørkesteg lenger - høstet bud brukes direkte på benken. Krever fysisk
-- oppmøte ved et av bordene, og at spilleren allerede har nok bud OG poser i
-- inventaret - ellers kan ikke benken i det hele tatt åpnes.
-- ---------------------------------------------------------------------------
Config.WeedBench = {
    stations = {
        vector4(0.0, 0.0, 0.0, 0.0), -- SETT INN KOORDINATER
    },
    radius = 1.5,
    propModel = `bkr_prop_weed_table_01a`,
    propModelOptions = {
        `bkr_prop_weed_table_01a`,
        `bkr_prop_weed_table_01b`,
    },
    bagPropModel = `bkr_prop_weed_bag_01a`,
    budPropModel = `bkr_prop_weed_bud_01b`,
    carryBoneId = 28422, -- SKEL_R_HAND

    budItem = 'weed_branch',
    budCountPerBag = 5,
    bagItem = 'empty_bag',
    bagCountPerBag = 1,
    outputItem = 'weed_bag',
    outputCount = 1,
}
