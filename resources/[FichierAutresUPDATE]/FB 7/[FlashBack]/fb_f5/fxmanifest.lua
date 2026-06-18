fx_version 'cerulean'
game 'gta5'
version '1.0.0'
lua54 "yes"

ui_page 'html/index.html'

loadingscreen 'html/loadingscreen/index.html'
loadingscreen_manual_shutdown 'yes'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'fb_tenuejob/config.lua',
    'Server/*.lua',
    'Server/jobs/*.lua',
    'fb_fuel/config.lua',
    'fb_fuel/source/fuel_server.lua',
    'fb_fuel/client/lib/.syncQueue.js',
    'fb_tenuejob/job_outfits_server.lua',
}
shared_scripts {
   'shared/config.lua',
   'shared/emotes.lua',
   'shared/ipl.lua',
}
client_scripts {
    'fb_tenuejob/config.lua',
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
    'Client/*.lua',
    'Client/jobs/*.lua',
    'fb_fuel/config.lua',
    'fb_fuel/functions/functions_client.lua',
    'fb_fuel/functions/dui.lua',
    'fb_fuel/source/fuel_client.lua',
    'fb_tenuejob/job_outfits_client.lua',
}

files {
    'html/listener.js',
    'html/style.css',
    'html/reset.css',
    'html/index.html',
    'html/yeet.ogg',
    'html/script.js',
    'stream/*.gfx',
    'stream/*.ytd',
    'fb_fuel/ui/index.html',
    'fb_fuel/ui/script.js',
    'fb_fuel/ui/styles.css',
}
exports {
    'MenotterJoueur',  -- Expose l'export pour menotter
    'DemenotterJoueur', -- Expose l'export pour déménotter
    'GetFuel',
}