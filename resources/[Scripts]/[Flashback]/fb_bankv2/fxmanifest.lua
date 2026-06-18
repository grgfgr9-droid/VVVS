fx_version "adamant"
game "gta5"
lua54 "yes"

name "name"
author "author"
version "1.0.0"

ui_page "web/dist/index.html"

files {
    "web/dist/index.html",
    "web/dist/assets/*.js",
    "web/dist/assets/*.css",
    "web/dist/*.png"
}

export 'openBankInterface'
server_export 'AddSocietyMoney'

client_scripts {
    "RageUI/RMenu.lua",
    "RageUI/menu/RageUI.lua",
    "RageUI/menu/Menu.lua",
    "RageUI/menu/MenuController.lua",
    "RageUI/components/*.lua",
    "RageUI/menu/elements/*.lua",
    "RageUI/menu/items/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/windows/*.lua",
    'client/*.lua'
    --'Client/jobs/*.lua'
}

shared_scripts { "shared/*.lua" }
server_scripts { "@oxmysql/lib/MySQL.lua", "server/**/*.lua"}