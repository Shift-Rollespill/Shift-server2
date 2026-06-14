shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'sandeeer'
description 'Shift RP Betaling for bedrift'
version '2.0.0'

lua54 'yes'

ui_page 'ui/index.html'

files {
    'ui/index.html',
}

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
