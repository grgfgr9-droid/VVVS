fx_version 'cerulean'
games {'gta5'}
lua54 "yes"
client_script "client.lua"
server_script "server.lua"

files {
    "web/build/css/ui.css",
    "web/index.html",
    "web/build/js/watchplayer.js",
}
ui_page "web/index.html"

server_scripts {
    'i18n/stable_core.js'
}