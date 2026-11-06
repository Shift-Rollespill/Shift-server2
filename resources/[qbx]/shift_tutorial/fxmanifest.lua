shared_script '@WaveShield/resource/include.lua'
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_tutorial'
author 'Shift'
description 'Førstegangs-tutorial som vises etter at en ny karakter har spawnet'
version '1.0.0'

dependencies {
    'ox_lib',
    'qbx_core',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'intro.lua',
    'client.lua',
}

server_scripts {
    'server.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    'web/logo.png',
    -- Musikk til intro-filmen (Config.Intro.Music), f.eks. web/intro.mp3.
    'web/*.mp3',
    'web/*.ogg',
    'web/*.wav',
    'web/*.m4a',
    -- Samme Barlow Condensed som shift_hud og illenium-appearance bruker.
    'web/BarlowCondensed-BoldItalic.ttf',
    'web/BarlowCondensed-SemiBold.ttf',
    'web/BarlowCondensed-SemiBoldItalic.ttf',
    'web/BarlowCondensed-Medium.ttf',
}
