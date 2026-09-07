fx_version 'cerulean'

game 'gta5'

Description 'Rogers Scrapyard Revamp--Highly optimized--35 custom props made by Dewayne-DeArchitect'
version '0.9.7'

this_is_a_map 'yes'

files {
    'stream/**/v_int_13.ytyp',
    'stream/**/warehouse_props.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'stream/**/v_int_13.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/**/warehouse_props.ytyp'



escrow_ignore{
    'stream/**/*.ymap',
    'stream/**/*.ybn',
}
dependency '/assetpacks'
