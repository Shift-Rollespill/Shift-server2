shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
lua54 'yes'
game 'gta5'

name 'shift_minibankran'
author 'Shift'
description 'Minibankran i NoPixel-stil: brekk opp panelet, sedlene faller ut'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/util.lua',
}

client_scripts {
    'client/state.lua',
    'client/keyhint.lua',
    'client/dispatch.lua',
    'client/witness.lua',
    'client/minigame.lua',
    'client/visual.lua',
    'client/props.lua',
    'client/main.lua',
    'client/dev.lua',
}

server_scripts {
    'server/main.lua',
}

ui_page 'web/keyhint.html'

files {
    'web/keyhint.html',
    'web/progress.html',
    'web/fonts/*.woff2',
    'web/fonts/*.ttf',
    'locales/*.json',
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
}

ox_libs {
    'locale',
    'math',
}
