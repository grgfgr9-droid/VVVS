fx_version 'cerulean'
game 'gta5'
author 's4na.re'
description 'S4NA - Go Fast'
version '1.0.1'

lua54 'yes'

ui_page {
    'web/index.html',
}

files {
    'web/index.html',
    'web/style.css',
    'web/globals.css',
    'web/script.js',
    'web/*.png',
    'web/*.svg',
    'web/macron.mp3',
}

server_script {
    'server.lua',
}

client_script {
    'client.lua',
}

shared_script {
    'config.lua'
}

escrow_ignore {
    'config.lua',
}

dependency '/assetpacks'