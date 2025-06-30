shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

lua54("yes")
fx_version 'cerulean'
game 'gta5'
description 'Politiresepsjon laget for shift'


shared_scripts { '@ox_lib/init.lua', 'config.lua' }
client_scripts { 'client.lua' }
server_scripts { 'server.lua' }

dependencies {
    'ox_target',
    'ox_lib',
    'ps-dispatch'
}

