return {
    disable = {
        -- Disables the Idle Cinematic Camera
        idleCamera = true,

        -- Disabled distance sirens, distance car alarms, etc
        ambience = true,

    },

    blacklisted = {
        scenarioTypes = {
            'WORLD_VEHICLE_AMBULANCE',
            'WORLD_VEHICLE_FIRE_TRUCK',
            'WORLD_VEHICLE_POLICE_BIKE',
            'WORLD_VEHICLE_POLICE_CAR',
            'WORLD_VEHICLE_POLICE',
            'WORLD_VEHICLE_POLICE_NEXT_TO_CAR',
            'WORLD_VEHICLE_SECURITY_CAR',
            'WORLD_VEHICLE_HELI_LIFEGUARD',
            'WORLD_VEHICLE_MILITARY_PLANES_BIG',
            'WORLD_VEHICLE_MILITARY_PLANES_SMALL',
        },

        -- Any vanilla GTA vehicle model listed here is removed from the ambient traffic pool.
        -- Not just emergency vehicles — add any standard model name you want gone.
        suppressedModels = {
            'SHAMAL',
            'LUXOR',
            'LUXOR2',
            'JET',
            'LAZER',
            'TITAN',
            'CRUSADER',
            'RHINO',
            'AIRTUG',
            'RIPLEY',
            'BLIMP',

            -- Standard GTA emergency service vehicles (we use our own addon cars for police/ambulance/fire jobs)
            'POLICE',
            'POLICE2',
            'POLICE3',
            'POLICE4',
            'POLICEOLD1',
            'POLICEOLD2',
            'POLICEB',
            'POLICET',
            'SHERIFF',
            'SHERIFF2',
            'FBI',
            'FBI2',
            'RIOT',
            'RIOT2',
            'PBUS',
            'AMBULANCE',
            'FIRETRUK',
            'PRANGER',
            'LGUARD',
            'PREDATOR',
            'POLMAV',

            'RUMPO3',
            'STRETCH',
        },

        scenarioGroups = {
            'LSA_Planes',
            'SANDY_PLANES',
            'GRAPESEED_PLANES',
            `ng_planes`,
        },
    },
}
