shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_moneywash'
author 'Shift'
description 'Server-autoritativ money wash for QBX, ox_lib, ox_target, ox_inventory, lb-phone og ps-dispatch'
version '1.1.0'

ui_page 'ui/index.html'

files {
    'ui/index.html',
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/phone.lua',
    'server/dispatch.lua',
    'server/main.lua',
}

dependencies {
    'qbx_core',
    'ox_lib',
    'oxmysql',
    'ox_target',
    'ox_inventory',
}
