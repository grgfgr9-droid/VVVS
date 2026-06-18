fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Utopia'
description 'Advanced Dispatch System'
version '1.0.0'

client_scripts {
'config.lua',
'client.lua'
}

server_scripts {
'@oxmysql/lib/MySQL.lua',
'config.lua',
'server.lua'
}

ui_page 'html/index.html'

files {
'html/index.html',
'html/style.css',
'html/script.js',
'html/sound/*.mp3'
} 

escrow_ignore {
    'config.lua'
}