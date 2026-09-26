Config = {}

-- ============================================================
-- GRUNNLEGGENDE
-- ============================================================

-- Høyeste mulige stressnivå. Stress klemmes alltid mellom 0 og denne verdien.
Config.MaksStress = 100

-- ============================================================
-- KAMP (skyting, nærkamp, det å ta skade)
-- ============================================================
Config.Kamp = {
    aktivert = true,

    -- Hvor mange sekunder uten kamp-relatert aktivitet før spilleren regnes
    -- som "ute av kamp" igjen.
    kampSluttEtter = 15,

    -- Et nytt "skudd" som kommer mer enn dette antall sekunder etter forrige
    -- teller som starten på en NY skuddgruppe. Skudd som kommer tettere enn
    -- dette regnes som del av samme gruppe (automatvåpen spammer ikke stress
    -- per kule, de holder bare gruppen "åpen" lenger).
    skuddCooldown = 2,

    -- Stress for det aller første skuddet i en ny gruppe. Dette er også
    -- taket for hva ett enkeltstående skudd (som ikke følges opp) gir.
    stressForsteSkudd = 1,

    -- Ekstra stress for hvert påfølgende "skuddCooldown"-intervall gruppen
    -- holdes åpen (dvs. spilleren fortsetter å skyte). En kort byge på
    -- 2-5 skudd rekker typisk å utløse denne én gang, en lang skuddveksling
    -- utløser den flere ganger - men aldri mer enn maksStressPerMinutt totalt.
    stressPerSkuddgruppe = 2,

    -- Flatt stress når spilleren tar skade fra en annen spiller/NPC.
    stressVedSkade = 4,

    -- Stress per registrerte nærkampstreff (både gitt og mottatt).
    stressPerNaerkampTreff = 2,

    -- Liten ekstra stress når spilleren er i aktiv kamp OG har mer enn én
    -- annen person svært nær seg samtidig. Gis maks én gang per intervall,
    -- slik at det forblir en LITEN ekstra-bonus og ikke overtar for
    -- skyting/skade som hovedkilde i en stor kamp.
    stressEkstraPerAngriper = 1,
    flereAngripereIntervallSekunder = 10,

    -- Avstand (meter) for at en fiendtlig NPC/spiller skal telle som "svært nær".
    fiendtligAvstand = 5.0,

    -- Makstak for hvor mye stress kamp-kategorien kan gi i løpet av 60 sekunder.
    maksStressPerMinutt = 30,
}

-- ============================================================
-- FARLIG KJØRING (valgfritt, kan skrus helt av)
-- ============================================================
Config.FarligKjoring = {
    aktivert = true,

    -- -- Høy hastighet over tid --
    hastighetAktivert = true,
    minimumHastighet = 160.0, -- km/t
    tidForStress = 15, -- sekunder sammenhengende over grensen før stress utløses
    stressPerIntervall = 2, -- gis for hvert "tidForStress"-intervall som fortsetter

    -- -- Kraftige kollisjoner --
    kollisjonAktivert = true,
    kollisjonMinimumHastighet = 90.0, -- km/t rett før smellet
    kollisjonHelseterskel = 150, -- fall i karosseri-helse som regnes som "kraftig"
    stressMinKollisjon = 3,
    stressMaksKollisjon = 8,

    -- -- Kjøring mot trafikken --
    motTrafikkAktivert = true,
    tidMotTrafikkForStress = 10, -- sammenhengende sekunder mot trafikken
    stressMotTrafikk = 2,

    -- -- Nestenulykker (brå oppbremsing uten faktisk kollisjon) --
    -- Fartsfallet måles mellom to påfølgende sjekk-intervaller (Config.Ytelse.sjekkIntervall).
    nestenulykkerAktivert = true,
    nestenulykkeFartsfallKmt = 40.0, -- fartsfall som regnes som brå oppbremsing
    nestenulykkerForStress = 3, -- antall nestenulykker innenfor kort tid...
    nestenulykkerVindu = 20, -- ...i løpet av så mange sekunder...
    stressPerNestenulykkeSerie = 3, -- ...gir denne mengden stress

    -- Makstak for hvor mye stress farlig kjøring kan gi i løpet av 60 sekunder.
    maksStressPerMinutt = 12,
}

-- ============================================================
-- ANDRE VALGFRIE STRESSKILDER
-- Hver kan skrus av/på uavhengig av de andre.
-- ============================================================

Config.LavHelse = {
    aktivert = false,
    helseterskel = 40, -- av 100 (GetEntityHealth - 100)
    tidForStress = 30, -- sammenhengende sekunder under terskelen
    stressPerIntervall = 1,
}

Config.FallSkade = {
    aktivert = false,
    minimumSkade = 10, -- helsepoeng tapt i fallet for at det skal telle
    stressPerFall = 3,
    stressMaksPerFall = 6,
}

Config.LangvarigSprint = {
    aktivert = false,
    minimumTidSekunder = 20, -- sammenhengende sprint MENS spilleren er i kamp
    stressPerIntervall = 1,
    intervallSekunder = 15,
}

Config.OmringetAvFiender = {
    aktivert = false,
    antallForTrigger = 3, -- antall fiendtlige NPC-er/spillere
    radius = 8.0,
    stressPerIntervall = 2,
    intervallSekunder = 10,
}

-- Felles makstak (per 60 sekunder) for SUMMEN av alle kildene over.
Config.Valgfritt = {
    maksStressPerMinutt = 15,
}

-- ============================================================
-- NATURLIG REDUKSJON
-- ============================================================
Config.NaturligReduksjon = {
    -- Spilleren må ha vært utenfor aktiv kamp/fare i minst så mange sekunder
    -- før stress begynner å synke naturlig igjen.
    tryggTidForReduksjon = 30,

    -- Hvor ofte (sekunder) stress reduseres når vilkårene over er oppfylt.
    intervall = 12,

    -- Hvor mye stress som fjernes per intervall.
    mengde = 1,
}

-- ============================================================
-- TRYGGE OMRÅDER
-- Bruker ox_lib sine soner (lib.zones). Støtter 'boks', 'sfaere' og 'poly'.
-- Sett inn egne koordinater/radius for serveren din under.
-- ============================================================
Config.TryggeOmrader = {
    {
        navn = 'Skytebane',
        type = 'sfaere',
        koordinater = vector3(0.0, 0.0, 0.0), -- SETT INN KOORDINATER
        radius = 30.0,
        deaktiverSkyting = true,
    },
    {
        navn = 'Treningsomrade',
        type = 'sfaere',
        koordinater = vector3(0.0, 0.0, 0.0), -- SETT INN KOORDINATER
        radius = 20.0,
        deaktiverNaerkamp = true,
    },
    {
        navn = 'Sykehus',
        type = 'sfaere',
        koordinater = vector3(0.0, 0.0, 0.0), -- SETT INN KOORDINATER
        radius = 40.0,
        raskereReduksjon = true,
        reduksjonMultiplikator = 2.0,
    },
    -- Spillerens hjem håndteres normalt av boligsystemet (f.eks. shift_properties)
    -- som kaller exports.shift_stress:SettSoneStatus(...) selv når spilleren er
    -- hjemme, i stedet for en fast sone her - se README.
}

-- ============================================================
-- EFFEKTER PER STRESSNIVÅ
-- Alt kan justeres eller skrus av uavhengig av resten.
-- ============================================================
Config.Effekter = {
    -- Under denne grensen skjer det aldri noe.
    startNivaa = 25,

    terskler = {
        {
            min = 25, maks = 49,
            intervallMinMs = 60000, intervallMaksMs = 90000,
            lyd = true, lydNavn = 'Heartbeat_Freefall', lydSett = 'PLAYER_FREEFALL_SOUNDS', lydVolum = 0.35,
            kameraSkjelv = false,
            postFx = false,
        },
        {
            min = 50, maks = 74,
            intervallMinMs = 45000, intervallMaksMs = 60000,
            lyd = true, lydNavn = 'Heartbeat_Freefall', lydSett = 'PLAYER_FREEFALL_SOUNDS', lydVolum = 0.5,
            kameraSkjelv = true, skjelvType = 'HAND_SHAKE', skjelvStyrke = 0.15, skjelvVarighetMs = 1500,
            postFx = true, postFxNavn = 'DrugsDrivingIn', postFxVarighetMs = 1800,
        },
        {
            min = 75, maks = 89,
            intervallMinMs = 30000, intervallMaksMs = 45000,
            lyd = true, lydNavn = 'Heartbeat_Freefall', lydSett = 'PLAYER_FREEFALL_SOUNDS', lydVolum = 0.65,
            kameraSkjelv = true, skjelvType = 'DRUNK_SHAKE', skjelvStyrke = 0.25, skjelvVarighetMs = 2200,
            postFx = true, postFxNavn = 'DrugsDrivingIn', postFxVarighetMs = 2800,
        },
        {
            min = 90, maks = 100,
            intervallMinMs = 40000, intervallMaksMs = 60000, -- lang cooldown, jf. krav om at 90-100 skal være sjeldne
            lyd = true, lydNavn = 'Heartbeat_Freefall', lydSett = 'PLAYER_FREEFALL_SOUNDS', lydVolum = 0.8,
            kameraSkjelv = true, skjelvType = 'DRUNK_SHAKE', skjelvStyrke = 0.35, skjelvVarighetMs = 3000,
            postFx = true, postFxNavn = 'FocusIn', postFxVarighetMs = 3000, -- midlertidig tunnelsyn-følelse
        },
    },
}

-- ============================================================
-- INTEGRASJON MED SHIFT_DRUGS
-- ============================================================
Config.ShiftDrugs = {
    aktivert = true,
    ressursnavn = 'shift_drugs',
    maksEndringPerKall = 25,
    loggEndringer = false,
}

-- ============================================================
-- GENERELL SIKKERHET FOR NETTVERKS-EVENTS
-- ============================================================
Config.Sikkerhet = {
    -- Minste tid (ms) mellom hver gang SAMME spiller kan trigge
    -- shift_stress:server:leggTilStress / fjernStress over nettverket.
    nettverkCooldownMs = 1000,

    -- Absolutt tak per enkelthendelse fra klient-deteksjon (kamp/kjøring/valgfritt),
    -- uavhengig av per-minutt-takene over. Ren "kan ikke bli helt syk i hodet"-sikring.
    maksPerHendelse = 10,
}

-- ============================================================
-- YTELSE
-- ============================================================
Config.Ytelse = {
    -- Vanlige situasjonssjekker (helse, nærhet, kjøring, sone-status).
    sjekkIntervall = 1000,

    -- Skudd-deteksjon: rask puls mens spilleren faktisk har et våpen ute,
    -- treg puls (bare en enkel våpen-sjekk) ellers.
    skytingTickAktiv = 150,
    skytingTickInaktiv = 1000,

    -- Naturlig reduksjon / kamp-timeout / modifikator-opprydding (server).
    -- Styres normalt av Config.NaturligReduksjon.intervall, men aldri raskere enn dette.
    minimumServerTickMs = 5000,
}

-- ============================================================
-- FEILSØKING
-- ============================================================
Config.Feilsoking = {
    aktivert = false,
}

-- ============================================================
-- SPRÅK
-- Denne ressursen leverer kun locales/no.json (ingen engelsk fil, etter
-- ønske). ox_lib sin lib.locale() prøver alltid å laste 'en' først uansett
-- convar - siden vi bevisst ikke har en en.json, gjør vi det trygt selv:
-- last norsk direkte, og fall tilbake til å lese filen manuelt hvis
-- lib.locale sin egen 'en'-innlasting skulle stoppe opp.
-- ============================================================
CreateThread(function()
    local aapnet = pcall(lib.locale, 'no')

    if not aapnet or not next(lib.getLocales()) then
        local raw = LoadResourceFile(cache.resource, 'locales/no.json')
        local data = raw and json.decode(raw) or {}
        local dict = lib.getLocales()

        for key, value in pairs(data) do
            dict[key] = value
        end
    end
end)
