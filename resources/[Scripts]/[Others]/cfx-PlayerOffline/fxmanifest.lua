
fx_version('cerulean')
games({ 'gta5' })
lua54 'yes'


shared_script('config.lua');

server_script('@oxmysql/lib/MySQL.lua');

server_script('server.lua');

client_script('client.lua');


escrow_ignore 'config.lua'

files {
    'data.json',
}