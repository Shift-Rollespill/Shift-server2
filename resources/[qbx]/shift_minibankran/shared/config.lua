--[[
    shift_minibankran - konfigurasjon

    Tallene under er målt bilde-for-bilde fra NoPixel-klippet ranet er kopiert
    fra: 3 trinn, ca. 7 sekunder per trinn, cyan #4FF2E4 på de fylte trinnene,
    "PRY OPEN" / "PICKUP" som verdens-prompt og "ROLLED CASH ADDED xN" når
    sedlene plukkes opp.

    Propene merket PLASSHOLDER er base-game-modeller som står inntil custom
    modeller finnes. Bytt dem her - ingenting annet må endres.
--]]

Config = {}

-- Slå på for målinger i konsollen og /mb*-kommandoene (se client/dev.lua).
Config.debug = false

-- /mbanim og /mbcrowbar: prøv animasjoner og brekkjern-plassering live.
-- Slå av når alt ser riktig ut.
Config.tuning = true

-- Minibankene som kan ranes. Samme liste som shift_banking Config.Atms.
Config.atmModels = {
    `prop_atm_01`,
    `prop_atm_02`,
    `prop_atm_03`,
    `prop_fleeca_atm`,
}

-- Verktøy som kreves for å starte. nil = ingen krav.
-- Brekkjern (ox_inventory: weapons.lua, "Brekkjern"). Brukes ikke opp.
Config.requiredItem = 'drill'
Config.consumeRequiredItem = false

-- ox_target-avstand på "DRILL OPP"/"PLUKK OPP"
Config.targetDistance = 1.6

-- "DRILL OPP" har sitt eget målpunkt ved SIDEN av minibanken, så det ikke
-- havner i samme punkt som "Åpne minibank" (shift_banking) og blir G.
Config.targetSide = {
    out = -0.14,    -- meter utenfor høyre kant av minibanken (negativ = innenfor kanten)
    forward = -0.07, -- meter ut fra fronten (negativ = inn i minibanken)
    height = 0.55,  -- høyde, andel av minibankens høyde (0 = bunn, 1 = topp)
    radius = 0.30,
}

Config.minigame = {
    -- 'tap'  = spam E for å fylle ringen (som "[E] TAP" i klippet)
    -- 'hold' = ringen fyller seg av seg selv så lenge du står i gang
    mode = 'tap',

    -- Antall streker under ringen. Klippet viser 3.
    stages = 3,

    -- Hvor lang tid ett trinn skal ta ved jevn tapping / i 'hold'-modus.
    -- Målt i klippet: 7,0 s per sveip, 3 trinn => ~21 s per minibank.
    stageSeconds = 7.0,

    -- 'tap': hvor mye ett E-trykk fyller ringen (0-1).
    -- stageSeconds / tapGain gir antall trykk: 7.0 / 0.055 => ~18 trykk.
    tapGain = 0.055,

    -- 'tap': hvor fort ringen renner tilbake hvis du slutter å trykke (per sekund).
    decayPerSecond = 0.085,

    -- Minste tid mellom to godkjente trykk (ms). Stopper autoclicker-spam.
    tapCooldownMs = 85,

    -- Hvor mye progresjon som mistes hvis du avbryter midt i et trinn.
    -- 1.0 = hele det påbegynte trinnet nullstilles (som i klippet).
    cancelStagePenalty = 1.0,
}

-- Plassering av ring-widgeten. Den tegnes verdenslåst på bakken foran
-- minibanken, akkurat som i klippet - ikke festet til spilleren.
Config.widget = {
    -- 'screen' = fast midt på skjermen. 'world' = står på bakken foran minibanken.
    mode = 'screen',
    -- Målt i klippet: ringsenteret står 49,7 % inn og 81,6 % ned.
    screenX = 0.497,
    screenY = 0.816,

    -- Målt fra minibankens FRONT. I klippet står ringen på bakken mellom
    -- spilleren og kamera, litt til høyre - ikke under føttene.
    forward = 1.25, -- meter ut fra fronten (spilleren står på 0.55)
    right = 0.50,   -- meter til høyre (sett fra spilleren)
    zOffset = 0.03, -- løftet litt over bakken
    -- Tegnestørrelse i piksler ved 1080p. Skaleres med oppløsningen, så
    -- ringen er 90 px i diameter på 1080p som i klippet, og like stor
    -- (relativt) på 1440p/4K.
    size = 144,
    -- Tegnes i denne gangen oppløsning og skaleres ned for glatte kanter.
    -- 2 er best (GTA filtrerer 2x2 piksler). 1 = av.
    supersample = 2,
    maxDistance = 14.0,
}

-- Pry-animasjonen. I klippet STÅR spilleren oppreist med hendene oppe mot
-- minibankens front (ikke på huk). Den gamle bum_wash-animasjonen var en
-- knestående vaskeanimasjon og så helt feil ut.
-- Hvis første dict ikke finnes, prøves fallback (vanlig minibank-bruk).
Config.anim = {
    -- Sekvensen, som i klippet:
    --   1) spilleren går bort og stiller seg ved KANTEN av minibanken
    --   2) tar fram brekkjernet (takeOut) - det dukker opp i hånda
    --   3) setter det i kanten og brekker (pry), med et kraftig rykk (jerk)
    --      hvert par sekund og hver gang et trinn blir ferdig
    --   4) legger det bort igjen (putAway)
    -- Alle dicts er basespill/mpheist. Finnes en ikke, brukes fallback.

    -- Hvor nærme fronten spilleren står (meter).
    standDistance = 0.55,
    -- Sideforskyvning fra midten av fronten, sett fra spilleren (meter).
    -- Negativ = til venstre, så brekkjernet går inn i kanten av minibanken.
    standSide = 0.0,

    takeOut = { dict = 'reaction@intimidation@1h', clip = 'intro', durationMs = 1100, attachAtMs = 450 },
    -- Stående, hendene framme i brysthøyde, små arbeidsbevegelser (samme som
    -- dirkeskript bruker på dører).
    pry = { dict = 'missheistfbisetup1', clip = 'unlock_loop_janitor', flag = 1 },
    -- Kraftig bryt med brekkjern (bilinnbrudd med makt).
    jerk = { dict = 'veh@break_in@0h@p_m_one@', clip = 'low_force_entry_ds', durationMs = 1400, everyMs = 3500 },
    putAway = { dict = 'reaction@intimidation@1h', clip = 'outro', durationMs = 900, detachAtMs = 500 },
    fallback = { dict = 'amb@prop_human_atm@male@idle_a', clip = 'idle_b', flag = 1 },

    -- Brekkjernet i høyre hånd. PH_R_Hand (28422) holder våpenmodeller
    -- slik de holdes i spillet, så null-offset peker det rett fram.
    prop = { model = `w_me_crowbar`, bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
}

Config.pickupAnim = {
    dict = 'pickup_object',
    clip = 'pickup_low',
    flag = 0,
    durationMs = 900,
}

Config.props = {
    -- Frontpanelet som løsner og havner på fortauet.
    -- 'draw' = tegnes i koden (client/visual.lua) i nøyaktig samme størrelse
    -- som fronten på minibanken, mørkt metall med ribber på baksiden som i
    -- klippet. Ingen base-game-prop ligner, så dette er standard.
    -- Sett til en modell (f.eks. `prop_elecbox_16`) for å bruke en prop i stedet.
    -- false = ingen panel faller ut (hullet i fronten blir likevel).
    panel = false,
    -- Dyttes inn i minibankens front for å fake den utgravde innmaten.
    -- nil = hopp over. PLASSHOLDER.
    inner = nil,
    -- Bytt hele minibanken til denne modellen når den er åpnet.
    -- nil = behold originalen. Her hører en custom "åpen minibank" hjemme.
    openModel = nil,
    -- Enkeltsedlene som sprutes ut av sluket. Funnet via forge.plebmasters.de:
    -- en flat 100-dollarseddel, samme som i klippet.
    note = `prop_cash_note_01`,
    -- Ekstra haug-prop under hver sedelklynge. I klippet ligger sedlene
    -- LØST og spredt utover bakken, ikke i tette hauger, så standard er nil.
    -- Sett til `bkr_cash_scatter_02` hvis du vil ha mer synlige hauger.
    pile = nil,
    -- Pengebunken som ligger igjen på bakken og plukkes opp (én per haug).
    stack = `h4_prop_h4_cash_stack_02a`,

    -- Hvor langt ut fra minibanken panelet lander (meter).
    panelLandDistance = 1.15,
    -- Høyden på utmatingssluket som andel av minibankens høyde (0-1).
    -- Posisjonen regnes ut fra modellens faktiske mål, så det virker på
    -- alle fire minibankmodellene. De gamle faste offsetene lå UNDER
    -- bakken på flere modeller, og da forsvant panel og sedler.
    dispenserHeight = 0.40,
}

-- Det åpne hullet og det tegnede panelet (client/visual.lua).
Config.visual = {
    -- Mørk, tom front når minibanken er åpnet: det klare tegnet på at den er
    -- ranet (Trello #129). Vises for alle til minibanken nullstilles.
    hole = true,
    fallMs = 650,           -- hvor lang tid panelet bruker på å falle
    panelThickness = 0.05,
    panelGap = 0.35,        -- meter fra veggen til panelets hengselkant på bakken
    panelRibs = 4,
    drawDistance = 30.0,    -- Ytelse: var 45; hullet er bare et par piksler lenger unna
    nightFactor = 0.45,     -- DrawPoly er ulyst, så fargene dempes om natta
    colors = {
        hole = { 12, 12, 14 },
        holeEdge = { 34, 35, 38 },
        shelf = { 46, 47, 50 },
        panelBack = { 52, 54, 58 },
        panelFront = { 32, 64, 128 },
        panelEdge = { 40, 42, 46 },
        panelRib = { 92, 95, 100 },
    },
}

-- Hvor på minibanken fronten/hullet er, som andel av modellens mål.
-- w = bredde, zMin/zMax = fra/til høyde, x = sideforskyvning i meter.
-- Juster med /mbface (Config.debug = true) hvis hullet ikke treffer.
Config.atmFace = {
    default = { w = 0.70, zMin = 0.35, zMax = 0.82 },
    [`prop_atm_01`] = { w = 0.72, zMin = 0.42, zMax = 0.80 },
    [`prop_atm_02`] = { w = 0.74, zMin = 0.28, zMax = 0.84 },
    [`prop_atm_03`] = { w = 0.74, zMin = 0.28, zMax = 0.84 },
    [`prop_fleeca_atm`] = { w = 0.70, zMin = 0.32, zMax = 0.82 },
}

-- Drille opp minibanken (standard). Rockstars Fleeca-drilleanimasjon med
-- drillen i hånda. Borspissen måles og spilleren flyttes én gang så spissen
-- treffer midt på fronten. Krever Config.requiredItem ('drill').
Config.drill = {
    enabled = true,
    model = `hei_prop_heist_drill`,
    bone = 57005, -- SKEL_R_Hand
    -- Samme feste som qb-bankrobbery bruker på bankboksene.
    offset = { pos = vec3(0.14, 0.0, -0.01), rot = vec3(90.0, -90.0, 180.0) },
    anim = {
        dict = 'anim@heists@fleeca_bank@drilling',
        start = 'drill_straight_start',
        idle = 'drill_straight_idle',
        jerk = 'drill_straight_fail',  -- når et trinn er ferdig
        jerkMs = 900,
        finish = 'drill_straight_end',
        flag = 1,
    },
    standDistance = 0.65, -- første ståplass (justeres automatisk etter borspissen)
    standSide = 0.0,
    headingOffset = 0.0,
    targetSide = 0.0,     -- hvor på fronten spissen skal treffe (meter til siden fra midten)
    targetUp = 0.0,       -- ... og opp/ned (bare til gnistene; høyden følger animasjonen)
    bite = 0.03,          -- hvor langt spissen går inn i fronten (meter)
    reach = 0.42,         -- fra høyre hånd til borspissen (meter) - øk hvis han står for nær, senk hvis for langt unna
    sound = true,
    sparks = nil,         -- ingen gnister
    bigShake = 0,         -- ingen kamerarist
    stepBack = 1.0,       -- hvor langt han går tilbake etter drillingen før pengene kommer (meter)
    -- Andre spillere innenfor så mange meter ser drillen i hånda og hører den.
    syncDistance = 60.0,
}

-- Slå opp minibanken med brekkjernet. Brekkjernet sitter i høyre hånd og
-- spilleren slår på frontpanelet: hvert E-trykk = et slag med gnister,
-- hvert ferdige trinn = et ekstra kraftig slag. enabled = false går tilbake
-- til brekke-varianten under (Config.pry).
Config.smash = {
    enabled = false,
    standDistance = 0.80, -- meter ut fra fronten (en armlengde + brekkjern)
    standSide = 0.0,      -- sideforskyvning (meter, + = mot høyre på fronten)
    headingOffset = 0.0,
    impactSide = 0.0,     -- hvor gnistene kommer på fronten (meter til siden)
    impactUp = 0.0,       -- ... og opp/ned
    maxQueue = 2,         -- maks slag på vent
    chain = 0.85,         -- neste slag kan starte når forrige er så langt ferdig
    bigShake = 0.06,      -- kamerarist ved ferdig trinn (0 = av)
    sparks = { asset = 'core', name = 'bul_carmetal', scale = 1.0, bigScale = 1.6, bigBursts = 3 },
    -- Slagene som veksles mellom. Første som finnes brukes; de som ikke
    -- finnes hoppes over. Prøv nye live med /mbsmash <dict> <clip>.
    -- cut = bruk bare denne andelen av animasjonen, impact = når treffet
    -- skjer (andel av varigheten).
    hits = {
        { dict = 'melee@small_wpn@streamed_core', clip = 'small_melee_wpn_short_range_0', impact = 0.40, cut = 0.85 },
        { dict = 'melee@small_wpn@streamed_core', clip = 'small_melee_wpn_long_range_0', impact = 0.45, cut = 0.85 },
        { dict = 'melee@large_wpn@streamed_core', clip = 'car_side_attack_a', impact = 0.45 },
        { dict = 'melee@large_wpn@streamed_core', clip = 'ground_attack_on_spot', impact = 0.45 },
    },
}

-- Brekkingen, bygd i kode (client/pry.lua). Som i klippet: spilleren står
-- tett inntil foran høyre del av skjermen, brekkjernet er kilt inn i HØYRE
-- kant av fronten, og begge hendene holder i håndtaket i brysthøyde.
-- Alt kan justeres live med /mbpry <navn> <verdi> (Config.tuning).
Config.pry = {
    enabled = true,
    -- 'hand' = naturlige armer fra animasjonen, brekkjernet følger hånda og
    --          peker inn i kanten (anbefalt).
    -- 'ik'   = brekkjernet står fast i kanten og hendene tvinges til det
    --          (ga rare armer).
    mode = 'hand',
    handGrip = 1.0,      -- 1.0 = enden av brekkjernet ligger i hånda (ikke bak i armen)
    insertDepth = 0.12,  -- hvor langt spissen stikker inn i minibanken (meter). nil = følg hånda i stedet
    gripForward = 0.14,  -- meter fra håndleddet fram til grepet - høyere = lenger fram i hånda
    workTwist = 4.0,     -- vridning av overkroppen i arbeidsbevegelsen (grader)
    kickTwist = 12.0,    -- vridning ved rykk (grader)
    rockBack = 0.05,     -- hvor langt han vugger bakover i arbeidsbevegelsen (meter)
    kickBack = 0.08,     -- hvor langt han lener seg bakover i et rykk (meter)
    wedgeDz = -0.02,     -- spissen litt under hånda, så brekkjernet heller svakt opp
    -- Kraftig rykk med overkroppen (drillen setter seg fast og rives tilbake).
    pull = { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_straight_fail', flag = 48, durationMs = 1300, everyMs = 2400 },
    wedgeHeight = 0.45,  -- hvor høyt på kanten brekkjernet sitter (0 = nederst, 1 = øverst)
    wedgeOut = -0.01,    -- meter ut fra fronten (negativ = inn i fronten)
    wedgeInset = 0.05,   -- meter inn fra kanten (sprekken mellom skjermpanelet og rammen)
    standOut = 0.48,     -- hvor langt ut fra kilepunktet spilleren står
    standLeft = -0.15,   -- hvor langt til venstre for kilepunktet spilleren står
    headingOffset = 0.0, -- vri spilleren (grader)
    faceStraight = true, -- stå rett mot minibanken i stedet for å vri seg mot kanten
    leftHandOnBar = 0.14, -- venstre hånd så langt foran den høyre på brekkjernet (meter). nil = av

    restYaw = 18.0,      -- håndtaket svinger så mange grader til siden i ro
    restPitch = 12.0,    -- håndtaket peker så mange grader opp
    workSpeed = 3.2,     -- tempo på arbeidsbevegelsen
    workYaw = 3.0,
    workPitch = 2.0,
    kickYaw = 14.0,      -- hvor langt et rykk drar håndtaket
    kickPitch = 4.0,
    kickDecay = 0.25,    -- sekunder før et rykk har dødd ut

    rightHandAt = 0.95,  -- hvor på brekkjernet hendene holder (0 = spissen, 1 = enden)
    leftHandAt = 0.70,
    flipCrowbar = false, -- snu brekkjernet hvis feil ende står inn i minibanken

    -- Står og holder med begge hender framover i brysthøyde (Fleeca-drillen).
    -- Prøv andre live med /mbstance <dict> <clip>.
    -- flag 49 = kun overkroppen, så beina står normalt (ikke bredbeint).
    stance = { dict = 'anim@heists@fleeca_bank@drilling', clip = 'drill_straight_idle', flag = 49 },
}

-- Sedlene. I klippet skytes de RETT OPP i en søyle fra minibanken i ca. 5
-- sekunder, og drysser ned og blir liggende spredt rundt panelet.
Config.notes = {
    -- Sedlene spruter ut i en lang søyle, som i klippet, og bunkene kastes
    -- ut spredt utover. Bunkene er det som plukkes opp.
    sprayMs = 150000,    -- hvor lenge det spruter (ms) - 2 min 30 s
    intervalMs = 70,     -- tid mellom hver salve
    notesPerTick = 3,    -- sedler per salve (mer = tettere sprut)
    fanDegrees = 140,    -- hvor bred vifte pengene spruter i (grader)
    noteLifeMs = 950,    -- sedlene forsvinner rett før de treffer bakken (kun bunkene blir liggende)
    -- Ytelse: gjenbruk sedlene i stedet for å lage og slette en ny hver gang
    -- (~45 objekter per ran i stedet for ~6 400). false = gammel oppførsel.
    reuseNotes = true,
    -- Sedlene sprutes bare for spillere innenfor så mange meter fra minibanken.
    -- Bunkene og PLUKK OPP er der uansett.
    viewDistance = 50.0,
    spread = 2.0,        -- lengste avstand bunkene lander fra minibanken (meter)
    spreadMin = 0.6,     -- korteste avstand
    forwardForce = 1.1,  -- sedlenes fart utover
    upForce = 4.2,       -- sedlenes fart oppover (søylen)
    settleSeconds = 1,   -- venter så lenge etter sprutet før siste rydding
    -- Sedel-effekt fra spillet som spruter hele tiden. nil = av.
    -- Av: spillets sedel-effekt la igjen små sedler på bakken.
    ptfx = nil,
    cleanupSeconds = 900, -- det som ikke plukkes opp forsvinner etter dette
}

Config.loot = {
    item = 'rolled_cash',
    -- Totalt per minibank (ca. 10 000), fordelt på bunkene.
    min = 9000,
    max = 11000,
    -- Hver bunke er verdt 300-500, så det blir ca. 20-30 bunker som kommer
    -- omtrent hvert 5.-7. sekund gjennom sprutet. (pilesMin/pilesMax brukes
    -- bare hvis stackMin/stackMax fjernes.)
    stackMin = 300,
    stackMax = 500,
    pilesMin = 8,
    pilesMax = 12,
}

Config.cooldown = {
    -- Sekunder før samme minibank kan ranes igjen.
    perAtm = 45 * 60,
    -- Sekunder før spilleren kan rane en ny minibank. 0 = av.
    perPlayer = 90 * 60,
    -- Sekunder før noen som helst kan rane igjen globalt. 0 = av.
    global = 0,
}

Config.dispatch = {
    enable = true,
    -- Automatisk varsel når drillingen starter, uten vitner (0-1). 0 = av:
    -- da er det bare vitnene under som kan varsle politiet.
    chance = 0.0,
    -- Automatisk varsel også når minibanken åpnes (uten vitner).
    alertOnOpen = false,

    code = '10-90',
    alertTime = 10, -- sekunder varselet vises på skjermen til politiet
    blip = { sprite = 500, color = 1, scale = 1.2, length = 2, radius = 0, flash = false },

    -- NPC-er rett i nærheten som ser deg, kan ringe politiet. De må ha fri
    -- sikt til deg (ikke gjennom vegger) og se i din retning.
    witnesses = {
        enabled = true,
        radius = 15.0,        -- NPC-en må være så nær deg (meter)
        viewAngle = 140.0,    -- synsfelt: NPC-en må se i din retning (grader)
        hearRadius = 4.0,     -- så nær hører de drillen selv om de ser en annen vei
        ignoreInVehicle = true, -- folk i biler ringer aldri, bare folk til fots
        -- Sjansen for at HVER NPC som ser deg ringer. De fleste gjør det,
        -- men ikke alle. Med 1 vitne: 60 %, 2 vitner: 84 %, 3 vitner: 94 %.
        callChance = 0.6,
        callTimeMin = 6000,   -- samtalen tar 6-12 s før varselet går
        callTimeMax = 12000,  -- (rekker du å stoppe vitnet, går det ikke)
        checkMs = 1500,       -- hvor ofte vi ser etter nye vitner
        watchMs = 6 * 60 * 1000, -- hvor lenge etter drillestart vitner kan ringe
        fleeAfterCall = true, -- vitnet løper vekk etter samtalen
    },
}

Config.police = {
    -- Minste antall politi på vakt for at ranet kan starte. 0 = av.
    -- Telles med qbx_core GetDutyCountType('leo'), som dekker alle LEO-jobber,
    -- så det er ingen jobliste å holde oppdatert her.
    required = 1,
}
