cfg = cfg or {}


cfg.vehicles = {
    {                   -- Default Bus
        id    = "coach",   -- id/vehicle spawncode
        label = "Coach Buss",
        image = "vehicles/coach.png", -- We store images locally if you prefer online images put direct path here.
        level = 1,
        price = 200,
        seats = 8,
    },
    {
        id    = "bus",
        label = "Buss",
        image = "vehicles/bus.png",
        level = 3,
        price = 10000,
        seats = 14,
    },
    {
        id    = "airbus",
        label = "Luft Buss",
        image = "vehicles/airbus.png",
        level = 6,
        price = 15000,
        seats = 14,
    },
}