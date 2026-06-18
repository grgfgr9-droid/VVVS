fx_version 'cerulean'
game 'gta5'

author 'Votre Nom'
description 'Script Médecin - Examen des joueurs avec stéthoscope'
version '1.0.0'

client_scripts {
    'client.lua',
    'ped.lua'
}

server_scripts {
    'server.lua'
}

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/style.css',
    'ui/script.js',
    'ui/images/*.png',
    'ui/images/*.jpg',
    'ui/images/*.svg'
}


exports {
    'isUIOpen'
}