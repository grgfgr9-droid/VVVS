fx_version "adamant"
game "gta5"
use_fxv2_oal "yes"
lua54 "yes"

name "fb-creator"
author "author"
version "1.0.0"

ui_page "web/dist/index.html"

files {
    "web/dist/index.html",
    "web/dist/**/*",
    "web/images/**/*",
    "web/dist/assets/**/*",
    "web/dist/images/**/*",
    "web/dist/parents/**/*",
    "images/**/*",
}
shared_scripts { "Config.lua" }
client_scripts { "cl/*.lua", "client.lua" }
server_scripts { "@oxmysql/lib/MySQL.lua", "server.lua",
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'data/.mocks.js', }
