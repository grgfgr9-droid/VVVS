fx_version 'cerulean'
game 'gta5'

version "1.0.0"
lua54 'yes'

-- Suppression des fichiers de polices personnalisées pour utiliser les polices par défaut
-- files {
--     'stream/*.gfx',
--     'RageUI/stream/*.gfx'
-- }

shared_scripts {
	'shared/*.lua'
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
    "RageUI/menu/windows/*.lua",
    'client/ks_perquisition.lua',
	'client/*.lua',
}
	
server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/*.lua'
}
