Config = {}

-- Politi paa vakt som kreves for at burneren faar svar
Config.minPolice = 3

-- Cooldowns i sekunder
Config.globalCooldown = 90 * 60
Config.playerCooldown = 12 * 60 * 60

Config.burnerUses = 3

-- Sirkelen den som ringer faar paa kartet (meter) og hvor lenge den vises
Config.callerRadius = 150.0
Config.callerBlipSeconds = 15 * 60

-- Tid fra bestilling til kassen er paa bakken (sekunder), og hvor lenge den ligger
Config.landAfter = 100
Config.crateLifetime = 25 * 60

-- Hvor lenge det tar a bryte opp kassen (ms)
Config.openTime = 50000

-- Fly og kasse vises for spillere naermere enn dette (meter)
Config.viewDistance = 1500.0

-- Hvor naer kassen man maa staa (meter, i planet) for a bryte den opp / se i den. Serveren sjekker.
Config.interactRange = 15.0

-- Spillere naermere enn dette (meter) faar vite om en landet drop (kassen vises fra 250 m)
Config.revealDistance = 400.0

-- Fly-hoyde over bakken
Config.planeHeight = 260.0

-- Faste soner (aapne omrader). Koordinatene er ikke testet in-game: bruk /airdroptp <nr> for a sjekke dem.
Config.zones = {
    { label = 'Sandy flyplass',   coords = vec3(1740.0, 3250.0, 41.0) },
    { label = 'Grapeseed-jorder', coords = vec3(2460.0, 4850.0, 40.0) },
    { label = 'Steinbruddet',     coords = vec3(2600.0, 2800.0, 38.0) },
    { label = 'Route 68 oerken',  coords = vec3(1100.0, 2650.0, 38.0) },
    { label = 'Paleto-skogen',    coords = vec3(-380.0, 6130.0, 31.0) },
    { label = 'Alamo-stranda',    coords = vec3(1360.0, 3650.0, 34.0) },
    { label = 'Tataviam-slette',  coords = vec3(2310.0, 5000.0, 45.0) },
    { label = 'Vestre jorder',    coords = vec3(-1090.0, 2700.0, 19.0) },
}

-- Innhold: ett av vaapnene + ammo, blueprint med liten sjanse
Config.loot = {
    weapons = { 'WEAPON_SMG', 'WEAPON_MACHINEPISTOL' },
    ammo = { name = 'ammo-9', count = 60 },
    blueprint = { name = 'combat_pistol_blueprint', chance = 25 },
}
