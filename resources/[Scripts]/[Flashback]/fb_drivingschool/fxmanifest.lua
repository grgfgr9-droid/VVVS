fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'esx_drivingschool_flashback'
description 'Auto-ecole Flashback Style (Simplifié)'
author 'Toi + ChatGPT'

shared_script 'config.lua'

client_scripts {
    'client/client.lua'
}

server_scripts {
    '@es_extended/imports.lua',
    'server/server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}