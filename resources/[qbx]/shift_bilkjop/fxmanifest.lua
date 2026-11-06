shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'Sandeeer'
description 'Bilkjøp for bedrifter'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'config.lua'
}

-- Garasjen på ansattparkeringene (html/garage.html). Siden er gjennomsiktig når den er lukket
-- og tar også imot NUI-kallene fra bilkjøp-appen (html/index.html), som kjører i FruitOS.
ui_page 'html/garage.html'

client_scripts {
    '@qbx_core/modules/playerdata.lua',
    'client/cl_main.lua',
    'client/cl_garage.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/sv_main.lua',
    'server/sv_fleet.lua'
}

-- Bilkjøpet er en app i FruitOS (shift_fruitos).
files {
    'html/nui.html',
    'html/garage.html',
    'html/garage.css',
    'html/garage.js',
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/assets/*.png',
    'html/assets/*.svg',
    'html/assets/fonts/*.woff2',
    -- Bilbilder: legg png/jpg/jpeg/webp i html/assets/vehicles/ (placeholder.png holder glob-en i live)
    'html/assets/vehicles/*'
}

escrow_ignore {
    'config.lua'
}
