shared_script '@WaveShield/resource/include.lua'

fx_version "cerulean"
game "gta5"
lua54 "yes"

author 'MXC'
description 'KEBABSTORE'
version '1.0.0'

this_is_a_map 'yes'

data_file 'TIMECYCLEMOD_FILE' 'mxc_timecycle_list_01.xml'
data_file 'DLC_ITYP_REQUEST' 'mxc_kebabstore_props_ytyp.ytyp'

files {
    'mxc_timecycle_list_01.xml',
}

client_scripts {
    'kebab_entityset_mods.lua',
}

escrow_ignore {
    'kebab_entityset_mods.lua',
    'stream/[interior]/mxc_kebabstore_prop_logo.ydr',
    'stream/[multilocation]/[building]/mxc_kebabstore_ext_loc1_biglogo.ydr',
}
dependency '/assetpacks'