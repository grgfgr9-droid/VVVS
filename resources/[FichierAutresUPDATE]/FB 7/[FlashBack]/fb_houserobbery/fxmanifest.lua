fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'MannyDEV'
description 'Script de cambriolage de maison'
version '1.0.1'

shared_scripts {
    '@ox_lib/init.lua',
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'RageUI/RMenu.lua',
    'RageUI/menu/RageUI.lua',
    'RageUI/menu/Menu.lua',
    'RageUI/menu/MenuController.lua',
    'RageUI/components/*.lua',
    'RageUI/menu/elements/*.lua',
    'RageUI/menu/items/*.lua',
    'RageUI/menu/panels/*.lua',
    'RageUI/menu/windows/*.lua',
    'client/main.lua',
    'client/builder.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'data/houses.json'
}

dependencies {
    'es_extended',
    'ox_lib',
    'fb_context',
    'fb_timerbars',
    'rprogress'
}
