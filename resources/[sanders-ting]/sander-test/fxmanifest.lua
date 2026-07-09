shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
this_is_a_map 'yes'
version '1.0.0'

shared_scripts {
	'@ox_lib/init.lua',
	'config.lua',
	"meta_file/*.lua",
}

ui_page 'karteditor/index.html'

files({
    'html/index.html',
	'plates/*.png',
	'html/sounds/sound_beep-sound-1.ogg',
	'html/sounds/*.ogg',
	'stream/**',
	'karteditor/index.html',
	'karteditor/style.css',
	'karteditor/app.js',
	'karteditor/map.png',
})

client_scripts {
	'client/*.lua',
}

server_scripts {
	'server/*.lua',
}

dependency "ox_lib"

lua54 'yes'