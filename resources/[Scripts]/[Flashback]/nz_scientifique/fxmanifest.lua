fx_version 'cerulean'
game {'gta5'} 
lua54 'yes' 

name 'nz_scientifique'
author 'nezox'
version '1.0.0'

shared_script {
    'config.lua'
}

client_scripts {
    "RageUI/RMenu.lua",
    "RageUI/menu/RageUI.lua",
    "RageUI/menu/Menu.lua",
    "RageUI/menu/MenuController.lua",
    "RageUI/components/*.lua",
    "RageUI/menu/elements/*.lua",
    "RageUI/menu/items/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/windows/*.lua",
    'client/*.lua',
    'meta/names.lua'
} 

server_script {
    'server/*.lua'
}

files { 
    "data/*.json",
    'html/index.html',
    'html/styles.css',
    'html/script.js',
    'html/assets/JustSignature.woff',  
    'meta/*.meta', 
}

data_file 'TEXTFILE_METAFILE' 'meta/dlctext.meta'
data_file 'DLC_WEAPON_PICKUPS' 'meta/pickups.meta'
data_file 'CONTENT_UNLOCKING_META_FILE' 'meta/contentunlocks.meta'
data_file 'WEAPON_SHOP_INFO_METADATA_FILE' 'meta/shop_weapon.meta'
data_file 'PED_PERSONALITY_FILE' 'meta/pedpersonality.meta'
data_file 'WEAPON_METADATA_FILE' 'meta/weaponarchetypes.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'meta/weaponanimations.meta'
data_file 'WEAPONCOMPONENTSINFO_FILE' 'meta/weaponcomponents.meta'
data_file 'WEAPONINFO_FILE' 'meta/weapon_pocketlight.meta'

ui_page 'html/index.html'
