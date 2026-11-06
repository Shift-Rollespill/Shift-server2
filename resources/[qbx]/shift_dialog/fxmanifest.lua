shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_dialog'
author 'Shift Rollespill'
description 'Karakterer man snakker med: dialog, kjøp (crafting) og jobber for materialer'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'characters/*.lua',   -- én fil per karakter
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@qbx_core/modules/lib.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/characters/*.js', -- replikkene til hver karakter
    'web/fonts/*.ttf',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'qbx_core',
    'tgg-minigames',
}
