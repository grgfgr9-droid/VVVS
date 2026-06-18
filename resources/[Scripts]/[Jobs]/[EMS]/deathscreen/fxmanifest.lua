fx_version 'cerulean'
game 'gta5'
lua54 'yes'
version '1.0.0'

client_scripts {
    'client/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/*.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'server/utils/.validate.js',
}


shared_scripts {
    '@ox_lib/init.lua',
    'shared/*.lua',
}

ui_page {
    "dist/index.html"
 }
 
 files {
    "dist/index.html",
    "dist/assets/**",
 }
 

