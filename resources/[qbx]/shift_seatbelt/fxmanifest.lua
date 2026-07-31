shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

lua54 'yes'

version '1.1.1'

author 'Shift'
description 'Shift seatbelt system'

shared_scripts {
    'config.lua',
    '@ox_lib/init.lua',
}

client_scripts {
    'code/modules/editable.lua',
    'code/modules/client.lua',
}

server_scripts {
    'code/modules/server.lua',
}

files {
    'code/web/index.html',
    'code/web/styles.css',
    'code/web/main.js',
    'code/web/assets/indicator.png',
    'code/web/assets/heartbeat.ogg',
    'code/web/sounds/seatbeltbuckle.ogg',
    'code/web/sounds/seatbeltunbuckle.ogg',
    'code/web/sounds/seatbeltalarm.ogg'
}

ui_page 'code/web/index.html'

data_file 'DLC_ITYP_REQUEST' 'mst_seatbelt.ytyp'

escrow_ignore {
    'config.lua',
    'code/modules/editable.lua',
}
dependency '/assetpacks'