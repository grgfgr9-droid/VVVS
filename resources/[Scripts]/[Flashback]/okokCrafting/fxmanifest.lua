fx_version 'adamant'
lua54 'yes'
game 'gta5'
author 'Miharaa'
description 'Craft System by Miharaa'

ui_page 'web/ui.html'

files {
	'web/*.*',
	'web/icons/*.png'
}

shared_script 'config.lua'

client_scripts {
	'client.lua',
    'crafts.json',
    "RageUI/RMenu.lua",
    "RageUI/menu/RageUI.lua",
    "RageUI/menu/Menu.lua",
    "RageUI/menu/MenuController.lua",
    "RageUI/components/*.lua",
    "RageUI/menu/elements/*.lua",
    "RageUI/menu/items/*.lua",
    "RageUI/menu/panels/*.lua",
    "RageUI/menu/windows/*.lua",
}

server_scripts {
	'server.lua'
}

exports {
    'CreateCraftingTable',
    'AddCraftRecipe',
    'RemoveCraftingTable',
    'OpenCraftingMenu'
}
