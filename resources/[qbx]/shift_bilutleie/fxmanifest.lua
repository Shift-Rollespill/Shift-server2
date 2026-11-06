shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'Bilutleie – app i FruitOS (utleietabletten)'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'config.lua'
}

client_script 'client/main.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

-- Tom side: trengs bare for NUI-callbackene. Appen (html/index.html) kjører i FruitOS.
ui_page 'html/nui.html'

files {
    'html/nui.html',
    'html/idle.html',
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/fonts/*.woff2',
    'html/fonts/*.ttf'
}

dependencies {
    'ox_lib',
    'qbx_core',
    'oxmysql',
    'shift_fruitos'
}
