return {
    policeGroups = {
        "police",
    },
    BatteringRam = {
        item = "WEAPON_BATTERINGRAM",
        hitDuration = 3000, -- ms for selve slaget/loop-animasjonen (bør være et helt sekund, se anim@batteringram)
        maxReach = 1.75, -- maks avstand (meter) fra spilleren til døren for at slaget skal telle
        usesPerRam = 20, -- antall dører rambukken tåler å bryte opp før den ødelegges
    },
    stationBlips = {
        {
            enabled = true,
            coords = vec3(-598.777, -632.282, 32.558),
            sprite = 60,
            color = 38,
            scale = 0.8,
            display = 4,
            shortRange = true,
            name = "Sentrum stasjon"
        }
    }
}
