fx_version 'cerulean'
game 'gta5'
lua54 'yes'

files {
    'web/*.html'
}

client_scripts {
    'dist/client/**/*.lua'
}

server_scripts {
    'dist/server/**/*.lua'
}

shared_script {
    'config.lua'
}

escrow_ignore {
    'config.lua'
}
dependency '/assetpacks'