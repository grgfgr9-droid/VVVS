fx_version 'cerulean'
game 'gta5' 



shared_scripts{
    '@es_extended/imports.lua',
    '@ox_lib/init.lua',
    'config.lua'
   -- 'RageUI/shared.lua'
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

server_scripts{
    '@oxmysql/lib/MySQL.lua',
'server/*.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'server/utils/.snapshot.js',
} 


files {
    'locales/*.json'
}

lua54 'yes'
