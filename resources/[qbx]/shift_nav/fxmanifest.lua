shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Shift NAV paycheck + jobbsøknad service'

shared_script '@ox_lib/init.lua'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua'
}

client_scripts {
    'config.lua',
    'client.lua'
}

-- Garanterer at qbx_core (qb-core-broen) og ox_target er oppe før shift_nav starter.
-- Uten dette er start-rekkefølgen innad i [qbx]-mappen ikke garantert, og
-- exports['qb-core']:GetCoreObject() kan feile ved ressursstart (NAV-peden spawner da aldri).
dependencies {
    'ox_lib',
    'oxmysql',
    'qbx_core',
    'ox_target'
}

exports {
    'AddToPaycheck',
    'GetPaycheck',
    'WithdrawPaycheck',
    'CalculatePaycheck',
    'GetPlayerSkatt',
    'GetJobTax',
    'GetRevenueTax',
    'SendPaycheckLog'
}
