shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_friluft'
author 'shift'
version '1.0.0'
description 'Fritidsaktiviteter: jakt, metalldetektor på stranda og dykking etter skatter. Alt selges i Jaktia.'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'ox_inventory',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'data/zones.lua',
    'shared/zones.lua',
}

client_scripts {
    'client/salg.lua',
    'client/jakt.lua',
    'client/detektor.lua',
    'client/dykk.lua',
    'client/fiske.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.ttf',
}

server_scripts {
    'server/main.lua',
}
