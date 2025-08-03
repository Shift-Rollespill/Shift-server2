shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield


fx_version 'cerulean'
game 'gta5'
description 'L2S Paint Ball For QBCore [l2s.dev]'
author '@L2S'
version '1.4.1'
lua54 'yes'


shared_script {
	'shared/sh_settings.lua',
	'shared/sh_locations.lua',
	'shared/sh_clothes.lua',

}

client_scripts {
    'client/cl_*.lua',
}

server_scripts { 
	'@oxmysql/lib/MySQL.lua',
    'server/sv_*.lua',
}

ui_page "html/index.html"
files {
	'html/index.html',
	'html/assets/audio/*.mp3',
	'html/assets/css/style.css',
	'html/assets/js/script.js',
	'html/assets/css/imgs/*.*',
	'html/assets/css/fonts/*.*',
	'html/assets/css/fonts/*.ttf',
	'html/*',
}

escrow_ignore {
	'shared/sh_*.lua',  -- Only ignore one file
	'server/sv_editable.lua',  -- Only ignore one file
	'client/cl_editable.lua',  -- Only ignore one file
    'client/cl_telescope.lua',
    'database.json',
    'ReadMe.md',
    'shared/*.lua',
}
dependency '/assetpacks'