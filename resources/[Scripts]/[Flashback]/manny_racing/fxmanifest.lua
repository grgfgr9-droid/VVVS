fx_version 'cerulean'
game 'gta5'

description 'Exost Racing System'
version '1.0.0'

shared_script 'config.lua'

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server/main.lua'
}
