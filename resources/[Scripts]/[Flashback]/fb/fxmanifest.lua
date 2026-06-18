fx_version "adamant"
lua54 "yes"
game "gta5"
author "Exodia.re - https://Exodia.fr"
version "1.0.0"
description "Template Exodia V3"

-- Scripts

shared_scripts {
    "config.lua"
}

client_scripts {
    "config.lua",
    "menu/menu.lua",
    "scripts/**/Client/*.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "config.lua",
    "scripts/**/Server/*.lua"
}

-- Weapons

files {
    'data/weapons/*.dat',
    'data/weapons/*.meta',
    'data/fb_timecycle.xml',
}

-- Loading Screen

loadscreen 'ui/index.html'

files {
    'ui/index.html',
    'ui/css/style.css',
    'ui/js/jquery.min.js',
    'ui/js/script.js',
    'ui/fonts/Prime-Regular.woff2',
    'ui/img/volume.svg',
    'ui/img/volume-mute.svg',
    'ui/img/cursor.svg'
}

-- Elevators

ui_page "html/index.html"

files {
	"html/build/css/*.css",
	"html/build/js/*.js",
    "html/build/images/*.svg",
	"html/*.html"
}

-- Weapons

data_file 'TIMECYCLEMOD_FILE' 'data/fb_timecycle.xml'

data_file 'WEAPONCOMPONENTSINFO_FILE' 'data/weapons/weaponcomponents*.meta'
data_file 'WEAPON_METADATA_FILE' 'data/weapons/weaponarchetypes*.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'data/weapons/weaponanimations*.meta'
data_file 'WEAPONINFO_FILE' 'data/weapons/weapon_*.meta'
data_file 'WEAPONINFO_FILE' 'data/weapons/weapons_*.meta'
data_file 'PED_PERSONALITY_FILE' 'data/weapons/pedpersonality*.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'data/weapons/patch_*.meta'

data_file 'EXPLOSION_INFO_FILE' 'data/weapons/explosion.meta'
data_file 'EXPLOSIONFX_FILE' 'data/weapons/explosionfx.dat'

data_file 'LOADOUTS_FILE' 'data/weapons/loadouts*.meta'
data_file 'DLC_WEAPON_PICKUPS' 'data/weapons/pickups*.meta'
data_file 'PTFXASSETINFO_FILE' 'data/weapons/ptfxassetinfo*.meta'


data_file "WEAPONINFO_FILE" "data/weapons/weapon_mac10.meta"
data_file "WEAPONINFO_FILE" "data/weapons/weapon_ump45.meta"
data_file "WEAPONINFO_FILE" "data/weapons/weapon_glock.meta"
data_file "WEAPONINFO_FILE_PATCH" "data/weapons/*.meta"