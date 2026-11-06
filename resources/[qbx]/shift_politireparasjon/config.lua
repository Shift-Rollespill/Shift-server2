Config = {}

-- Reparasjonsbenkene. Kjør inn til punktet og trykk E som sjåfør.
Config.Benches = {
    { name = 'MRPD-garasjen', coords = vec3(455.55, -974.60, 25.71), radius = 4.0 },
}

-- Hvem som kan bruke benken (jobbnavn eller jobbtype, på vakt).
Config.Jobs = { police = true, leo = true }

-- Benken virker bare når ingen fra disse jobbene er på vakt.
Config.MechanicJobs = { 'mechanic', 'mechanic2' }

Config.RepairMs = 15000
Config.CooldownSeconds = 30 -- per spiller, mot spam
