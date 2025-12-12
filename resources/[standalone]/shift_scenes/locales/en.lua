local Translations = {
    notify = {
        ["laser_error"] = "Laseren traff ingenting.",
        ["scene_delete"] = "Scene slettet",
        ["scene_error"] = "Ingen scene funnet her.",
    }
}
Lang = Locale:new({phrases = Translations, warnOnMissing = true})
