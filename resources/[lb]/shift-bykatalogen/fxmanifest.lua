shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift-bykatalogen'
description 'Personkatalog for LB Phone'
version '1.0.0'
author 'Shift'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

files {
    'ui/index.html',
    'ui/icon.svg',
}

dependencies {
    'ox_lib',
    'oxmysql',
    'qbx_core',
    'lb-phone',
}
