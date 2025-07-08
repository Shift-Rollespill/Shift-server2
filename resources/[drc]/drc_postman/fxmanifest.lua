shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'adamant'


game 'gta5'


ui_page 'html/index.html'

files {
	'locales/translations.json',
    'html/index.html',
    'html/styles.css',
    'html/scripts.js'  -- Make sure it's 'scripts.js' if that's the filename
}

shared_scripts {
	'config.lua',
	'@ox_lib/init.lua'
}

client_script {
	'client/*.lua'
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