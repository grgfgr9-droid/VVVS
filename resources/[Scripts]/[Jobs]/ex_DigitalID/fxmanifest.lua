fx_version 'cerulean'
author 'Exost <3'
game 'gta5'
version '1.0.0'
lua54 "yes"

shared_script 'config.lua' -- Partage la config pour le client et le serveur

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua',
}

client_scripts {
    'client.lua',
}
