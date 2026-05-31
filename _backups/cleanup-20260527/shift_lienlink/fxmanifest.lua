shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'SHIFT'
description 'LienLink supplier app for lb-tablet'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
    'shared/shop_prices.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'ui/index.html',
    'ui/style.css',
    'ui/app.js',
    'ui/lienlink.png'
}

dependencies {
    'lb-tablet',
    'ox_lib',
    'oxmysql',
    'ox_inventory',
    'qbx_core',
    'shift-faktura',
    'shift_banking'
}
