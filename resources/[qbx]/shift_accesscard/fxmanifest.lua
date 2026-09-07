shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_accesscard'
author 'shift'
version '1.0.0'
description 'Adgangskortsystem for politi/ambulanse: tjeneste-ID, inventory-item og ox_doorlock-nokkel'

-- NB: shift_management og screenshot-basic er IKKE listet her som harde dependencies selv om
-- de brukes nar tilgjengelige (laptop-UI-bro / hoykvalitets bildefangst) - client/*.lua sjekker
-- GetResourceState selv for begge, med fallback til MugShotBase64 for bilder, slik at
-- kjernefunksjonaliteten (dor-integrasjon, kortvalidering, item-visning) alltid fungerer.
-- Administrasjons-UI-en lever na i shift_management sin egen "Adgangskort"-fane (se
-- client/dashboard.lua sine eksporter og shift_management/client/cl_accesscard.lua sin bro).
dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'ox_doorlock',
    'oxmysql',
    'MugShotBase64'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config/shared.lua'
}

client_scripts {
    'client/main.lua',
    'client/photo.lua',
    'client/dashboard.lua',
    'client/cardview.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/photo.lua',
    'server/cards.lua',
    'server/doorhook.lua',
    'server/jobs.lua',
    'server/logging.lua',
    'server/callbacks.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/css/style.css',
    'web/js/app.js',
    'web/img/*.svg',
    'web/fonts/*.otf'
}
