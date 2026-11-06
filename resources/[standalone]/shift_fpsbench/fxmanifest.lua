shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_fpsbench'
description 'Admin-FPS-måling på faste steder (/fpsbench <navn>) for før/etter-sammenligning'
version '1.0.0'

shared_script '@ox_lib/init.lua'
client_script 'client.lua'
server_script 'server.lua'

dependency 'ox_lib'
