fx_version 'cerulean'
lua54 'yes'
game 'gta5'
this_is_a_map 'yes'

name 'Ryzen_Craft'
description 'Système d\'assemblage d\'armes avec détection souris précise'
version '2.0.0'
author 'RyzenCityRP'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

client_scripts {
    'client/detection.lua',
    'client/camera.lua',
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

files {
    'locales/*.json',
    'stream/**/*.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'stream/glock/glock_lower.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/glock/glock_upper.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/glock/glock_canon.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/sawnoff/sawnoff_main.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/sawnoff/sawnoff_canon.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/sawnoff/sawnoff_poignee.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/sawnoff/sawnoff_lower.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/assaultrifle/assaultrifle_main.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/assaultrifle/assaultrifle_canon.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/assaultrifle/assaultrifle_clip.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/assaultrifle/assaultrifle_cross.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/assaultrifle/assaultrifle_poignee.ytyp'

dependencies {
    'ox_lib',
    'ox_inventory'
}
