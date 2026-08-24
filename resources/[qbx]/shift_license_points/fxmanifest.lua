shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'Shift'
description 'Prikkbelastning pa forerkort fra lb-tablet MDT-forelegg, med automatisk inndragning og utlop over tid'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
}

lua54 'yes'

dependency 'oxmysql'
dependency 'qbx_core'
