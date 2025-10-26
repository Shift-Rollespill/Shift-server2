shared_script '@WaveShield/resource/include.lua'

fx_version 'adamant'

game 'gta5'

ui_page 'html/index.html'

files {
	'locales/translations.json',
    'html/index.html',
    'html/styles.css',
    'html/scripts.js'
}

shared_scripts {
	'config.lua',
	'@ox_lib/init.lua'
}

client_script {
	'client/cl_utils.lua',
	'client/client.lua'
--	'client/cl_newspaper.lua'
}

server_script {
	'@oxmysql/lib/MySQL.lua',
	'server/*.lua'
}

escrow_ignore {
    'config.lua',
	'client/cl_utils',
	'locales/translations.json',
	'server/sv_utils'
  }

lua54 'yes'
dependency '/assetpacks'