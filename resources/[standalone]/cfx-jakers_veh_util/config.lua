Config = {}

Config.Framework = 'auto'          -- Valg: 'standalone', 'qbcore', 'esx', 'auto'
Config.NotificationSystem = 'auto' -- Valg: 'ox_lib', 'qbcore', 'esx', 'native', 'auto'

-- Ytelsesinnstillinger
Config.Performance = {
    attachZoneCheckInterval = 1000,    -- Hvor ofte det sjekkes om du er i festeområde
    maxRampsSearchDistance = 25.0,     -- Maks avstand for å søke etter tilhengerkjøretøy
    deletionCheckInterval = 1000,      -- Hvor ofte det sjekkes etter slettede kjøretøy i millisekunder
}

Config.TextUI = {
    enabled = true,             -- Bruk ox_lib TextUI (går tilbake til native hvis ox_lib ikke er tilgjengelig) !!! HØYT RESMON NÅR AKTIVERT I FESTEOMRÅDE !!!
    position = "bottom-center",
    icon = 'hand',
    style = {
        borderRadius = 5,
    }
}

-- TASTEBINDINGER (standard)
Config.Keybinds = {
    lower_ramps = 'DOWN',
    raise_ramps = 'UP',
    toggle_hook = 'E', 
    toggle_winch = 'LEFT',
    detach_vehicle = 'RIGHT',
    drive_on_attach = 'E',
}


Config.Towtrucks = {
    [GetHashKey("vrunnerrc")] = {
        Jobs = "bergning", -- Alle kan bruke (ingen begrensning) / 'police',  -- Kun politi kan bruke dette kjøretøyet / {'police', 'mechanic'},  -- Flere jobber tillatt

        Vehicle = {
            ydr = 'vrunnerrc_ramps',
            basepos = { pos = { 0.0, 0.0, 0.0 }, rot = { 90.0, 0.0, 360.0 } },
            rollbackpos = { pos = { 0.0, -3.5, 0.0 }, rot = { 90.0, 0.0, 360.0 } },
            downpos = { pos = { 0.0, -3.7, 0.0 }, rot = { 100.0, 0.0, 360.0 } },
            attachpos = { pos = { 0.0, 0.65, 2.5 }, rot = { -90.0, 0.0, 0.0 } },
        },

        Rope = {
            hookModel = "prop_rope_hook_01",
            ropeAttachBone = 0,
            ropeAttachOffset = { 0.0, 0.0, 0.47 },
            maxRopeLength = 50.0,
            minRopeLength = 1.0,
            ropeType = 4,
            ropeLengthChangeRate = 0.8,
            autoAttachDistance = 6.0,
            autoAttachBone = 0,
            hookAttachDistance = 2.0,
            driveOnAttachDistance = 2.0,
        },

        Detach = {
            liftHeight = 0.65,
            rolloffSpeed = 6.0,
        },

        VehicleWhitelist = {
            ["sultan"] = {
                pos = { 0.0, 0.65, 2.5 },
                rot = { -90.0, 0.0, 0.0 },
                liftHeight = 0.65
            },
            ["blista"] = {
                pos = { 0.0, 1.1, 2.5 },
                rot = { -90.0, 0.0, 0.0 },
                liftHeight = 0.65
            },
        }
    },
}

Config.Locales = {
    no_veh = 'Ingen kjøretøy i nærheten',
    vehicle_attached = 'Kjøretøy festet',
    vehicle_detached = 'Kjøretøy løsnet',
    no_vehicle_attached = 'Ingen kjøretøy festet',
    cannot_move_ramps_rope = 'Kan ikke bevege rampene mens tauet er festet',
    bed_lowered = 'Rampen er senket',
    bed_raised = 'Rampen er hevet',
    bed_moving = 'Rampen beveger seg, vennligst vent',
    bed_already_down = 'Rampen er allerede nede',
    bed_already_up = 'Rampen er allerede oppe',
    ramps_title = 'Ramper',
    hook_attached = 'Krok festet',
    hook_detached = 'Krok løsnet',
    pickup_hook = 'Krok plukket opp',
    start_winch = 'Vinsjen startet',
    stop_winch = 'Vinsjen stoppet',
    no_job = 'Du har ikke riktig jobb for å bruke dette kjøretøyet',
    press_to_attach = 'Trykk ~INPUT_CONTEXT~ for å sikre kjøretøyet på lasteplanet',
    ramps_not_down = 'Senke rampene først',
    already_attached = 'Et kjøretøy er allerede festet',
    cant_attach_towtruck = 'Kan ikke feste bergingsbilen til seg selv',
}
