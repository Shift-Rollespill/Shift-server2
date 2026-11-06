shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_airdrop'
author 'shift'
version '0.1.0'
description 'Airdrop: fiks en odelagt telefon til en burner, ring, fly slipper kasse med SMG/maskinpistol'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'ox_target',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_script 'client/main.lua'
server_script 'server/main.lua'
