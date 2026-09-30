shared_script '@WaveShield/resource/include.lua'

fx_version "adamant"
game "gta5"
use_fxv2_oal "yes"
lua54 "yes"

-- Resource metadata shown by FiveM and used by the version checker.
name "clx_collisiondetector"
author "Cylix Development"
version "1.0.1"

-- The client only owns NUI focus, NUI callbacks, and player-facing notifications.
client_scripts {
    "client/main.lua"
}

-- Server scripts are loaded in dependency order because modules expose globals for FiveM compatibility.
server_scripts {
    "config.lua",
    "server/utils.lua",
    "server/escrow.lua",
    "server/scanner.lua",
    "server/reporter.lua",
    "server/access.lua",
    "server/version.lua",
    "server/main.lua"
}

-- The NUI entry point is kept outside dist so FiveM can load stable asset paths.
ui_page "web/index.html"

-- Only runtime UI assets are exposed to FiveM; source files remain build-time only.
files {
    "web/index.html",
    "web/dist/app.css",
    "web/dist/main.js"
}
