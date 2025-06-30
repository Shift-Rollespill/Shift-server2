shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version("cerulean")
game("gta5")

author("Modiz. [Meta-Scripts]")
description("Clothes as items (ox_inventory)")
version("3.0.0")

shared_script({
	"shared/**.lua",
	"@ox_lib/init.lua",
})

client_scripts({
	"client/**.lua",
	"clothing-shop-handlers/**.lua",
})
server_script({
	"server/**.lua",
})

lua54("yes")

escrow_ignore({
	"shared/default_clothings.lua",
	"#Installation/**/**",
})

dependency '/assetpacks'