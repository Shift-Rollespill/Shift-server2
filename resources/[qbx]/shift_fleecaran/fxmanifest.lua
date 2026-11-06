shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_fleecaran'
author 'shift'
version '1.0.0'
description 'Ran av Flecca-filialene: hack panelet, tidslås, hvelvdøra åpnes, bor opp bankboksene'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'tgg-minigames',
    'fivem-drilling',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}
