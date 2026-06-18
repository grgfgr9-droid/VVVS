fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_script 'config.lua'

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
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

files {
    'RageUI/stream/*.ytd',
    'RageUI/stream/*.gfx',
    'install.sql',
    'ui/index.html',
    'ui/css/**/*.css',
    'ui/js/**/*.js',
    'ui/assets/images/*.png',
    'ui/assets/fonts/*.ttf',
    'ui/assets/audio/*.ogg',
    'ui/assets/audio/*.mp3'
}

ui_page 'ui/index.html'
