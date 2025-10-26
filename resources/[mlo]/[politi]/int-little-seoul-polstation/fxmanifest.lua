shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
this_is_a_map 'yes'
lua54 'yes' 
-- Download Door Audio and Door Tuning at https://github.com/Heleniust/helnius-map-data
author 'helnius' -- Discord: https://discord.gg/RGgqnsxvMv, Tebex: https://store.helnius.com/
description 'Little Seoul station, Los Santos Police Department' 
version '1.0.2-release'

server_script 'version-check.lua' 

escrow_ignore {
    'config.lua',
    'client.lua',
    'version-check.lua',
    'stream/INT/Non-Escrowed/*.ydr',
    'stream/EXT_kt1_04/Non-Escrowed/*.ydr'
}

client_scripts {
    'client.lua',
    'config.lua'
}

file 'stream/AUDIO/h_int_alta_polstation_game.dat151.rel'
data_file 'AUDIO_GAMEDATA' 'stream/AUDIO/h_int_alta_polstation_game.dat'
dependency '/assetpacks'