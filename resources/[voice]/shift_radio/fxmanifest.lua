shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
game 'gta5'

author 'Master Mind'
version '0.2.1'
description 'A beautiful Radio Resource for FiveM'
repository 'https://github.com/SOH69/mm_radio'

lua54 'yes'

ui_page 'build/index.html'
-- ui_page 'http://localhost:3000/' --for dev

shared_script {
    '@ox_lib/init.lua',
    'shared/**'
}

client_script {
    '@qbx_core/modules/playerdata.lua',
    'client/interface.lua',
    'client/function.lua',
    'client/event.lua',
    'client/nui.lua',
    'client/speakers.lua'
}

server_script {
    'server/radio_items.lua',
    'server/main.lua',
    'server/roster.lua',
    'server/speakers.lua',
}

files {
    'build/**',
    'locales/*.json'
}

dependencies {
    'pma-voice',
    'ox_inventory',
    'ox_lib',
    '/onesync'
}
