return {
    -- Global tuning, applies to every weapon below
    settings = {
        adsMultiplier = 0.55,       -- recoil multiplier while aiming (INPUT_AIM held)
        climbStep = 0.15,           -- how much the bloom multiplier grows per consecutive shot
        climbMax = 2.0,             -- cap on the bloom multiplier during sustained fire
        climbResetTime = 450,       -- ms without a shot before the bloom resets
        recoverDelay = 180,         -- ms after the last shot before the camera starts settling
        recoverSpeed = 0.12,        -- fraction of the remaining kick removed per frame while settling
        maxKickMultiplier = 5,      -- caps total accumulated kick at (vertical/horizontal * this)
        gripReduction = 0.75,       -- multiplier when an afgrip is attached
        compensatorReduction = 0.75, -- multiplier when a compensator is attached
    },

    -- Only the firearms actually obtainable on the server (see ox_inventory/data/weapons.lua).
    -- vertical/horizontal = camera kick per shot fired.
    weapons = {
        -- Håndvåpen
        [`WEAPON_SNSPISTOL`]      = { vertical = 0.26, horizontal = 0.09 },
        [`WEAPON_VINTAGEPISTOL`]  = { vertical = 0.28, horizontal = 0.09 },
        [`WEAPON_PISTOL`]         = { vertical = 0.30, horizontal = 0.10 },
        [`WEAPON_COMBATPISTOL`]   = { vertical = 0.28, horizontal = 0.11 },
        [`WEAPON_PISTOL_MK2`]     = { vertical = 0.32, horizontal = 0.10 },
        [`WEAPON_CERAMICPISTOL`]  = { vertical = 0.31, horizontal = 0.10 },
        [`WEAPON_HEAVYPISTOL`]    = { vertical = 0.42, horizontal = 0.13 },
        [`WEAPON_PISTOL50`]       = { vertical = 0.58, horizontal = 0.17 },
        [`WEAPON_REVOLVER`]       = { vertical = 0.60, horizontal = 0.15 },
        [`WEAPON_MACHINEPISTOL`]  = { vertical = 0.10, horizontal = 0.06 },

        -- Maskinpistoler
        [`WEAPON_MICROSMG`]  = { vertical = 0.09, horizontal = 0.05 },
        [`WEAPON_SMG`]       = { vertical = 0.10, horizontal = 0.05 },
        [`WEAPON_GUSENBERG`] = { vertical = 0.15, horizontal = 0.08 },

        -- Rifler
        [`WEAPON_ASSAULTRIFLE`]     = { vertical = 0.14, horizontal = 0.07 },
        [`WEAPON_BULLPUPRIFLE`]     = { vertical = 0.12, horizontal = 0.06 },
        [`WEAPON_CARBINERIFLE`]     = { vertical = 0.13, horizontal = 0.07 },
        [`WEAPON_CARBINERIFLE_MK2`] = { vertical = 0.12, horizontal = 0.06 },
        [`WEAPON_COMPACTRIFLE`]     = { vertical = 0.13, horizontal = 0.07 },
        [`WEAPON_SPECIALCARBINE`]   = { vertical = 0.13, horizontal = 0.07 },

        -- Hagler
        [`WEAPON_PUMPSHOTGUN`]    = { vertical = 0.55, horizontal = 0.14 },
        [`WEAPON_SAWNOFFSHOTGUN`] = { vertical = 0.60, horizontal = 0.17 },
        [`WEAPON_DBSHOTGUN`]      = { vertical = 0.65, horizontal = 0.19 },
        [`WEAPON_COMBATSHOTGUN`]  = { vertical = 0.32, horizontal = 0.11 },

        -- Snikskyttere
        [`WEAPON_SNIPERRIFLE`] = { vertical = 0.70, horizontal = 0.14 },
        [`WEAPON_HEAVYSNIPER`] = { vertical = 0.85, horizontal = 0.17 },
    },
}
