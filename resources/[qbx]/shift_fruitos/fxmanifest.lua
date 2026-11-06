shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'FruitOS — skrivebord med apper på laptop- og PC-skjermer (DUI)'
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

-- keys.html er den usynlige NUI-siden som fanger tastatur mens man bruker en
-- maskin. Selve skrivebordet (os.html) vises som DUI på skjermteksturen.
ui_page 'html/keys.html'

files {
    'html/keys.html',
    'html/hints/*',
    'html/os.html',
    'html/os.css',
    'html/os.js',
    'html/sdk/fruitos-app.js',
    'html/fonts/*.woff2',
    'html/apps/**/*'
}

-- Egne props (PC-skjermer osv.) ligger i shift_props/stream/fruitos, så de
-- ikke lastes av og på når denne ressursen restartes.

dependencies {
    'ox_lib',
    'ox_target',
    'oxmysql'
}

exports {
    'RegisterApp',
    'UnregisterApp',
    'SendAppMessage',
    'GetActiveSession',
    'useLaptop'
}

server_exports {
    'PlayerHasApp',
    'GetMachine',
    'SetMachineMeta',
    'GetPlayerMachine',
    'FindPortable'
}
