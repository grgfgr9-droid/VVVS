fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fb_bankrobbery'
description 'Braquage de banque: décryptage (ultra-voltlab/ps-ui), perçage, code coffre'
author 'fb'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'drilling.lua',
    'client.lua'
}

client_exports {
    'decrypt_key',
    'drill2',
    'fb_contract',
    'GetNearestLockerAtPosition',
    'OpenLockerCodePrompt'
}

server_scripts {
    'server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}
