fx_version 'cerulean'
game "gta5"

dependencies {
	'es_extended'
}

name 'kgv-blackjack'
description 'Playable Blackjack at the casino, similar to GTAOnline.'
author 'Xinerki - https://github.com/Xinerki/'
url 'https://github.com/Xinerki/kgv-blackjack'
lua54 'yes'

shared_scripts {
    '@es_extended/imports.lua',
	'coords.lua',
}

client_scripts{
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

	'client/*.lua'
} 

files {
    'RageUI/stream/*.ytd',
    'RageUI/stream/*.gfx',
    'html/fonts/Helvetica.ttf'
}

server_scripts{
	'server/*.lua'
} 
