shared_script '@WaveShield/resource/include.lua'

-- ████████╗ ██████╗  ██████╗      ███╗   ███╗██╗███╗   ██╗██╗ ██████╗  █████╗ ███╗   ███╗███████╗███████╗
-- ╚══██╔══╝██╔════╝ ██╔════╝      ████╗ ████║██║████╗  ██║██║██╔════╝ ██╔══██╗████╗ ████║██╔════╝██╔════╝
--    ██║   ██║  ███╗██║  ███╗     ██╔████╔██║██║██╔██╗ ██║██║██║  ███╗███████║██╔████╔██║█████╗  ███████╗
--    ██║   ██║   ██║██║   ██║     ██║╚██╔╝██║██║██║╚██╗██║██║██║   ██║██╔══██║██║╚██╔╝██║██╔══╝  ╚════██║
--    ██║   ╚██████╔╝╚██████╔╝     ██║ ╚═╝ ██║██║██║ ╚████║██║╚██████╔╝██║  ██║██║ ╚═╝ ██║███████╗███████║
--    ╚═╝    ╚═════╝  ╚═════╝      ╚═╝     ╚═╝╚═╝╚═╝  ╚═══╝╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝╚══════╝╚══════╝

fx_version "cerulean"

description "A pack of 45 minigames for FiveM"
author "TeamsGG Development"
version '2.4.1'

lua54 'yes'

game 'gta5'

ui_page 'web/build/index.html'

shared_scripts {
  '@ox_lib/init.lua',
  "config/**/*.lua",
}

client_scripts {
  "client/**/*.lua",
}

server_script 'sv_main.lua'

files {
  'web/build/index.html',
  'web/build/**/*',
}

escrow_ignore {
  'config/**/*',
}

dependencies {
  'ox_lib',
}

dependency '/assetpacks'