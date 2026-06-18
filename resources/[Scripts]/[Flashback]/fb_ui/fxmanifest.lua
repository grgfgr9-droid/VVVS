fx_version "cerulean"
games {"gta5", "rdr3"}
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 "yes"

shared_scripts {
    'config.lua'
}

dependencies {
    'es_extended',
    'pma-voice'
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
    "client/*.lua"

}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "server/*.lua",
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'node_modules/internal/.gitkeep.js',
}
files {
    "build/**/*",
}

ui_page "build/index.html"

export 'useRadio'

client_exports {'OpenKeypad','CloseKeypad'}