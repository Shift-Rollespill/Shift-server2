shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
game 'gta5'
lua54 'yes'

name 'tgg-markets'
description 'Markets (Crypto & Stocks) integration for tgg-banking and yseries.'
author 'TeamsGG Development'
version '1.0.0'

ox_libs {
    'table',
}

client_script 'client/**/*.lua'

shared_scripts {
    '@ox_lib/init.lua',
    'config/*.lua',
    'shared/**/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/utils/password.lua',
    'server/utils/validation.lua',
    'server/utils/cache.lua',
    'server/utils/api.lua',
    'server/utils/functions.lua',
    'server/utils/priceService.lua',
    'server/utils/logos.lua',
    'server/utils/filters.lua',
    'server/accounts/sessions.lua',
    'server/accounts/auth.lua',
    'server/accounts/settings.lua',
    'server/apiKeys.lua',
    'server/database/**/*.lua',
    'server/main.lua',
    'server/utils/transferValidation.lua',
    'server/transfers.lua',
    'server/exports.lua',
}

escrow_ignore {
    'config/**/*',
    'server/apiKeys.lua',
    'shared/**/*.lua',
}

dependencies {
    '/server:9549',
    '/onesync',
    'oxmysql',
    'ox_lib',
}

dependency '/assetpacks'