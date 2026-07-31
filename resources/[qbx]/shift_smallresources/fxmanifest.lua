shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

name 'qbx_smallresources'
description 'Collection of small scripts'
repository 'https://github.com/Qbox-project/qbx_smallresources'
version '0.2.0'

ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'qbx_vehiclepush/config.lua'
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    '**/client.lua'
}

server_script '**/server.lua'

files {
    'locales/*.json',
    '**/config.json',
    '**/config.lua',
    'shift_lommelykt/stream/flashlight_corona_prop.ytyp',
    'shift_lommelykt/stream/flashlight_corona_prop.ydr',
    'shift_lommelykt/stream/flashlightanim@walk@base.ycd'
}

data_file 'DLC_ITYP_REQUEST' 'shift_lommelykt/stream/flashlight_corona_prop.ytyp'

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory'
}

lua54 'yes'
use_experimental_fxv2_oal 'yes'
