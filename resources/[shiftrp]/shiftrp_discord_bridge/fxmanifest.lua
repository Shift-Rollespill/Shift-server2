shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shiftrp_discord_bridge'
author 'shift'
version '1.0.0'
description 'Envei-bro FiveM -> SHIFT RP | BOT: status, join/leave, karakterer, jobber, spilletid og moderering (kun lesing/logging)'

dependencies {
    'qbx_core',
    'oxmysql'
}

-- Kun server. config.lua lastes bevisst IKKE som shared_script, slik at klienter aldri ser
-- URL-er eller convar-navn.
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua'
}
