fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Lee Ta Chang'
description 'Système de contrats'
version '1.0.0'

shared_scripts {
	'@ox_lib/init.lua',
}

client_scripts {
	'client.lua'
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server.lua'
}

files {
    'web/*.html',
    'web/*.js',
    'web/*.css',
    'web/*.json',
    'web/*.mp3'
}

ui_page 'web/ui.html'
