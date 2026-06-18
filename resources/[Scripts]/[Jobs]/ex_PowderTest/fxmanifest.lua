fx_version 'cerulean'
author 'Exost <3'
game 'gta5'
version '1.0.0'
lua54 "yes"

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'config.lua',
    'server.lua',
}

client_scripts {
    'client.lua',
}
