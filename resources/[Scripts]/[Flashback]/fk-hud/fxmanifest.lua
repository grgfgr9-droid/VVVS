fx_version 'adamant'
game 'gta5'

author 'FuryKawaïï'

client_scripts {
	"stream/hud_reticle.gfx",
    "stream/minimap.gfx",
	'client.lua'
}

ui_page 'ui.html'

files {
	'ui.html',
}

shared_scripts {
    'config.lua',
}

dependencies {
	'es_extended',
	'esx_status',
}
