shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
lua54 'yes'
game 'gta5'
name 'shift_storerobbery'
description 'Store robbery script for Shift'

client_scripts {
    'config/client.lua',
    'bridge/client.lua',
    'client/*.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config/server.lua',
    'bridge/server.lua',
    'server/*.lua'
}

shared_scripts {
    'config/shared.lua',
    'config/icons.lua',
    'data/*.lua',
    '@ox_lib/init.lua',
}

files {
    'web/note.html',
    'locales/*.json',
    'html/safehack/*',
    'html/safehack/fonts/*.ttf'
}

ui_page 'web/note.html'

dependencies {
	'ox_lib',
    'ox_target',
    'ox_inventory'
}

ox_libs {
    'locale',
    'math'
}
