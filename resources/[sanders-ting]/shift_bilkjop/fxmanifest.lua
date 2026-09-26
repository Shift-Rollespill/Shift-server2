shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Sandeeer'
description 'Bilkjøp for bedrifter'
version '1.0.0'


shared_scripts {
    'config.lua'
}

ui_page 'html/index.html'

client_scripts {
    'client/cl_main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/sv_main.lua'
}


exports {
    'openDealerMenu'
}

dependency 'cr-3dnui'
dependency 'shift_dui_creator'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/assets/*.png',
    'html/assets/*.svg',
    'html/assets/fonts/*.woff2',
    'html/assets/vehicles/*.png',
    'html/assets/vehicles/*.jpg',
    'html/assets/vehicles/*.jpeg',
    'html/assets/vehicles/*.webp',
    'stream/*.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'stream/*.ytyp'

escrow_ignore {
    'config.lua'
}

