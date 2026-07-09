shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
games {'gta5'}

author 'PyosSobachy | Weave'
description 'Immersive Consumables for FiveM'
version '1.0.1'

lua54 'yes'


shared_scripts {
	'custom/shared/config.lua',
	'custom/shared/consumables.lua',
	'custom/shared/eventHandlers.lua',	
}

server_scripts {
	'custom/server/items.lua',
	'core/server/functions.lua',
	'custom/server/bars.lua',
	'custom/server/itemListCreator.lua',
}

client_scripts {
	'core/client/functions.lua',
	'core/client/bars.lua',
	'core/client/alcotester.lua',
}

ui_page 'core/html/index.html'

files {
    'core/html/index.html',
    'core/html/app.css',
    'core/html/app.js',
    'core/html/fonts/LCDFont.ttf',
}

escrow_ignore {
	'additional/icons/*.png',
	'additional/esxDbItems.sql',
	'additional/itemsList.lua',
	'custom/shared/config.lua',
	'custom/shared/consumables.lua',
	'custom/shared/eventHandlers.lua',
	'custom/server/items.lua',
	'custom/server/bars.lua',
	'custom/server/itemListCreator.lua',
	'README.MD'		
}
dependency '/assetpacks'