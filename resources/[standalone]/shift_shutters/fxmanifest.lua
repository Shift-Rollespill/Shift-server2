shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'shift_shutters'
description 'Plassering og styring av butikkporter (samy_shutters_pack)'

shared_scripts { '@ox_lib/init.lua', 'config.lua' }
client_script 'client/main.lua'
server_script 'server/main.lua'

dependencies { 'ox_lib', 'samy_shutters_pack' }

files { 'audiodirectory/*' }
data_file 'AUDIO_WAVEPACK' 'audiodirectory'
data_file 'AUDIO_SOUNDDATA' 'audiodirectory/shift_shutters_sounds.dat'
