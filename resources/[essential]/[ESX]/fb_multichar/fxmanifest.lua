fx_version 'cerulean'
game 'gta5'

author 'Benewww'
description 'Multichar custom style flashback'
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
    'client/*.lua'
}

-- server_scripts intentionally disabled to avoid duplicating multicharacter server events

ui_page 'web/index.html'

files { 'web/index.html', 'web/**/*.*'}

escrow_ignore {
    'config.lua'
}
dependency '/assetpacks'