-- Marihuana: plantes hvor som helst på gyldig bakke (ikke faste flekker som
-- coca). Hann-/hunnfrø med bestøvning, full vann/næring/helse-simulering
-- (regnes ut når noen faktisk ser på/samhandler med planten - ingen løkke som
-- går gjennom alle planter på tvers av kartet).

Config.WeedGrowing = {
    femaleSeedItem = 'weed_seed',
    maleSeedItem = 'weed_seed_male',
    branchItem = 'weed_branch',

    -- Plassering - sikte-basert (kamera-raycast), samme mønster som
    -- ps-weedplanting: bruker lib.raycast.cam (GetShapeTestResultIncludingMaterial),
    -- IKKE StartShapeTestRay rett ned. De to nativene har vist seg å levere
    -- materialHash i ulik representasjon på denne serveren.
    searchRadius = 3.0,              -- hvor langt fra spilleren en ledig flekk letes etter
    minDistanceBetweenPlants = 3.0,  -- ingen to planter kan stå nærmere hverandre enn dette
    rayCastDistance = 10.0,          -- hvor langt frem kamera-siktet sjekker bakken
    -- Flat justering, samme verdi og prinsipp som ps-weedplanting selv bruker
    -- for alle 5 stadiene. Faktisk vekststadie-propp bakke-forankres i
    -- TILLEGG via PlaceObjectOnGroundProperly ved spawn (se snapToGround i
    -- client/growing_weed.lua) som en ekte kollisjons-basert garanti.
    objectZOffset = -0.5,

    -- Ingen cap på antall planter en spiller kan ha samtidig. For å unngå at
    -- forlatte døde planter hoper seg opp (DB-rader + propper), rydder en
    -- periodisk server-tråd opp planter som har vært døde lenge OG som ingen
    -- er i nærheten av akkurat nå - se den periodiske løkken nederst i
    -- server/growing_weed.lua.
    abandonedCleanupIntervalMinutes = 30,  -- hvor ofte opprydderen sjekker
    abandonedCleanupAfterMinutes = 180,    -- hvor lenge en plante må ha vært død før den kan fjernes

    -- Godkjente bakke-hasher (fra lib.raycast.cam sin materialHash). Satt som
    -- et rent hash-sett (O(1) oppslag). Original liste er fra ps-weedplanting
    -- sin Config.GroundHashes (signerte int32-tall) - usignert variant
    -- (signert + 2^32) av hver er lagt inn i tillegg som sikkerhetsnett siden
    -- GetShapeTestResult (brukt et tidligere forsøk her) og
    -- GetShapeTestResultIncludingMaterial (brukt av lib.raycast.cam) ikke
    -- nødvendigvis er verifisert å returnere samme fortegn på denne serveren.
    groundHashes = {
        [1333033863] = true,
        [-1286696947] = true,
        [223086562] = true,
        [-1885547121] = true,
        [-461750719] = true,
        [951832588] = true,
        [-1942898710] = true,
        [510490462] = true,

        [-1286696947 + 4294967296] = true,
        [-1885547121 + 4294967296] = true,
        [-461750719 + 4294967296] = true,
        [-1942898710 + 4294967296] = true,

        -- Funnet via /weedbakke tidligere (fjell-/grussti), ukjent navn.
        [303362] = true,
        [342018] = true,
    },

    -- Vekst: 5 stadier fordelt over totalGrowMinutes, jevne 20%-terskler.
    -- untilPercent er hvor stor andel av total vekst som må være nådd før
    -- stadiet vises.
    totalGrowMinutes = 60,
    stages = {
        { model = `bkr_prop_weed_01_small_01b`, untilPercent = 20 },
        { model = `bkr_prop_weed_med_01a`,       untilPercent = 40 },
        { model = `bkr_prop_weed_med_01b`,       untilPercent = 60 },
        { model = `bkr_prop_weed_lrg_01a`,       untilPercent = 80 },
        { model = `bkr_prop_weed_lrg_01b`,       untilPercent = 100 }, -- moden, kan høstes
    },

    -- Vann/næring/helse. Regnes ut ut fra tid siden sist vannet/gjødslet,
    -- ikke en tikkende løkke. Helse "fanges opp" (regnes ferdig) neste gang
    -- noen samhandler med eller synker planten.
    --
    -- Justert opp fra 0.5/0.3 - med totalGrowMinutes=60 var det gamle tempoet
    -- så lavt at ÉN vanning/gjødsling ved planting holdt hele vekstsyklusen
    -- ut (120 min til terskel > 60 min total vekst). Nå kreves minst 2-3 av
    -- hver over en full syklus: (100-40)/2.5 = 24 min til terskel.
    waterDecayPerMinute = 2.5,
    waterThreshold = 40,
    nutritionDecayPerMinute = 2.5,
    nutritionThreshold = 40,
    healthCheckIntervalMinutes = 15, -- hvor ofte helseskade "tikker" når under terskel
    healthDecayPerTick = 12,
    waterDurationMs = 6000,
    fertilizeDurationMs = 6000,
    pollinateDurationMs = 6000,       -- egen verdi (gjenbrukte tidligere waterDurationMs ved en feil)
    waterCanItem = 'water_can',       -- verktøy med begrenset ladning, se WaterCan nedenfor
    fertilizerItem = 'fertilizer',    -- forbrukes per gjødsling

    -- Vannkanne: IKKE lenger stabelbar - hver kanne har sin egen ladning
    -- (metadata.charge, 0-100) i stedet for å være et uendelig gjenbrukbart
    -- verktøy. Hver vanning bruker chargePerUse av kannens EGEN ladning (ikke
    -- selve plantens vann-nivå, som fortsatt fylles opp til 100% som før).
    -- Tom kanne (0% ladning) blir liggende ubrukelig til den fylles opp igjen
    -- ved vann - ikke slettet automatisk.
    WaterCan = {
        chargePerUse = 4,       -- % av kannens EGEN ladning brukt per vanning (~25 vanninger pr. full kanne)
        fillDurationMs = 4000,  -- hvor lang tid det tar å fylle kanna ved vann
    },

    -- Bestøvning: legg hannfrø i en voksende hunnplante. Ingen straff lenger
    -- - øker utbyttet drastisk ved høsting i stedet. Frø tilbake er nå en
    -- sjanse (ikke garantert) ved høsting, ikke noe du får med det samme du
    -- bestøver.
    pollinationYieldBonusPercent = 80,  -- hvor mye mer bud en bestøvet plante gir ved høsting
    pollinationSeedReturnChance = 65,   -- % sjanse for frø tilbake ved høsting av en bestøvet plante
    pollinationBonusSeeds = { min = 1, max = 3 },

    yieldBranchesFemale = { min = 4, max = 7 },
    yieldSeedsMale = { min = 2, max = 4 }, -- utbytte av å høste en hannplante

    -- Tidlig høsting: mulig fra earlyHarvestPercent (80%) i stedet for å måtte
    -- vente til 100%. Utbyttet skaleres rett proporsjonalt med vekstprosenten
    -- på høstetidspunktet (growthPercent/100) - venter du til 100% får du alt.
    earlyHarvestPercent = 80,

    plantDurationMs = 4000,
    harvestDurationMs = 8000,
    clearDurationMs = 8500,
    harvestBudPropModel = `bkr_prop_weed_bud_02b`, -- vises festet på hånden mens man høster, som om man tar den av planten
    harvestCarryBoneId = 28422, -- SKEL_R_HAND

    -- Hvor ofte klienten sjekker hvilke planter som er i nærheten (sekunder).
    proximitySyncSeconds = 15,
    proximityRadius = 60.0,

    -- Ødelegg med lighter: planten tar IKKE fyr momentant - den brenner
    -- gradvis, blir så svidd (dead) i stedet for å slettes momentant - fjernes
    -- til slutt av samme opprydder som andre døde/forlatte planter. Synlig
    -- for ALLE spillere (ikke bare den som tente på), og KUN på den
    -- spesifikke planten som ble tent - ikke naboplanter.
    --
    -- Brenntiden er basert på PROPPENS STØRRELSE (vekststadiet) da den ble
    -- tent - lite stadie brenner fortere ferdig enn et stort/modent.
    -- Lineært interpolert mellom stadie 1 (burnMinMinutes) og siste stadie
    -- (burnMaxMinutes).
    burnMinMinutes = 1,
    burnMaxMinutes = 5,
    burnRampUpFraction = 0.3,        -- maks andel av brenntiden brukt på opptrapping av flammer
    burnCheckIntervalSeconds = 20,   -- hvor ofte serveren sjekker om noen branner er ferdige
    burnPtfxAsset = 'core',
    burnPtfxName = 'ent_ray_paleto_gas_flames', -- samme effekt ps-weedplanting selv bruker til å brenne ned et felt
}

-- ---------------------------------------------------------------------------
-- Pakkebenk: hasj-bud (weed_branch) + tomme poser (empty_bag) -> weed_bag.
-- Ingen tørkesteg lenger - høstet bud brukes direkte på benken. Krever fysisk
-- oppmøte ved et av bordene, og at spilleren allerede har nok bud OG poser i
-- inventaret - ellers kan ikke benken i det hele tatt åpnes.
-- ---------------------------------------------------------------------------
Config.WeedBench = {
    stations = {
        vector4(2473.475, 1603.628, 31.72, 178 ), -- SETT INN KOORDINATER
    },
    radius = 1.5,
    -- Custom-redigert modell (bruker fjernet deler i Blender + la til
    -- vekt/pottestabel-dekor direkte i mesh'en) - overstyrer den vanilla
    -- bkr_prop_weed_table_01a via resources/[qbx]/shift_props/stream. Samme
    -- navn, så INGEN andre steder som bruker det navnet (inkl. nolag_properties)
    -- trenger endring - de får automatisk denne versjonen også. Re-eksportert
    -- 2. gang etter en ugyldig fixup-feil på første forsøk.
    propModel = `bkr_prop_weed_table_01a`,
    propModelOptions = {
        `bkr_prop_weed_table_01a`,
        `bkr_prop_weed_table_01b`,
    },
    bagPropModel = `bkr_prop_weed_bag_01a`,
    budPropModel = `bkr_prop_weed_bud_01b`,
    filledBagPropModel = `xm3_prop_xm3_bag_weed_01a`, -- vises kort idet en pose blir full, før den byttes tilbake til en tom pose

    budItem = 'weed_branch',
    budCountPerBag = 5,
    bagItem = 'empty_bag',
    bagCountPerBag = 1,
    outputItem = 'weed_bag',
    outputCount = 1,

    -- Kamera-minispill: kamera rett ned over bordet, musepekeren drar
    -- fysiske bud-propper over bordflaten til posen. Kontinuerlig - fortsetter
    -- automatisk med nye bud/pose så lenge spilleren har nok av begge, helt
    -- til lageret er tomt eller [Esc] trykkes.
    camHeightAboveTable = 1.8,       -- meter over bordflaten
    camFov = 45.0,
    tableSurfaceZOffset = 0.95,      -- antatt bordflate-høyde over bordets egen origo
    tableRadius = 0.5,               -- hvor stort område på bordet buddene kan dras innenfor

    -- Bud-sonen er en FRITT TEGNET polygon (liste av lokale x/y-punkter,
    -- relativt til bordmodellens FAKTISKE geometriske senter - GetModelDimensions,
    -- IKKE bordets origo/0,0,0 direkte - roterer med bordets heading) - tegn
    -- den med /weedbenkeditor (venstreklikk = legg til punkt) i stedet for å
    -- taste inn tall. Trenger minst 3 punkter for å være gyldig - tom liste
    -- faller tilbake til en liten firkant rundt bordsenteret.
    -- Tegnet med /weedbenkeditor.
    budSpawnPolygon = {
        { x = -0.330, y = 0.026 },
        { x = -0.352, y = -0.444 },
        { x = 0.246, y = -0.461 },
        { x = 0.242, y = -0.012 },
        { x = -0.018, y = -0.003 },
    },
    -- Pose-posisjon og kamera-fokus er hvert sitt ENKELTPUNKT (samme lokale
    -- koordinatsystem) - sett med venstreklikk i hhv. "Pose"- og
    -- "Kamera"-modus i /weedbenkeditor.
    bagAreaOffset = { x = 0.410, y = -0.171 },
    camFocusOffset = { x = 0.0, y = 0.0 },
    pickupRadius = 0.15,             -- hvor nærme cursor-punktet må være en bud for å plukke den opp
    depositRadius = 0.2,             -- hvor nærme posen den holdte budden må slippes for å telle som lagt i
    filledBagFlashMs = 600,          -- hvor lenge "full pose"-modellen vises før den byttes tilbake
    camTransitionMs = 1200,          -- hvor lang tid selve kamera-overgangen inn/ut av bordvisningen tar
    -- Skjerm->bord-projeksjonen (rett-ned-kamera) er ikke testet i spillet -
    -- snu disse hvis budden beveger seg feil vei i forhold til musa.
    invertDragX = false,
    invertDragY = false,

    -- Dekor (vekt, pottestabel) er nå bakt inn direkte i den custom-redigerte
    -- bordmodellen (se propModel-kommentaren over) - ingen separate
    -- dekor-propper spawnes lenger av scriptet.
}
