fx_version 'cerulean'
game 'gta5'

author 'Lotso'
description 'discord.gg/lotsoshop'
version '1.0.0'

lua54 'yes'

ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/styles.css',
    'ui/script.js'
}

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'es_extended'
}

escrow_ignore {
    'config.lua'
}
