Config = {}

-- Hvor lenge baren vises etter at du satte deg inn (ms).
-- Sett til 0 for å la den stå framme så lenge du sitter i kjøretøyet.
Config.DisplayTime = 10500

-- Vis baren på nytt når du bytter sete i samme kjøretøy.
Config.ShowOnSeatChange = true

-- Vis baren kun for sjåføren (true) eller for alle i kjøretøyet (false).
Config.DriverOnly = false

-- Skjul baren når du kjører fortere enn dette (km/t). 0 = aldri skjul på fart.
Config.HideAboveSpeed = 0

-- Når du setter deg inn glir baren opp nedenfra i høyre hjørne og står
-- stille. Når speedometeret i shift_hud kommer (vehicleHudEnterDelay i
-- shift_hud/configs/config.lua, standard 1200 ms etter at du satte deg inn),
-- sender shift_hud 'shift_hud:vehicleHudVisible', og baren glir inn mot
-- midten samtidig med speedometeret. Uten shift_hud følger baren motoren.
--
-- hudGap: 16,5 % av skjermbredden gir litt luft mellom baren og speedometeret.
Config.Animation = {
    enter = 550,      -- hvor lenge baren bruker på å gli opp nedenfra (ms)
    exit = 300,       -- hvor lenge den bruker på å gli ned igjen (ms)
    followHud = true, -- false = baren står alltid midt på
    hudGap = 16.5,    -- hvor langt den flytter seg når speedometeret kommer (% av skjermbredden)
    hudSlide = 550,   -- hvor lenge forflytningen varer (ms), samme som speedometeret i shift_hud
    scale = 0.8,      -- størrelse på baren (1 = som referansebildet, 0.8 = 20 % mindre)
}

-- Linjene i baren, i den rekkefølgen de skal vises.
--
-- Hver linje finner tasten automatisk, slik at den følger det spilleren faktisk
-- har bundet i FiveM-innstillingene (Keybinds). Du velger hvor den skal lete:
--
--   control        = en innebygd GTA-kontroll (tall-ID)
--   command        = navnet på en ox_lib-keybind (lib.addKeybind{ name = '...' })
--   commandPattern = tekstbit vi leter etter blant registrerte keybinds, for
--                    ressurser der vi ikke kjenner det eksakte navnet
--   key            = fast tekst som brukes hvis ingenting over gir treff
--
-- Finner vi ingen tast, og det ikke er satt noen `key`, hopper vi over linja
-- i stedet for å vise feil tast. Skriv /vehiclehints i F8 for å se hva hver
-- linje lander på.
--
-- driverOnly = true gjør at linja kun vises for sjåføren. Passasjerer ser
-- bare SETEBELTE og GÅ UT.
-- altLabel brukes i stedet for label når motoren går.
Config.Hints = {
    {
        -- shift_vehiclekeys: lib.addKeybind{ name = 'toggleengine' }
        -- NB: den keybinden har ingen standardtast på serveren, så linja dukker
        -- først opp når spilleren har bundet "Toggle Engine" selv. Vil du ha en
        -- fast tast uansett, sett f.eks. key = 'G' her.
        label = 'START MOTOR',
        altLabel = 'STOPP MOTOR',
        command = 'toggleengine',
        driverOnly = true,
    },
    {
        -- shift_vehiclekeys: lib.addKeybind{ name = 'togglelocks' } (standard L)
        label = 'LÅS KJØRETØY',
        command = 'togglelocks',
        key = 'L',
        driverOnly = true,
    },
    {
        -- shift_seatbelt er escrowet, så vi kjenner ikke navnet på keybinden.
        -- Vi leter derfor etter en registrert keybind som inneholder
        -- 'seatbelt', og faller tilbake på B fra shift_seatbelt/config.lua.
        label = 'SETEBELTE',
        commandPattern = 'seatbelt',
        key = 'B',
    },
    {
        label = 'LYS',
        control = 74, -- INPUT_VEH_HEADLIGHT
        driverOnly = true,
    },
    {
        label = 'HORN',
        control = 86, -- INPUT_VEH_HORN
        driverOnly = true,
    },
    {
        label = 'GÅ UT',
        control = 75, -- INPUT_VEH_EXIT
    },
}
