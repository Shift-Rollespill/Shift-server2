fx_version 'cerulean'
games {'gta5'}

author 'wolvezx - wxmaps team'
description 'Los Santos Mechanic, for support join our discord https://discord.gg/sSR2M8c78v'

version '1.0.0'

this_is_a_map "yes"

files {
	'audio/wx_lsmechanic_doors_game.dat151.rel',
	--'audio/wx_lshospital_oneocc_game.dat151.rel',
}

escrow_ignore {
	'stream/TXDs/*',
    'stream/GTA/*',
}

data_file 'AUDIO_GAMEDATA' 'audio/wx_lsmechanic_doors_game.dat'
--data_file 'AUDIO_GAMEDATA' 'audio/wx_lshospital_oneocc_game.dat'

dependency 'wxmaps_commons'
dependency 'wxmaps_lsmechanic_v'
dependency '/assetpacks'
dependency '/assetpacks'