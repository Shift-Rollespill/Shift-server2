shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'Svartverkstedet — bilhoggeri på Lillestrøm: ta deler av biler fra trafikken og lever dem via FruitOS'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_script 'client/main.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'html/app.html',
    'html/app.css',
    'html/app.js',
    'html/parts/*.png',
    'html/fonts/*.woff2'
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'oxmysql',
    'shift_fruitos'
}
