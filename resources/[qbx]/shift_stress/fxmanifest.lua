shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'shift_stress'
author 'shift'
description 'Stressystem koblet mot qbx_core metadata, med valgfri integrasjon mot shift_drugs'
version '1.0.0'

dependencies {
    'qbx_core',
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/funksjoner.lua',
}

server_scripts {
    'server/hoved.lua',
}

client_scripts {
    'client/hoved.lua',
    'client/registrering.lua',
    'client/effekter.lua',
}

files {
    'locales/*.json',
}
