fx_version 'cerulean'
game 'gta5'
lua54 'yes'
version '1.0.0'
author 'Toad - Cyborg de Lee Ta'
description 'Garage et fourrière - FB'


client_scripts {
    "RageUI/RMenu.lua",
    "RageUI/menu/RageUI.lua",
    "RageUI/menu/Menu.lua",
    "RageUI/menu/MenuController.lua",
    "RageUI/components/*.lua",
    "RageUI/menu/elements/*.lua",
    "RageUI/menu/items/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/windows/*.lua",
    'client/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua',
}


shared_scripts {
    '@ox_lib/init.lua',
    'shared/*.lua',
}

ui_page {
    "dist/index.html"
 }
 
 files {
    "dist/index.html",
    "dist/assets/**",
    "stream/**",
    "stream/*.gfx",
 }
 

