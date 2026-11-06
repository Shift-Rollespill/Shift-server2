shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_clothesrobbery'
description 'Enkelt ran av klesbutikker med ekspeditør bak kassa'
version '1.0.0'

shared_scripts { '@ox_lib/init.lua', 'config.lua' }
dependencies { 'ox_lib', 'ox_target' }
client_script 'client.lua'
server_script 'server.lua'
