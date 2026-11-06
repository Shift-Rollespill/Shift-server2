Config = {}

-- Hvem kan bruke radaren: jobbtype i qbx_core (police har type 'leo'), og bare på vakt.
Config.JobType = 'leo'

-- Kjøretøy med radar: alle i utrykningsklassen (18), pluss modeller som er lagt inn her
-- (f.eks. sivile politibiler som ligger i en annen klasse).
Config.VehicleClass = 18
Config.ExtraVehicles = {
    -- [`police5`] = true,
}

-- Frontradar i bil
Config.Front = {
    range = 200.0,       -- meter fremover
    laneWidth = 4.5,     -- maks sideavstand (m) fra bilens midtlinje ved 0 m
    spread = 0.04,       -- strålen blir bredere med avstanden: + spread * avstand
    minDistance = 4.0,   -- ignorer biler tettere enn dette (sin egen henger o.l.)
    minSpeed = 1.0,      -- m/s (≈ 4 km/t): biler som står stille ignoreres, som på en ekte trafikkradar
    interval = 250,      -- ms mellom målinger
}

-- Håndholdt lasermåler (ox_inventory-våpen)
Config.Handheld = {
    weapon = `WEAPON_PROLASER4`,
    range = 1000.0,      -- GTA strømmer sjelden inn biler mye lenger unna enn ca. 400–500 m
    radius = 2.0,        -- tykkelse på laserstrålen (m)
    -- Treffer ikke strålen, velges bilen nærmest siktet som ligger innenfor
    -- tolerance + spread * avstand meter fra siktelinja (og som er synlig).
    tolerance = 1.5,
    spread = 0.012,
    interval = 150,
}

-- Radaren slås på i radialmenyen (Radar -> Slå på radar) og står på i den bilen til den slås
-- av igjen. En bil der radaren aldri er slått på, starter med denne verdien.
Config.StartOn = false

Config.Limits = { 30, 40, 50, 60, 70, 80, 90, 100, 110 }
Config.DefaultLimit = 80

Config.PaperItem = 'radarutskrift'
Config.ShowDistance = 3.0  -- maks avstand for «vis til nærmeste»
