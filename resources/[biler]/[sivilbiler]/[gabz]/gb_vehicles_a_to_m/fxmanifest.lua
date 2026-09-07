shared_script '@WaveShield/resource/include.lua'

---- Cleaned By Advanced Leaks Fixer V2
---- http://discord.gg/yRak5SEp4H

fx_version 'cerulean'
game 'gta5'
author 'Gabz'
description 'Lore Friendly Vehicles'
version '1.0'
lua54 'yes'

data_file 'HANDLING_FILE' 'data/**/handling.meta'
data_file 'VEHICLE_METADATA_FILE' 'data/**/vehicles.meta'
data_file 'CARCOLS_FILE' 'data/**/carcols.meta'
data_file 'VEHICLE_VARIATION_FILE' 'data/**/carvariations.meta'
data_file 'VEHICLE_LAYOUTS_FILE' 'data/**/vehiclelayouts.meta'

files {
  'data/**/*.meta'
}

client_script 'data/**/vehicle_names.lua'


