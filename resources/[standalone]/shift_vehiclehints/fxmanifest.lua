shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'Liten tastehjelp nederst på skjermen når du sitter i et kjøretøy'
version '1.0.0'

client_scripts {
    'config.lua',
    'client.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/app.js',
    -- Samme Barlow Condensed som shift_hud bruker, pakket med her så den ser
    -- lik ut for alle spillere uavhengig av hvilke fonter de har installert.
    'web/BarlowCondensed-BoldItalic.ttf',
    'web/BarlowCondensed-SemiBold.ttf'
}
