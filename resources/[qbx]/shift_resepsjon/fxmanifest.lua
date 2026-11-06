shared_script '@WaveShield/resource/include.lua'

lua54("yes")
fx_version 'cerulean'
game 'gta5'
description 'Politiresepsjon laget for shift'

shared_scripts { '@ox_lib/init.lua', 'config.lua' }
client_scripts { 'client.lua' }
ui_page 'html/nui.html'

files {
    'html/nui.html',
    'html/terminal.html',
    'html/terminal.css',
    'html/terminal.js',
    'html/icon.svg'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

dependencies {
    'qbx_core',
    'ox_target',
    'ox_lib',
    'ox_inventory',
    'oxmysql',
    'ps-dispatch'
}

