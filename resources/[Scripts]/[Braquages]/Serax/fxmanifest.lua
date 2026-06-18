fx_version('bodacious')
game('gta5')

lua54 'yes'

shared_scripts {
    'config.lua',
    'game/apu/shared/*.lua',
    'game/ata/shared/*.lua',
    'game/chasse/shared/*.lua',
}

client_scripts {
    
    -----------------------
    -------- Libs ---------
    -----------------------
    'RageUI/RMenu.lua',
    'RageUI/menu/RageUI.lua',
    'RageUI/menu/Menu.lua',
    'RageUI/menu/MenuController.lua',
    'RageUI/components/*.lua',
    'RageUI/menu/elements/*.lua',
    'RageUI/menu/items/*.lua',
    'RageUI/menu/panels/*.lua',
    'RageUI/menu/windows/*.lua',

    

    -----------------------
    ------- Modules -------
    -----------------------
    'game/ata/client/*.lua',
    'game/apu/client/*.lua',
    'game/chasse/client/Loaded.lua',
    'game/chasse/client/Menu.lua',
    'game/chasse/client/Main.lua',
    'game/game/client/*.lua',
    'game/telescope/client/*.lua',
    'game/clearmap/client/*.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'game/ata/server/*.lua',
    'game/chasse/server/*.lua',
    'game/apu/server/*.lua',
}

ui_page 'UI/index.html'

files {
    'UI/index.html',
    'UI/main.js',
    'UI/jquery.js'
}

data_file 'DLC_ITYP_REQUEST' 'stream/badge1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/copbadge.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/prideprops_ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/lilflags_ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_foodpack'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_torch_fire001.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/natty_props_lollipops.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/apple_1.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_food_icecream_pack.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_food_dessert_a.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_give_gift.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/ultra_ringcase.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_food_xmas22.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/knjgh_pizzas.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/pata_christmasfood.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_cake_love_001.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_cake_birthday_001.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_cake_baby_001.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_prop_cake_casino001.ytyp'

exports {
    "GetVIP",
    "GetLevel",
    "XNL_GetCurrentPlayerLevel",
    "VerifyToken",
    "GenerateSocietyPlate",
    "GetIDfromUID",
    "MomoLogs",
    "isNotificationEnabled",
    "enableNotification",
    "disableNotification"
}


escrow_ignore {
    'config.lua',
}

dependency '/assetpacks'
