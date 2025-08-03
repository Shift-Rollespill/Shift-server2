shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
game 'gta5'
lua54 'yes'
use_experimental_fxv2_oal 'yes'

author 'rainmad <store.rainmad.com>'
version '1.6.2'

shared_scripts {
    '@ox_lib/init.lua',
    'cfg.lua',
    'bridge/dispatch/*.lua',
    'bridge/notification/*.lua',
}

server_scripts {
    'bridge/**/server.lua',
    'server/discord_log.lua',
    'server/main.lua',
}

client_scripts {
    'client/sprites.lua',
    'client/main.lua',
    'client/truck_handler.lua',
    'client/editable_functions.lua',
    'bridge/target/*.lua',
    'bridge/textui/*.lua',
    'bridge/minigame/*.lua',
    'bridge/vehiclelock/*.lua',
    'bridge/**/client.lua',
}

data_file 'DLC_ITYP_REQUEST' 'stream/qua_heist_gas_pump.ytyp'

files {
    'locales/*.json',
    'assets/images/*.png',
    'assets/sprites/*.png',
    'data/*.lua',
    'stream/qua_heist_gas_pump.ytyp',
}

escrow_ignore {
    '[items]',
    'cfg.lua',
    'data/*.lua',
    'bridge/**.*',
    'assets/**.*',
    'client/editable_functions.lua',
    'server/discord_log.lua',
}

dependency '/assetpacks'