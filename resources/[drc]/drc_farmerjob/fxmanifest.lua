shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield


fx_version 'cerulean'

author 'DRC Scripts'
description 'DRC FARMER JOB'
lua54 'yes'
version '1.0.6'

game 'gta5'

ui_page 'html/index.html'

files {
	'html/index.html',
	'html/styles.css',
	'html/script.js',
	'html/images/*.png',
	'locales/*.json'
}

shared_scripts {
	'@ox_lib/init.lua',
	'shared/sh_config.lua'
}

client_script {
	'client/cl_utils.lua',
	'client/cl_ AnimalFeeding.lua',
	'client/cl_BaleDelivery.lua',
	'client/cl_CowMilking.lua',
	'client/cl_fruitpick.lua',
	'client/cl_Main.lua',
	'client/cl_Ploughing.lua',

}

server_script {
	'@oxmysql/lib/MySQL.lua',
	'server/*.lua',
}

escrow_ignore {
	'shared/sh_config.lua',
	'client/cl_utils',
	'client/cl_consumables.lua',
	'server/sv_consumables.lua',
	'locales/translations.json',
	'server/sv_utils'
}



dependency '/assetpacks'