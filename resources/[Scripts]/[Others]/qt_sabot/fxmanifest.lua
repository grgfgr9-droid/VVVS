fx_version 'cerulean'
game 'gta5'

author 'Quantom'
description 'Rework sabot flashback by Quantom'
version '1.0.2'

shared_script '@es_extended/imports.lua'

client_scripts {
    'sabots_client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'sabots_server.lua'
}

files {
    'stream/clamp.ytyp'
}

dependencies {
    'ox_inventory',
    'es_extended'
}

data_file 'DLC_ITYP_REQUEST' 'stream/clamp.ytyp'