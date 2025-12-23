shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version 'cerulean'
game       'gta5'
author "Spartan Estlandia roleplay"
version '2.0.02'
lua54      'yes'


--
-- Shared
--

shared_scripts {
    'shared/*',
    '@ox_lib/init.lua' -- Disable this if not using ox_lib
}

--
-- Server
--

server_scripts {
    'server/*',
}

--
-- Client
--

client_scripts {
  --'@PolyZone/client.lua', --- Enable this if not using ox_lib (https://github.com/mkafrin/PolyZone)
  --'@PolyZone/BoxZone.lua', --- Enable this if not using ox_lib (https://github.com/mkafrin/PolyZone)
  --'@PolyZone/EntityZone.lua', --- Enable this if not using ox_lib (https://github.com/mkafrin/PolyZone)
  --'@PolyZone/CircleZone.lua', --- Enable this if not using ox_lib (https://github.com/mkafrin/PolyZone)
  --'@PolyZone/ComboZone.lua', --- Enable this if not using ox_lib (https://github.com/mkafrin/PolyZone)
    'client/*',
}


escrow_ignore {
	'shared/*',
}
dependency '/assetpacks'