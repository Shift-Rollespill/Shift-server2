Config = {}


----------------------------------------------------------------------------------------------------
-- # BACKGROUND SECTION # --
----------------------------------------------------------------------------------------------------
-- Allows you to set the preferred background Color from a list of available options.
Config.Background = "background_blue"

-- Available Options --
-- background_blue
-- background_darkblue
-- background_darkerblue
-- background_darkgreen
-- background_green
-- background_other
-- background_pink
-- background_projectsloth
-- background_red
-- background_yellow

-- Allows you to change the opactiy of the Background
Config.Opacity = 100

----------------------------------------------------------------------------------------------------
-- # HEADER and OPTIONS SECTION # --
----------------------------------------------------------------------------------------------------

Config.Header = {
    -- LEFT MENU CONFIG
    ["TITLE"] = "SHIFT ROLLESPILL",
    ["SUBTITLE"] = "",

    ["MAP"] = "Kart",
    ["GAME"] = "Exit Game",
    ["LEAVE"] = "Leave",
    ["QUIT"] = "Quit",
    ["INFO"] = "Info",
    ["STATS"] = "Statistikk",
    ["SETTINGS"] = "Innstillinger",
    ["GALLERY"] = "Bilder",
    ["KEYBIND"] = "Shift keybinds",
    ["EDITOR"] = "Rockstar Editor",

    -- RIGHT MENU CONFIG
    ["SERVER_NAME"] = "",
    ["SERVER_TEXT"] = "",
    ["SERVER_DISCORD"] = ""
}

--Allows you to Change the Colour ( Use this Website: https://rgbacolorpicker.com/ )
Config.RGBA = {
    LINE = { -- Line over the Options
        ["RED"] = 33,
        ["GREEN"] = 158,
        ["BLUE"] = 231,
        ["ALPHA"] = 1.000,
    },
    STYLE = { -- Pause Menu Options
        ["RED"] = 0,
        ["GREEN"] = 0,
        ["BLUE"] = 0,
        ["ALPHA"] = 186,
    },
    WAYPOINT = { -- Waypoint
        ["RED"] = 33,
        ["GREEN"] = 158,
        ["BLUE"] = 231,
        ["ALPHA"] = 1.000,
    }
}

TGIANN = {}
TGIANN.key = 10 -- Page Up
TGIANN.which = "name" -- "steam", "steamv2", "license", "licensev2", "name"
TGIANN.commandName = "sjekkid" -- chat command /id
TGIANN.drawDistance = 3