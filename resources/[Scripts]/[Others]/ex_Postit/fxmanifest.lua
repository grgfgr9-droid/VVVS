fx_version 'cerulean'
game 'gta5'

description 'Post-it System for GTA RP Server'
version '1.0.0'

author 'Exost'

exports {
    'usePostIt'
}

client_scripts {
    'client.lua'  
}

server_scripts {
    'server.lua'
}

ui_page 'web/index.html' 

files {
    'web/index.html',
    'web/script.js',
    'web/style.css'
}
