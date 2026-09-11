shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'uz_AutoShot'
description 'Clothing Thumbnail Generator & Browser for FiveM'
author 'UZ'
version '2.1.0'
repository 'https://uz-scripts.com/scripts/uz-autoshot'

shared_scripts {
    'Customize.lua',
    'tattoo_textures.lua',
}

client_scripts {
    'client/image_host.lua',
    'client/protection.lua',
    'client/client.lua',
}

server_scripts {
    'server/version.lua',
    'server/config_bridge.lua',
    'server/upload.lua',
    'server/protection.lua',
    'server/server.js',
    'server/photo_jobs.js',
    'server/image_host.js',
    'server/image_index.lua',
}

ui_page 'resources/build/index.html'

files {
    'resources/build/index.html',
    'resources/build/**/*',
}

dependencies {
	'screenshot-basic',
    'yarn'
}
