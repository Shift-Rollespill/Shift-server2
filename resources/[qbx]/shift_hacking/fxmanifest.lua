shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Shift'
description 'Breach — hacking fra den bærbare FruitOS-laptopen: USB-er, varme, VPN og mål'
version '0.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_script 'client/main.lua'
server_script 'server/main.lua'

-- Appen kjører som FruitOS-app (iframe i skrivebordets DUI). ui_page er tom,
-- men må finnes for at NUI-kallene fra appen skal nå denne ressursen.
ui_page 'html/nui.html'

files {
    'html/nui.html',
    'html/index.html',
    'html/breach.css',
    'html/icon.svg',
    'html/fonts/*.ttf'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'shift_fruitos'
}

server_exports {
    'RegisterTarget',
    'RemoveTarget',
    'AddHeat',
    'GetHeat',
    'UseCharge'
}
