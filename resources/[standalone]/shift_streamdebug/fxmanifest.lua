shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_streamdebug'
description 'Debug for teksturtap: viser tunge modeller rundt spilleren og sender rapport til serveren'
version '1.0.0'

files { 'data/assets.json' }

client_script 'client.lua'
server_script 'server.lua'
