shared_script '@WaveShield/resource/include.lua'
shared_script '@WaveShield/resource/waveshield.js'

fx_version "cerulean"
game "gta5"
lua54 "yes"

description "For support or other queries: discord.gg/jgscripts"
version 'v1.1.1'
author "JG Scripts"

dependencies {
  "ox_lib",
  "/server:7290",
  "/onesync",
}

shared_scripts {
  "@ox_lib/init.lua",
  "locales/*",
  "config/config.lua",
  "shared/*",
}

client_scripts {
  "client/cl-*",
}

server_scripts {
  "config/config.upload.lua",
  "server/sv-perms.lua",
  "server/sv-*",
}

files {
  "web/dist/index.html",
  "web/dist/**/*",
  "sql/*.sql"
}

ui_page "web/dist/index.html"

escrow_ignore {
  "config/*",
  "locales/*",
  "server/sv-perms.lua",
}

dependency '/assetpacks'