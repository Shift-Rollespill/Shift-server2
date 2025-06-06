lua54("yes")
fx_version 'cerulean'
game 'gta5'

author 'DinNavn'
description 'Politilobby med PED, ox_target, kamera og anmeldelsessystem'

shared_scripts { '@ox_lib/init.lua', 'config.lua' }

client_scripts { 'client.lua' }
server_scripts { 'server.lua' }

dependencies {
    'ox_target',
    'ox_lib',
    'ox_inventory'
}
