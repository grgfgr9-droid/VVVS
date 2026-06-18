local containers = {}

---@class ItemContainerProperties
---@field slots number
---@field maxWeight number
---@field whitelist? table<string, true> | string[]
---@field blacklist? table<string, true> | string[]

local function arrayToSet(tbl)
	local size = #tbl
	local set = table.create(0, size)

	for i = 1, size do
		set[tbl[i]] = true
	end

	return set
end

---Registers items with itemName as containers (i.e. backpacks, wallets).
---@param itemName string
---@param properties ItemContainerProperties
---@todo Rework containers for flexibility, improved data structure; then export this method.
local function setContainerProperties(itemName, properties)
	local blacklist, whitelist = properties.blacklist, properties.whitelist

	if blacklist then
		local tableType = table.type(blacklist)

		if tableType == 'array' then
			blacklist = arrayToSet(blacklist)
		elseif tableType ~= 'hash' then
			TypeError('blacklist', 'table', type(blacklist))
		end
	end

	if whitelist then
		local tableType = table.type(whitelist)

		if tableType == 'array' then
			whitelist = arrayToSet(whitelist)
		elseif tableType ~= 'hash' then
			TypeError('whitelist', 'table', type(whitelist))
		end
	end

	containers[itemName] = {
		size = { properties.slots, properties.maxWeight },
		blacklist = blacklist,
		whitelist = whitelist,
	}
end

setContainerProperties('paperbag', {
	slots = 5,
	maxWeight = 1000,
	blacklist = { 'testburger' }
})

setContainerProperties('pizzabox', {
	slots = 5,
	maxWeight = 1000,
	whitelist = { 'pizza' }
})

setContainerProperties('key_chain', {
	slots = 20,
	maxWeight = 20000,
	whitelist = { 'car_key', 'clepolice', 'clef_multichest', 'clef_casier', 'clesabot', 'cle_menottes', 'clef_maison', 'carkeys' }
})

setContainerProperties('wallet', {
	slots = 20,
	maxWeight = 20000,
	whitelist = { 'id_card', 'vehicle_card', 'cpd_card', 'id_press', 'id_lsmc', 'id_avocat', 'ppa', 'cb', 'driver_license', 'card_hunter' }
})

setContainerProperties('portedocument', {
	slots = 20,
	maxWeight = 1000,
	whitelist = { 'contrat', 'notepad', 'postit'}
})

return containers
