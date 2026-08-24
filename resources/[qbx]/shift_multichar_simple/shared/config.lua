Config = {}

-- User-supplied coordinates, replacing the previous qbx_core-borrowed list
-- entirely.
Config.Locations = {
    { label = 'Skøyen', pedCoords = vec4(-497.485, -1049.469, 110.167, 308.243) },
    { label = 'Holmekollen', pedCoords = vec4(-670.996, 842.778, 225.052, 356.647) },
    { label = 'Ensjø', pedCoords = vec4(1058.35, -738.384, 57.264, 153.329) },
    { label = 'Røa', pedCoords = vec4(-1340.396, 428.596, 100.614, 40.955) },
    { label = 'Bislett Stadion', pedCoords = vec4(905.476, 3.522, 111.275, 308.086) },

    { label = 'Skøyenparken', pedCoords = vec4(-936.518, -785.575, 18.57, 146.941), stands = { 'WORLD_HUMAN_SEAT_LEDGE' }, camDistance = 2.8 },
}
    -- Sits on the ledge with legs hanging down, hands on the edge --
    -- WORLD_HUMAN_SEAT_LEDGE, the same stock scenario this server's own
    -- shift_sit resource already uses for its "ledge" sit type
    -- (shift_sit/client.lua) -- not guessed. `stands` overrides the global
    -- Config.Stands list for this location only.
    -- camDistance overrides the global camera distance for this location
    -- only -- the seated ledge pose needs a wider shot than the default
    -- chest-up framing to actually show the legs/hands.

-- "Stands" -- different idle poses the preview ped cycles through.
-- Stock GTA scenarios only (always loaded, can't fail/time out streaming).
-- A location can override this with its own `stands` list (see
-- Skøyenparken above).
Config.Stands = {
    'WORLD_HUMAN_STAND_IMPATIENT',
    'WORLD_HUMAN_HANG_OUT_STREET',
    'WORLD_HUMAN_SMOKING',
    'WORLD_HUMAN_MUSCLE_FLEX',
    'WORLD_HUMAN_AA_COFFEE',
    'WORLD_HUMAN_LEANING',
}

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
Config.NewCharacterAppearanceCoords = vec4(-76.628, -815.99, 242.385, 294.523)

-- Where a brand-new character spawns once appearance customization is
-- finished -- separate from Config.SpawnLocations (that's only for
-- existing characters played via Spill).
Config.NewCharacterSpawnCoords = vec4(-1042.624, -2745.799, 20.359, 327.604)

-- Standard/fallback spawn location -- used by doSpawn() as the last-resort
-- default (e.g. if a character somehow has no session-fixed spawn point
-- yet). Ensjø specifically, per explicit request -- looked up by label
-- rather than duplicating its coordinates, so it can never drift out of
-- sync with the entry above.
Config.DefaultLocation = nil
for i = 1, #Config.Locations do
    if Config.Locations[i].label == 'Ensjø' then
        Config.DefaultLocation = Config.Locations[i]
        break
    end
end

-- Same 6 spots as Config.Locations above (confirmed -- not a separate list).
-- Built from it directly rather than duplicated, so there's only ever one
-- place to edit/add a location and both stay in sync automatically. One is
-- picked at random ONCE per client session (on join/rejoin) and used for
-- every spawn that session, regardless of what "Bytt utsikt" location is
-- being previewed at the time -- Bytt utsikt never changes where you
-- actually spawn.
Config.SpawnLocations = {}
for i = 1, #Config.Locations do
    Config.SpawnLocations[i] = Config.Locations[i].pedCoords
end

-- Set to false to disable "Bytt utsikt" entirely -- hides/disables the
-- hamburger-menu button so the location shown in the preview can't be
-- changed at all.
Config.EnableCycleLocation = false

Config.Buckets = {
    PreviewBucket = 1500,
    DefaultBucket = 0,
    PopulationEnabled = true,
}

-- Placeholder -- swap in the real Tebex store URL before the button is real.
Config.TebexUrl = 'https://your-store.tebex.io'

-- Default appearance applied to a bare mp_m/mp_f_freemode ped (empty slot /
-- new character / gender toggle on the create screen). A freemode ped set
-- via SetPlayerModel alone, with no component data applied afterward, can
-- render invisible/broken in this server's client -- copied verbatim from
-- qbx_core's own reference (config/client/character.lua's randomPeds list,
-- currently unused since useExternalCharacters=true), not guessed, since
-- that's the exact table qbx_core itself relies on for the same situation.
Config.DefaultAppearance = {
    male = {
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
