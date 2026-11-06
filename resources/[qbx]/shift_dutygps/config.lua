-- shift_dutygps - tjeneste-GPS for politi og helse.
--
-- Serveren er autoritativ for ALT: jobb, vakt, item, kallesignal, routing bucket,
-- posisjon, heading, kjoretoy, sjafor og gruppering. Klienten mottar ferdig state og
-- gjor kun opptegning og interpolering. Ingenting i denne fila kan utnyttes av en
-- modifisert klient - den fins pa klienten kun fordi blip-utseendet tegnes der.

Config = {}

-- ===========================================================================
-- ITEM
-- ===========================================================================

-- Itemet som brukes for a sla GPS-en av og pa. Ma finnes i ox_inventory/data/items.lua
-- med consume = 0 og server = { export = 'shift_dutygps.useGpsItem' }.
Config.GPSItem = 'tjeneste_gps'

-- Minste tid mellom to itembruk per spiller (ms). Hindrer at rask dobbeltbruk
-- toggler GPS-en to ganger.
Config.UseCooldown = 400

-- ===========================================================================
-- JOBBER OG SYNLIGHET
-- ===========================================================================

-- Jobber som i det hele tatt kan bruke tjeneste-GPS. Nokkelen er job.name
-- (IKKE job.type) - nye jobber ma legges inn eksplisitt her.
Config.AllowedJobs = {
    police = true,
    ambulance = true
}

-- Hvem ser hvem. Ytre nokkel = mottakerens jobb, indre nokkel = jobbene mottakeren
-- far se. En jobb ma ha seg selv listet for a se sine egne kolleger.
--
-- Matrisen styrer ogsa GRUPPETELLINGEN: en mottaker teller kun enheter den har lov
-- til a se. Hvis politiet senere ikke far se mechanic, og en politimann sitter i
-- bilen til en mechanic, ser politiet "S-32" - aldri "S-32 * 2".
Config.Visibility = {
    police = {
        police = true,
        ambulance = true
    },
    ambulance = {
        police = true,
        ambulance = true
    }
}

-- Ma mottakeren selv ha GPS-en aktiv for a se andre?
--   true  = GPS-en er en fysisk enhet; har du den ikke pa, ser du ingenting.
--   false = tillatt jobb + pa vakt er nok, selv uten item eller aktivert GPS.
Config.ReceiveRequiresGPSActive = true

-- Skal GPS-en respektere routing buckets? Spillere i egen bucket (karaktervalg,
-- provekjoring hos bilforhandler, admin-instanser) blir da usynlige for andre,
-- og ser heller ikke andre selv.
Config.RespectRoutingBuckets = true

-- ===========================================================================
-- KALLESIGNAL
-- ===========================================================================

-- Hvilket lb-tablet MDT kallesignalet hentes fra, per jobb.
Config.MDTDepartments = {
    police = 'Police',
    ambulance = 'Ambulance'
}

-- Hvor lenge et oppslag caches for det hentes pa nytt (ms). Lavere verdi = raskere
-- effekt nar noen endrer kallesignal i MDT-en, men flere kall mot lb-tablet.
Config.CallsignCacheTTL = 15000

-- Kallesignal som regnes som ugyldige (sammenlignes i lowercase, uten mellomrom
-- i start og slutt). Tom streng er alltid ugyldig.
Config.InvalidCallsigns = {
    ['no callsign'] = true,
    ['none'] = true,
    ['n/a'] = true,
    ['-'] = true
}

-- Hvis bade lb-tablet-exporten og SQL-fallbacken feiler (lb-tablet stoppet, database
-- nede): behold sist kjente kallesignal fra cache i stedet for a sla av GPS-en.
Config.KeepCallsignOnLookupFailure = true

-- ===========================================================================
-- FARGER
-- ===========================================================================

-- Farge per kallesignal-prefiks. Prefiks = ALT for forste bindestrek:
--   S-32    -> 'S'
--   SP-32   -> 'SP'
--   11-1111 -> '11'
--   Uten bindestrek brukes hele kallesignalet som prefiks.
--
-- VIKTIG: nokkelen ma alltid vaere en STRENG, ogsa for tallprefiks. Skriv ['11'] = 1,
-- ikke [11] = 1 - et tallprefiks med tallnokkel vil aldri matche.
-- Oppslaget er ikke case-sensitivt.
--
-- Vanlige GTA blip-farger: 0 hvit, 1 rod, 2 gronn, 3 bla, 5 gul, 7 fiolett,
-- 11 lysegronn, 12 lysebla, 15 cyan, 17 oransje. Full liste finnes i FiveM-docs.
Config.CallsignColors = {
    ['S'] = 3,   -- bla
    ['L'] = 5,   -- gul
    ['T'] = 17,  -- oransje
    ['K'] = 7,   -- fiolett
    ['H'] = 1,   -- rod
    ['11'] = 1   -- rod (ambulanse med numerisk format)
}

-- Brukes nar prefikset ikke finnes i tabellen over.
Config.DefaultColor = 3

-- ===========================================================================
-- BLIPS
-- ===========================================================================

Config.MainSprite = 1       -- hovedmarkoren, lik for alle enheter uansett kjoretoy
Config.BlipScale = 0.85
Config.ShortRange = false   -- false = synlig over hele kartet, ikke bare naer deg
Config.BlipDisplay = 2      -- 2 = bade minimap og hovedkart
Config.BlipCategory = 7     -- seksjonen blipsene havner i pa pausekartet
Config.ShowHeightIndicator = false
Config.ShowFriendIndicator = false

-- Outline rundt blipen. Gir sirkelen og retningstrekanten en kontrastkant, slik at
-- de leses tydelig mot kartet uansett bakgrunn.
Config.ShowOutlineIndicator = false -- av: kanten ble en svart blurring rundt blipen

-- Fargen pa outlinen, som { r, g, b } 0-255. Sett til false for a la GTA velge selv.
Config.OutlineColour = { 12, 32, 42 }

-- Din EGEN blip vises kun nar Config.Debug er pa. I normal drift ser du ikke deg selv
-- pa kartet - spillerpilen din er der allerede.
--
-- Dette gjelder kun blipen som representerer DEG ALENE (til fots, eller alene i et
-- kjoretoy). Sitter du sammen med andre, vises alltid gruppeblipen, for den
-- representerer hele patruljen og ikke bare deg.

-- Retningsindikator:
--   'native' = GTA sin innebygde heading-indikator pa selve hovedblipen. Spillet
--              tegner trekanten UTENFOR sirkelen med et mellomrom, og roterer den
--              etter SetBlipRotation. EN blip - ingen ekstra oppforing i kartlegenden,
--              og det er dette som gir utseendet sirkel + mellomrom + trekant.
--   'sprite' = egen blip med Config.DirectionSprite oppa hovedblipen. To blips per
--              enhet, og trekanten ligger da INNI sirkelen i stedet for utenfor.
--   'off'    = ingen retningsindikator
Config.DirectionMode = 'native'
Config.DirectionSprite = 443
Config.DirectionScale = 0.90
Config.DirectionBlipDisplay = 2

-- Hvor mange meter foran enheten retningsblipen skal ligge. 0.0 = rett oppa
-- hovedblipen. Kun i bruk nar DirectionMode = 'sprite'.
Config.DirectionOffset = 0.0

-- ===========================================================================
-- KJORETOYGRUPPERING
-- ===========================================================================

Config.GroupVehicles = true

-- Navnet pa en gruppe med flere GPS-aktive. Forste verdi er eierens kallesignal,
-- andre er antallet GPS-aktive mottakeren har lov til a se. Ved en person brukes
-- kallesignalet alene - aldri "S-32 * 1".
Config.GroupNameFormat = '%s * %d'

-- ===========================================================================
-- SYNK OG INTERPOLERING
-- ===========================================================================

-- Hvor ofte serveren sender ny posisjon (ms). Klienten interpolerer mellom
-- oppdateringene, sa lavere verdi gir ikke jevnere bevegelse - bare mer trafikk.
Config.PositionUpdateInterval = 750

-- Flytter en enhet seg lenger enn dette mellom to oppdateringer (meter), snapper
-- blipen i stedet for a gli. 75 m pa 750 ms tilsvarer ca. 360 km/t.
Config.TeleportThreshold = 75.0

-- Smart teleportvakt: snap bare hvis spranget ogsa er mye storre enn forrige
-- bevegelse. Lar fly og raske helikoptre gli jevnt selv over terskelen, mens
-- ekte teleportering fortsatt snapper.
Config.SmartTeleport = true
Config.SmartTeleportFactor = 3.0

-- Ingen oppdatering pa sa lenge (ms) = blipen fryses pa siste kjente posisjon.
-- Det ekstrapoleres aldri videre.
Config.StaleTimeout = 1500

-- Ingen oppdatering pa sa lenge (ms) = blipen fjernes helt.
Config.RemoveTimeout = 10000

-- ===========================================================================
-- LIFECYCLE
-- ===========================================================================

Config.DisableOnOffDuty = true      -- av vakt -> GPS av
Config.DisableOnItemRemoved = true  -- item borte -> GPS av
Config.DisableOnJobChange = true    -- jobbendring -> GPS av

-- ===========================================================================
-- VARSLER
-- ===========================================================================

Config.Notifications = {
    title = 'Tjeneste-GPS',

    enabled = { type = 'success', text = 'Tjeneste-GPS aktivert' },
    disabled = { type = 'inform', text = 'Tjeneste-GPS deaktivert' },

    noJob = { type = 'error', text = 'Du har ikke tilgang til tjeneste-GPS.' },
    offDuty = { type = 'error', text = 'Du ma vaere i tjeneste for a aktivere tjeneste-GPS.' },
    noItem = { type = 'error', text = 'Du har ikke GPS-enheten.' },
    noCallsign = { type = 'error', text = 'Du ma ha et gyldig kallesignal for a aktivere tjeneste-GPS.' },

    -- Tvangsdeaktivering. %s erstattes av arsaken under.
    forced = { type = 'warning', text = 'Tjeneste-GPS ble deaktivert fordi %s' },
    reasonDuty = 'du gikk av vakt.',
    reasonJob = 'jobben din endret seg.',
    reasonItem = 'du ikke lenger har GPS-enheten.',
    reasonCallsign = 'kallesignalet ditt ikke er gyldig.'
}

-- ===========================================================================
-- DEBUG
-- ===========================================================================

-- Skriver tilstandsoverganger til konsollen (aktivering, deaktivering med arsak,
-- eierbytte, nye/fjernede enheter, duplikate kallesignal). Aldri per tick.
Config.Debug = false

Config.DebugCommand = 'dutygps_debug'
Config.DebugAce = 'group.admin'

-- TEST-PEDER
--
-- Lar deg teste kjoretoygruppering helt alene: /dutygps_testped spawner en ped som
-- oppforer seg som en ekte GPS-aktiv tjenesteperson. Peden kopierer modellen til en
-- faktisk spiller (deg selv om ingen annen oppgis), far sitt eget kallesignal, og gar
-- gjennom nøyaktig samme gruppering, synlighet og blip-logikk som alle andre enheter.
--
-- Sitter du i et kjoretoy nar du kjorer kommandoen, settes peden rett inn i forste
-- ledige sete - da ser du "S-32 * 2" med en gang.
--
-- Kommandoene virker kun nar Config.Debug er pa.
Config.TestPedCommand = 'dutygps_testped'
Config.TestPedClearCommand = 'dutygps_testped_fjern'

-- Kallesignal som brukes nar du ikke oppgir et selv. %d erstattes av et lopenummer.
Config.TestPedCallsignFormat = 'T-%02d'

-- Hvor mange test-peder som kan finnes samtidig.
Config.TestPedLimit = 8

-- Hvor langt foran deg peden settes nar du ikke sitter i et kjoretoy (meter).
Config.TestPedSpawnDistance = 1.5
