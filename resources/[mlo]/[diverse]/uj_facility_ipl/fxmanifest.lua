shared_script '@WaveShield/resource/include.lua'

fx_version "bodacious"
game "gta5"
lua54 "yes"

client_scripts {
	"client.lua",
	"cfg.lua"
}

escrow_ignore {
  'cfg.lua',
}

dependency '/assetpacks'