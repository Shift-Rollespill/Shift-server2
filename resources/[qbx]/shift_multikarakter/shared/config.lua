Config = {}

-- Post-spawn diagnostic print (requested/actual coords, control, ragdoll,
-- WaveShield state) -- off by default, flip on only when chasing a spawn bug.
Config.Debug = false

-- Preview-only camera spots for character select. One is picked at random
-- when the UI opens. These are never used as the actual spawn point --
-- existing characters spawn at their last saved position, new characters
-- at Config.NewCharacterSpawnCoords.
Config.Locations = {
    { label = 'Skøyen', pedCoords = vec4(-497.485, -1049.469, 110.167, 308.243) },
    { label = 'Holmekollen', pedCoords = vec4(-670.996, 842.778, 225.052, 356.647) },
    { label = 'Ensjø', pedCoords = vec4(1058.35, -738.384, 57.264, 153.329) },
    { label = 'Røa', pedCoords = vec4(-1340.396, 428.596, 100.614, 40.955) },
    { label = 'Bislett Stadion', pedCoords = vec4(905.476, 3.522, 111.275, 308.086) },
    -- WORLD_HUMAN_SEAT_LEDGE sits on the ledge with legs hanging down.
    -- `stands` / `camDistance` override the global lists for this spot only
    -- so the seated pose gets a wider shot than the default chest-up framing.
    -- Sitteplass: seat = true sitter på kanten av rampen. seatZOffset senker
    -- (minus) eller hever karakteren i meter. Finjuster i spillet med
    -- /sittehoyde -0.05 osv. mens Skøyenparken vises, og lim inn verdien her.
    { label = 'Skøyenparken', pedCoords = vec4(-936.518, -785.575, 19.57, 146.941), stands = { 'WORLD_HUMAN_SEAT_LEDGE' }, camDistance = 2.8,
      seat = true, seatZOffset = -0.07 },
}

-- "Stands" -- idle poses the preview ped cycles through. Empty on purpose:
-- the stock scenarios (STAND_IMPATIENT, SMOKING, MUSCLE_FLEX, AA_COFFEE)
-- walk/shift the ped off its stand point and out of the centre of the
-- camera shot, so the ped now just stands still in its normal idle. A
-- location can still set its own `stands` list (see Skøyenparken above).
Config.Stands = {}

-- The in-game clock is forced to this time for the whole character-select
-- session (restored to whatever it should be once the player spawns), so
-- every location looks the same regardless of the server's real time --
-- 20:00 was asked for specifically, not left to drift into full darkness.
Config.PreviewClockHour = 20

-- Same idea as the clock override -- forced to always-nice weather for the
-- whole character-select + appearance-customization experience, cleared
-- back to normal (real server weather/time) the moment the player actually
-- spawns.
Config.PreviewWeather = 'EXTRASUNNY'

-- Where a brand-new character stands during illenium-appearance
-- customization (after Opprett karakter, before the editor opens).
Config.NewCharacterAppearanceCoords = vec4(-76.628, -815.99, 243.385, 294.523)

-- Where a brand-new character spawns once appearance customization is
-- finished. Existing characters played via Spill always spawn at their
-- last saved world position instead.
Config.NewCharacterSpawnCoords = vec4(-1042.624, -2745.799, 21.359, 327.604)

-- Set to false to disable "Bytt utsikt" entirely -- hides/disables the
-- hamburger-menu button so the location shown in the preview can't be
-- changed at all.
Config.EnableCycleLocation = false

-- Existing characters walk into the preview camera (from behind their
-- stand point) instead of popping in after the name has already appeared.
-- Seated/custom-stand locations skip the walk automatically.
Config.PreviewWalkIn = false
Config.PreviewWalkInDistance = 2.9

-- Brand-new characters walk from here to Config.NewCharacterSpawnCoords
-- as the spawn cutscene (airport arrival), instead of the lie/get-up intro.
Config.NewCharacterWalkStart = vec4(-1045.302, -2750.72, 22.363, 329.243)

-- Played after Spill (existing) / after appearance (new). Controls stay
-- off until the camera handoff finishes. Preview weather/time is kept
-- for the whole intro and only restored after gameplay cam takes over.
Config.SpawnIntro = {
    Enabled = true,
    -- NUI veil: used for the new-character walk, not the Spill flyover.
    FadeInMs = 900,
    -- Existing-character Spill flyover:
    -- 1) lift off the preview ped  2) fly to map centre  3) arrive
    -- overhead of last location  4) drop in behind the player.
    Flyover = {
        Enabled = true,
        -- 1) Rise directly above the character and pitch the camera fully
        --    down (90°) so it looks straight at them from a bird's-eye spot.
        OverHeight = 45.0,
        OverMs = 900,
        -- 2) Continue straight up from there into the sky.
        CruiseHeight = 420.0,
        RiseMs = 1100,
        -- 3) One continuous arc across to directly above the last
        --    location -- no stop/hover halfway across the map. Travel time
        --    scales with distance (clamped per leg); ArcBulge bows the
        --    path upward at the midpoint so it reads as a curve rather
        --    than a flat line.
        ArriveHeight = 58.0,
        ArcBulge = 90.0,
        TravelMsPerMeter = 1.85,
        MinTravelMs = 2400,
        MaxTravelMs = 6800,
        -- 4) Drop from overhead to directly behind the player.
        DescendMs = 2800,
        HoverMs = 180,
        StartFov = 40.0,
        CruiseFov = 62.0,
        EndFov = 50.0,
        BehindRadius = 3.35,
        BehindHeight = 0.72,
    },
    ReturnToGameplayMs = 1400,
    -- New-character walk cutscene.
    WalkSpeed = 1.05,
    WalkTimeoutMs = 10000,
    WalkCamDistance = 3.35,
    WalkCamHeight = 1.05,
    WalkCamSide = 0.55,
}

-- Every player doing character select/appearance gets their OWN routing
-- bucket (server/main.lua hands out the lowest id from PreviewBucketBase
-- upward that nobody currently holds), instead of everyone sharing one
-- fixed bucket -- two players in character select at the same time used to
-- land on the same shared preview coords and walk into each other.
Config.Buckets = {
    PreviewBucketBase = 1500,
    DefaultBucket = 0,
    PopulationEnabled = true,
}

---------------------------------------------------------------------------
-- Startskjerm
---------------------------------------------------------------------------
-- Vises før karaktervalget: kamera ut over byen gjort uskarpt, stor tittel og
-- «TRYKK ENTER FOR Å STARTE». Tittelen er tekst (første ord hvitt, resten som
-- omriss). Kameraet er satt med /startkamera.
-- Ny plass: stå i spillet og se dit du vil, skriv /startkamera i chatten, og
-- lim inn de to linjene den kopierer (coords og lookAt) under Camera.
Config.StartScreen = {
    Enabled = false,               -- av: man kommer rett til karaktervalget
    OnlyFirstOpen = true,          -- bare når man kobler til, ikke ved bytte av karakter
    Title = 'Shift Rollespill',
    -- Utseende: 'center' (tittel midt på), 'left' (stor tittel nede til
    -- venstre) eller 'band' (mørkt bånd tvers over skjermen, som dialogene).
    Style = 'center',
    Tagline = '',                  -- liten tekst under tittelen, f.eks. 'Lukket beta' ('' = ingen)
    Version = '',                  -- liten tekst nede til høyre, f.eks. '1.0.0' ('' = ingen)
    Blur = true,                   -- spillets egen skjermblur over byen
    ClockHour = nil,               -- eget klokkeslett, f.eks. 23 (nil = som karaktervalget). Natt passer bare med utsikt over byen.
    Camera = {
        coords = vec3(-409.3, 4431.3, 69.6),
        lookAt = vec3(-608.9, 4419.2, 64.2),
        fov = 50.0,
        drift = 3.0,         -- meter kameraet glir rolig fram og tilbake (0 = står stille)
        driftSeconds = 30.0, -- tid for én vei
    },
    LoadTimeoutMs = 4000,
}

---------------------------------------------------------------------------
-- Karakterinfo (etter karakterskaperen, før man kommer inn i byen)
---------------------------------------------------------------------------

-- Bakgrunnen bak bank- og tutorialstegene.
--   Enabled = false (standard): menyen kommer som en søyle foran karakteren,
--   med et kamera rett foran (PedCamera). Enabled = true: utsikt over byen
--   fra kameraet under, gjort uskarp.
Config.SetupBackground = {
    Enabled = false,
    PedCamera = true,
    PedCamDistance = 2.6,   -- meter foran karakteren
    PedCamHeight = 0.35,
    PedCamFov = 50.0,
    Blur = true,
    -- Camera = { coords = vec3(...), lookAt = vec3(...), fov = 55.0 },
}

-- Steg 1: velg første bank. Valget lagres i karakterens metadata
-- (MetadataKey) som bankens id, slik at shift_telefon kan lese det når
-- mobilbanken får støtte for flere banker. id-ene er de samme som i
-- shift_telefon/web/src/apps/mobilbank.tsx (BANKS.fleeca / BANKS.maze).
-- Velger spilleren «Fortsett uten bankkonto», blir feltet stående tomt.
--
-- Hver bank:
--   logo    bilde i html/img/banks/ (PNG/SVG, gjennomsiktig bakgrunn), vises
--           når kortet er valgt (hvitt). logoOnDark vises på det mørke kortet.
--           Mangler fila, vises banknavnet i stedet.
--   bonus   velkomstbonus (settes inn på bankkontoen)
--   fee     kort linje under bonusen, f.eks. gebyr
--   perks   fordelene som vises på kortet. icon: shirt, cart, car, scooter,
--           fuel, medical, house, transfer, percent, shield, star, atm
--   effects det samme i tall, for andre script. Hentes med
--           exports.shift_multikarakter:GetPlayerBank(source).effects
--           NB: fordelene virker først når scriptet som tar betalt (butikk,
--           drivstoff, bilutleie, telefonbanken) leser dette.
Config.BankChoice = {
    Enabled = true,
    MetadataKey = 'bank',
    AllowLater = true,       -- vis «Fortsett uten bankkonto»
    -- Én bonus per Rockstar-lisens, så man ikke kan lage og slette karakterer
    -- for å samle bonuser. Sett til false for én gang per karakter.
    BonusOncePerLicense = true,
    BonusReason = 'velkomstbonus',
    Currency = { symbol = 'kr', position = 'after' }, -- 'before' gir f.eks. $250
    Banks = {
        {
            id = 'fleeca',
            label = 'Fleeca',
            color = '#2F9E44',
            logo = 'img/banks/fleeca.png',            -- på hvitt (valgt) kort
            logoOnDark = 'img/banks/fleeca-light.png', -- på mørkt kort
            bonus = 250,
            fee = 'Overføringsgebyr 1 %',
            perks = {
                { icon = 'shirt', label = 'Klesbutikker', value = '3 % tilbake' },
                { icon = 'cart', label = 'Dagligvarer', value = '2 % tilbake' },
            },
            effects = { cashback = { clothing = 3, groceries = 2 }, transferFee = 1 },
        },
        {
            id = 'maze',
            label = 'Maze Bank',
            color = '#D3262E',
            logo = 'img/banks/maze.png',
            logoOnDark = 'img/banks/maze-light.png',
            bonus = 350,
            fee = 'Overføringsgebyr 1 %',
            perks = {
                { icon = 'car', label = 'Bilutleie', value = '4 % tilbake' },
                { icon = 'fuel', label = 'Drivstoff', value = '3 % tilbake' },
            },
            effects = { cashback = { vehicleRental = 4, fuel = 3 }, transferFee = 1 },
        },
    },
}

-- Steg 2: se eller hopp over tutorialen (shift_tutorial). Vises bare når
-- shift_tutorial kjører. «Hopp over» markerer tutorialen som fullført, så
-- verken intro-filmen eller kortene kommer.
Config.TutorialChoice = {
    Enabled = true,
}

-- Default appearance applied to a bare mp_m/mp_f_freemode ped (empty slot /
-- new character / gender toggle on the create screen). A freemode ped set
-- via SetPlayerModel alone, with no component data applied afterward, can
-- render invisible/broken in this server's client -- copied verbatim from
-- qbx_core's own reference (config/client/character.lua's randomPeds list,
-- currently unused since useExternalCharacters=true), not guessed, since
-- that's the exact table qbx_core itself relies on for the same situation.
--
-- qbx_core's own male entry is missing `headBlend` (confirmed in its
-- source, not just our copy) -- harmless there since that whole table is
-- dead code on this server, but SetPedHeadBlendData never runs on a male
-- ped without it, and illenium-appearance's headOverlays/faceFeatures
-- natives are no-ops on a freemode head that was never blended (eyebrows,
-- chest hair, sun damage, ageing, nose/jaw sliders etc. silently fail to
-- render, while components/props/tattoos/hair -- which don't depend on
-- head blend -- work fine). Added below with the same all-zero values
-- illenium-appearance's own client.setPlayerModel uses for a fresh
-- mp_m_freemode_01 (game/util.lua), not guessed.
Config.DefaultAppearance = {
    male = {
        headBlend = {
            shapeFirst = 0,
            shapeSecond = 0,
            shapeThird = 0,
            skinFirst = 0,
            skinSecond = 0,
            skinThird = 0,
            shapeMix = 0,
            skinMix = 0,
            thirdMix = 0,
        },
        headOverlays = {
            beard = {color = 0, style = 0, secondColor = 0, opacity = 1},
            complexion = {color = 0, style = 0, secondColor = 0, opacity = 0},
            bodyBlemishes = {color = 0, style = 0, secondColor = 0, opacity = 0},
            blush = {color = 0, style = 0, secondColor = 0, opacity = 0},
            lipstick = {color = 0, style = 0, secondColor = 0, opacity = 0},
            blemishes = {color = 0, style = 0, secondColor = 0, opacity = 0},
            eyebrows = {color = 0, style = 0, secondColor = 0, opacity = 1},
            makeUp = {color = 0, style = 0, secondColor = 0, opacity = 0},
            sunDamage = {color = 0, style = 0, secondColor = 0, opacity = 0},
            moleAndFreckles = {color = 0, style = 0, secondColor = 0, opacity = 0},
            chestHair = {color = 0, style = 0, secondColor = 0, opacity = 1},
            ageing = {color = 0, style = 0, secondColor = 0, opacity = 1},
        },
        components = {
            {texture = 0, drawable = 0, component_id = 0},
            {texture = 0, drawable = 0, component_id = 1},
            {texture = 0, drawable = 0, component_id = 2},
            {texture = 0, drawable = 0, component_id = 5},
            {texture = 0, drawable = 0, component_id = 7},
            {texture = 0, drawable = 0, component_id = 9},
            {texture = 0, drawable = 0, component_id = 10},
            {texture = 0, drawable = 15, component_id = 11},
            {texture = 0, drawable = 15, component_id = 8},
            {texture = 0, drawable = 15, component_id = 3},
            {texture = 0, drawable = 34, component_id = 6},
            {texture = 0, drawable = 61, component_id = 4},
        },
        props = {
            {prop_id = 0, drawable = -1, texture = -1},
            {prop_id = 1, drawable = -1, texture = -1},
            {prop_id = 2, drawable = -1, texture = -1},
            {prop_id = 6, drawable = -1, texture = -1},
            {prop_id = 7, drawable = -1, texture = -1},
        }
    },
    female = {
        headBlend = {
            shapeMix = 0.3,
            skinFirst = 0,
            shapeFirst = 31,
            skinSecond = 0,
            shapeSecond = 0,
            skinMix = 0,
            thirdMix = 0,
            shapeThird = 0,
            skinThird = 0,
        },
        hair = {
            color = 0,
            style = 15,
            texture = 0,
            highlight = 0
        },
        headOverlays = {
            chestHair = {secondColor = 0, opacity = 0, color = 0, style = 0},
            bodyBlemishes = {secondColor = 0, opacity = 0, color = 0, style = 0},
            beard = {secondColor = 0, opacity = 0, color = 0, style = 0},
            lipstick = {secondColor = 0, opacity = 0, color = 0, style = 0},
            complexion = {secondColor = 0, opacity = 0, color = 0, style = 0},
            blemishes = {secondColor = 0, opacity = 0, color = 0, style = 0},
            moleAndFreckles = {secondColor = 0, opacity = 0, color = 0, style = 0},
            makeUp = {secondColor = 0, opacity = 0, color = 0, style = 0},
            ageing = {secondColor = 0, opacity = 1, color = 0, style = 0},
            eyebrows = {secondColor = 0, opacity = 1, color = 0, style = 0},
            blush = {secondColor = 0, opacity = 0, color = 0, style = 0},
            sunDamage = {secondColor = 0, opacity = 0, color = 0, style = 0},
        },
        components = {
            {drawable = 0, component_id = 0, texture = 0},
            {drawable = 0, component_id = 1, texture = 0},
            {drawable = 0, component_id = 2, texture = 0},
            {drawable = 0, component_id = 5, texture = 0},
            {drawable = 0, component_id = 7, texture = 0},
            {drawable = 0, component_id = 9, texture = 0},
            {drawable = 0, component_id = 10, texture = 0},
            {drawable = 15, component_id = 3, texture = 0},
            {drawable = 15, component_id = 11, texture = 3},
            {drawable = 14, component_id = 8, texture = 0},
            {drawable = 15, component_id = 4, texture = 3},
            {drawable = 35, component_id = 6, texture = 0},
        },
        props = {
            {prop_id = 0, drawable = -1, texture = -1},
            {prop_id = 1, drawable = -1, texture = -1},
            {prop_id = 2, drawable = -1, texture = -1},
            {prop_id = 6, drawable = -1, texture = -1},
            {prop_id = 7, drawable = -1, texture = -1},
        }
    }
}
