shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
lua54 'yes'
game "gta5"

author 'tstudio - turbosaif'
description 'TStudio resource that overrides gta scenarios'
version '1.0.0'

this_is_a_map "yes"

files {
    'scenarios/sp_manifest.ymt'
}

data_file "SCENARIO_POINTS_OVERRIDE_PSO_FILE" "scenarios/sp_manifest.ymt"

client_scripts {
    'client/*.lua',
}

escrow_ignore{
    'scenarios/*',
    'stream/*',
}
dependency '/assetpacks'