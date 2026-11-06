Config = {}

-- ACE for admin-verktøyet (/fruitos place, flytt og slett via ox_target).
-- server.cfg: add_ace group.admin command.fruitos allow
Config.AdminAce = 'command.fruitos'

-- MIDLERTIDIG: false = alle spillere kan bruke /fruitos place og flytte/slette
-- maskiner. Sett tilbake til true når plasseringen er ferdig.
Config.RequireAdmin = true

-- Avstand (meter, fra spilleren til kanten av propen) for «Bruk».
Config.UseDistance = 1.2

-- Speiling: spillere innen denne avstanden (meter) fra en maskin som er i bruk
-- ser skjermen (hva den som sitter der gjør). Bare maskiner i bruk, og bare de
-- som står ved siden av. Hver tilskuer får sin egen kopi av skrivebordet, så
-- kortere avstand = færre som betaler for det. 3 m ≈ står ved pulten.
Config.MirrorDistance = 3.0
-- Tilskuerne ser skjermen i lavere oppløsning (andel av eierens), som er nok
-- på litt avstand og mye lettere å tegne.
Config.MirrorScale = 0.6
-- Props settes ut innen denne avstanden (meter) og fjernes igjen 15 m utenfor.
-- Små skrivebordsprops trenger ikke mer; lavere = færre entiteter i minnet.
Config.SpawnDistance = 75.0

-- Siktesonen for admin-kommandoene (/fjernprop, /fruitos flytt|slett): props
-- innenfor denne radiusen (meter) fra punktet du sikter på kan velges.
Config.AimRadius = 0.5

-- /fruitos erstattalle: alle props av samme modell innen så mange meter fra
-- deg byttes ut (maks 150, serverens grense).
Config.ReplaceAllRange = 80.0

-- Skjermflater i egen modell (Lua-mønstre for modellnavn). Noen MLO-er har
-- skjermbildene til alle PC-ene i et rom i én modell som ikke kan siktes på.
-- Når en prop byttes ut med /fruitos erstatt(alle), skjules en slik modell også
-- hvis den dekker originalen (hele rommets skjermbilder forsvinner da).
-- NoPixel 4-stasjonen: sm_nve_op_lspd_int_ef_records_screens, …_jmain_screens osv.
Config.ReplaceOverlays = {
    '^sm_nve_op_lspd_int_.+_screens$'
}

-- Skjermprops. FruitOS tegnes på propens egen skjermtekstur (txd + txn):
-- teksturen MÅ ligge i en .ytd. Egne props fra Blender: legg skjermteksturen i
-- en egen .ytd.
--
-- activeModel (valgfri): kopi av modellen med egen teksturordbok (se
-- shift_props/stream/fruitos/*_on). Maskinen som er i bruk byttes til kopien,
-- så skrivebordet bare vises på den ene skjermen. Uten activeModel gjelder
-- teksturbyttet alle kopier av modellen (bare hos den som bruker maskinen).
--
-- resW/resH: oppløsningen på skrivebordet. Høyere = skarpere, men tyngre.
-- 1920 er skarpt på vanlige skjermer. resW = 'auto' (krever screen): like
-- mange piksler som skjermflaten tar opp i bildet når kameraet er framme.
--
-- uv = { u0, v0, u1, v1 } (valgfri): hvis skjermflaten bare bruker en del av
-- teksturen, tegnes skrivebordet bare der (resW/resH gjelder den delen).
-- inset = { top, right, bottom, left } (valgfri): andel av skjermflaten som er
-- dekket av rammen; skrivebordet holdes innenfor, med svart kant utenfor.
-- offset = vec3 (valgfri): finjuster hvor modellen står. Propene plasseres
-- ellers med midten av bunnen der man sikter / der originalen stod.
--
-- screen = { width, height, center, tilt } (valgfri): skjermflatens mål i
-- meter; tilt = grader skjermen heller bakover fra loddrett (pult/tablett).
-- Da regnes oppløsningen (resH) og kameraavstanden ut automatisk, og
-- skrivebordet får samme format som skjermen — for store og brede skjermer.
-- Uten screen brukes resW/resH og camera.distance/height/targetHeight.
-- autostart = { id, fullscreen } (valgfri): app som åpnes når propen tas i
-- bruk, hvis maskinoppsettet har den.
-- mirror = false (valgfri): ingen speiling, ingen andre ser skjermen din,
-- heller ikke de som står rett ved maskinen.
--
-- Sjekket og IKKE brukbare (skjermbildet ligger inni modellen):
--   prop_monitor_01a, prop_monitor_04a, prop_monitor_li,
--   vw_prop_vw_trailer_monitor_01, ex_prop_trailer_monitor_01.
--
-- camera.axis: hvilken vei skjermen vender i forhold til propen
--   "left" | "right" | "forward" | "back" | "auto" (siden spilleren står på)
Config.Props = {
    laptop = {
        label = 'Laptop (Lester)',
        model = 'prop_laptop_lester',
        txd = 'prop_laptop_lester',
        txn = 'prop_lester_screen',
        -- GTA-prop: ingen egen «_on»-kopi (teksturbyttet gjelder alle laptoper
        -- av denne modellen, men bare hos den som bruker maskinen).
        resW = 1920,
        resH = 960,
        camera = { axis = 'left', distance = 0.36, height = 0.18, targetHeight = 0.16, fov = 38.0 }
    },

    -- PC-skjermen (egen prop i shift_props/stream/fruitos): kopi av vw-trailer-skjermen der
    -- skjermbildet prop_trailer_desktop_01 ligger i shift_monitor_01.ytd i
    -- stedet for inni modellen. Teksturbytte som på laptopen = full oppløsning.
    -- Skjermflaten er målt i modellen (0,593 × 0,329 m, emissive-shader).
    pc_ex = {
        label = 'PC-skjerm (med tastatur)',
        model = 'shift_monitor_01',
        txd = 'shift_monitor_01',
        txn = 'prop_trailer_desktop_01',
        activeModel = 'shift_monitor_01_on',
        -- Selve skjermflaten (meter): bredde, høyde og midtpunkt i forhold til
        -- propen. Ut fra dette tilpasses oppløsningen, skrivebordet og
        -- kameraavstanden automatisk.
        screen = { width = 0.593, height = 0.329, center = vec3(0.0, -0.026, 0.269) },
        resW = 1920,
        -- axis = 'auto': kameraet går til den siden du står på (forfra).
        -- margin: luft rundt skjermen (1.0 = skjermen fyller hele bildet,
        -- 1.55 = hele monitoren med god luft rundt). Høyere = lenger unna.
        camera = { axis = 'auto', fov = 40.0, margin = 1.55 }
    },

    -- PC-skjerm 2 (shift_monitor.yft i shift_props/stream/fruitos). Skjermteksturen
    -- gz_v_ct_airtraffic02 ligger i shift_monitor.ytd, men skjermflaten bruker
    -- bare øverste høyre fjerdedel av den (uv).
    pc_monitor = {
        label = 'PC-skjerm 2 (uten tastatur)',
        model = 'shift_monitor',
        txd = 'shift_monitor',
        txn = 'gz_v_ct_airtraffic02',
        activeModel = 'shift_monitor_on',
        uv = { 0.5, 0.0, 1.0, 0.5 },
        -- Nederste del av flaten ligger bak rammen; skrivebordet (og dokken)
        -- holdes over den, med svart kant under.
        inset = { 0.0, 0.0, 0.045, 0.0 },
        screen = { width = 0.364, height = 0.285, center = vec3(0.0, -0.0385, 0.066) },
        -- Bredden på den synlige skjermflaten; DUI-en blir dobbelt så stor
        -- fordi flaten bare er en fjerdedel av teksturen.
        resW = 1200,
        camera = { axis = 'auto', fov = 40.0, margin = 1.55 }
    },

    monitor_li = {
        label = 'PC-skjerm Lifeinvader (uten tastatur)',
        model = 'shift_monitor_li',
        txd = 'shift_monitor_li',
        txn = 'prop_life_screen_01',
        activeModel = 'shift_monitor_li_on',
        -- Modellen er basert på prop_monitor_li og kan beholde den opprinnelige
        -- teksturordboken i shaderen selv om YTD-en har fått nytt navn.
        txdAliases = { 'shift_monitor_li', 'shift_monitor_li_on', 'prop_monitor_li' },
        resW = 1920,
        resH = 1080,
        -- Skjermflaten (meter), anslått fra skjermbilder i PDM: ca. 0,50 × 0,37 m,
        -- nederste kant ca. 0,15 m over foten. Uten dette sikter kameraet på foten.
        -- Ser du for mye/lite, juster center.z (opp/ned) eller margin (nær/langt).
        screen = { width = 0.50, height = 0.37, center = vec3(0.0, 0.0, 0.33) },
        -- 1.5: litt luft rundt skjermen, så tastebaren nede til høyre får plass.
        camera = { axis = 'auto', fov = 40.0, margin = 1.5 },
        -- ox_target-sirkelen litt under skjermmidten.
        targetDrop = 0.035,
        targetForward = 0.055,
        targetRight = 0.005
    },

    fm_lsc_car_monitor_prop = {
        label = 'Bilforhandler-skjerm (LSC)',
        model = 'fm_lsc_car_monitor_prop',
        txd = 'fm_lsc_textures',
        txn = 'fm_lsc_logo',
        resW = 1024,
        resH = 1024,
        uv = { 0.0, 0.0, 1.0, 1.0 },
        camera = { axis = 'auto', fov = 40.0, margin = 1.55 }
    },

    kiiya_dealer_prop_infostand = {
        label = 'Bilforhandler-infostand',
        model = 'kiiya_dealer_prop_infostand',
        txd = 'kiiya_deal_extratxd',
        txn = 't_details',
        resW = 1024,
        resH = 1024,
        uv = { 0.0, 0.0, 1.0, 1.0 },
        camera = { axis = 'auto', fov = 40.0, margin = 1.55 }
    },

    -- Infotabletten i Pillbox-MLO-en (kiiya_pillbox, må kjøre). Modellen er
    -- kryptert, men skjermteksturen ligger i den åpne kiiya_pillbox_main.ytd.
    -- kiiya_pillbox_screen2 er et atlas med to skjermbilder (512 × 256 hver):
    -- nettside øverst, kalender-PC nederst. Tabletten antas å bruke øverste
    -- halvdel; viser den feil del, bytt uv til { 0.0, 0.5, 1.0, 1.0 }.
    -- NB: ingen «_on»-kopi (modellen er kryptert), så andre skjermer i MLO-en
    -- med samme tekstur viser skrivebordet mens tabletten er i bruk (bare hos
    -- den som bruker den). Skjermmålene er anslått (modellen kan ikke leses).
    info_tablet = {
        label = 'Infotablett (Pillbox)',
        model = 'kiiya_pillbox_prop_info_tablet',
        txd = 'kiiya_pillbox_main',
        txn = 'kiiya_pillbox_screen2',
        uv = { 0.0, 0.0, 1.0, 0.5 },
        -- Skjermen heller bakover som en pult (tilt = grader fra loddrett).
        -- Målene er regnet ut fra skjermbilde i spillet: flaten er 16:9-aktig
        -- (0,543 × 0,309 m), ikke 2:1, ellers ble alt strukket i høyden.
        screen = { width = 0.543, height = 0.309, center = vec3(0.0, 0.03, 0.19), tilt = 70.0 },
        -- Venstre kant av flaten ligger bak rammen (iFruit-logoen ble kuttet).
        inset = { 0.0, 0.0, 0.0, 0.025 },
        -- 'auto': skrivebordet får like mange piksler som skjermen tar opp i
        -- spillerens oppløsning. For lav = uskarpt, for høy = hakkete kanter
        -- (teksturen krympes uten utjevning).
        resW = 'auto',
        -- margin 1.15: skjermen fyller nesten hele bildet (lettere å lese).
        camera = { axis = 'auto', fov = 40.0, margin = 1.15 },
        -- Skjermen lyses opp av rommet (ikke selvlysende): målt i spillet blir
        -- en farge vist som ca. 1,7 × farge + 13. Uten dette ble mørke flater
        -- grå og alt så utvasket ut. (Ulik justering per fargekanal ga brunt.)
        display = { gain = 1.7, offset = 13 },
        -- Bilkjøp åpnes i fullskjerm når tabletten tas i bruk (maskinoppsettet
        -- må ha bilkjøp, f.eks. «ambulanse»).
        autostart = { id = 'bilkjop', fullscreen = true }
    }
}

-- Maskinoppsett. En maskin som plasseres med /fruitos place får ett av disse.
-- Alle spillere kan bruke alle maskiner og se appene på dem.
--   label   : navnet som vises i «Om denne maskinen»
--   job     : valgfri. Hvem som jobber her: streng, liste, eller
--             { jobbnavn = minstegrad }. De kommer rett inn i appene; alle
--             andre får en innlogging som aldri godtar brukernavn/passord.
--             Mappene (folders) vises bare for de som jobber her.
--   apps    : apper som bare finnes på denne typen maskin. En app kan være
--             en streng ("sjefsmeny") eller { id = "bilkjop", params = { dealer = "politi" } }
--             Med public = true slipper alle inn i appen; job = {...} gir appen
--             et eget jobbkrav.
--   folders : faste mapper med dokumenter som kan leses i Finder
--   idle    : valgfri { url = 'nui://…' }. Side som vises på skjermen når
--             ingen bruker maskinen (ventebilde). Får uv/inset/gain som i skrivebordet.
--   autostart : valgfri { id, fullscreen, kiosk }. App som åpnes når maskinen
--             tas i bruk. Går foran propens autostart. kiosk = true: bare appen
--             vises, uten menylinje, dokk og vindusramme; lukkes den, går man fra maskinen.
-- Finder, Spill og Søppel finnes alltid på alle maskiner og er åpne for alle.
Config.Machines = {
    offentlig = {
        label = 'Offentlig maskin',
        apps = {},
        folders = {
            { name = 'Velkommen', files = {
                { name = 'Les meg.txt', content = 'Velkommen til FruitOS.\n\nKlikk på ikonene i dokken for å åpne programmer. Trykk Esc for å gå fra maskinen.' }
            } }
        }
    },

    politi = {
        label = 'Politiet – Kontor',
        job = { police = 0 },
        apps = {
            { id = 'bilkjop', params = { dealer = 'politi' } },
            'resepsjon',
            'sjefsmeny'
        },
        folders = {
            { name = 'Rutiner', files = {
                { name = 'Beslag.txt', content = 'Rutine for beslag\n\n1. Registrer beslaget med saksnummer.\n2. Legg gjenstanden i beslagsskapet.\n3. Kvitter ut i beslagsloggen.' },
                { name = 'Pågripelse.txt', content = 'Ved pågripelse\n\n- Opplys om grunnen til pågripelsen.\n- Opplys om retten til å forklare seg eller la være.\n- Opplys om retten til forsvarer.' }
            } },
            { name = 'Kontakter', files = {
                { name = 'Vakthavende.txt', content = 'Vakthavende nås på radio kanal 1.' }
            } }
        }
    },

    -- Svartverkstedet (shift_chop) for alle spillere (ingen jobbkrav), men bare
    -- på maskinene som plasseres med dette oppsettet.
    skraphaug = {
        label = 'Svartverkstedet',
        -- true/false per app på denne typen maskin.
        apps = {
            chop = true,
            sjefsmeny = false,
            bilkjop = false
        },
        folders = {
            { name = 'Rutiner', files = {
                { name = 'Skrallenøkkel.txt', content = 'Slik fungerer delelisten\n\n1. Se de aktive oppdragene i Svartverkstedet-appen.\n2. Kjør NPC-biler (ikke eide biler) til hoggeriet og bruk skrallenøkkelen. Markørene viser bare delene oppdragene dine trenger.\n3. «Hogg en …»: kjør den bilen hit og ta ut motoren til slutt. Da hogges bilen. Søk så gjennom restene ved skiltet etter skrap.\n4. Trykk «Lever deler» i appen. Når alt er levert: «Hent belønning».' }
            } }
        }
    },

    -- Bilforhandlerne (shift_bilforhandler). Appen bruker jobben til den som sitter
    -- ved maskinen; params.dealer sørger for at PDM-maskiner bare brukes av PDM osv.
    pdm = {
        label = 'PDM – Kontor',
        job = { cardealer = 0 },
        apps = {
            { id = 'bilforhandler', params = { dealer = 'cardealer' } },
            'sjefsmeny'
        },
        folders = {
            { name = 'Rutiner', files = {
                { name = 'Import.txt', content = 'Slik bestiller du biler\n\n1. Bestill: legg 1–6 biler på hengeren og trykk «Bestill og start oppdrag». Innkjøpet trekkes fra firmakontoen.\n2. Sett deg i lastebilen i bakgården. Hengeren kobles på automatisk.\n3. Kjør til hentestedet ved havna (GPS) og stopp i markeringen. Bilene lastes på.\n4. Kjør tilbake og parker hengeren i leveringssonen.\n5. Gå til hengeren og velg «Last av bil». Kjør hver bil inn i lagersonen og trykk E.\n\nFristen er 30 minutter. Blir lastebilen eller hengeren ødelagt, eller forlatt i to minutter, er lasset tapt.' },
                { name = 'Salg.txt', content = 'Salg og prøvekjøring\n\nVelg bil fra lageret og en kunde som står ved deg under «Salg». Kunden får tilbudet på sin skjerm og velger bank eller kontant. Du får 4 % provisjon.\n\nInnbytte: kunden kjører bilen inn i innbyttesonen og står ved den. Trykk «Søk på nytt» under «Innbytte» og send tilbudet.' }
            } }
        }
    },

    route68 = {
        label = 'Route 68 – Kontor',
        job = { cardealer3 = 0 },
        apps = {
            { id = 'bilforhandler', params = { dealer = 'cardealer3' } },
            'sjefsmeny'
        },
        folders = {
            { name = 'Rutiner', files = {
                { name = 'Import.txt', content = 'Slik bestiller du biler\n\n1. Bestill: legg 1–6 biler på hengeren og trykk «Bestill og start oppdrag». Innkjøpet trekkes fra firmakontoen.\n2. Sett deg i lastebilen på gårdsplassen. Hengeren kobles på automatisk.\n3. Kjør til hentestedet ved havna (GPS) og stopp i markeringen. Bilene lastes på.\n4. Kjør tilbake og parker hengeren i leveringssonen.\n5. Gå til hengeren og velg «Last av bil». Kjør hver bil inn i lagersonen og trykk E.\n\nFristen er 30 minutter. Blir lastebilen eller hengeren ødelagt, eller forlatt i to minutter, er lasset tapt.' }
            } }
        }
    },

    ambulanse = {
        label = 'Helse – Kontor',
        job = { ambulance = 0 },
        apps = {
            { id = 'bilkjop', params = { dealer = 'helse' } },
            'sjefsmeny'
        },
        folders = {}
    },

    -- Kontormaskiner med sjefsmeny (shift_management) for bedriftene.
    pizzathis = {
        label = 'Pizzathis – Kontor',
        job = { pizzathis = 0 },
        apps = { 'sjefsmeny' },
        folders = {}
    },

    kebab = {
        label = 'Amir Kebab – Kontor',
        job = { kebab = 0 },
        apps = { 'sjefsmeny' },
        folders = {}
    },

    dynasty8 = {
        label = 'Dynasty 8 – Kontor',
        job = { realestate = 0 },
        apps = { 'sjefsmeny' },
        folders = {}
    },

    mekaniker = {
        label = 'Auto Bodyshop – Kontor',
        job = { mechanic = 0 },
        apps = { 'sjefsmeny' },
        folders = {}
    },

    mekaniker2 = {
        label = 'Auto Repairs – Kontor',
        job = { mechanic2 = 0 },
        apps = { 'sjefsmeny' },
        folders = {}
    },

    -- Bilutleie (shift_bilutleie), åpen for alle spillere. Plasser med
    -- /fruitos plasser (eller /fruitos erstatt): prop «Infotablett (Pillbox)»
    -- og dette oppsettet. Utleien åpnes i fullskjerm når tabletten tas i bruk.
    bilutleie = {
        label = 'Bilutleie',
        apps = { 'bilutleie' },
        -- kiosk = true: bare appen vises (ingen menylinje, dokk eller vindusramme).
        autostart = { id = 'bilutleie', fullscreen = true, kiosk = true },
        -- Ventebilde på skjermen når ingen bruker tabletten.
        idle = { url = 'nui://shift_bilutleie/html/idle.html' },
        hints = false,
        folders = {}
    },

    -- Butikkranet (shift_storerobbery): PC-en på bakrommet i 24/7 og LTD, åpen for alle.
    -- PC-ene legges inn med /butikkpc import (eller plasser én med /fruitos plasser og
    -- kopier til like butikker med /butikkpc <butikknr>). Etterpå: restart shift_fruitos.
    -- Appen «Tresor Service» (safehacket) åpnes i fullskjerm.
    butikkran = {
        label = 'Butikk – safesystem',
        apps = { { id = 'store_safe', public = true } },
        autostart = { id = 'store_safe', fullscreen = true, kiosk = true },
        -- Ventebilde (klokke + safestatus) når ingen bruker PC-en. Gjelder bare dette oppsettet.
        idle = { url = 'nui://shift_storerobbery/html/safehack/idle.html' },
        hints = false,
        folders = {}
    },

    -- Bærbar laptop som spillere kjøper i Digital Den og setter ned selv
    -- (Config.Portable). Breach (shift_hacking) er åpen for alle.
    privat = {
        label = 'Bærbar',
        apps = { { id = 'breach', public = true } },
        folders = {}
    }
}

-- ---------------------------------------------------------------------------
-- Bærbar laptop (item). Brukes itemet, settes laptopen ned der man sikter
-- (innen placeDistance), og den blir en vanlig FruitOS-maskin som alle kan
-- bruke og plukke opp (også stjele). Itemets metadata (navn, passord, eier,
-- USB-er i portene, varme fra shift_hacking …) følger laptopen mellom
-- inventar og verden.
-- ---------------------------------------------------------------------------
Config.Portable = {
    item = 'fruit_laptop',
    prop = 'laptop',
    profile = 'privat',
    label = 'Fruit-laptop',      -- navnet før eieren har gitt den et eget
    placeDistance = 3.0,         -- hvor langt fra spilleren den kan settes ned
    pickupTime = 1500,           -- ms for å plukke den opp
    maxPerPlayer = 3,            -- laptoper samme spiller kan ha stående ute samtidig
    ports = 2,
    -- USB-er som passer i portene. model = prop som festes på siden av laptopen.
    usb = {
        usb_breach = { label = 'Breach-USB', model = 'hei_prop_hst_usb_drive' },
        usb_vpn = { label = 'VPN-nøkkel', model = 'hei_prop_hst_usb_drive' }
    },
    -- Hvor USB-ene sitter, i laptopens egne akser (meter fra midten av bunnen)
    -- og rotasjon (grader). ANSLÅTT – justeres når vi har sett det i spillet.
    portOffsets = {
        { pos = vec3(0.06, 0.17, 0.012), rot = vec3(0.0, 0.0, 90.0) },
        { pos = vec3(0.00, 0.17, 0.012), rot = vec3(0.0, 0.0, 90.0) }
    }
}

-- Bakgrunnsbilder som kan velges i Innstillinger (lagres per spiller).
Config.Wallpapers = { 'bolge', 'natt', 'solnedgang', 'skog', 'grafitt' }
Config.DefaultWallpaper = 'bolge'
Config.DefaultTheme = 'light'

-- Pekeren følger spillerens egen musehastighet (Windows-markøren). Denne
-- verdien brukes bare hvis spillet ikke rapporterer markørposisjonen.
Config.CursorSensitivity = 0.085

-- Leser apps i begge formater og gir en liste { { id, params, job, public }, ... }:
--   apps = { 'sjefsmeny', { id = 'bilkjop', params = { dealer = 'politi' } } }
--   apps = { chop = true, sjefsmeny = false, bilkjop = { dealer = 'politi' } }
-- I tabellformen kan en app også ha job = {...} (eget jobbkrav) eller
-- public = true (ingen innlogging, selv om maskinen har job).
function ProfileAppList(profile)
    local list, seen = {}, {}
    local apps = profile and profile.apps or {}
    for _, entry in ipairs(apps) do
        local id = type(entry) == 'table' and entry.id or entry
        if type(id) == 'string' and not seen[id] then
            seen[id] = true
            local t = type(entry) == 'table' and entry or {}
            list[#list + 1] = { id = id, params = t.params or {}, job = t.job, public = t.public == true }
        end
    end
    local named = {}
    for key, value in pairs(apps) do
        if type(key) == 'string' and value and not seen[key] then named[#named + 1] = key end
    end
    table.sort(named)
    for _, id in ipairs(named) do
        local value = apps[id]
        seen[id] = true
        local t = type(value) == 'table' and value or {}
        -- { params = {...}, job = ..., public = ... } eller bare params direkte.
        local params = (t.params or t.job ~= nil or t.public ~= nil) and (t.params or {}) or t
        list[#list + 1] = { id = id, params = params, job = t.job, public = t.public == true }
    end
    return list
end

-- Jobbkrav: nil (alle), 'police', { 'police', 'ambulance' } eller { police = 2 }.
function JobMatches(requirement, jobName, grade)
    if not requirement then return true end
    if type(requirement) == 'string' then return jobName == requirement end
    if requirement[1] then
        for _, name in ipairs(requirement) do if name == jobName then return true end end
        return false
    end
    local minGrade = requirement[jobName]
    return minGrade ~= nil and (grade or 0) >= minGrade
end

-- Kommer spilleren rett inn i appen (ellers vises innloggingen)?
function AppAllowed(profile, entry, jobName, grade)
    if entry.public then return true end
    return JobMatches(profile and profile.job, jobName, grade) and JobMatches(entry.job, jobName, grade)
end
