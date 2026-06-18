fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Manny'
description 'Burgershot Job'

shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'dui.lua',
    'client.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'stream/dui_texture.gfx'
}

exports {
    'StartDUI',
    'DestroyDUI'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

dependencies {
    'ox_inventory',
    'ox_lib',
    'es_extended'
}
