fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_hud'
author 'Shift'
description 'Custom React + Mantine HUD for Shift server'
version '0.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client.lua',
}

server_scripts {
    'server.lua',
}

ui_page 'web/build/index.html'

files {
    'web/build/index.html',
    'web/build/**/*',
    'web/src/**/*',
    'shared/*.lua',
}

dependencies {
    'ox_lib',
    'sander-test',
}
