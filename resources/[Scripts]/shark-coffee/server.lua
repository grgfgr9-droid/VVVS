local ox_inventory = exports.ox_inventory

lib.locale()

--------- Coffee Machines
local itemName = {
	'Black Coffee', 'Coffee with Milk', 'Coffee with Sugar', 'Double Double', -- Coffees, 1-4
	'Sprunk', 'Sprunk-Light', 'Orang-O-Tang', 'eCola', 'Diet-eCola', -- Sodas 5-9
	'sunchips','cheez_its', 'chips_ahoy',
	'cigarette'

}

local classes = {
	['sunchips'] = {
		waitTime = Config.ProgressBar['Chips'].duration,--7500,
		prix = Config.ProgressBar['Chips'].prix
	},
	['coffee'] = {
		waitTime = Config.ProgressBar['Cafe'].duration,
		prix = Config.ProgressBar['Cafe'].prix
	},
	['can'] = {
		waitTime = Config.ProgressBar['Soda'].duration,
		prix = Config.ProgressBar['Soda'].prix
	},
	['water'] = {
		waitTime = Config.ProgressBar['water'].duration,
		prix = Config.ProgressBar['water'].prix
	},
	['cigarette'] = {
		waitTime = Config.ProgressBar['Cigarette'].duration,
		prix = Config.ProgressBar['Cigarette'].prix
	}
}

RegisterServerEvent('sharkcoffee:buy', function(type, name)
	local src = source
	Wait(classes[type].waitTime)
	local count = ox_inventory:Search(src, 'count', 'money')
	if count >= classes[type].prix then
		ox_inventory:RemoveItem(src, 'money', classes[type].prix)
		if type == 'coffee' then
			ox_inventory:AddItem(src, 'coffee', 1, {label = itemName[name], description = 'A '..itemName[name]})
		elseif type == 'can' then
			ox_inventory:AddItem(src, 'can', 1, {label = itemName[name], description = 'A can of '..itemName[name], image = itemName[name]})
		elseif type == 'water' then
			ox_inventory:AddItem(src, 'water', 1)
		elseif type == 'sunchips' then
			ox_inventory:AddItem(src, 'sunchips', 1 , {label = itemName[name], description = 'sunchips '..itemName[name], image = itemName[name]})
		elseif type == 'cigarette' then
			ox_inventory:AddItem(src, 'cigarette', 1 , {label = itemName[name], description = 'sunchips '..itemName[name], image = itemName[name]})
		end
	else
		TriggerClientEvent('ox_lib:notify', src, {
			id = 'vendError',
			title = locale('notify_title'),
			description = locale('description_notify'),
			type = 'error'
		})
	end
end)