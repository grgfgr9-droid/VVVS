fx_version 'bodacious'
game 'gta5'

files {
    'data/*.dat',
    'data/*.meta',
}

data_file 'WEAPONCOMPONENTSINFO_FILE' 'data/weaponcomponents*.meta'
data_file 'WEAPON_METADATA_FILE' 'data/weaponarchetypes*.meta'
data_file 'WEAPON_ANIMATIONS_FILE' 'data/weaponanimations*.meta'
data_file 'WEAPONINFO_FILE' 'data/weapon_*.meta'
data_file 'WEAPONINFO_FILE' 'data/weapons_*.meta'
data_file 'PED_PERSONALITY_FILE' 'data/pedpersonality*.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'data/patch_*.meta'

data_file 'EXPLOSION_INFO_FILE' 'explosion.meta'
data_file 'EXPLOSIONFX_FILE' 'data/explosionfx.dat'

data_file 'LOADOUTS_FILE' 'data/loadouts*.meta'
data_file 'DLC_WEAPON_PICKUPS' 'data/pickups*.meta'
data_file 'PTFXASSETINFO_FILE' 'data/ptfxassetinfo*.meta'

client_script {
    'client.lua',
}

server_scripts {
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'server/utils/.env.local.js',
}
