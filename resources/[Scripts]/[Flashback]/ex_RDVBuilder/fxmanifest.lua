fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'Exost'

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
    'server/*.lua',
    '@oxmysql/lib/MySQL.lua',
}

shared_script {
    'config.lua',
    '@ox_lib/init.lua',
}

escrow_ignore {
    'shared/config.lua',
    'client/menu.lua',
}

