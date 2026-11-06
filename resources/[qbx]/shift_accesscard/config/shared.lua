Config = {}

-- Hvilke avdelinger systemet kjenner til. Nye avdelinger legges til her og i de tre
-- tabellene under (CardIssuers/CardManagers/SerialPrefix) - alt annet er allerede generisk.
-- `logo` peker pa en fil i web/img/ som vises pa selve kortet. Politiet sin er den ekte,
-- offisielle logoen (levert av brukeren); ambulansen sin er kun en generisk plassholder inntil
-- en faktisk etats-logo leveres pa samme mate.
-- `shortLabel` er etatsordet slik det faktisk star trykt pa et fysisk tjenestebevis
-- (kun "POLITI", ikke "POLITIET") - brukes utelukkende av tjenestebevis-visningen.
-- `units` er en valgfri, utvidbar "under-avdeling" per etat (vises i enhets-baandet pa selve
-- kortet, f.eks. "KRIPOS") - en fast liste her, valgt per kort i administrasjons-UI-en. Legg til
-- flere ved bare a utvide listen. REKKEFOLGEN HER ER OGSA ET HIERARKI (brukt av dor-krav sin
-- `minUnit`, se Config.Doors under og server/doorhook.lua sin unitRank()): forste enhet er
-- LAVEST rangert (patrulje for politiet - alle andre enheter har derfor automatisk tilgang til
-- alt patruljen har tilgang til), siste er HOYEST (direktoratet - se ogsa Config.MasterUnits,
-- som gir direktoratet ubetinget tilgang til ALLE dorer uansett etat/enhets-krav).
Config.Departments = {
    police = {
        label = 'Politiet',
        shortLabel = 'POLITI',
        color = '#1b3a6b',
        logo = 'img/politiet-logo.svg',
        -- `item` er ox_inventory-item-navnet dette kortet skrives ut som (se
        -- data/items.lua i ox_inventory) - hver etat har sitt eget item (samme visningsnavn
        -- "Adgangskort", men eget ikon), slik at man kan se pa selve inventory-slotten hvilken
        -- etat et kort tilhorer uten a apne det.
        item = 'politi_adgangskort',
        units = {
            { key = 'patrulje', label = 'Patrulje' },
            { key = 'kripos', label = 'Kripos' },
            { key = 'patale', label = 'Påtale' },
            { key = 'utrykningspolitiet', label = 'Utrykningspolitiet' },
            { key = 'politihogskolen', label = 'Politihøgskolen' },
            { key = 'direktoratet', label = 'Direktoratet' },
        },
    },
    ambulance = {
        label = 'Ambulansetjenesten',
        shortLabel = 'AMBULANSE',
        color = '#a11f2b',
        logo = 'img/ambulance-generic.svg',
        item = 'helse_adgangskort',
        units = {
            { key = 'ambulanse', label = 'Ambulanse' },
        },
        -- `cardStyle = 'hospital'` bytter selve ADGANGSKORT-visningen (web/index.html sin
        -- #hospital-card, IKKE tjenestebeviset) til en sykehus-ID-badge-stil i stedet for
        -- standard-politikortet - se web/css/style.css. `cardSubLines` er FASTE linjer under
        -- etatsnavnet (kun klinikk-niva na - IKKE avdeling) - den ENESTE dynamiske linjen er
        -- kortets faktiske Avdeling (unitLabel, valgt per kort i administrasjons-UI-en akkurat
        -- som politiets Kripos/Patrulje), som web/js/app.js legger til automatisk under denne.
        -- `cardFooterOrg` brukes kun som alt-tekst pa logoen (selve navnet star allerede skrevet
        -- inni `cardFooterLogo`-bildet). `logo` over brukes fortsatt andre steder (f.eks.
        -- vannmerket pa selve kortet og eventuelt admin-UI-ikoner) - `cardFooterLogo` er en EGEN,
        -- ekte logo-fil kun for bunnlinjen pa dette kortet.
        cardStyle = 'hospital',
        cardSubLines = { 'Prehospital Klinikk' },
        cardFooterLogo = 'img/oslo-universitetssykehus-logo.png',
        cardFooterOrg = 'Oslo universitetssykehus',
    },
}

-- Hvem som kan skrive ut NYE kort (minimum grade.level pa jobben).
Config.CardIssuers = {
    police = { minGrade = 2 },
    ambulance = { minGrade = 2 },
}

-- Hvem som kan deaktivere/reaktivere/soke opp/administrere ANDRES kort.
Config.CardManagers = {
    police = { minGrade = 3 },
    ambulance = { minGrade = 3 },
}

-- Serienummer-format: <PREFIX>-<AAR>-<6 siffer>
Config.SerialPrefix = {
    police = 'POL',
    ambulance = 'EMS',
}

-- Kort med en av disse enhetene ("avdeling" i UI-en, se `units` over) far MESTERTILGANG: apner
-- ALLE konfigurerte dorer i systemet uansett hvilken etat/avdeling doren selv krever, og uansett
-- eventuell krevd spesialtilgang (kun StrictCardOwner respekteres fortsatt, se FindUsableCardForDoor
-- i server/doorhook.lua). Tenkt for en overordnet direktorat-rolle som skal kunne bevege seg fritt
-- pa tvers av alle avdelinger/etater - IKKE det samme som CardManagers (som handler om a
-- ADMINISTRERE kort, ikke a bruke dem pa dorer).
Config.MasterUnits = {
    police = { 'direktoratet' },
}

-- Skal et nytt kort automatisk deaktivere personens eldre AKTIVE kort i samme avdeling?
Config.NewCardInvalidatesOldCards = false

-- Skal aktive kort automatisk deaktiveres nar spilleren mister/bytter bort jobben kortet gjelder for?
Config.DisableCardsOnJobLoss = true

-- false = den som fysisk har kortet i inventar kan forsoke a bruke det pa en dor (mer RP for tyveri/lan).
-- true  = kortet fungerer kun for den registrerte eieren, selv om andre har det fysisk.
Config.StrictCardOwner = false

-- Pa etter forslag: kort som ikke fornyes gar ut pa dato og slutter a virke pa dorer (lazy-utlopt
-- neste gang kortet slas opp, se GetCardBySerial). Sett enabled=false for a skru av decay helt.
Config.CardExpiry = {
    enabled = true,
    durationDays = 45, -- ~1,5 maned
}

-- Kort som har vaert DEAKTIVERT (status='inactive' - altsa aktivt deaktivert av en admin eller
-- automatisk ved jobbtap, IKKE 'expired' som er en egen tilstand kortet kan fornyes fra) i mer enn
-- `afterDays` dager blir permanent slettet fra databasen (server/cleanup.lua). Historikken i
-- shift_accesscard_log beholdes uendret - dette rydder kun bort selve kort-raden.
Config.DeactivatedCardWipe = {
    enabled = true,
    afterDays = 14,
    checkIntervalMinutes = 60,
}

-- NB: ikke lenger håndhevet noe sted (dørene sjekker ikke lenger nivå, se server/doorhook.lua) -
-- stående ubrukt/dormant siden UI-en for å faktisk SETTE et nivå på et kort også er fjernet.
-- Beholdt urørt (kolonnen finnes fortsatt i databasen) i tilfelle det trengs igjen senere.
Config.AccessLevels = {
    { level = 1, label = 'Standard' },
    { level = 2, label = 'Supervisor' },
    { level = 3, label = 'Ledelse' },
}

-- Katalog over navngitte permissions som kan tildeles enkeltkort (i tillegg til access_level),
-- for a gi spesifikke personer tilgang til spesialomrader uten a heve hele tilgangsnivaet deres.
Config.KnownPermissions = {
    'evidence_room',
    'armory',
    'holding_cells',
    'server_room',
}

Config.Logging = {
    database = true,
    console = false,
    discord = {
        enabled = false,
        webhookUrl = '',
    },
}

-- Gjenbruker samme Fivemanage-konto/nokkel som shift_mugshot_sync (samme prosjekt/kvote).
-- Vurder a sentralisere denne (f.eks. et felles config-eksport) fremfor a duplisere hemmeligheten
-- pa tvers av ressurser hvis den roteres.
-- Sanity-cap mot en korrupt/uventet stor data-URI.
Config.MaxPhotoBytes = 5 * 1024 * 1024

-- Hvor langt unna en ansatt kan sta for a kunne velges som mal for "Ta bilde av ansatt i naerheten".
Config.NearbyPhotoRange = 5.0

-- Prop som holdes i handen nar kortet vises (samme monster som shift_idcard).
Config.CardProp = 'prop_franklin_dl'

Config.CardView = {
    closeKey = 'Backspace',
    autoCloseMs = 8000,
}

-- Vis kortet til naermeste spiller (innen rekkevidde) i stedet for til deg selv, som med et
-- fysisk ID-kort man holder opp. Skrudd av = kortet vises alltid kun til deg selv.
Config.AllowShowToOthers = true
Config.ShowToOthersRange = 2.0

-- Statiske dor-krav som lastes inn (upsertes) i databasen ved oppstart. Etter at en admin har
-- opprettet en dor i ox_doorlock (kommandoen /doorlock), noter dor-id-en og legg den inn her,
-- ELLER bruk kommandoen /accesscard adddoor <doorlockId> <department> [minUnit] [permission]
-- in-game (krever CardManagers-rettighet) - den skriver direkte til databasen uten restart.
-- `minUnit` er valgfri (nil = apen for alle enheter i etaten) - MA vaere en av nokkel-verdiene i
-- Config.Departments[department].units. REKKEFOLGEN pa den listen ER hierarkiet (forste = lavest,
-- f.eks. "patrulje" for politiet - siste = hoyest, f.eks. "direktoratet") - en dor krevd til den
-- laveste enheten er derfor i praksis apen for absolutt alle enheter.
---@type { doorlockId: number, department: string, minUnit: string?, requiredPermission: string?, label: string? }[]
Config.Doors = {
    -- { doorlockId = 1, department = 'police', minUnit = 'patrulje', label = 'Politistasjon - bakinngang' },
}
