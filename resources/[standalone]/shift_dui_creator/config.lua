Config = {}

Config.Command = 'duicreator'
Config.ListCommand = 'duilist'
Config.DeleteCommand = 'duidelete'
Config.PropCommand = 'duiprop'
-- Sett til et ACE-navn (for eksempel 'shift.duicreator') for å låse
-- creatoren. `false` gjør den tilgjengelig uten admin-/ACE-avhengighet.
Config.AcePermission = false
Config.MaxRayDistance = 25.0
Config.DefaultWidth = 0.80
Config.DefaultHeight = 0.45
Config.DefaultResolution = { width = 1280, height = 720 }
Config.SurfaceOffset = 0.003
Config.FineStep = 0.002
Config.NormalStep = 0.01
Config.CoarseStep = 0.025
Config.TargetEnabled = true
Config.TargetDistance = 3.0

-- Modeller som egner seg som fysiske DUI-skjermer. «surface» bruker en
-- cr-3dnui-flate foran glasset og fungerer uten å endre originale GTA-teksturer.
Config.PropPresets = {
    laptop = {
        label = 'Lester-laptop',
        model = 'prop_laptop_lester',
        mode = 'replace_texture'
    },
    sf_monitor = {
        label = 'Security-monitor',
        model = 'sf_prop_sf_monitor_b_02b',
        mode = 'replace_texture'
    }
}
