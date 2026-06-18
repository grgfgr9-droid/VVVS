-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc

fx_version 'cerulean'

games {"gta5"}

author "SaltyHub Development"
description "SaltyTrains - SaltyHub Development"
version '1.0.1'

lua54 'yes'

ui_page 'web/dist/index.html'

client_scripts {
    "config.lua",
    "client/*.lua", 
}

server_scripts {
    "@oxmysql/lib/MySQL.lua", 
    "config.lua",
    "server/utils.lua",
    "server/framework.lua",
    "server/main.lua"
}


data_file 'TRAINCONFIGS_FILE' 'data/trains.xml'

files {'web/dist/**/*', 'web/dist/index.html', 'data/trains.xml'}

-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc