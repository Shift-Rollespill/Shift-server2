-- Nikotin: sigarett/sigar (røyk-økt med trekk/dump/kast) og snus (boks med
-- interne porsjoner), kjøpes i vanlige "Butikk"-butikker (se
-- ox_inventory/data/shops.lua). Bruk gir stress-lindring/nikotin, men bygger
-- opp en glidende "nikotinnivå"-kurve (0-100) per spiller - hyppig bruk drar
-- nivået oppover raskere enn det forfaller, spredt bruk lar det falle
-- tilbake ned. Blir nivået værende høyt og det går for lenge siden sist
-- brukt, kan tilfeldige abstinens-sjokk (stress + en trygg "snuble"-effekt)
-- trigges. Hvert overlevd sjokk drar nivået videre ned - til slutt havner
-- man under curedThreshold og er friskmeldt. Ingen UI/meter for dette -
-- merkes kun gjennom stress-stat og sjokk-symptomene.

Config.Nicotine = {
    -- Røyk: tennes med lighter (kreves i inventar, forbrukes ikke). Følger
    -- DEVCore Realistic Smoking sin modell (referanse delt av bruker): et
    -- engangs "intro"-anim tenner den, og den havner i HÅNDEN med en gang -
    -- Trekk/Bytt/Kast vises med det samme (ikke bare "Ta ut"). Bytt (samme
    -- fidget_sniff_fingers-anim begge veier) flytter den til munnkroken
    -- (hendene fri, kan gå/kjøre normalt) og viser da bare "Ta ut" til man
    -- bytter tilbake. Kast er én knapp - ingen kaste-animasjon (referansen
    -- har ingen) - som først tar den over i hånden hvis den satt i munnen.
    -- Alle anim-avspillinger bruker flagg 49 (samme som referansens egen
    -- playAnim()) slik at man fortsatt kan gå/kjøre mens de spilles.
    -- Trekk-antallet er fast, ikke tidsstyrt (i motsetning til referansen).
    -- Total stress/rustning/helse-effekt er delt jevnt over trekkene.
    smoking = {
        cigarette = {
            label = 'Sigarett',
            requiredItem = 'lighter',
            requiredLabel = 'Lighter',
            prop = 'prop_cs_ciggy_01',

            -- Begge festepunktene (hånd/munnkrok) er referansescriptets egne
            -- verifiserte verdier for akkurat denne propen - ikke gjettet.
            handBone = 64097,
            handPos = vec3(0.020, 0.02, -0.008),
            handRot = vec3(100.0, 0.0, 100.0),
            mouthBone = 47419,
            mouthPos = vec3(0.015, -0.009, 0.003),
            mouthRot = vec3(55.0, 0.0, 110.0),

            -- lomme -> munn, spilles én gang
            introDict = 'amb@world_human_smoking@male@male_a@enter',
            introClip = 'enter',
            introDurationMs = 1800,

            -- hånd <-> munn, samme anim begge veier (og før kast fra munnen)
            takeOutDict = 'move_p_m_two_idles@generic',
            takeOutClip = 'fidget_sniff_fingers',
            takeOutDurationMs = 1000,

            -- ett trekk (E) mens den holdes i hånden
            dragDict = 'amb@world_human_aa_smoke@male@idle_a',
            dragClip = 'idle_a',
            dragDurationMs = 2800,

            -- røyk-partikkeleffekt festet på selve propen mens den er tent
            fx = { lib = 'core', name = 'ent_anim_cig_smoke', pos = vec3(-0.08, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), scale = 1.0 },
            -- kort pust-effekt fra munnen på hvert trekk
            exhaleFx = { lib = 'core', name = 'exp_grd_bzgas_smoke', bone = 20279, scale = 0.35, durationMs = 1800 },

            dragCount = 6,
            dragCooldownMs = 2000,
            totalStress = 25,
            totalArmour = 10,
            totalDamageHealth = 5,
            totalDose = 4,
        },
        cigar = {
            label = 'Sigar',
            requiredItem = 'lighter',
            requiredLabel = 'Lighter',
            prop = 'prop_cigar_02',

            -- Sigar-modellen ligger motsatt vei av sigaretten, så den snus 180
            -- grader. Munn-verdiene er de samme som /e cigar i emotemenyen.
            handBone = 64097,
            handPos = vec3(0.020, 0.02, -0.008),
            handRot = vec3(100.0, 0.0, -80.0),
            mouthBone = 47419,
            mouthPos = vec3(0.010, 0.0, 0.0),
            mouthRot = vec3(50.0, 0.0, -80.0),

            introDict = 'amb@world_human_smoking@male@male_a@enter',
            introClip = 'enter',
            introDurationMs = 1800,

            takeOutDict = 'move_p_m_two_idles@generic',
            takeOutClip = 'fidget_sniff_fingers',
            takeOutDurationMs = 1000,

            dragDict = 'amb@world_human_aa_smoke@male@idle_a',
            dragClip = 'idle_a',
            dragDurationMs = 2800,

            fx = { lib = 'core', name = 'ent_anim_cig_smoke', pos = vec3(-0.08, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0), scale = 1.0 },
            exhaleFx = { lib = 'core', name = 'exp_grd_bzgas_smoke', bone = 20279, scale = 0.35, durationMs = 1800 },

            dragCount = 6,
            dragCooldownMs = 2000,
            totalStress = 25,
            totalArmour = 10,
            totalDamageHealth = 5,
            totalDose = 4,
        },
    },
    minHealthFloor = 110, -- røykeskade kan aldri ta helsa under dette (ingen kan dø av å røyke)

    -- Sigarettpakke: åpnes til løse sigaretter i én stack, boksen forsvinner.
    cigarettePack = {
        item = 'cigarette_pack',
        givesItem = 'cigarette',
        givesCount = 20,
    },

    -- Snus: boksen har et internt antall porsjoner (metadata.uses per boks,
    -- lastes til usesPerTin ved første bruk). "Ta snus" bruker én porsjon
    -- direkte - det finnes aldri løse snus-gjenstander. Effekten er en svak,
    -- jevnlig stress-lindring i durationSeconds i stedet for alt på én gang.
    snus = {
        label = 'Snus',
        usesPerTin = 20,
        totalDose = 3,
        useAnim = { dict = 'mp_suicide', clip = 'pill' },
        useDuration = 2000,
        durationSeconds = 300,  -- 5 minutter
        tickSeconds = 30,
        totalStressRelief = 15,
    },

    -- Tyggis: et LITE hjelpemiddel mot abstinens, ikke en snarvei - akkurat
    -- som ekte nikotintyggis i virkeligheten lindrer den suget litt, den
    -- kurerer ingenting alene. Liten reduksjon, lang cooldown - det skal
    -- kreve mange tyggiser over flere dager for å utgjøre en reell forskjell.
    -- dependencyReduction er bevisst enda mindre enn levelReduction i forhold
    -- til skalaen (se dependencyAddictionThreshold under) - selv flittig
    -- tyggis-bruk skal bare fremskynde friskmeldingen litt, ikke gjøre den
    -- momentan.
    gum = {
        item = 'tyggis',
        levelReduction = 4,
        dependencyReduction = 0.3,
        cooldownMinutes = 180, -- 3 timer
        useAnim = { dict = 'mp_common', clip = 'givetake1_a' },
        useDuration = 2000,
    },

    -- Toleranse-kurve (felles for alle nikotinkilder). Tallene under er
    -- research-baserte, men komprimert til spill-skala - ikke ekte
    -- virkelighet: ekte nikotinavhengighet kan starte i løpet av noen dager
    -- til to uker med jevnlig bruk (moderne forskning, Difranza et al./DANDY-
    -- studien - reverserte den eldre antagelsen om 1-2 år), og abstinens
    -- topper seg dag 2-3 og avtar gradvis over 3-4 uker (full normalisering
    -- tar måneder). "level" (under) er kortsiktig - stiger raskt av all bruk,
    -- driver stress-lindring/overdose, forfaller på timer. Selve
    -- avhengighets-FLAGGET styres derimot utelukkende av "dependency" lenger
    -- ned, ALDRI av level direkte - se sessionGapMinutes for hvorfor.
    decayPerHour = 1.0,
    addictionThreshold = 60, -- kun brukt til å skalere abstinens-sjokk-sjansen ut fra hvor høyt level er akkurat nå
    curedThreshold = 5, -- kun brukt til å sjekke om level fortsatt er høyt nok til at abstinens i det hele tatt kan trigges

    -- "Dybde"-avhengighet: en skjult, separat verdi som bygger seg sakte opp
    -- og er det ENESTE som styrer selve avhengig-flagget (se
    -- dependencyAddictionThreshold/dependencyCuredThreshold). Poenget: å ta
    -- flere sigaretter/snus rett etter hverandre i én og samme økt er IKKE
    -- hvordan ekte nikotinavhengighet oppstår - kroppen bygger ikke reell
    -- toleranse av å "binge" i én sittende stund, den bygges av GJENTATT
    -- bruk spredt over separate anledninger over tid. Derfor: dependency øker
    -- KUN når en dose regnes som starten på en ny "økt" (minst
    -- sessionGapMinutes siden forrige dose) - alle doser innenfor samme økt
    -- (f.eks. alle 6 trekk på én sigarett, eller å røyke flere sigaretter på
    -- rappen) gir null ekstra dependency utover den første. Man må altså
    -- faktisk komme tilbake og bruke nikotin på nytt, gang på gang, over
    -- flere separate anledninger (i praksis: dager), før dependency i det
    -- hele tatt kan nå addictionThreshold. Forfaller MYE saktere enn level -
    -- dager, ikke timer - og jo høyere den er, jo saktere forfaller også
    -- level selv (dependencySlowdown), så tung/langvarig bruk gir en
    -- betydelig lengre friskmeldingskurve enn en som nettopp ble avhengig.
    sessionGapMinutes = 45, -- gap som kreves siden forrige dose for at neste skal telle som en ny, egen økt
    dependencyGainPerSession = 4, -- fast dependency-gevinst for FØRSTE dose i en ny økt - resten av økta gir 0
    dependencyAddictionThreshold = 20, -- ca. en ukes jevnlig daglig bruk (se project-memory for utregning)
    dependencyCuredThreshold = 3,
    dependencyDecayPerHour = 0.05,
    dependencySlowdown = 4.0,  -- ved dependency=100, forfaller nivået (1+4)=5x saktere

    -- Første gang noensinne man bruker nikotin (uansett kilde) - en kort,
    -- mild svimmel/kvalm-effekt. Bruker samme trygge skjermeffekt-kombo som
    -- referansescriptets eget "high"-nivå (SetTimecycleModifier/SetPedIsDrunk/
    -- SetPedMotionBlur) - ingen ny animasjon å gjette på.
    firstUseEffectSeconds = 12,
    firstUseEffectStrength = 0.4,

    -- Overdose: nikotinnivået økte for fort (spam) og krysset denne
    -- terskelen - en kraftigere/lengre versjon av samme effekt, pluss et
    -- stress-hopp, og nivået kuttes ned igjen etterpå (kroppen "avviser" noe).
    overdoseThreshold = 90,
    overdoseLevelCut = 30,
    overdoseStress = { min = 20, max = 35 },
    overdoseEffectSeconds = 45,
    overdoseEffectStrength = 0.8,

    -- Spying spilt av ved starten av kvalm-effekten (både første gangs bruk
    -- og overdose) - animasjon + partikkeleffekt hentet fra scully_emotemenu
    -- sin vanlige "Puke"-emote (Trevors spy-anim fra Paleto Score-heisten,
    -- IKKE "Puke 3" som er en nedbøyd toalett-variant). I den originale
    -- emoten må man holde inne en egen tast for at partikkeleffekten skal
    -- vises (CanHold) - her trigges den automatisk med en gang, ingen tast,
    -- og synkroniseres til alle klienter (se smokeFxStart-mønsteret) slik at
    -- andre spillere faktisk ser det. Varer lenge nok til at man ikke rekker
    -- å avbryte den (ingen cancel-logikk er koblet til i det hele tatt).
    sickVomitDict = 'missheistpaletoscore1leadinout',
    sickVomitClip = 'trv_puking_leadout',
    sickVomitDurationMs = 7000,
    sickVomitFx = { lib = 'scr_paletoscore', name = 'scr_trev_puke', bone = 20279, scale = 1.0 },

    -- Craving-varsler vist sammen med hvert abstinens-sjokk - ett trekkes
    -- tilfeldig hver gang, for variasjon.
    cravingMessages = {
        'Du føler deg stresset - kanskje en røyk eller snus hadde hjulpet?',
        'Hendene dine skjelver litt. Du trenger nikotin.',
        'Du kjenner en sterk trang til å røyke.',
        'Du er anspent og rastløs - en snus ville roet nervene.',
        'Kroppen din skriker etter nikotin.',
    },

    -- Abstinens
    withdrawalOnsetHours = 3,
    checkIntervalMinutes = 12,
    shockBaseChance = 0.12,
    shockChancePerLevelAbove = 0.006,
    shockChancePerHourOverdue = 0.02,
    shockStress = { min = 15, max = 30 },
    shockLevelPenalty = { min = 8, max = 12 },

    -- Trygg "snuble"-effekt (aldri ragdoll, aldri kontrolltap i kjøretøy)
    shockShake = { name = 'DRUNK_SHAKE', amplitude = 0.5, durationMs = 3000 },
    shockMoveRateOverride = 0.7,
    shockBlurMs = 800,
}
