
fx_version 'cerulean'
game  'gta5' 
lua54 'yes'
author 'General Shark'
description 'Get yourself a nice cup of coffee.'
version '1.5'
dependencies { 'ox_lib', 'ox_inventory', 'fb_context'}
shared_scripts {'@ox_lib/init.lua','config.lua'}

server_scripts {
	'server.lua'
}
client_scripts {
	'client.lua'
}
files {
    'locales/*.json'
}