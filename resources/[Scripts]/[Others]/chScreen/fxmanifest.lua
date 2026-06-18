fx_version "cerulean"
lua54 "yes"

game "gta5"

client_script "dist/client.js"

server_script "dist/server.js"

file "config.json"

dependency "screenshot-basic"

shared_scripts {
    'temp/functions.js'
}