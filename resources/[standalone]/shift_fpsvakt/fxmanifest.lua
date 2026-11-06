shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_fpsvakt'
description 'Passiv FPS-vakt: finner hvor og når FPS-en faller hos spillerne, rapport ved hver restart.'

files {
    'shared/agg.lua',
}

shared_script '@ox_lib/init.lua'
server_script 'server.lua'
client_script 'client.lua'
