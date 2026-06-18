fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'G&N_s Studio'
description 'G&N_s Vespucci Police Department'
version '4.2.0'

this_is_a_map 'yes'

dependencies {
    'cfx_gn_collection',
    'cfx_gn_pd_props_dlc'
}

client_scripts {
    'config.lua',
    'client/ipl_manager.lua'
}

data_file 'TIMECYCLEMOD_FILE' 'gn_vspd_timecycle.xml'

files {
    'gn_vspd_timecycle.xml'
}
dependency '/assetpacks'