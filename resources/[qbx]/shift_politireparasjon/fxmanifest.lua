shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_politireparasjon'
author 'shift'
version '1.0.0'
description 'Reparasjonsbenk for politiet i MRPD-garasjen, virker bare når ingen mekanikere er på vakt'

dependencies {
    'qbx_core',
    'ox_lib',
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
