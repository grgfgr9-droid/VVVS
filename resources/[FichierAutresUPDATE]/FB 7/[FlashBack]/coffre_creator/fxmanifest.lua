fx_version 'cerulean'
games { 'gta5' }
author 'Manny'
description 'Coffre'
version '1.0.0'
lua54 'yes'

dependencies { 'ox_lib' }

server_scripts { '@mysql-async/lib/MySQL.lua' }

shared_script { '@ox_lib/init.lua' }
shared_script '@es_extended/imports.lua'

shared_scripts {
	'config.lua',
}

client_scripts {
    'RageUI/RMenu.lua',
    'RageUI/menu/RageUI.lua',
    'RageUI/menu/Menu.lua',
    'RageUI/menu/MenuController.lua',
    'RageUI/components/*.lua',
    'RageUI/menu/elements/*.lua',
    'RageUI/menu/items/*.lua',
    'RageUI/menu/panels/*.lua',
    'RageUI/menu/windows/*.lua',
	'cl_main.lua',
    'cl_builder.lua'
}

server_scripts {
	'sv_main.lua',
}

server_scripts { '@mysql-async/lib/MySQL.lua' }