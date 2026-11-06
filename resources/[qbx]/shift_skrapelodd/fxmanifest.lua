shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_skrapelodd'
author 'shift'
version '1.0.0'
description 'Kløver-skrapelodd: kjøpes i butikken, skrapes med musa. Gevinsten trekkes på serveren.'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
}

shared_script '@ox_lib/init.lua'

client_script 'client/main.lua'

server_scripts {
    'server/lodd.lua',
    'server/main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/img/*.png',
    'html/fonts/*.ttf',
    'html/fonts/*.woff2',
}
