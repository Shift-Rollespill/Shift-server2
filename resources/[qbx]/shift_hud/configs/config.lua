return {
    debug = false,
    dontTiltMinimap = false, -- Will have an affect on performance as its a loop (I used this at Element, but its a preference)
    useMPH = false,
    useWeaponHud = false,
    hudSettings = {
        enabled = true, -- NOT YET DONE
        styleAvailability = { -- Sett en stil til false for å skjule den i HUD-innstillingene
            player = {
                square = true, -- Firkant
                bar = true, -- Minimalistisk
                circle = true, -- Sirkel
                ring = true, -- Ring
            },
            vehicle = {
                bars = true, -- Minimalistisk
                ['speedometer-column'] = true, -- Fartsmåler
                circular = true, -- Sirkulær speedometer
                linear = true, -- Linjær speedometer
            },
        },
        defaultHUDSettings = { -- THIS WORKS
            hudDisabled = false,
            cinematicBarsHeight = 0,
            playerStatusIndicator = 'ring',
            playerHudPosition = 'bottom-left',
            vehicleHudStyle = 'circular',
        }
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
