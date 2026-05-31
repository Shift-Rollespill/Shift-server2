shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

author 'Jakers'
description 'Vehicle Utilities'
version '2.0.0'
lua54 'yes'

shared_script '@ox_lib/init.lua'

shared_scripts {
	'config.lua',
}

client_scripts {
	'client/framework.lua',
	'client/client.lua',
}

server_scripts {
	'server/server.lua',
}

escrow_ignore {
    'config.lua',
	'client/framework.lua',
}
dependency '/assetpacks'