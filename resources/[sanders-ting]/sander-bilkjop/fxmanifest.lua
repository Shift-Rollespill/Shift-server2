shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Sandeeer'
description 'Bilkjøp for bedrifter'
version '1.0.0'


shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}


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

escrow_ignore {
    'config.lua'
}

