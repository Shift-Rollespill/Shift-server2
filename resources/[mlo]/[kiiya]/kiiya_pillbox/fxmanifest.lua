shared_script '@WaveShield/resource/include.lua'

fx_version 'bodacious'
game 'gta5'
description 'Pillbox Hill Medical Center v1.0'

this_is_a_map 'yes'
lua54 'yes'

data_file 'TIMECYCLEMOD_FILE' 'kiiya_timecycle.xml'

files {
  'pillbox_game.dat151.rel',
  'kiiya_timecycle.xml',
}

data_file 'AUDIO_GAMEDATA' 'pillbox_game.dat'

  client_scripts {
  'config.lua',
  'NativeUI.lua',
  'menu.lua',
  'functions.lua',  
}

escrow_ignore {
  'config.lua', 
}
dependency '/assetpacks'

-- Shift: prop-ytyp-ene lastes overalt, ikke bare ved sykehuset. Trengs for
-- at infotabletten (kiiya_pillbox_prop_info_tablet) kan brukes som
-- FruitOS-maskin andre steder, f.eks. bilutleie (shift_fruitos).
data_file 'DLC_ITYP_REQUEST' 'stream/ytyp/kiiya_pillbox_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/ytyp/kiiya_pillbow_l_props.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/ytyp/kiiya_pillbox_r_props.ytyp'
