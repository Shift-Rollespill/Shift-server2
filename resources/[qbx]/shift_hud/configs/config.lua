return {
    debug = false,
    dontTiltMinimap = false, -- Will have an affect on performance as its a loop (I used this at Element, but its a preference)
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
    -- Tiltak mot at blips og GPS-linjen havner utenfor kartsirkelen. Test dem live
    -- med /kartlab (se client/maplab.lua), og sett de som virker her.
    mapClip = {
        circleRect = true,  -- kartet legges ut på nytt og kartteksturene bygges på nytt etter spawn (/kartlab bredde 2 fungerte)
        circleWidth = 2.0,  -- bredde på 'minimap'-rekten x sirkelen, klemmes til 1.0-1.4: 1.0 = kvadratisk (kartet presses), 1.4 = full bredde
        mask1g = false,     -- bytt også ut radarmask1g
        blipRadius = 0,     -- meter: blips lenger unna enn dette skjules på minikartet (0 = av)
        pauseTrip = true,   -- åpner og lukker pausekartet automatisk én gang per økt (bak en kort fade), så kartet lastes riktig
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
