fx_version "cerulean"
game "gta5"

author "snakewiz & iLLeniumStudios"
description "A flexible player customization script for FiveM servers."
repository "https://github.com/iLLeniumStudios/illenium-appearance"
version "v5.7.0"

lua54 "yes"

client_scripts {
  "client/cache_sync.lua",
  "game/constants.lua",
  "game/util.lua",
  "game/camera_math.lua",
  "game/customization.lua",
  "game/nui.lua",
  "game/react_bridge.lua",
  "game/instructional.lua",
  "client/outfits.lua",
  "client/common.lua",
  "client/hints.lua",
  "client/wardrobes.lua",
  "client/wardrobe_setup.lua",
  "client/zones.lua",
  "client/framework/framework.lua",
  "client/framework/qb/compatibility.lua",
  "client/framework/qb/main.lua",
  "client/framework/qb/migrate.lua",
  "client/framework/esx/compatibility.lua",
  "client/framework/esx/main.lua",
  "client/framework/ox/main.lua",
  "client/target/target.lua",
  "client/target/qb.lua",
  "client/target/ox.lua",
  "client/management/management.lua",
  "client/management/common.lua",
  "client/management/qb.lua",
  "client/management/qbx.lua",
  "client/management/esx.lua",
  "client/radial/radial.lua",
  "client/radial/qb.lua",
  "client/radial/ox.lua",
  "client/stats.lua",
  "client/defaults.lua",
  "client/blips.lua",
  "client/props.lua",
  "client/client.lua",
  "client/photo_studio.lua",
}

server_scripts {
  "@oxmysql/lib/MySQL.lua",
  "server/database/database.lua",
  "server/database/jobgrades.lua",
  "server/database/managementoutfits.lua",
  "server/database/playeroutfitcodes.lua",
  "server/database/playeroutfits.lua",
  "server/database/players.lua",
  "server/database/playerskins.lua",
  "server/database/users.lua",
  "server/framework/qb/main.lua",
  "server/framework/qb/migrate.lua",
  "server/framework/esx/main.lua",
  "server/framework/esx/migrate.lua",
  "server/framework/esx/callbacks.lua",
  "server/framework/esx/management.lua",
  "server/framework/ox/main.lua",
  "server/util.lua",
  "server/server.lua",
  "server/react_checkout.lua",
  "server/wardrobe_setup.lua",
  "server/wardrobes.lua",
  "server/hairstyles.lua",
  "server/permissions.lua",
  "server/photo_studio.lua",
}

shared_scripts {
  "shared/config.lua",
  "shared/commerce.lua",
  "shared/jobuniforms.lua",
  "shared/uniforms.lua",
  "shared/blacklist.lua",
  "shared/peds.lua",
  "shared/tattoos.lua",
  "shared/theme.lua",
  "shared/framework/framework.lua",
  "shared/framework/esx/util.lua",
  "locales/locales.lua",
  "locales/ar.lua",
  "locales/bg.lua",
  "locales/cs.lua",
  "locales/de.lua",
  "locales/en.lua",
  "locales/nb.lua",
  "locales/es-ES.lua",
  "locales/fr.lua",
  "locales/hu.lua",
  "locales/it.lua",
  "locales/nl.lua",
  "locales/pt-BR.lua",
  "locales/ro-RO.lua",
  "locales/id.lua",
  "@ox_lib/init.lua",
}

files {
  "web/dist/index.html",
  "web/dist/assets/*.js",
  "web/react-dist/index.html",
  "web/react-dist/**/*",
}

-- React source: web/src. Build with npm run build from web/.
-- The original web/dist bundle is retained for rollback.
ui_page "web/react-dist/index.html"
