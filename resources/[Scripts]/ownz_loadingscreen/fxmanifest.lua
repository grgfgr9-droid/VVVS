fx_version 'cerulean'
games { 'gta5' }

author 'Ownz'
description 'discord.gg/ownzshop'
version '1.0.0'

loadscreen 'html/index.html'

files {
    'html/index.html',
	'html/assets/logo.png',
    'html/css/style.css',
	'html/js/main.js',
    'html/assets/*.mp4',
    'html/assets/*.mp3',
    'html/assets/*.ogg',
}

--loadscreen_manual_shutdown 'yes'

client_script 'client/client.lua'
