fx_version 'cerulean'
lua54 'yes'
game 'gta5'

author 'TonNom'
description 'Garage Job avec interface moderne'
version '1.0.0'

-- Inclure RageUI (chargé localement depuis ce resource) puis notre client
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
    'client.lua'
}
server_script 'server.lua'
shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'html/js/cache_old.js'
}

dependencies {
    'ox_lib'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/images/*.png',
    'html/images/*.svg'
}