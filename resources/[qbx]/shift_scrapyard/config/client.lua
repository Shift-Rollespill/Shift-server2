return {
    useTarget = GetConvar('UseTarget', 'true') == 'true',
    debugPoly = false,
    useBlips = false,
    locations = {
        main = {
            coords = vec4(2403.51, 3127.95, 48.15, 250),
            blipName = 'Skraphaug',
            blipIcon = 380,
            pedModel = 'a_m_m_hillbilly_01',
            pedScenario = 'WORLD_HUMAN_CLIPBOARD',
            pedLabel = 'Snakk med Billy',
            pedIcon = 'fas fa-list-ul'
        },
        deliver = {
            coords = vec3(2351.5, 3132.96, 48.2),
            blipName = 'Skraphaug levering',
            blipIcon = 810,
        }
    }
}
