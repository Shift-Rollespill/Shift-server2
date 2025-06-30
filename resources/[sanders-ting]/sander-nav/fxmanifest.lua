shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield











fx_version 'cerulean'
game 'gta5'

author 'ditt-navn'
description 'Jobbsøknadsystem med QB Management integrasjon'
version '1.0.0'

shared_script '@ox_lib/init.lua'

client_scripts {
    'config.lua',
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua'
}

lua54 'yes'
