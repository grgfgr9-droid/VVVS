fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Xelo'
description 'Barber Shop by Xelo Dev'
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
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
'server.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'client/lib/.specHelper.js',
}

escrow_ignore {
    'config.lua',
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/script.js',
    'ui/style.css',
    'ui/*.svg',
    'ui/*.png',
}