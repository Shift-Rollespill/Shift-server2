shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'In-game creator for cr-3dnui surfaces'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}
client_script 'client/main.lua'
server_script 'server/main.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/preview.html'
}

dependencies {
    'cr-3dnui',
    'ox_target'
}

exports {
    'GetPlacement',
    'GetPlacements',
    'OpenCreator'
}
