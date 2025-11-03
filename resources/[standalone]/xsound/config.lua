config = {}

-- How much ofter the player position is updated ?
config.RefreshTime = 300

-- default sound format for interact
config.interact_sound_file = "ogg"

-- is emulator enabled ?
config.interact_sound_enable = true

-- how much close player has to be to the sound before starting updating position ?
config.distanceBeforeUpdatingPos = 40

-- Message list
config.Messages = {
["streamer_on"]  = "Streamer-modus er på. Fra nå av vil du ikke høre musikk/lyd.",
["streamer_off"] = "Streamer-modus er av. Fra nå av kan du høre musikken som spillere spiller.",

["no_permission"] = "Du kan ikke bruke denne kommandoen, du har ikke tillatelse til det!",

}

-- Addon list
-- True/False enabled/disabled
config.AddonList = {
    crewPhone = false,
}