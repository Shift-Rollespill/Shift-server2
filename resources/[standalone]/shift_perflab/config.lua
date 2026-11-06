-- shift_perflab: måleverktøy for klient-FPS. BARE DEV (startes ikke uten «DEV» i sv_projectName).
return {
    -- Kontrollstedet måles først i hver runde. Ingen MLO-er eller by, så det viser
    -- hvor belastet PC-en er akkurat nå.
    control = { name = 'Skog', x = -570.0, y = 5300.0, z = 70.0, h = 250.0 },

    -- Faste steder (samme som /fpsbench, så tallene kan sammenlignes).
    points = {
        { name = 'Legion',     x = 215.8,   y = -810.1,  z = 30.7, h = 160.0 },
        { name = 'MRPD',       x = 425.1,   y = -979.5,  z = 30.7, h = 90.0 },
        { name = 'Pillbox',    x = 298.6,   y = -584.5,  z = 43.3, h = 70.0 },
        { name = 'Rockford',   x = -720.0,  y = -160.0,  z = 37.0, h = 120.0 },
        { name = 'MirrorPark', x = 1110.0,  y = -640.0,  z = 57.0, h = 180.0 },
        { name = 'Vespucci',   x = -1300.0, y = -1390.0, z = 4.5,  h = 290.0 },
        { name = 'Paleto',     x = -150.0,  y = 6300.0,  z = 31.4, h = 45.0 },
    },

    settleMs = 8000,   -- la strømming bli ferdig før måling
    sampleMs = 10000,  -- måletid per sted/scenario
    reps = 5,          -- runder per arm (minst 3 for at dommen kan bli «sikker»)
    controlTolerance = 0.10, -- kontrollen kan avvike 10 % fra første runde før målingen stoppes

    -- Bil som kjører en fast rute (styrt av scriptet).
    drive = {
        model = 'sultan',
        from = { x = 233.0, y = -876.0, z = 30.5, h = 340.0 },
        to = { x = 296.0, y = -585.0, z = 43.0 },
        speed = 20.0,
        sampleMs = 20000,
    },

    -- Oppsett for A/B. mode:
    --   live     rene script: stoppes og startes direkte mellom rundene (A/B/A/B i samme økt).
    --            Sammenlignes i rå ms, fordi et script koster overalt, også på kontrollstedet.
    --   restart  kart/MLO/klær (strømming): settes i perflab.cfg og krever restart av dev.
    --            Sammenlignes som andel av kontrollstedet, fordi armene måles i ulike økter.
    profiles = {
        { id = 'alt', label = 'Alt på (som i dag)', mode = 'live', stop = {} },
        { id = 'uten_hud', label = 'Uten shift_hud', mode = 'live', stop = { 'shift_hud' } },
        { id = 'uten_streamdebug', label = 'Uten shift_streamdebug', mode = 'live', stop = { 'shift_streamdebug' } },
        -- Akseptansetest: med /canary 1 skal perflab finne ~1 ms forskjell («sikker»), med /canary 0 ingen.
        { id = 'uten_canary', label = 'Uten perf_canary (test av perflab)', mode = 'live', stop = { 'perf_canary' } },
        { id = 'uten_mlo6', label = 'Uten 6 MLO-er (Legion, Pillbox, Paleto)', mode = 'restart', stop = {
            'tstudio_legionsquare', 'kiiya_pillbox', 'cfx-mxc-kebabstore',
            'wxmaps_lsimpound', 'cfx-mxc-realestateagency', 'cfx-mxc-hayesauto',
        } },
        { id = 'uten_mrpd', label = 'Uten MRPD-MLO', mode = 'restart', stop = { 'nopixel4_mission_row_police_department' } },
        { id = 'uten_mlo', label = 'Uten alle MLO-er', mode = 'restart', stop = { '[mlo]' } },
    },

    -- Disse stoppes aldri av perflab (da stopper alt annet også).
    neverStop = {
        ox_lib = true, qbx_core = true, oxmysql = true, WaveShield = true, shift_perflab = true,
        ['pma-voice'] = true, ox_inventory = true, spawnmanager = true, sessionmanager = true,
    },
}
