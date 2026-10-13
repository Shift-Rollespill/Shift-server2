shared_script '@WaveShield/resource/include.lua'

-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

fx_version 'cerulean'
use_experimental_fxv2_oal 'yes'
game 'gta5'
lua54 'yes'

description 'Wasabi ESX/QBCore Advanced Ambulance Job'
author 'wasabirobby'
version '1.14.2'

ui_page 'nui/index.html'
files { 'nui/*', 'nui/**/*' }

data_file 'DLC_ITYP_REQUEST' 'stream/wasabi_stretcher.ytyp'

client_scripts { 'game/client/*.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'game/configuration/logs.lua', 'game/configuration/weapons.lua', 'game/server/*.lua' }
shared_scripts { '@ox_lib/init.lua', 'game/configuration/config.lua', 'game/configuration/shift_hospitals.lua', 'game/configuration/locales/*.lua', 'game/data.lua', '@wasabi_bridge/import.lua' }

dependencies { 'wasabi_bridge', 'ox_lib', 'oxmysql', 'ox_target', 'ox_inventory', 'qbx_core' }

provides { 'esx_ambulancejob', 'qb-ambulancejob' }

escrow_ignore {
  'game/**/*.lua',
  'game/configuration/locales/*.lua'
}





dependency '/assetpacks'
