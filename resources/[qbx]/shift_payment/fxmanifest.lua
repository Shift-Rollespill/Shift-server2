shared_script '@WaveShield/resource/waveshield.lua' -- Denne ble automatisk lagt til av WaveShield

fx_version 'cerulean'
game 'gta5'

author 'sandeeer'
description 'Shift RP Betaling for bedrift'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua',
}

