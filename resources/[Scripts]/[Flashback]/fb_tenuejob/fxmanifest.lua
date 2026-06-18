fx_version 'cerulean'
author 'Manny'
game 'gta5'
version '1.0.0'
lua54 "yes"

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'job_outfits_server.lua'
}

client_scripts {
    'job_outfits_client.lua'
}

shared_scripts {
    'config.lua'
}
