shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
game 'gta5'

author "Spartan Estlandia roleplay"
version '2.0.0'
lua54 'yes'

shared_scripts {
    'shared/*',
    '@ox_lib/init.lua'
}

client_scripts {
	'client/*',
}

ui_page 'web/keyhint.html'

files {
    'web/keyhint.html',
    'web/progress.html',
    'web/fonts/*.woff2',
    'web/fonts/*.ttf',
}

server_scripts {
    'server/*',
}

escrow_ignore {
    'client/*',
	'server/*',
	'shared/*.lua',
    "[IMG-Minigames]/minigames/client/**/*",
	"[IMG-Minigames]/minigames/web/**/*",
	"[IMG-Minigames]/minigames/build/**/*",
}
dependency '/assetpacks'