shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_script {
  '@ox_lib/init.lua',
  'config.lua',
}

client_scripts {
  'client/*.lua',
}

server_scripts {
  'server/*.lua',
  '@oxmysql/lib/MySQL.lua'
}
