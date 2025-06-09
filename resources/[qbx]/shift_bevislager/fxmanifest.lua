fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_script {
  '@ox_lib/init.lua',
  'config.lua',
}

files {
  'locales/*.json',
}

client_scripts {
  'client/*.lua',
}

server_scripts {
  'server/*.lua',
  '@oxmysql/lib/MySQL.lua'
}
