Config = {}

-- Hvilke avdelinger systemet kjenner til. Nye avdelinger legges til her og i de tre
-- tabellene under (CardIssuers/CardManagers/SerialPrefix) - alt annet er allerede generisk.
-- `logo` peker pa en fil i web/img/ som vises pa selve kortet. Politiet sin er den ekte,
-- offisielle logoen (levert av brukeren); ambulansen sin er kun en generisk plassholder inntil
-- en faktisk etats-logo leveres pa samme mate.
-- `shortLabel` er etatsordet slik det faktisk star trykt pa et fysisk tjenestebevis
-- (kun "POLITI", ikke "POLITIET") - brukes utelukkende av tjenestebevis-visningen.
-- `units` er en valgfri, utvidbar "under-avdeling" per etat (vises i enhets-baandet pa selve
-- kortet, f.eks. "KRIPOS") - fungerer pa samme mate/niva som Config.AccessLevels: en fast liste
-- her, valgt per kort i administrasjons-UI-en. Legg til flere ved bare a utvide listen.
Config.Departments = {
    police = {
        label = 'Politiet',
        shortLabel = 'POLITI',
        color = '#1b3a6b',
        logo = 'img/politiet-logo.svg',
        units = {
            { key = 'patrulje', label = 'Patrulje' },
            { key = 'kripos', label = 'Kripos' },
            { key = 'patale', label = 'Påtale' },
            { key = 'utrykningspolitiet', label = 'Utrykningspolitiet' },
            { key = 'politihogskolen', label = 'Politihøgskolen' },
        },
    },
    ambulance = {
        label = 'Ambulansetjenesten',
        shortLabel = 'AMBULANSE',
        color = '#a11f2b',
        logo = 'img/ambulance-generic.svg',
        units = {
            { key = 'ambulanse', label = 'Ambulanse' },
        },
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
    console = true,
    discord = {
        enabled = false,
        webhookUrl = '',
    },
}

-- Gjenbruker samme Fivemanage-konto/nokkel som shift_mugshot_sync (samme prosjekt/kvote).
-- Vurder a sentralisere denne (f.eks. et felles config-eksport) fremfor a duplisere hemmeligheten
-- pa tvers av ressurser hvis den roteres.
Config.FivemanageApiKey = 'K3Ak8tmsKSFuvQhIk53c4iKdCRQfaBLF'
-- 5MB sanity-cap. Hoyere enn shift_mugshot_sync sin 3MB fordi client/photo.lua sin
-- screenshot-basic-fangst (full skjermopplosning) gir storre bilder enn en ren pedheadshot-tekstur.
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
-- ELLER bruk kommandoen /accesscard adddoor <doorlockId> <department> <minLevel> [permission]
-- in-game (krever CardManagers-rettighet) - den skriver direkte til databasen uten restart.
---@type { doorlockId: number, department: string, minAccessLevel: number, requiredPermission: string?, label: string? }[]
Config.Doors = {
    -- { doorlockId = 1, department = 'police', minAccessLevel = 1, label = 'Politistasjon - bakinngang' },
}
