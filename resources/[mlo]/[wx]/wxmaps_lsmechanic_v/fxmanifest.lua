fx_version 'cerulean'
games {'gta5'}

author 'wolvezx - wxmaps team'
description 'Los Santos Mechanic, for support join our discord https://discord.gg/sSR2M8c78v'

version '1.0.0'

this_is_a_map "yes"

files {
    'sp_manifest.ymt'
}



data_file 'SCENARIO_POINTS_OVERRIDE_FILE' 'sp_manifest.ymt'

escrow_ignore {
	'stream/*'
}

dependency '/assetpacks'