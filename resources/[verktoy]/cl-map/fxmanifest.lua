shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'cLo_oDy, Shift'
description 'Nopixel V Inspired Map + Apple-atlas, etiketter og kartskaper'
version '2.0.0'

shared_script 'config.lua'

client_scripts {
    'client/map.lua',
    'client/main.lua',
    'client/kartdata.lua',
}

server_scripts {
    'server/kartdata.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js',
    'html/vendor/*',
    'html/vendor/fa/css/*.css',
    'html/vendor/fa/webfonts/*.woff2',
    'html/fonts/*',
    'html/img/**/*',
    'html/data/*.json',
    'html/tiles/**/*.webp',
    'html/tiles/**/*.jpg',
    'html/tiles/light/kant.json',
    'html/tiles/dark/kant.json',
    'html/egne/*',
}

exports {
    'open',
    'close',
    'isOpen',
    'addMapLocation',
    'removeMapLocation'
}
