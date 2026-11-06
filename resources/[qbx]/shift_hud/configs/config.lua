return {
    debug = false, -- true = /kartlab-kommandoen er tilgjengelig (kun for testing)
    -- Minikartet låses hver frame: alltid flatt (ingen 3D-vipping), fast zoom,
    -- og alltid utendørskartet, også inne i MLO-er/interiører.
    minimap = {
        -- Fast zoom (0-1400, samme verdi som shift_kart bruker). 0 = la GTA/shift_kart styre
        -- zoomen selv (da zoomer GTA ut i fart og inn i bygg).
        zoom = 1100,
        -- true = vis utendørskartet inne i MLO-er i stedet for et kart over interiøret.
        exteriorInInteriors = true,
    },
    useMPH = false,
    useWeaponHud = false,
    -- Når du setter deg inn glir shift_vehiclehints opp først og står litt,
    -- så kommer speedometeret. Hvor lenge etter at du satte deg inn (ms):
    vehicleHudEnterDelay = 1200,
    -- Hvor lenge speedometeret venter når du starter motoren mens du
    -- allerede sitter i bilen (ms).
    vehicleHudOpenDelay = 0,
    hudSettings = {
        defaultHUDSettings = {
            vehicleHudStyle = 'circular',
        }
    },
    -- Tiltak mot at blips og GPS-linjen havner utenfor kartsirkelen. Kan testes live
    -- med /kartlab når debug = true (se client/maplab.lua), men det er BARE denne
    -- configen som gjelder for spillerne.
    mapClip = {
        circleRect = false, -- true presser kartet i bredden og krever bigmap-blink etter spawn; la stå av
        circleWidth = 1.4,  -- bare brukt med circleRect: 1.0 = kvadratisk (kartet presses), 1.4 = full bredde
        mask1g = true,      -- bytt også ut radarmask1g, ellers kan kartet bli firkantet i enkelte moduser
        blipRadius = 0,     -- meter: blips lenger unna enn dette skjules på minikartet (0 = av)
    },
    -- GPS-linje tegnet av NUI (client/gpsroute.lua). AV: HUD-siden som lastes
    -- (web/build/index.html) har ingen mottaker for UPDATE_ROUTE_*-meldingene, så
    -- med denne på ble GTAs egen linje og veipunkt-blippen skjult uten at noen ny
    -- linje ble tegnet, mens løkka gikk 30 ganger i sekundet. Av = GTAs vanlige linje.
    -- Slås bare på igjen sammen med et UI-bygg som tegner linja.
    gpsRoute = {
        enabled = false,
    },
    lookAtPlayerWhileSpeaking = {
        enabled = true,
        distance = 20,
    },
    waypointSettings = {
        enabled = true,
        color = { r = 142, g = 77, b = 171, a = 247 },
    },
}
