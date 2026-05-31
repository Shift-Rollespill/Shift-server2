shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift-faktura'
description 'Faktura- og betalingssystem for lb-phone'
version '1.0.0'
author 'Shift'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'ui/**/*'
}

dependencies {
    'oxmysql',
    'ox_lib',
    'qbx_core',
    'lb-phone',
    'shift_banking',
}
