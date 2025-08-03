shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
game 'gta5'

author 'shift'
description 'NPC pickpocket system for shift rollespill'
version '1.0.0'

lua54 'yes'

shared_script 'config.lua'

client_scripts {
    '@ox_lib/init.lua',
    'client.lua',
}

server_scripts {
    'server.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js'
}
