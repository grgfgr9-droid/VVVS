fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Ryzen City'
description 'Debug tool for Ryzen Craft'
version '1.0.0'

server_scripts {
    '@ox_lib/init.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'Ryzen_Craft'
}
