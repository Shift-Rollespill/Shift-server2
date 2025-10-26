Config          = Config or {}
Config.KeyBinds = {
    -- If you previously was using `F1`*default key* to open the phone it will be cached.
    -- After changing the keybind you need to clear your cache to apply the new keybind
    --  or change the keybind manually through GTA's keybind settings.
    -- Any new player that joins the server will have the new keybind applied.
    Open = {
        Bind = "M",
        Description = "åpne telefonen din"
    },
    FlipOrFoldPhone = {
        Bind = "SLASH", -- Høyre / - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        Description = "Vipp eller brett (åpne/lukk) telefonen"
    },
    Focus = {
        Bind = 'LMENU',                 -- Venstre Alt - https://docs.fivem.net/docs/game-references/controls/#controls
        DisplayValue = "Venstre ALT",   -- Vises i info-popup i telefonappen
        Description = "Slå av/på musepekerfokus"
    },
    AnswerCall = {
        Bind = "RETURN", -- Enter - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        Description = "Svar på samtale"
    },
    CancelCall = {
        Bind = "BACK", -- Backspace - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        Description = "Avbryt samtale"
    },

    TakePhoto = {
        Bind = "RETURN",        -- Enter - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        DisplayValue = "Enter", -- Brukes i info-popup i kameraappen
        Description = "Ta bilde"
    },
    RotateCamera = {
        Bind = "UP",               -- Pil opp - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        DisplayValue = "Pil opp",  -- Brukes i info-popup i kameraappen
        Description = "Roter kamera"
    },
    MoveCamera = {
        -- Denne brukes ikke som tastebinding etter versjon 0.99.0.
        -- Bruk `Focus`-tasten ovenfor for å slå av/på kamerafokus i stedet.
        Bind = "",
        DisplayValue = "Venstre Alt",          -- Brukes i info-popup i kameraappen
        Description = "Slå av/på kamerafokus"  -- Brukes i info-popup i kameraappen
    },
    CloseCamera = {
        Bind = "BACK",              -- Backspace - https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        DisplayValue = "Backspace", -- Brukes i info-popup i kameraappen
        Description = "Lukk kamera"
    },

    UnlockPhone = { -- https://www.toptal.com/developers/keycode -- hent `event.code`
        Bind = "Space",
        Description = "Lås opp telefonen",
    }
}
