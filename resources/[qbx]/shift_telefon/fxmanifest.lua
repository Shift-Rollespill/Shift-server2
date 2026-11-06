shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_telefon'
author 'shift'
version '0.4.0'
description 'iFruit - egen telefon som erstatter lb-phone'

-- Ressursen ligger i [qbx] og startes derfor sammen med resten av mappen. Den slar seg av med en
-- gang med mindre instansen har "setr shift_telefon_aktiv true" (se server/main.lua), slik at den
-- ikke kolliderer med lb-phone pa prod for overgangen i fase 6.
dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'oxmysql'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/animations.lua'
}

client_scripts {
    'client/main.lua',
    'client/anim.lua',
    'client/coverage.lua',
    'client/comms.lua',
    'client/content.lua',
    'client/lykt.lua',
    'client/lyd.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/sha256.lua',
    'server/main.lua',
    'server/notifications.lua',
    'server/contacts.lua',
    'server/messages.lua',
    'server/calls.lua',
    'server/photos.lua',
    'server/notes.lua',
    'server/firma.lua',
    'server/assets.lua',
    'server/torget.lua',
    'server/lifeinvader.lua',
    'server/weather.lua',
    'server/bank.lua',
    'server/crypto.lua',
    'server/compat.lua'
}

ui_page 'web/build/index.html'

files {
    'web/build/index.html',
    'web/build/**/*'
}
