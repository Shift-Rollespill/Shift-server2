shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_multikarakter'
author 'shift'
description 'Multikarakter: kamera-preview, stands, locations og spawn-intro'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/main.js',
    'html/img/banks/*.png',
    'html/img/banks/*.svg',
    'html/fonts/BarlowCondensed-BoldItalic.ttf',
    'html/fonts/BarlowCondensed-SemiBoldItalic.ttf',
    'html/fonts/BarlowCondensed-Medium.ttf',
}
