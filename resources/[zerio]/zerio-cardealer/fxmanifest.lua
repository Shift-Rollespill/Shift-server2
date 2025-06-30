shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

lua54("yes")
fx_version("cerulean")
game("gta5")

version("1.0.4")

escrow_ignore({
	"locale.lua",
	"locales/*.lua",
	"config.lua",
	"server/functions.lua",
	"client/functions.lua",
})

client_scripts({
	"locale.lua",
	"locales/*.lua",
	"config.lua",
	"client/functions.lua",
	"client/main.lua",
})

server_scripts({
	"locale.lua",
	"locales/*.lua",
	"config.lua",
	"server/functions.lua",
	"server/main.lua",
	"server/versioncheck.lua",
})

files({
	"html/libs/vue/script.js",
	"html/libs/sweetalert2/script.js",
	"html/libs/sweetalert2/style.css",
	"html/images/categories/*.png",
	"html/images/categories/*.jpg",
	"html/style.css",
	"html/index.html",
})

ui_page("html/index.html")

dependency '/assetpacks'