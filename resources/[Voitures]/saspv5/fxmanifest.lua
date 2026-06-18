fx_version 'bodacious'
game 'gta5'
lua54 'yes'

escrow_ignore {
    'data/*.meta',
    'stream/*.yft',
    'stream/*.ytd',
}

files {
	'data/*.meta',
}

data_file 'HANDLING_FILE' '**/handling.meta'
data_file 'VEHICLE_METADATA_FILE' '**/vehicles.meta'
data_file 'CARCOLS_FILE' '**/carcol*.meta'
data_file 'VEHICLE_VARIATION_FILE' '**/carvariation*.meta'
data_file 'VEHICLE_LAYOUTS_FILE' '**/*layout*.meta'