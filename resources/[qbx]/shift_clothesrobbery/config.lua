Config = {}

-- 'auto' finner selv qbx_core / qb-core / es_extended. Ellers: 'qbx', 'qb', 'esx' eller 'standalone'
Config.Framework = 'auto'

-- Hvilket dispatch-system politiet bruker: 'ps-dispatch', 'cd_dispatch' eller 'default'
-- 'default' = enkel varsling + blip til alle med politijobb (fungerer uten ekstra script)
Config.Dispatch = 'ps-dispatch'
Config.PoliceJobs = { 'police', 'bcso', 'sasp' }

-- Belønning
Config.MoneyType = 'cash'          -- QB: 'cash' / ESX: 'money' eller 'black_money'
Config.Reward = { min = 9000, max = 11000 }

-- Tider
Config.Cooldown = 20 * 60          -- sekunder før samme butikk kan ranes igjen
Config.PlayerCooldown = 2 * 60 * 60   -- sekunder du må vente før du kan rane en ny klesbutikk (alle butikker)
Config.HandsUpTime = 5000          -- ms hun står med hendene opp før hun begynner å tømme kassa
Config.RobTime = 12000             -- ms hun bruker på å plukke penger ut av kassa
Config.CallPoliceDelay = 7000      -- ms etter ranet (eller etter at hun er skadet) før hun sier "I'm calling the police" og ringer
Config.WarnBeforeCall = 2500       -- ms fra hun sier "I'm calling the police" til hun faktisk ringer
Config.RecoverTime = 5 * 60        -- sekunder hun sitter på huk før hun reiser seg og går tilbake til kassa
Config.ClerkRespawnTime = 10 * 60  -- sekunder før en skadet/drept ekspeditør byttes ut med en ny
Config.StopAimTime = 3500          -- ms uten at du sikter på henne før hun tar frem telefonen og sier hun ringer politiet
Config.CallGraceTime = 5000        -- ms du har på å sikte på henne igjen før hun faktisk ringer
Config.AimAngle = 15.0             -- hvor nøyaktig du må sikte "i området" rundt henne (grader)
Config.SelfRobTime = 15000         -- ms det tar å tømme kassa selv når hun er skadet/død
Config.SelfRobAlertDelay = 5000   -- ms etter at du har fått opp kassa (og begynt å tømme den) før politiet varsles
Config.SelfRobItem = 'lockpick'      -- dirkesettet du må ha for å tømme kassa selv (item-navnet i ox_inventory, false = trengs ikke)
Config.LockpickBreakChance = 0.5    -- sjanse (0-1) for at dirken knekker når du feiler skill checken
Config.SelfRobSkillCheck = {      -- ox_lib skill check før du får opp kassa selv (sett til false for å slå av)
    difficulty = { 'easy', 'easy', 'medium' },
    keys = { 'w', 'a', 's', 'd' },     -- tilfeldig tast hver runde
}
Config.SelfRobDistance = 1.6       -- hvor nær kassa du må stå for å få "Tøm kassa" i target
-- Når hun gir posen: slutten av GTA Online-ransanimasjonen (posen med begge hender over disken).
-- Starter hun midt i noe annet: juster startAt. Slipper hun posen feil: juster release.
-- Henger posen rart i hendene: juster bagPos / bagRot.
Config.Holdup = {
    dict = 'mp_am_hold_up',
    anim = 'holdup_victim_20s',
    bagModel = 'p_poly_bag_01_s',      -- den åpne plastposen fra GTA Online
    startAt = 0.78,                    -- hvor i animasjonen hun starter (0-1) - delen med posen
    release = 0.88,                    -- når posen slippes over disken (0-1)
    speed = 1.0,                       -- avspillingsfart
    forward = 0.25,                    -- hvor mye nærmere disken (meter) hun står når hun legger posen
    placePush = 1.6,                   -- fart fram når hun slipper posen (høyere = lenger over disken)
    placeLift = 1.2,                   -- litt fart opp så posen kommer over kanten på disken
    bagStayTime = 2500,                -- ms posen blir liggende på disken før den forsvinner
    bagBone = 57005,                   -- høyre hånd
    bagPos = vec3(0.10, 0.02, -0.10),
    bagRot = vec3(0.0, 0.0, 0.0),
}

-- Posen hun gir deg (juster pos/rot hvis den henger rart i hånda)
Config.Bag = {
    model = 'prop_poly_bag_01',
    bone = 57005,                      -- høyre hånd
    pos = vec3(0.38, 0.0, -0.03),
    rot = vec3(0.0, 270.0, 60.0),
}

Config.Debug = false                      -- skriver i F8 hvis hun ikke finner kassa i en butikk

-- Kasseapparatet. Hun finner nærmeste kasse bak disken og går dit.
-- Finner hun den ikke, kan du sette plassen hennes ved kassa manuelt i butikken nederst, f.eks:
-- { label = '...', model = '...', coords = vector4(...), till = vector4(126.5, -224.1, 54.56, 70.0) },
Config.TillModels = { 'prop_till_01', 'prop_till_02', 'prop_till_03' }
Config.TillOpenModels = {                 -- kassa med åpen skuff (tøm tabellen for å slå den av)
    [`prop_till_01`] = 'prop_till_01_dam',
}
Config.TillSearchRadius = 5.0             -- hvor langt fra ekspeditøren den leter etter kasse
Config.TillPreferMiddle = true            -- flere kasser på rad: bruk den i midten
Config.TillRemoveSmoke = false            -- gammel metode (fjerner røyken hele tiden, men gir knirkelyd). La stå false
Config.TillOpenMode = 'swap'              -- 'swap' = den vanlige kassa byttes til den åpne. 'gtao' = GTA Online-kassa (annet design)
Config.TillGtao = {
    model = 'p_till_01_s',
    dict = 'mp_am_hold_up',
    anim = 'holdup_victim_20s_till',   -- skuffen i GTA Online-ransanimasjonen
    openAmount = 0.35,                 -- hvor åpen skuffen er: 0.35 = litt åpen, 1.0 = helt åpen
    phase = nil,                       -- (avansert) fast punkt i animasjonen i stedet for automatisk måling
    offset = nil,                      -- vec3(x, y, z) hvis kassa havner litt feil i forhold til den vanlige
}
Config.TillBlockSmoke = true              -- stopper røyk/gnister fra den åpne kassa før de starter (ingen knirkelyd)
Config.TillSmokeEffects = {               -- effekter som blokkeres mens skuffen er åpen
    'ent_brk_sparking_wires', 'ent_brk_sparking_wires_sp', 'sp_ent_sparking_wires', 'ent_amb_sparking_wires',
    'ent_dst_elec_fire', 'ent_dst_elec_fire_sp', 'ent_dst_elec_crackle', 'ent_dst_electrical',
    'ent_amb_elec_crackle', 'ent_amb_elec_crackle_sp', 'ent_col_electrical', 'ent_sht_electrical_box',
    'ent_amb_pro_elec_fires', 'ent_brk_gate_smoke', 'ent_brk_steam_burst', 'ent_amb_smoke_general',
    'ent_amb_smoke_scrap', 'ent_brk_banknotes', 'ent_brk_coins', 'ent_brk_metal_frag', 'ent_dst_metal_frag',
}
Config.MaxWalkToTill = 4.0               -- lenger unna enn dette går hun ikke, men jobber der hun står
Config.TillStandDistance = 0.55           -- hvor langt bak kassa hun stiller seg
Config.TillSideOffset = 0.2               -- hvor mye til venstre (sett fra henne) hun står ved kassa, minus = til høyre
Config.TillBackOffset = 0.08              -- hvor mye bakover (bort fra kassa) hun står når hun tar penger

-- Avstander
Config.SpawnDistance = 60.0        -- butikker nærmere enn dette sjekkes av scriptet (ekspeditørene lages av serveren)
Config.GreetDistance = 8.0         -- brukes bare i butikker som ikke er et eget interiør (hun hilser/sier ha det på avstand)
Config.MaxRobDistance = 12.0       -- går du lenger unna under ranet, avbrytes det

-- Våpen som teller (nil = alle våpen inkl. kniv, bat osv. Ubevæpnet teller aldri)
Config.AllowedWeapons = nil

-- Talelinjer fra GTA (butikkansatt-stemmene). Hun prøver linjene i rekkefølge
-- og bruker den første hennes stemme har. Første linje er den "riktige", resten er reserve.
Config.Speech = {
    hello  = { 'SHOP_GREET', 'GENERIC_HI' },                  -- "Welcome" / "Hi"
    bye    = { 'SHOP_GOODBYE', 'GENERIC_BYE' },               -- "Bye" / "Come again"
    scared = { 'GUN_BEG', 'SHOP_SCARED' },                    -- "Please don't shoot!"
    hurry  = { 'SHOP_HURRYING', 'GENERIC_FRIGHTENED_MED' },   -- "Okay, okay, I'm going!"
    police = {                                                -- "I'm calling the police!" (testet med /testpoliti)
        'CALL_COPS_COMMIT',
        { 'CALL_COPS_THREAT', 'A_F_Y_BEVHILLS_01_WHITE_FULL_01' },
    },
}

-- Klesbutikker. Koordinatene er der ekspeditøren står bak disken.
-- Sjekk/finjuster dem i spillet (f.eks. med /coords) hvis en ped står litt feil.
-- Modeller: Binco/Discount = s_f_y_shop_low, Suburban = s_f_y_shop_mid, Ponsonbys = s_f_m_shop_high
Config.Stores = {
    { label = 'Discount Store - Strawberry', model = 's_f_y_shop_low',  coords = vector4(73.95, -1392.89, 29.38, 268.0) },
    { label = 'Discount Store - Textile City', model = 's_f_y_shop_low', coords = vector4(427.00, -806.00, 29.49, 87.0) },
    { label = 'Discount Store - Vespucci',   model = 's_f_y_shop_low',  coords = vector4(-823.00, -1072.30, 11.33, 210.0) },
    { label = 'Discount Store - Paleto',     model = 's_f_y_shop_low',  coords = vector4(5.82, 6511.50, 31.88, 44.0) },
    { label = 'Discount Store - Grapeseed',  model = 's_f_y_shop_low',  coords = vector4(1695.37, 4822.84, 42.06, 98.0) },
    { label = 'Discount Store - Harmony',    model = 's_f_y_shop_low',  coords = vector4(1196.60, 2711.60, 38.22, 178.0) },
    { label = 'Discount Store - Route 68',   model = 's_f_y_shop_low',  coords = vector4(-1102.40, 2711.50, 19.11, 220.0) },
    { label = 'Suburban - Hawick',           model = 's_f_y_shop_mid',  coords = vector4(127.00, -223.30, 54.56, 66.0) },
    { label = 'Suburban - Harmony',          model = 's_f_y_shop_mid',  coords = vector4(613.00, 2762.80, 42.09, 270.0) },
    { label = 'Suburban - Chumash',          model = 's_f_y_shop_mid',  coords = vector4(-3169.00, 1043.20, 20.86, 61.0) },
    { label = 'Suburban - Del Perro',        model = 's_f_y_shop_mid',  coords = vector4(-1194.00, -767.40, 17.32, 214.0) },
    { label = 'Ponsonbys - Rockford Hills',  model = 's_f_m_shop_high', coords = vector4(-709.13, -151.47, 37.42, 120.0) },
    { label = 'Ponsonbys - Burton',          model = 's_f_m_shop_high', coords = vector4(-165.07, -302.73, 39.73, 250.0) },
    { label = 'Ponsonbys - Morningwood',     model = 's_f_m_shop_high', coords = vector4(-1449.82, -238.64, 49.81, 47.0) },
}
