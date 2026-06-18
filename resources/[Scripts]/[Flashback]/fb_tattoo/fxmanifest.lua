fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Xelo'
description 'Tattoo Shop by Xelo'
version '1.0'

shared_scripts {
    'config.lua',
    '@es_extended/imports.lua'
}

client_scripts {
    "RageUI/RMenu.lua",
    "RageUI/menu/RageUI.lua",
    "RageUI/menu/Menu.lua",
    "RageUI/menu/MenuController.lua",
    "RageUI/components/*.lua",
    "RageUI/menu/elements/*.lua",
    "RageUI/menu/items/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/windows/*.lua",
    'client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

ui_page 'build/html.html'

files {
    'build/html.html',
    'build/style.css',
    'build/app.js',
    'build/default.png',
    'build/arrow.svg',
    'build/logo.svg',
    'build/tattoo.svg',
    -- 'build/icons/**/*'
}

escrow_ignore {
    'config.lua',
}