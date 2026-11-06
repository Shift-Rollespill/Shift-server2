shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_berging'
author 'shift'
version '1.0.0'
description 'Trygg Berging: tauing via politiet og kunder, oppdrag i iFruit-appen Berging, levering til inntauingen'

dependencies {
    'qbx_core',
    'ox_lib',
    'oxmysql'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}
