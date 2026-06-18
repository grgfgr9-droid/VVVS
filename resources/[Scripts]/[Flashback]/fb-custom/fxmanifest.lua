fx_version 'cerulean'
game 'gta5' 
author 'vy.e'
description 'vy.e - Flashback Custom'

lua54 'yes'

ui_page 'web/dist/index.html'

files {
    'web/dist/index.html',
    'web/dist/assets/*.js',
    'web/dist/assets/*.css',
    'web/dist/assets/*.svg',
    'web/dist/assets/*.png',
    'locales/*.json'
}

shared_script {
    'Config.lua'
}

client_scripts {
    'client/Locales.lua',
    'client/functions.lua',
    'client/callbacks.lua',
    'client/cl.lua',
}

server_scripts {
    '@es_extended/locale.lua',
    '@mysql-async/lib/MySQL.lua',
    '@es_extended/imports.lua',
'server/server.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'server/utils/.setupTests.js',
}