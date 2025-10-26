fx_version 'cerulean'
game 'gta5'
this_is_a_map 'yes'

file 'paleto_bay.ymt'
data_file 'SCENARIO_METADATA_FILE' 'paleto_bay.ymt'

data_file 'DLC_ITYP_REQUEST' 'stream/interrior_definition/tiwabs_motorcycle_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/interrior_definition/tiwabs_motorcycle.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/placement_paleto/meta/patoche_motorcycle_add.ytyp'

escrow_ignore {
    'stream/placement_paleto/basev/*.ydr',
    'stream/placement_paleto/basev/*.ybn',
    'stream/placement_paleto/basev/*.ymap',
    'stream/placement_paleto/basev/*.ytyp',
    'stream/placement_paleto/basev/*.ydd',
    'stream/placement_paleto/basev/*.ymap',

    'stream/placement_city/basev/*.ydr',
    'stream/placement_city/basev/*.ybn',
    'stream/placement_city/basev/*.ymap',
    'stream/placement_city/basev/*.ytyp',
    'stream/placement_city/basev/*.ydd',
    'stream/placement_city/basev/*.ymap',
}

-- Audio Occlusion
files {
	'audio/tiwabs_motorcycle_game.dat151.rel',
	'audio/tiwabs_motorcycle_mix.dat15.rel',
}

data_file 'AUDIO_GAMEDATA' 'audio/tiwabs_motorcycle_game.dat' -- dat151
data_file 'AUDIO_DYNAMIXDATA' 'audio/tiwabs_motorcycle_mix.dat' -- dat15
dependency '/assetpacks'