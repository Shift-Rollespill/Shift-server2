Config = {}

Config.TowVehicles = {
    [`flatbed`] = {
        name = 'Flatbed',
        plankBone = 'bodyshell',
        plankState = false,
        attachOffset = vec3(0.0, -6.0, 0.3),
        hookProp = 'prop_tool_box_04'
    },
}


Config.Hook = {
    model = 'prop_tool_box_04', -- 🚨 EKSISTERENDE PROP
    bone = 28422,
    pos = vec3(0.1, 0.0, 0.0),
    rot = vec3(0.0, 0.0, 90.0)
}
