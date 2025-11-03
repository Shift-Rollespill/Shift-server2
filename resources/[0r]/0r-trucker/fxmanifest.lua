fx_version 'adamant'
game 'gta5'
lua54 'yes'

version '1.0.5'

ui_page 'ui/index.html'

files {
    "ui/img/*.**",
    "ui/index.html",
    "ui/script.js",
    "ui/style.css",
}

shared_scripts {
    '@ox_lib/init.lua',
    'shared/**.lua'
}

client_scripts {
    'client/utils.lua',
    'client/lobby.lua',
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    -- '@mysql-async/lib/MySQL.lua', -- if you are using ESX framework uncommand this
    'server/utils.lua',
    'server/lobby.lua',
    'server/main.lua'
}

escrow_ignore {
    'client/*.lua',
    'server/*.lua',
    'shared/*.lua',
}

replace_levelmeta 'gta5'
dependency '/assetpacks'
dependency '/assetpacks'
dependency '/assetpacks'
dependency '/assetpacks'