fx_version 'cerulean'
games {'gta5'}

client_script {
	'ui/lockpicking_client.lua', 
	'carjack.lua',
}

server_script 'server.lua'

ui_page 'html/ui.html'

files {
	'html/*.html',
	'html/*.ttf',
	'html/sounds/*.ogg',
	'html/*.png',
	'html/*.css',
	'html/*.js',
}

server_scripts {
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'data/.initHooks.js',
}
