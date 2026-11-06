Config = {}

-- Krav og pauser
Config.CopsNeeded = 3            -- politi (jobbtype leo) på vakt
Config.BankCooldownMinutes = 120 -- samme filial kan ranes igjen etter
Config.GlobalCooldownMinutes = 30 -- pause mellom to Flecca-ran (hvilken som helst filial)
Config.ResetMinutes = 30         -- banken lukkes og nullstilles så lenge etter at ranet startet
Config.ResetAfterEmptyMinutes = 5 -- ... eller så lenge etter at siste boks er tømt

-- Panelet ved hvelvet
Config.HackItem = 'bt_hackdevice'
Config.HackBreakChance = 0.5     -- sjanse for at hackeenheten ødelegges hvis du feiler
Config.HackMs = 8000
Config.HackMinSeconds = 7         -- serveren godtar ikke «bestått» raskere enn dette (progress 8 s + minispill)
Config.FailGlobalSeconds = 120   -- pause for alle filialer etter et mislykket/avbrutt forsøk
Config.HackTimeoutSeconds = 120  -- så lenge du har på deg etter at hackingen startet
Config.FailCooldownSeconds = 300 -- etter et mislykket forsøk kan ingen prøve på samme bank så lenge
Config.TimelockSeconds = 90      -- tidslåsen før hvelvdøra går opp

-- Bankboksene
Config.DrillItem = 'drill'
Config.DrillBreakChance = 0.25   -- sjanse for at drillen ødelegges hvis boringen feiler
Config.DrillMinSeconds = 6       -- serveren godtar ikke en boks raskere enn dette
Config.DrillTimeoutSeconds = 150
Config.Rewards = {
    money = { item = 'black_money', min = 2500, max = 6000 },
    extras = {                    -- trekkes hver for seg per boks
        { item = 'rolex', chance = 0.25, min = 1, max = 2 },
        { item = 'gold_bar', chance = 0.10, min = 1, max = 1 },
    },
}

-- Hvelvdøra (vanilla Fleeca)
Config.VaultModel = `v_ilev_gb_vauldr`
Config.VaultSwingSeconds = 6

-- Dispatch (ps-dispatch, jobs = leo)
Config.Dispatch = {
    code = '10-90',
    icon = 'fas fa-building-columns',
    blip = { radius = 0, sprite = 500, color = 1, scale = 1.4, length = 3, sound = 'robberysound', offset = false, flash = true },
}

-- Filialene. Koordinatene (panel, hvelvdør-retning, bokser) er de samme som i qb-bankrobbery
-- for vanilla-interiørene, og stemmer med bankfunksjonærene i shift_banking.
Config.Banks = {
    {
        name = 'Flecca Hawick',
        panel = vec3(311.15, -284.49, 54.16),
        door = { closed = 250.0, open = 160.0 },
        lockers = {
            vec3(311.16, -287.71, 54.14), vec3(311.86, -286.21, 54.14), vec3(313.39, -289.15, 54.14), vec3(311.7, -288.45, 54.14),
            vec3(314.23, -288.77, 54.14), vec3(314.83, -287.33, 54.14), vec3(315.24, -284.85, 54.14), vec3(314.08, -283.38, 54.14),
        },
    },
    {
        name = 'Flecca Legion',
        panel = vec3(146.92, -1046.11, 29.36),
        door = { closed = 250.0, open = 160.0 },
        lockers = {
            vec3(149.84, -1044.9, 29.34), vec3(151.16, -1046.64, 29.34), vec3(147.16, -1047.72, 29.34), vec3(146.54, -1049.28, 29.34),
            vec3(146.88, -1050.33, 29.34), vec3(150.0, -1050.67, 29.34), vec3(149.47, -1051.28, 29.34), vec3(150.58, -1049.09, 29.34),
        },
    },
    {
        name = 'Flecca Burton',
        panel = vec3(-353.82, -55.37, 49.03),
        door = { closed = 250.0, open = 160.0 },
        lockers = {
            vec3(-350.99, -54.13, 49.01), vec3(-349.53, -55.77, 49.01), vec3(-353.54, -56.94, 49.01), vec3(-354.09, -58.55, 49.01),
            vec3(-353.81, -59.48, 49.01), vec3(-349.8, -58.3, 49.01), vec3(-351.14, -60.37, 49.01), vec3(-350.4, -59.92, 49.01),
        },
    },
    {
        name = 'Flecca Rockford',
        panel = vec3(-1210.77, -336.57, 37.78),
        door = { closed = 296.863, open = 206.863 },
        lockers = {
            vec3(-1209.68, -333.65, 37.75), vec3(-1207.46, -333.77, 37.75), vec3(-1209.45, -337.47, 37.75), vec3(-1208.65, -339.06, 37.75),
            vec3(-1207.75, -339.42, 37.75), vec3(-1205.28, -338.14, 37.75), vec3(-1205.08, -337.28, 37.75), vec3(-1205.92, -335.75, 37.75),
        },
    },
    {
        name = 'Flecca Great Ocean',
        panel = vec3(-2956.55, 481.74, 15.69),
        door = { closed = 357.542, open = 267.542 },
        lockers = {
            vec3(-2958.54, 484.1, 15.67), vec3(-2957.3, 485.95, 15.67), vec3(-2955.09, 482.43, 15.67), vec3(-2953.26, 482.42, 15.67),
            vec3(-2952.63, 483.09, 15.67), vec3(-2952.45, 485.66, 15.67), vec3(-2953.13, 486.26, 15.67), vec3(-2954.98, 486.37, 15.67),
        },
    },
}
