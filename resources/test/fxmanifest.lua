fx_version 'cerulean'
game 'gta5'

author 'fivem | qbx | ox'
description 'Avansert tauescript med krok og vinsj'
version '1.0.0'

shared_script {'config.lua', '@ox_lib/init.lua'}
client_script 'client.lua'
server_script 'server.lua'

files {
    'stream/*.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'stream/prop_hook.ytyp'

lua54 'yes'

dependencies {
    'ox_lib',
    'ox_target'
}
