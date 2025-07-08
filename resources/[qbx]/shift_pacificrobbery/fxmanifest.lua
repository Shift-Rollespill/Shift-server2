shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Wasabi Scripts'
description 'Wasabi Pacific Bank Robbery'
version '1.0.2'

ui_page 'web/dist/index.html'

files {
  'web/dist/index.html',
  'web/dist/assets/*.*',
}

shared_script {
  '@wasabi_bridge/import.lua',
  'config/config.lua',
  'config/maps/*.lua',
  'init.lua',
  'config/locales/*.lua',
  'shared/utils.lua',
  'shared/enums.lua',
}

client_scripts {
  '@mka-lasers/client/client.lua',
  'client/cameras.lua',
  'client/utils.lua',
  'client/functions.lua',
  'client/opensource.lua',
  'client/main.lua',
}
server_scripts {
  'server/utils.lua',
  'server/opensource.lua',
  'server/functions.lua',
  'server/setup.lua',
  'server/main.lua',
  'server/updater.lua',
}

escrow_ignore {
  'config/locales/*.lua',
  'server/opensource.lua',
  'client/opensource.lua',
  'config/config.lua',
  'config/maps/*.lua',
  'fxmanifest.lua'
}

dependency {
  '/gameBuild:2189',
  'wasabi_bridge',
}

dependency '/assetpacks'