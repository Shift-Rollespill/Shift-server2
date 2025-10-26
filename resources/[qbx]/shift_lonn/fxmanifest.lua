shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Shift Lønningskonto med justerbar skatt og ox integrations'

shared_script '@ox_lib/init.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua'
}

client_scripts {
    'config.lua',
    'client.lua'
}

exports {
    'AddToPaycheck',
    'GetPaycheck',
    'WithdrawPaycheck',
    'GetPlayerSkatt'
}
