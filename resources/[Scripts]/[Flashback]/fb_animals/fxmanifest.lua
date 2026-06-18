fx_version 'cerulean'
games {'gta5'}
lua54 'yes'
author 'Miharaa' 
description 'Animal script by Miharaa'

files {
    'html/index.html',
    'html/script.js',
    'html/icons/*.svg',
    'html/icons/*.png',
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
    "RageUI/menu/windows/*.lua",
    "client.lua",
    "interaction.lua",
    "recovery_shop.lua",
}

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server.lua",
}

escrow_ignore {
    'config.lua',
}
dependency '/assetpacks'