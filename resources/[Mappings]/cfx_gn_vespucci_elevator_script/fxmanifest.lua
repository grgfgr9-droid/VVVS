fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author "G&N's Studio x Pichotm"
description 'G&Ns Vespucci PD - Elevator Script'
version '4.0.1'

files {
    'web/build/index.html',
    'web/build/**/*'
}

ui_page 'web/build/index.html'

shared_scripts {
    'sh_*.lua',
}

client_script 'cl_*.lua'
server_script 'sv_*.lua'
dependency '/assetpacks'