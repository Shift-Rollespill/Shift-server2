Config = {}

-- Tast for a apne og lukke telefonen. Spillerne kan endre den selv under Innstillinger -> Taster i GTA.
Config.OpenKey = 'M'

-- Gjenstanden i ox_inventory. Nummeret ligger i metadata.number (lb-phone brukte metadata.lbPhoneNumber,
-- og det nummeret beholdes nar en gammel telefon brukes forste gang).
Config.Item = 'phone'

-- Norske mobilnummer: 8 sifre som starter pa 4 eller 9.
Config.NumberPrefixes = { '4', '9' }

-- Telefonen slar seg av i vann og virker igjen etter sa mange sekunder pa land.
Config.WaterOffSeconds = 60

-- Varsler slettes automatisk etter sa mange dager (i tillegg til at de kan sveipes bort).
Config.NotificationDays = 3

-- Hoyst sa mange varsler per spiller per minutt fra andre ressurser, mot spam.
Config.NotificationsPerMinute = 20

-- Feil PIN: etter sa mange feil pa rad sperres telefonen i ett minutt, sa to, fire ... (hoyst en time).
Config.PinAttemptsPerMinute = 5

-- Rekvisitt og animasjoner mens telefonen er apen. Byttes til var egen modell i fase 6.
Config.Prop = {
    model = `prop_npc_phone_02`,
    bone = 28422,
    offset = vec3(0.0, 0.0, 0.0),
    rotation = vec3(0.0, 0.0, 0.0),
}

-- Animasjonene ligger i shared/animations.lua (samme som lb-phone). 'default' eller 'two handed'.
Config.AnimationStyle = 'default'

-- Steder uten mobildekning (tunneler, bunkere, fjell). Sfaerer: senter og radius i meter.
-- Tomt til vi har gatt gjennom kartet sammen - legg inn punkter her.
Config.NoCoverage = {
    -- { coords = vec3(0.0, 0.0, 0.0), radius = 40.0, label = 'Eksempel-tunnel' },
}

-- Appene som er installert pa en ny telefon (systemappene er alltid med).
Config.DefaultApps = { 'mobilbank', 'lifeinvader', 'torget', 'garasje', 'eiendom' }

-- Apper som finnes. Brukes for a vaske lister som kommer fra UI-en.
Config.KnownApps = {
    telefon = true, meldinger = true, kamera = true, bilder = true, notater = true, kalender = true,
    innstillinger = true, appstore = true, vaer = true, mobilbank = true, lifeinvader = true,
    torget = true, garasje = true, eiendom = true, firma = true, stack = true, crypto = true, berging = true,
}

-- Hvilken app et lb-phone-varsel horer til. Andre ressurser sender lb-navn (Messages, Wallet ...).
Config.LbAppMap = {
    Messages = 'meldinger', Phone = 'telefon', Wallet = 'mobilbank', Mail = 'meldinger',
    Birdy = 'lifeinvader', Twitter = 'lifeinvader', Garage = 'garasje', Calendar = 'kalender',
    Photos = 'bilder', Camera = 'kamera', Notes = 'notater', Settings = 'innstillinger',
    berging = 'berging', -- shift_berging sender app = 'berging'
}

---------------------------------------------------------------------------------------------------
-- Fase 2: samtaler og meldinger
---------------------------------------------------------------------------------------------------

-- Sa lenge det ringer for anropet regnes som ubesvart.
Config.RingSeconds = 60

-- Nar ingen kan svare (av, utenfor dekning, blokkert, eller bare deg pa jobb i bedriften): det ringer i
-- UnreachableRingSeconds (0 = ingen ringing), sa kommer opptattsignal i UnreachableBeepSeconds og det
-- legges pa av seg selv.
Config.UnreachableRingSeconds = 0
Config.UnreachableBeepSeconds = 4

-- Kanalnumrene i pma-voice for samtaler starter her, sa de ikke kolliderer med andre systemer.
Config.CallChannelOffset = 4000

-- Hoyttaler: spillere innenfor sa mange meter horer (og blir hort i) samtalen.
Config.SpeakerRadius = 3.0

-- Hoyst sa mange personer i en gruppesamtale (ingen grense i praksis, men vi stopper misbruk).
Config.MaxCallMembers = 12

-- Hoyst sa mange anrop en spiller kan starte per minutt (mot ringe-spam og spam av «Tapt anrop»).
Config.CallsPerMinute = 6

-- Nodnumre. Ringer hos alle pa vakt i jobben (forste som svarer tar det), virker uten PIN fra
-- laseskjermen og viser alltid nummeret til den som ringer. Svarer ingen (eller ingen er pa vakt), far
-- etaten et varsel i ps-dispatch med posisjonen. dispatch = jobbtypene/-navnene i ps-dispatch som far det.
Config.EmergencyNumbers = {
    ['112'] = { job = 'police', label = 'Nødsamtale 112', dispatch = { 'leo' } },
    ['113'] = { job = 'ambulance', label = 'Nødsamtale 113', dispatch = { 'ems' } },
}

-- Hoyst sa mange meldinger per spiller per minutt.
Config.MessagesPerMinute = 30

-- Del kontakt / ansett: personer innenfor sa mange meter regnes som i naerheten.
Config.NearbyRadius = 5.0

-- Bedrifter som vises i Kontakter -> Bedrifter. Alle jobber i qbx_core vises, unntatt disse.
Config.HiddenBusinesses = { unemployed = true }

-- Tastene for a svare og legge pa nar det ringer. Spillerne kan endre dem i GTA.
Config.AnswerKey = 'RETURN'
Config.DeclineKey = 'BACK'

---------------------------------------------------------------------------------------------------
-- Fase 3: kamera, bilder, notater og kalender
---------------------------------------------------------------------------------------------------

-- Kameraet virker som i lb-phone: Alt slar pekeren av og pa (uten peker sikter musa), Enter eller venstre
-- musetast tar bilde, hoyre musetast fokuserer, pil opp snur kameraet, E skrur blitsen av og pa, pil
-- venstre/hoyre bytter format, Z/C vipper og scrollehjulet zoomer. Liggende er kameraet hele skjermen, og H
-- skjuler knappene. HUD-en er borte sa lenge kameraet er oppe. Spillerne kan endre tastene i GTA.
Config.Camera = {
    ShowTip = false,          -- hjelpetekst med tastene oppe til venstre (lb-phone hadde den pa)
    Roll = true,
    DefaultFov = 60.0, MinFov = 10.0, MaxFov = 70.0,
    MaxLookUp = 80.0, MaxLookDown = -80.0,
    Vehicle = { MaxLookUp = 50.0, MaxLookDown = -30.0, MaxLeftRight = 120.0 },
    Selfie = { Offset = vec3(0.05, 0.55, 0.6), Pitch = 10.0, DefaultFov = 60.0, MinFov = 50.0, MaxFov = 90.0 },
    Keys = {
        Focus = 'LMENU', Shoot = 'RETURN', Flip = 'UP', Flash = 'E',
        PrevMode = 'LEFT', NextMode = 'RIGHT', RollLeft = 'Z', RollRight = 'C',
        HideUi = 'H',          -- skjuler knappene i fullskjerm (liggende)
    },
    -- Høyre musetast fokuserer på det som er midt i bildet (dybdeskarphet). Trykk mot himmelen for å slå av.
    Focus = { MaxDistance = 120.0, Near = 0.75, Far = 1.6 },
}

-- Bildene lastes opp til Fivemanage direkte fra telefonen med en engangsadresse som serveren henter.
-- API-nokkelen ligger bare pa serveren: set shift_telefon_fivemanage "nokkel" i instans.cfg (set, ikke setr).
Config.Photos = {
    Max = 1000,               -- bilder per telefon
    UploadsPerMinute = 6,
    Hosts = { 'fivemanage.com', 'fmfile.com' },   -- bildeadresser som godtas (med underdomener)
}

Config.MaxNotes = 200
Config.MaxEvents = 300

-- Pamminnelser fra kalenderen sjekkes sa ofte (sekunder).
Config.ReminderInterval = 30


---------------------------------------------------------------------------------------------------
-- Fase 5: Crypto (aksjer på BAWSAQ)
---------------------------------------------------------------------------------------------------

-- Hver bedrift i qbx_core med en sjefsrang blir en aksje (ikke politi, helse eller HiddenBusinesses).
-- Kursen følger snittet av firmaets saldo i banken siste døgn, så et innskudd må bli stående for å telle.
-- Konkursfare: saldoen er under null, eller firmaet har ikke tjent penger på 7 dager.
-- Konkurs: 3 dager under null eller 14 dager uten inntekt. Aksjen tas av børsen og eierne mister alt.
-- Den kommer tilbake på børsen når firmaet tjener penger igjen.
Config.Crypto = {
    Tick = 600,                -- sekunder mellom hver kursoppdatering
    DangerNoIncome = 7,        -- dager
    BankruptNegative = 3,
    BankruptNoIncome = 14,
    MaxTrade = 1000000,        -- kroner per handel
    Fee = 1,                   -- kurtasje i prosent per kjøp og salg (forsvinner fra økonomien)
    MaxPosition = 250000,      -- høyst så mange kroner i én aksje per person (regnet med dagens kurs)
    MaxMove = 0.02,            -- kursen endres høyst så mye per oppdatering (2 %)
    KeepDays = 400,            -- så lenge kurshistorikken tas vare på
    Exclude = {},              -- jobber som aldri skal på børsen
    -- Kortnavn og farge per jobb. Jobber som ikke står her får tre bokstaver fra navnet.
    Symbols = {
        pizzathis = { 'PIZ', '#e8553e' }, kebab = { 'KEB', '#f5b83d' }, realestate = { 'DYN', '#3fae7a' },
        cardealer = { 'PDM', '#3d7dd8' }, cardealer3 = { 'R68', '#c46a2f' }, mechanic = { 'ABS', '#9aa1a9' },
        mechanic2 = { 'ARP', '#7b8cd6' }, lawyer = { 'PAR', '#b08158' }, bergning = { 'TRB', '#e2384f' },
    },
    Fruitcoin = { sym = 'FRC', name = 'Fruitcoin', color = '#8bc53f', start = 30000 },
}

---------------------------------------------------------------------------------------------------
-- Mobilbank (telefonens egen bank, erstatter shift-faktura)
---------------------------------------------------------------------------------------------------

-- Pengene er spillerens bankpenger i qbx_core. Bedriftspenger ligger i tgg_banking_accounts.
-- Kontoutskriften viser alle endringer på bankkontoen, også lønn og kjøp i butikk.
Config.Bank = {
    -- Overføring mellom personer: gratis opp til FreeLimit24h til samme mottaker per døgn, ellers
    -- FeePercent i gebyr. Ingen kan sende mer enn YearlyLimit totalt på 365 dager.
    FreeLimit24h = 20000,
    YearlyLimit = 500000,
    FeePercent = 1,
    MaxAmount = 1000000,
    -- Forsinkelsesgebyr: GraceDays etter forfall kommer første gebyr på Percent, så ett nytt steg
    -- hver EscalateDays.
    LateFee = { Percent = 5, GraceDays = 7, EscalateDays = 2 },
    -- Laveste rang som kan sende faktura fra bedriften. Bedrifter som ikke står her: alle ansatte.
    CompanyInvoiceMinGrade = { police = 12, ambulance = 10 },
    KeepDays = 120,       -- så lenge kontoutskriften tas vare på
    -- Tekst i kontoutskriften for grunnene andre ressurser oppgir når de flytter bankpenger.
    Reasons = {
        ['shift-nav-paycheck'] = 'Lønn', paycheck = 'Lønn', ['shift_management-bonus'] = 'Bonus',
        ['hospital-checkin'] = 'Sykehuset', ['hospital-refund'] = 'Sykehuset, tilbakebetaling',
        ['bilutleie-depositum'] = 'Bilutleie, depositum', ['bilforhandler:provisjon'] = 'Provisjon',
        ['bilforhandler:innbytte'] = 'Innbytte av bil', ['moneywash-payout'] = 'Utbetaling',
    },
}

---------------------------------------------------------------------------------------------------
-- Lyder (GTA sine egne, som i npwd)
---------------------------------------------------------------------------------------------------

-- Ringetonene spilles fra karakteren, sa folk rundt deg horer dem. Meldingslyden er "Text_Arrive_Tone"
-- fra telefonlydene til hver hovedperson. Spilleren velger i Innstillinger -> Lyd og volum.
Config.Sounds = {
    Ringtones = { ifruit = 'PHONE_GENERIC_RING_01', bord = 'PHONE_GENERIC_RING_02', gammel = 'PHONE_GENERIC_RING_03' },
    Notifications = {
        standard = 'Phone_SoundSet_Default', michael = 'Phone_SoundSet_Michael',
        trevor = 'Phone_SoundSet_Trevor', franklin = 'Phone_SoundSet_Franklin',
    },
}

