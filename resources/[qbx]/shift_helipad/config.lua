Config = {}

-- Endre vectorene og helikoptermodellene her.
-- interaction: stedet spilleren bruker øye-menyen.
-- spawn: stedet helikopteret dukker opp (w er retningen).
Config.Helipads = {
    police = {
        label = 'Ta ut politihelikopter',
        icon = 'fa-solid fa-helicopter',
        job = 'police',
        requireDuty = true,
        stock = 2,
        model = 'aw139',
        interaction = vec3(476.73, -1003.39, 45.91),
        spawn = vec4(476.73, -1003.39, 45.91, 92.15)
    },

    ambulance = {
        label = 'Ta ut ambulansehelikopter',
        icon = 'fa-solid fa-helicopter',
        job = 'ambulance',
        requireDuty = true,
        stock = 2,
        model = 'haw139',
        interaction = vec3(351.473, -587.823, 74.164),
        spawn = vec4(351.473, -587.823, 74.164, 248.103)
    }
}

Config.InteractionDistance = 3.0
Config.SpawnClearRadius = 4.0
Config.ReturnRadius = 15.0
