shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_drugs'
author 'shift'
description 'Coke-, weed- og meth-produksjon, salg via shift_drugsales'
version '1.1.0'

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'oxmysql',
    'tgg-minigames',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/config_coke.lua',
    'config/config_weed.lua',
    'config/config_nicotine.lua',
    'config/config_meth.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/growing_coke.lua',
    'server/chopping_coke.lua',
    'server/packing_coke.lua',
    'server/pressing_coke.lua',
    'server/growing_weed.lua',
    'server/bench_weed.lua',
    'server/cooking_meth.lua',
    'server/nicotine.lua',
    'server/nicotine_debug.lua', -- TEST-KOMMANDO /avhengighet, fjern denne linjen (+ filen) når den ikke trengs lenger
}

client_scripts {
    'client/growing_coke.lua',
    'client/chopping_coke.lua',
    'client/packing_coke.lua',
    'client/pressing_coke.lua',
    'client/growing_weed.lua',
    'client/bench_weed.lua',
    'client/cooking_meth.lua',
    'client/nicotine.lua',
}
