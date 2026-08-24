shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_mugshot_sync'
author 'shift'
version '1.0.0'
description 'Captures a mugshot via MugShotBase64 once a character has finished loading, and stores it as the citizen avatar in lb-tablet MDT profiles.'

dependencies {
    'MugShotBase64',
    'qbx_core',
    'illenium-appearance',
    'lb-tablet',
    'oxmysql'
}

shared_script 'config.lua'

client_script 'client/main.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}
