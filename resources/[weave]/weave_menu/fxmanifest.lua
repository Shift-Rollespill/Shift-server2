shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games {'gta5'}

author 'PyosSobachy | Weave'
description 'Simple Menu for FiveM'
version '1.0.0'

lua54 'yes'

client_scripts {
	'wmenu.lua',
    'share.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/menu.css',
    'html/menu.js',
}

escrow_ignore {
    'README.MD'     
}
dependency '/assetpacks'