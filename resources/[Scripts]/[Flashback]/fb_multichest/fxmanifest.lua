fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/globals.css',
    'web/style.css',
    'web/script.js',
    'web/img/*.png'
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
    'client/client.lua',
    'client/menu.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua',
    'server/server_menu.lua',
}

shared_script {
    'shared/config.lua',
    '@ox_lib/init.lua',
}

escrow_ignore {
    'shared/config.lua',
    'client/menu.lua',
}

