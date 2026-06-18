fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Miharaa'
description 'Syst�me de drogues by Miharaa'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/script.js',
    'html/style.css',
    'html/icons/*.png',
    'html/icons/*.svg',
    'html/icons/*.dds',
}


shared_scripts {
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'functions.lua',
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

dependencies {
    'ox_inventory',
    'ox_lib'
}

escrow_ignore {
    'config.lua',
}