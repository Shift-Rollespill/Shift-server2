shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'TStudio'
description 'Prop Collector - Scan interiors for doors, chairs, and props'
version '2.0.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/assets/**/*',
}

shared_scripts {
    'shared/*.lua',
}

client_scripts {
    'client/*.lua',
}

server_scripts {
    'server/*.lua',
}

escrow_ignore {
    'shared/config.lua',
    'html/index.html',
    'html/assets/**/*',
}

dependency '/assetpacks'