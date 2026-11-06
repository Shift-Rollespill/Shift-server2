shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_perflab'
description 'Måleverktøy for klient-FPS (A/B, scenarioer, statistikk). BARE DEV.'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*',
    'config.lua',
    'shared/stats.lua',
    'shim/shim.lua', -- lastes av andre ressurser: client_script '@shift_perflab/shim/shim.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
}

server_scripts {
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
}
