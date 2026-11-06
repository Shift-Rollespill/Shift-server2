shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_radar'
author 'shift'
version '1.0.0'
description 'Politiradar: frontmåling med automatisk lås, skiltleser, håndholdt lasermåler og utskrift'

-- Lasermåleren (WEAPON_PROLASER4) er modell + metas fra Luxart Pro Laser 4
-- (github.com/TrevorBarns/ProLaser4, GPL-3.0, se data/PROLASER4-LICENSE.txt).
-- Bare modellen er tatt med; måling, HUD og utskrift er skrevet her.

dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/LidarBeep.ogg',
    'html/fonts/*',
    'html/img/*',
    'data/*.meta'
}

data_file 'WEAPONINFO_FILE' 'data/weapons.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'data/weaponanimations.meta'
data_file 'WEAPON_METADATA_FILE' 'data/weaponarchetypes.meta'
data_file 'PED_PERSONALITY_FILE' 'data/pedpersonality.meta'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'client/main.lua',
    'client/paper.lua'
}

server_scripts {
    'server/main.lua'
}
