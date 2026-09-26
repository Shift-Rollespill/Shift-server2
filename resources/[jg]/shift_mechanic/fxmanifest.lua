shared_script '@WaveShield/resource/include.lua'

fx_version "cerulean"
game "gta5"
lua54 "yes"

description "For support or other queries: discord.gg/jgscripts"
version 'v1.9.0'
author "JG Scripts"

dependencies {
  "oxmysql",
  "ox_lib",
  "ox_target",
  "jg-vehiclemileage",
  "/server:7290",
  "/onesync",
}

shared_scripts {
  "@ox_lib/init.lua",
  "config/config.lua",
  "config/config.mods.lua",
  "config/config.servicing.lua",
  "config/config.tuning.lua",
  "locales/*.lua",
  "shared/*.lua",
  "framework/main.lua"
}

client_scripts {
  "framework/**/cl-*.lua",
  "client/cl-*.lua"
}

server_scripts {
  "@oxmysql/lib/MySQL.lua",
  "config/config-sv.lua",
  "config/config.hooks.lua",
  "config/config.webhooks.lua",
  "framework/**/sv-*.lua",
  "server/sv-*.lua"
}

ui_page "web/dist/index.html"

files {
  "web/dist/index.html",
  "web/dist/**/*",
  "logos/*",
  "data/carcols_gen9.meta",
  "data/carmodcols_gen9.meta",
  "audiodirectory/jg_mechanic.awc",
  "data/jg_mechanic_sounds.dat54.rel"
}

data_file "CARCOLS_GEN9_FILE" "data/carcols_gen9.meta"
data_file "CARMODCOLS_GEN9_FILE" "data/carmodcols_gen9.meta"
data_file "AUDIO_WAVEPACK" "audiodirectory"
data_file "AUDIO_SOUNDDATA" "data/jg_mechanic_sounds.dat"

escrow_ignore {
  "config/*.lua",
  "framework/**/*",
  "install/**/*",
  "locales/*.lua",
  "logos/**/*",
  "logos/**/*",
  "client/cl-vehicleprops.lua",
  "client/cl-locations.lua",
  "client/cl-shops-stashes.lua",
  "client/cl-handling.lua",
  "client/cl-quick-repair.lua",
  "server/sv-usable-items.lua",
  "server/sv-shops-stashes.lua",
  "server/sv-quick-repair.lua"
}

dependency '/assetpacks'
