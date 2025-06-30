shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
game 'gta5'
this_is_a_map 'yes'
version '1.0.0'

shared_scripts {
	'@ox_lib/init.lua',
	'config.lua',
	"meta_file/*.lua",
}

files({
    'html/index.html',
	'plates/*.png',
	'html/sounds/sound_beep-sound-1.ogg',
	'html/sounds/*.ogg',
	'stream/**',
})

client_scripts {
	'client/*.lua',
}

server_scripts {
	'server/*.lua',
}

dependency "ox_lib"

lua54 'yes'