Config = {}

-- Discord webhook (settes til nil for å bruke intern meny i stedet)
Config.Webhook = nil -- "https://discord.com/api/webhooks/..."

-- Roller som har tilgang til å se klager i meny
Config.BossRanks = {
    police = { 'boss', 'lieutenant' }
}

-- Ped konfigurasjon
Config.Peds = {
    {
        model = 's_m_y_cop_01',
        coords = vec4(440.0, -981.0, 30.7, 90.0),
        camOffset = vec3(0.0, 1.5, 0.3), -- midten av kroppen
        accessRanks = { 'police', 'boss' },
        locationId = 'mrpd',
        label = "MRPD Anmeldelse"
    },
    {
        model = 's_m_m_ciasec_01',
        coords = vec4(1850.0, 3685.0, 34.2, 180.0),
        camOffset = vec3(0.0, 1.5, 0.3),
        accessRanks = { 'police' },
        locationId = 'sandy',
        label = "Sandy Shores Klage"
    }
}
