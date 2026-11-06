shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'Bilforhandler: PDM og Route 68. Import med lastebil og henger, salg, innbytte og showroom i FruitOS, katalog på skjermene i butikkene.'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    '@qbx_core/modules/lib.lua',
    'shared/config.lua',
    'shared/dealerships.lua',
    'shared/vehicles.lua',
    'shared/utils.lua'
}

client_scripts {
    'client/app.lua',
    'client/offers.lua',
    'client/import.lua',
    'client/showroom.lua',
    'client/kiosk.lua',
    'client/admin.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/db.lua',
    'server/money.lua',
    'server/stock.lua',
    'server/access.lua',
    'server/main.lua',
    'server/sales.lua',
    'server/import.lua',
    'server/showroom.lua',
    'server/kiosk.lua'
}

ui_page 'html/hints/index.html' -- tastehjelpen nede i høyre hjørne (katalogen)

files {
    'html/app/index.html',
    'html/app/app.css',
    'html/app/app.js',
    'html/kiosk/index.html',
    'html/kiosk/kiosk.css',
    'html/kiosk/kiosk.js',
    'html/hints/index.html',
    'html/hints/style.css',
    'html/hints/app.js',
    -- Bare filene sidene faktisk bruker (spillerne laster ned alt som står her).
    'html/shared/icons.js',
    'html/img/logo_pdm.png',
    'html/img/logo_r68.png',
    'html/fonts/barlow-condensed-*.woff2'
}

dependencies {
    'ox_lib',
    'ox_target',
    'oxmysql',
    'qbx_core',
    'ox_inventory',
    'shift_vehiclekeys',
    'shift_fruitos'
}
