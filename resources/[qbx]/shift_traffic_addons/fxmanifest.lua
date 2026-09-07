shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

name 'shift_traffic_addons'
description 'Adds addon/carpack vehicles into GTAs own native ambient traffic population'
version '1.0.0'

files {
    'popgroups.ymt',
    'popcycle.dat',
}

data_file 'FIVEM_LOVES_YOU_341B23A2F0E0F131' 'popgroups.ymt'
data_file 'POPSCHED_FILE' 'popcycle.dat'

client_scripts {
    'client.lua',
}

lua54 'yes'
