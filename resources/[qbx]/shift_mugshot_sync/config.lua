Config = {}

-- MDT department keys (see resources/[lb]/lb-tablet/config/mdts.json) to write the citizen profile picture for
Config.Departments = { 'Police', 'Ambulance' }

-- Milliseconds to wait after illenium-appearance finishes the character creation step
-- before capturing the mugshot (small settle delay after the customization UI closes)
Config.CharCreatedDelay = 1000

-- Milliseconds to wait after a normal login (QBCore:Client:OnPlayerLoaded) before capturing,
-- used only as a backfill for characters that don't have a photo yet (e.g. created before this
-- resource existed). Deliberately long so it never races ahead of an in-progress character
-- creation and grabs the default mp_freemode model before illenium-appearance has applied
-- the player's actual look.
Config.LoadedFallbackDelay = 60000

-- Only save a mugshot if the MDT profile doesn't already have an avatar,
-- so a picture staff set manually through the tablet is never overwritten
Config.OnlyIfMissing = true

-- lb-tablet's avatar column only fits a hosted URL (VARCHAR(500)), so the mugshot is
-- uploaded to Fivemanage and the returned URL is stored, same as lb-tablet's own uploads.
-- Use the same key as the "Image" entry in resources/[lb]/lb-tablet/server/apiKeys.lua
-- (this server is already on Fivemanage, so it's the same project/quota).
Config.FivemanageApiKey = 'K3Ak8tmsKSFuvQhIk53c4iKdCRQfaBLF'
