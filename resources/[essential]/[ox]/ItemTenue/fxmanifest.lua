fx_version 'cerulean'
author 'Kazuya'
game 'gta5'
version '1.0.0'
lua54 "yes"

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

client_scripts {
    'client.lua',
}
