shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_dutygps'
author 'shift'
version '1.0.0'
description 'Tjeneste-GPS: live blips mellom tjenestepersoner, med automatisk kjoretoygruppering'

-- lb-tablet er IKKE listet som hard dependency selv om kallesignalene bor der. Ressursen
-- sjekker GetResourceState selv og faller tilbake pa direkte SQL mot lbtablet_mdt_employees
-- (samme sporring ps-dispatch bruker), slik at GPS-en overlever at lb-tablet er nede.
dependencies {
    'qbx_core',
    'ox_lib',
    'ox_inventory',
    'oxmysql'
}

shared_script 'config.lua'

client_scripts {
    '@ox_lib/init.lua',
    'client/render.lua',
    'client/main.lua'
}

server_scripts {
    '@ox_lib/init.lua',
    '@oxmysql/lib/MySQL.lua',
    'server/callsign.lua',
    'server/units.lua',
    'server/main.lua',
    'server/debug.lua',
    -- Lastes etter main.lua fordi den bygger pa DutyGPS sine delte hjelpere.
    'server/testped.lua'
}
