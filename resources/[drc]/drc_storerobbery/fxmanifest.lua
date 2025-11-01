shared_script '@WaveShield/resource/include.lua'

fx_version "adamant"
game "gta5"
lua54 "yes"

author 'DRC Scripts'

description 'DRC STOREROBBERY'

version "1.2.0"

lua54 'yes'

ui_page 'web/build/index.html'

shared_scripts {
    "@ox_lib/init.lua",
    "shared/sh_zones.lua",
    "shared/sh_config.lua",
    "shared/sh_locales.lua",
}

client_scripts {
    "client/*.lua"
}

server_scripts {
    "server/*.lua"
}

files {
    'web/build/index.html',
    'web/build/assets/*.js',
    'web/build/assets/*.css',
    'web/build/*.png',
    'web/build/*.jpg',
    "locales/*.json"
}

escrow_ignore {
	'shared/*.lua',
	'client/cl_Utils.lua',
	'server/sv_Utils.lua',
}

data_file 'DLC_ITYP_REQUEST' 'stream/plan_map.ytyp'
dependency '/assetpacks'