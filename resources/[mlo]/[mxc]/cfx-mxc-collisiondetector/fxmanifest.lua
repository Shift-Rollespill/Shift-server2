shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version "cerulean"
game "gta5"
lua54 "yes"

server_scripts {
    "server/**.lua",
    "config.lua",
}

escrow_ignore {
    "config.lua"
}
dependency '/assetpacks'