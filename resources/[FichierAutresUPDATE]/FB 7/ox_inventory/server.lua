if not lib then return end

if GetConvar('inventory:versioncheck', 'true') == 'true' then
	lib.versionCheck('overextended/ox_inventory')
end

local TriggerEventHooks = require 'modules.hooks.server'
local db = require 'modules.mysql.server'
local Items = require 'modules.items.server'
local Inventory = require 'modules.inventory.server'

require 'modules.crafting.server'
require 'modules.shops.server'
require 'modules.pefcl.server'
require 'modules.bridge.server'

AddEventHandler('ox_inventory:openedInventory', function(playerId, invId)
    local inv = Inventory(playerId)
    if inv and inv.player and inv.slots ~= shared.playerslots then
        Inventory.SetSlotCount(inv, shared.playerslots)
    end
end)

CreateThread(function()
    while true do
        Wait(5000)
        for _, id in ipairs(GetPlayers()) do
            local pid = tonumber(id)
            local inv = Inventory(pid)
            if inv and inv.player and inv.slots ~= shared.playerslots then
                Inventory.SetSlotCount(inv, shared.playerslots)
            end
        end
    end
end)

---@param player table
---@param data table?
--- player requires source, identifier, and name
--- optionally, it should contain jobs/groups, sex, and dateofbirth
function server.setPlayerInventory(player, data)
	while not shared.ready do Wait(0) end

	if not data then
		data = db.loadPlayer(player.identifier)
	end

	local inventory = {}
	local totalWeight = 0

	if type(data) == 'table' then
		local ostime = os.time()

		for _, v in pairs(data) do
			if type(v) == 'number' or not v.count or not v.slot then
				if server.convertInventory then
					inventory, totalWeight = server.convertInventory(player.source, data)
					break
				else
					return error(('Inventory for player.%s (%s) contains invalid data. Ensure you have converted inventories to the correct format.'):format(player.source, GetPlayerName(player.source)))
				end
			else
				local item = Items(v.name)

				if item then
					v.metadata = Items.CheckMetadata(v.metadata or {}, item, v.name, ostime)
					local weight = Inventory.SlotWeight(item, v)
					totalWeight = totalWeight + weight

					inventory[v.slot] = {name = item.name, label = item.label, weight = weight, slot = v.slot, count = v.count, description = item.description, metadata = v.metadata, stack = item.stack, close = item.close}
				end
			end
		end
	end

	player.source = tonumber(player.source)
    print(('DEBUG: Creating inventory for source %s. Shared.playerweight: %s'):format(player.source, shared.playerweight))
	local inv = Inventory.Create(player.source, player.name, 'player', shared.playerslots, totalWeight, shared.playerweight, player.identifier, inventory)

	if inv and inv.player and inv.slots ~= shared.playerslots then
		Inventory.SetSlotCount(inv, shared.playerslots)
	end

	if inv then
		inv.player = server.setPlayerData(player)
		inv.player.ped = GetPlayerPed(player.source)

		if server.syncInventory then server.syncInventory(inv) end
		TriggerClientEvent('ox_inventory:setPlayerInventory', player.source, Inventory.Drops, inventory, totalWeight, inv.player)
	end
end
exports('setPlayerInventory', server.setPlayerInventory)
AddEventHandler('ox_inventory:setPlayerInventory', server.setPlayerInventory)

---@param playerPed number
---@param coordinates vector3|vector3[]
---@param distance? number
---@return vector3|false
local function getClosestStashCoords(playerPed, coordinates, distance)
	local playerCoords = GetEntityCoords(playerPed)

	if not distance then distance = 10 end

	if type(coordinates) == 'table' then
		for i = 1, #coordinates do
			local coords = coordinates[i] --[[@as vector3]]

			if #(coords - playerCoords) < distance then
				return coords
			end
		end

		return false
	end

	return #(coordinates - playerCoords) < distance and coordinates
end

---@param source number
---@param invType string
---@param data? string|number|table
---@param ignoreSecurityChecks boolean?
---@return table | false | nil, table | false | nil, string?
local function openInventory(source, invType, data, ignoreSecurityChecks)
	if Inventory.Lock then return false end

	local left = Inventory(source) --[[@as OxInventory]]
	local right, closestCoords

    left:closeInventory(true)
	Inventory.CloseAll(left, source)

    if invType == 'player' and data == source then
        data = nil
    end

	if data then
        local isDataTable = type(data) == 'table'

		if invType == 'stash' then
			right = Inventory(data, left, ignoreSecurityChecks)
			if right == false then return false end
		elseif isDataTable then
			if data.netid then
                if invType == 'trunk' then
                    local entity = NetworkGetEntityFromNetworkId(data.netid)
                    local lockStatus = entity > 0 and GetVehicleDoorLockStatus(entity)

                    -- 0: no lock; 1: unlocked; 8: boot unlocked
                    if lockStatus > 1 and lockStatus ~= 8 then
                        return false, false, 'vehicle_locked'
                    end
                end

				data.type = invType
				right = Inventory(data)
			elseif invType == 'drop' then
				right = Inventory(data.id)
			else
				return
			end
		elseif invType == 'policeevidence' then
			if ignoreSecurityChecks or server.hasGroup(left, shared.police) then
				right = Inventory(('evidence-%s'):format(data))
			end
		elseif invType == 'dumpster' then
			---@cast data string
			right = Inventory(data)

			if not right then
				local netid = tonumber(data:sub(9))

				-- dumpsters do not work with entity lockdown. need to rewrite, but having to do
				-- distance checks to some ~7000 dumpsters and freeze the entities isn't ideal
				if netid and NetworkGetEntityFromNetworkId(netid) > 0 then
					right = Inventory.Create(data, locale('dumpster'), invType, 15, 0, 100000, false)
				end
			end
		elseif invType == 'container' then
			left.containerSlot = data --[[@as number]]
			data = left.items[data]

			if data then
				right = Inventory(data.metadata.container)

				if not right then
					right = Inventory.Create(data.metadata.container, data.label, invType, data.metadata.size[1], 0, data.metadata.size[2], false)
				end
			else left.containerSlot = nil end
		else right = Inventory(data) end

		if not right then return end

		if not ignoreSecurityChecks and right.groups and not server.hasGroup(left, right.groups) then return end

		local hookPayload = {
			source = source,
			inventoryId = right.id,
			inventoryType = right.type,
		}

		if invType == 'container' then hookPayload.slot = left.containerSlot end
		if isDataTable and data.netid then hookPayload.netId = data.netid end

		if not TriggerEventHooks('openInventory', hookPayload) then return end

        if left == right then return end

		if right.player then
			if right.open then return end

			right.coords = not ignoreSecurityChecks and GetEntityCoords(right.player.ped) or nil
		end

		if not ignoreSecurityChecks and right.coords then
			closestCoords = getClosestStashCoords(left.player.ped, right.coords)

			if not closestCoords then return end
		end

		left:openInventory(right)
	else
		left:openInventory(left)
	end

	return {
		id = left.id,
		label = left.label,
		type = left.type,
		slots = left.slots,
		weight = left.weight,
		maxWeight = left.maxWeight
	}, right and {
		id = right.id,
		label = right.player and '' or right.label,
		type = right.player and 'otherplayer' or right.type,
		slots = right.slots,
		weight = right.weight,
		maxWeight = right.maxWeight,
		items = right.items,
		coords = closestCoords or right.coords,
		distance = right.distance
	}
end

---@param source number
---@param invType string
---@param data string|number|table
lib.callback.register('ox_inventory:openInventory', function(source, invType, data)
	return openInventory(source, invType, data)
end)

---@param netId number
lib.callback.register('ox_inventory:isVehicleATrailer', function(source, netId)
	local entity = NetworkGetEntityFromNetworkId(netId)
	local retval = GetVehicleType(entity)
	return retval == 'trailer'
end)

---@param playerId number
---@param invType string
---@param data string|number|table
function server.forceOpenInventory(playerId, invType, data)
	local left, right = openInventory(playerId, invType, data, true)

	if left and right then
		TriggerClientEvent('ox_inventory:forceOpenInventory', playerId, left, right)
		return right.id
	end
end

exports('forceOpenInventory', server.forceOpenInventory)

local Licenses = lib.load('data.licenses')

lib.callback.register('ox_inventory:buyLicense', function(source, id)
	local license = Licenses[id]
	if not license then return end

	local inventory = Inventory(source)
	if not inventory then return end

	return server.buyLicense(inventory, license)
end)

lib.callback.register('ox_inventory:getItemCount', function(source, item, metadata, target)
    local invId = target or source
    local count = Inventory.Search(invId, 'count', item, metadata)
    return count or 0
end)

lib.callback.register('ox_inventory:getInventory', function(source, id)
	local inventory = Inventory(id or source)
	return inventory and {
		id = inventory.id,
		label = inventory.label,
		type = inventory.type,
		slots = inventory.slots,
		weight = inventory.weight,
		maxWeight = inventory.maxWeight,
		owned = inventory.owner and true or false,
		items = inventory.items
	}
end)

RegisterNetEvent('ox_inventory:usedItemInternal', function(slot)
    local inventory = Inventory(source)

    if not inventory then return end

    local item = inventory.usingItem

    if not item or item.slot ~= slot then
        ---@todo
        --DropPlayer(inventory.id, 'sussy')

        return
    end

    TriggerEvent('ox_inventory:usedItem', inventory.id, item.name, item.slot, next(item.metadata) and item.metadata)

    inventory.usingItem = nil
end)

---@param source number
---@param itemName string
---@param slot number?
---@param metadata { [string]: any }?
---@return table | boolean | nil
lib.callback.register('ox_inventory:useItem', function(source, itemName, slot, metadata, noAnim)
	local inventory = Inventory(source) --[[@as OxInventory]]

	if inventory.player then
		local item = Items(itemName)
		local data = item and (slot and inventory.items[slot] or Inventory.GetSlotWithItem(inventory, item.name, metadata, true))

		if not data then return end

		slot = data.slot
		local durability = data.metadata.durability --[[@as number|boolean|nil]]
		local consume = item.consume
		local label = data.metadata.label or item.label

		if durability and consume then
			if durability > 100 then
				local ostime = os.time()

				if ostime > durability then
                    Items.UpdateDurability(inventory, data, item, 0)
					return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('no_durability', label) })
				elseif consume ~= 0 and consume < 1 then
					local degrade = (data.metadata.degrade or item.degrade) * 60
					local percentage = ((durability - ostime) * 100) / degrade

					if percentage < consume * 100 then
						return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('not_enough_durability', label) })
					end
				end
			elseif durability <= 0 then
				return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('no_durability', label) })
			elseif consume ~= 0 and consume < 1 and durability < consume * 100 then
				return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('not_enough_durability', label) })
			end

			if data.count > 1 and consume < 1 and consume > 0 and not Inventory.GetEmptySlot(inventory) then
				return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('cannot_use', label) })
			end
		end

		if item and data and data.count > 0 and data.name == item.name then
			data = {name=data.name, label=label, count=data.count, slot=slot, metadata=data.metadata, weight=data.weight}

			if item.ammo then
				if inventory.weapon then
					local weapon = inventory.items[inventory.weapon]

					if weapon and weapon?.metadata.durability > 0 then
						consume = nil
					end
				else return false end
			elseif item.component or item.tint then
				consume = 1
				data.component = true
			elseif consume then
				if data.count >= consume then
					local result = item.cb and item.cb('usingItem', item, inventory, slot)

					if result == false then return end

					if result ~= nil then
						data.server = result
					end
				else
					return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = locale('item_not_enough', item.name) })
				end
			elseif not item.weapon and server.UseItem and not (item.name == 'cloth' or item.name == 'cloth_outfit' or item.name:sub(1,6) == 'cloth_') then
                inventory.usingItem = data
				-- This is used to call an external useItem function, i.e. ESX.UseItem
				-- If an error is being thrown on item use there is no internal solution. We previously kept a list
				-- of usable items which led to issues when restarting resources (for obvious reasons), but config
				-- developers complained the inventory broke their items. Safely invoking registered item callbacks
				-- should resolve issues, i.e. https://github.com/esx-framework/esx-legacy/commit/9fc382bbe0f5b96ff102dace73c424a53458c96e
				return pcall(server.UseItem, source, data.name, data)
			end

			data.consume = consume

            ---@type boolean
			local success = lib.callback.await('ox_inventory:usingItem', source, data, noAnim)

			if item.weapon then
				inventory.weapon = success and slot or nil
			end

			if not success then return end

            inventory.usingItem = data

			if consume and consume ~= 0 and not data.component then
				data = inventory.items[data.slot]

				if not data then return end

				durability = consume ~= 0 and consume < 1 and data.metadata.durability --[[@as number | false]]

				if durability then
					if durability > 100 then
						local degrade = (data.metadata.degrade or item.degrade) * 60
						durability -= degrade * consume
					else
						durability -= consume * 100
					end

					if data.count > 1 then
						local emptySlot = Inventory.GetEmptySlot(inventory)

						if emptySlot then
							local newItem = Inventory.SetSlot(inventory, item, 1, table.deepclone(data.metadata), emptySlot)

							if newItem then
                                Items.UpdateDurability(inventory, newItem, item, durability)
							end
						end

						durability = 0
					else
                        Items.UpdateDurability(inventory, data, item, durability)
					end

					if durability <= 0 then
						durability = false
					end
				end

				if not durability then
					Inventory.RemoveItem(inventory.id, data.name, consume < 1 and 1 or consume, nil, data.slot)
				else
					inventory.changed = true

					if server.syncInventory then server.syncInventory(inventory) end
				end

				if item?.cb then
					item.cb('usedItem', item, inventory, data.slot)
				end
			end

			return true
		end
	end
end)

local function conversionScript()
	shared.ready = false

	local file = 'setup/convert.lua'
	local import = LoadResourceFile(shared.resource, file)
	local func = load(import, ('@@%s/%s'):format(shared.resource, file)) --[[@as function]]

	conversionScript = func()
end

RegisterCommand('convertinventory', function(source, args)
	if source ~= 0 then return warn('This command can only be executed with the server console.') end
	if type(conversionScript) == 'function' then conversionScript() end
	local arg = args[1]

	local convert = arg and conversionScript[arg]

	if not convert then
		return warn('Invalid conversion argument. Valid options: esx, esxproperty')
	end

	CreateThread(convert)
end, true)


lib.addCommand({'additem', 'giveitem'}, {
	help = 'Gives an item to a player with the given id',
	params = {
		{ name = 'target', type = 'playerId', help = 'The player to receive the item' },
		{ name = 'item', type = 'string', help = 'The name of the item' },
		{ name = 'count', type = 'number', help = 'The amount of the item to give', optional = true },
		{ name = 'type', help = 'Sets the "type" metadata to the value', optional = true },
	},
	restricted = 'group.admin',
}, function(source, args)
	local item = Items(args.item)

	if item then
		local inventory = Inventory(args.target) --[[@as OxInventory]]
		local count = args.count or 1
		local success, response = Inventory.AddItem(inventory, item.name, count, args.type and { type = tonumber(args.type) or args.type })

		if not success then
			return Citizen.Trace(('Failed to give %sx %s to player %s (%s)'):format(count, item.name, args.target, response))
		end

		source = Inventory(source) or { label = 'console', owner = 'console' }

		if server.loglevel > 0 then
			lib.logger(source.owner, 'admin', ('"%s" gave %sx %s to "%s"'):format(source.label, count, item.name, inventory.label))
		end
	end
end)

lib.addCommand('removeitem', {
	help = 'Removes an item to a player with the given id',
	params = {
		{ name = 'target', type = 'playerId', help = 'The player to remove the item from' },
		{ name = 'item', type = 'string', help = 'The name of the item' },
		{ name = 'count', type = 'number', help = 'The amount of the item to take' },
		{ name = 'type', help = 'Only remove items with a matching metadata "type"', optional = true },
	},
	restricted = 'group.admin',
}, function(source, args)
	local item = Items(args.item)

	if item and args.count > 0 then
		local inventory = Inventory(args.target) --[[@as OxInventory]]
		local success, response = Inventory.RemoveItem(inventory, item.name, args.count, args.type and { type = tonumber(args.type) or args.type }, nil, true)

		if not success then
			return Citizen.Trace(('Failed to remove %sx %s from player %s (%s)'):format(args.count, item.name, args.target, response))
		end

		source = Inventory(source) or {label = 'console', owner = 'console'}

		if server.loglevel > 0 then
			lib.logger(source.owner, 'admin', ('"%s" removed %sx %s from "%s"'):format(source.label, args.count, item.name, inventory.label))
		end
	end
end)

lib.addCommand('setitem', {
	help = 'Sets the item count for a player, removing or adding as needed',
	params = {
		{ name = 'target', type = 'playerId', help = 'The player to set the items for' },
		{ name = 'item', type = 'string', help = 'The name of the item' },
		{ name = 'count', type = 'number', help = 'The amount of items to set', optional = true },
		{ name = 'type', help = 'Add or remove items with the metadata "type"', optional = true },
	},
	restricted = 'group.admin',
}, function(source, args)
	local item = Items(args.item)

	if item then
		local inventory = Inventory(args.target) --[[@as OxInventory]]
		local success, response = Inventory.SetItem(inventory, item.name, args.count or 0, args.type and { type = tonumber(args.type) or args.type })

		if not success then
			return Citizen.Trace(('Failed to set %s count to %sx for player %s (%s)'):format(item.name, args.count, args.target, response))
		end

		source = Inventory(source) or {label = 'console', owner = 'console'}

		if server.loglevel > 0 then
			lib.logger(source.owner, 'admin', ('"%s" set "%s" %s count to %sx'):format(source.label, inventory.label, item.name, args.count))
		end
	end
end)

lib.addCommand('clearevidence', {
	help = 'Clears a police evidence locker with the given id',
	params = {
		{ name = 'locker', type = 'number', help = 'The locker id to clear' },
	},
}, function(source, args)
	if not server.isPlayerBoss then return end

	local inventory = Inventory(source)
	local group, grade = server.hasGroup(inventory, shared.police)
	local hasPermission = group and server.isPlayerBoss(source, group, grade)

	if hasPermission then
		MySQL.query('DELETE FROM ox_inventory WHERE name = ?', {('evidence-%s'):format(args.locker)})
	end
end)

lib.addCommand('takeinv', {
	help = 'Confiscates the target inventory, to restore with /restoreinv',
	params = {
		{ name = 'target', type = 'playerId', help = 'The player to confiscate items from' },
	},
	restricted = 'group.admin',
}, function(source, args)
	Inventory.Confiscate(args.target)
end)

lib.addCommand({'restoreinv', 'returninv'}, {
	help = 'Restores a previously confiscated inventory for the target',
	params = {
		{ name = 'target', type = 'playerId', help = 'The player to restore items to' },
	},
	restricted = 'group.admin',
}, function(source, args)
	Inventory.Return(args.target)
end)

lib.addCommand('clearinv', {
	help = 'Wipes all items from the target inventory',
	params = {
		{ name = 'invId', help = 'The inventory to wipe items from' },
	},
	restricted = 'group.admin',
}, function(source, args)
	Inventory.Clear(tonumber(args.invId) or args.invId == 'me' and source or args.invId)
end)

lib.addCommand('saveinv', {
	help = 'Save all pending inventory changes to the database',
	params = {
		{ name = 'lock', help = 'Lock inventory access, until restart or saved without a lock', optional = true },
	},
	restricted = 'group.admin',
}, function(source, args)
	Inventory.SaveInventories(args.lock == 'true', false)
end)



lib.addCommand('viewinv', {
	help = 'Inspect the target inventory without allowing interactions',
	params = {
		{ name = 'invId', help = 'The inventory to inspect' },
	},
	restricted = 'group.admin',
}, function(source, args)
	Inventory.InspectInventory(source, tonumber(args.invId) or args.invId)
end)


lib.addCommand('creativechest', {
help = "Tous les items, option job restreint",
    restricted = 'group.admin',
}, function(source, args)
    local src = source

    local jobRestricted = args[1] -- ex: 'police' ou nil si pas de restriction
	stashesData = stashesData or {}

    local inventoryResource = exports["ox_inventory"]
    if not inventoryResource then
        print("ox_inventory resource not found.")
        return
    end

    local items = {}
    for _, item in pairs(inventoryResource:Items()) do
        table.insert(items, { item.name, 9999999, {} })
    end

    local stashData = {
        label = "Creative Inventory",
        slots = 10000,
        maxWeight = 500000000000000000,
        owner = true,
        items = items,
        jobRestricted = jobRestricted -- ajout du job restreint dans la data stash
    }

    local id = inventoryResource:CreateTemporaryStash(stashData)

    -- Stocke les donn�es du stash pour v�rification future
    stashesData[id] = stashData

    -- Envoie au client l'ID du stash pour qu'il demande l'ouverture (appel serveur -> client)
	TriggerClientEvent('ox_inventory:openInventory', src, 'creative', id)
end)

lib.addCommand('createstash', {
    help = 'Cr�er un stash permanent pour un job',
    restricted = 'group.admin' -- accessible uniquement aux admins
}, function(source, args)
    local src = source
    local job = args[1]
    local stashName = args[2]
    local slots = tonumber(args[3]) or 50
    local maxWeight = tonumber(args[4]) or 50000

    if not job or not stashName then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Cr�ation de Stash',
            description = 'Usage: /createstash [job] [nom] [slots] [poidsMax]',
            type = 'error'
        })
        return
    end

    -- Demande la position au client (joueur)
    TriggerClientEvent('ox:getPlayerCoordsForStash', src, {
        job = job,
        stash = stashName,
        slots = slots,
        maxWeight = maxWeight
    })
end)


lib.addCommand('giveitemstash', {
    help = "Ouvrir un stash pour donner des items à un joueur",
    restricted = false,
}, function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    local targetId = args[1] and tonumber(args[1])
    
    if not targetId then
        return TriggerClientEvent('esx:showNotification', source, "~r~ID de joueur invalide")
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if not targetPlayer then
        return TriggerClientEvent('esx:showNotification', source, "~r~Joueur non trouvé")
    end

    local sourceCoords = GetEntityCoords(GetPlayerPed(source))
    local targetCoords = GetEntityCoords(GetPlayerPed(targetId))
    if #(sourceCoords - targetCoords) > 5.0 then
        return TriggerClientEvent('esx:showNotification', source, "~r~Vous êtes trop loin du joueur")
    end
    
    local giveStashId = 'give_' .. source .. '_to_' .. targetId
    exports.ox_inventory:RegisterStash(giveStashId, 'Donner à ' .. GetPlayerName(targetId), 1, 50000)
    
    TriggerClientEvent('ox_inventory:openInventory', source, 'stash', giveStashId)
    CreateThread(function()
        local lastItems = {}
        local stashActive = true
        local inactivityCount = 0
        local maxInactivity = 20 
        
        while stashActive do
            Wait(500)
            local stashExists = exports.ox_inventory:GetInventory(giveStashId)
            if not stashExists then
                break
            end
            
            local currentItems = exports.ox_inventory:GetInventoryItems(giveStashId)
            local hasActivity = false
            
            if currentItems and next(currentItems) then
                for slot, item in pairs(currentItems) do
                    if item and item.count and item.count > 0 then
                        hasActivity = true
                        local lastCount = lastItems[item.name] or 0
                        local newCount = item.count
                        
                        if newCount > lastCount then
                            local quantityToGive = newCount - lastCount
                            local sourcePlayer = ESX.GetPlayerFromId(source)
                            local targetPlayerCheck = ESX.GetPlayerFromId(targetId)
                            
                            if not sourcePlayer or not targetPlayerCheck then
                                exports.ox_inventory:ClearInventory(giveStashId)
                                break
                            end

                            local newSourceCoords = GetEntityCoords(GetPlayerPed(source))
                            local newTargetCoords = GetEntityCoords(GetPlayerPed(targetId))
                            if #(newSourceCoords - newTargetCoords) > 8.0 then
                                TriggerClientEvent('esx:showNotification', source, "~r~Trop loin...")
                                break
                            end
                            local canCarry = exports.ox_inventory:CanCarryItem(targetId, item.name, quantityToGive)
                            
                            if canCarry then
                                local removed = exports.ox_inventory:RemoveItem(giveStashId, item.name, quantityToGive)
                                
                                if removed then
                                    local added = exports.ox_inventory:AddItem(targetId, item.name, quantityToGive, item.metadata)
                                    
                                    if added then
                                        TriggerClientEvent('esx:showNotification', source, 
                                            ("~g~Vous avez donné x%s %s à %s"):format(quantityToGive, item.label, GetPlayerName(targetId)))
                                        TriggerClientEvent('esx:showNotification', targetId, 
                                            ("~g~Vous avez reçu x%s %s de %s"):format(quantityToGive, item.label, GetPlayerName(source)))
                                        TriggerClientEvent('ox_inventory:playGiveAnimation', source, targetId)

                                        lastItems[item.name] = 0
                                        inactivityCount = 0 
                                    else
                                        exports.ox_inventory:AddItem(giveStashId, item.name, quantityToGive, item.metadata)
                                        TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors du transfert")
                                    end
                                end
                            else
                                TriggerClientEvent('esx:showNotification', source, 
                                    ("~r~%s ne peut pas porter x%s %s"):format(GetPlayerName(targetId), quantityToGive, item.label))
                            end
                        else
                            lastItems[item.name] = newCount
                        end
                    end
                end
            end

            if not hasActivity then
                inactivityCount = inactivityCount + 1
                if inactivityCount >= maxInactivity then
                    stashActive = false
                end
            else
                inactivityCount = 0
            end

            for itemName, _ in pairs(lastItems) do
                local stillExists = false
                if currentItems then
                    for _, item in pairs(currentItems) do
                        if item and item.name == itemName then
                            stillExists = true
                            break
                        end
                    end
                end
                if not stillExists then
                    lastItems[itemName] = nil
                end
            end
        end
        Wait(1000) 
        local finalItems = exports.ox_inventory:GetInventoryItems(giveStashId)
        if finalItems and next(finalItems) then
            exports.ox_inventory:ClearInventory(giveStashId)
        end
    end)
end)

RegisterNetEvent('inventory:openStash')
AddEventHandler('inventory:openStash', function(stashName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Ici, tu dois r�cup�rer le stash dans ta config (ou base) pour r�cup�rer la restriction
    local stashData = GetStashDataByName(stashName) -- fonction fictive, � cr�er ou adapter
    
    if stashData.jobRestricted then
        if xPlayer.job.name ~= stashData.jobRestricted then
            TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas acc�s � ce coffre.")
            return
        end
    end

    -- Si ok, ouvrir le stash
    TriggerClientEvent('ox_inventory:openStash', source, stashName)
end)

lib.callback.register('ox_inventory:renameItem', function(source, slot, label)
	local inventory = Inventory(source)

	if label == "" or string.match(label, "^%s*$") or #label <= 0 then
		return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = "Veuillez entrer un nom qui n'est pas vide." })
	end
	if string.match(label, "\\x") then
		return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = "Veuillez entrer un nom valide." })
	end

	if #label > 60 then 
		return TriggerClientEvent('ox_lib:notify', source, { type = 'error', description = "Veuillez entrer un nom qui ne d�passe pas 60 caract�res." })
	end

	if inventory.player then
		local item = inventory.items[slot]
		if item then
			local data = item.metadata
			if not data then data = {} end
			data.label = label
			inventory.items[slot].metadata = data
			Inventory.SetMetadata(source, slot, data)
			print(json.encode(inventory.items[slot].metadata, { indent = true }))
			TriggerClientEvent('ox_inventory:updateSlots', inventory.id, {
				{
					item = inventory.items[slot],
					inventory = inventory.type
				}
			}, { left = inventory.weight })
		end
	end
end)

lib.callback.register('ox_inventory:applyOutfitSlots', function(source, outfit)
    local inv = Inventory(source)
    if not inv or not inv.player or type(outfit) ~= 'table' then return false end

    local updates = {}

    local function part(field)
        local p = outfit[field] or (
            field == 'Undershirt' and (outfit.tshirt_1 or (outfit.comp8 and { drawable = outfit.comp8, texture = outfit.comp8_2 }))
            or field == 'Torso' and (outfit.torso_1 or (outfit.comp11 and { drawable = outfit.comp11, texture = outfit.comp11_2 }))
            or field == 'Pants' and (outfit.pants_1 or (outfit.comp4 and { drawable = outfit.comp4, texture = outfit.comp4_2 }))
            or field == 'Shoes' and (outfit.shoes_1 or (outfit.comp6 and { drawable = outfit.comp6, texture = outfit.comp6_2 }))
            or field == 'Decals' and (outfit.decals_1 or (outfit.comp10 and { drawable = outfit.comp10, texture = outfit.comp10_2 }))
            or field == 'Arms' and (outfit.arms or (outfit.comp3 and { drawable = outfit.comp3, texture = outfit.comp3_2 }))
            or field == 'Accessories' and (outfit.accessories or (outfit.comp7 and { drawable = outfit.comp7, texture = outfit.comp7_2 }))
            or field == 'Mask' and (outfit.mask_1 or (outfit.comp1 and { drawable = outfit.comp1, texture = outfit.comp1_2 }))
            or field == 'Bags' and (outfit.bags_1 or (outfit.comp5 and { drawable = outfit.comp5, texture = outfit.comp5_2 }))
            or field == 'Bproof' and (outfit.bproof_1 or (outfit.comp9 and { drawable = outfit.comp9, texture = outfit.comp9_2 }))
            or field == 'Helmet' and (outfit.helmet or (outfit.prop0 and { drawable = outfit.prop0, texture = outfit.prop0_2 }))
            or field == 'Glasses' and (outfit.glasses_1 or (outfit.prop1 and { drawable = outfit.prop1, texture = outfit.prop1_2 }))
            or field == 'Ears' and (outfit.ears_1 or (outfit.prop2 and { drawable = outfit.prop2, texture = outfit.prop2_2 }))
            or field == 'Watches' and (outfit.watches_1 or (outfit.prop6 and { drawable = outfit.prop6, texture = outfit.prop6_2 }))
            or field == 'Bracelets' and (outfit.bracelets_1 or (outfit.prop7 and { drawable = outfit.prop7, texture = outfit.prop7_2 }))
        )
        if not p then return nil end
        local d = p.drawable ~= nil and p.drawable or p.index ~= nil and p.index or p.d ~= nil and p.d or p[1] or 0
        local t = p.texture ~= nil and p.texture or p.t ~= nil and p.t or p[2] or 0
        return { drawable = d or 0, texture = t or 0 }
    end

    local function set(name, compId, slotNum, field, slotKey)
        local comp = part(field)
        if not comp then 
            print('DEBUG: comp missing for ' .. field)
            return 
        end
        
        -- Si drawable est 0 ou -1, on ne met pas l'item
        if comp.drawable == 0 or comp.drawable == -1 then 
             local existing = inv.items[slotNum]
             if existing then
                 local old = Items(existing.name)
                 if old then Inventory.SetSlot(inv, old, -existing.count, existing.metadata, slotNum) end
                 updates[#updates+1] = { item = nil, slot = slotNum, inventory = inv.id }
             end
             return 
        end

        local item = Items(name)
        if not item then 
            print('DEBUG: Item not found: ' .. name)
            return 
        end
        
        local meta = {
            component = compId,
            drawable = comp.drawable or 0,
            texture = comp.texture or 0,
            slot = slotKey
        }
        
        -- Debug log
        print(string.format('DEBUG: Setting %s in slot %d. Drawable: %s', name, slotNum, tostring(comp.drawable)))

        local existing = inv.items[slotNum]
        if existing then
            local old = Items(existing.name)
            if old then Inventory.SetSlot(inv, old, -existing.count, existing.metadata, slotNum) end
        end
        local placed = Inventory.SetSlot(inv, item, 1, meta, slotNum)
        if placed then
            updates[#updates+1] = { item = placed, inventory = inv.id }
        else
            print('DEBUG: Failed to place ' .. name)
        end
    end

    local function setProp(name, propId, slotNum, field, slotKey)
        local prop = part(field)
        if not prop then 
            -- print('DEBUG: prop missing for ' .. field) -- Props are optional
            return 
        end

        if prop.drawable == -1 then 
             local existing = inv.items[slotNum]
             if existing then
                 local old = Items(existing.name)
                 if old then Inventory.SetSlot(inv, old, -existing.count, existing.metadata, slotNum) end
                 updates[#updates+1] = { item = nil, slot = slotNum, inventory = inv.id }
             end
             return 
        end

        local item = Items(name)
        if not item then 
             print('DEBUG: Item not found: ' .. name)
             return 
        end

        local meta = {
            prop = propId,
            drawable = prop.drawable or 0,
            texture = prop.texture or 0,
            slot = slotKey
        }

        print(string.format('DEBUG: Setting Prop %s in slot %d. Drawable: %s', name, slotNum, tostring(prop.drawable)))

        local existing = inv.items[slotNum]
        if existing then
            local old = Items(existing.name)
            if old then Inventory.SetSlot(inv, old, -existing.count, existing.metadata, slotNum) end
        end
        local placed = Inventory.SetSlot(inv, item, 1, meta, slotNum)
        if placed then
            updates[#updates+1] = { item = placed, inventory = inv.id }
        else
             print('DEBUG: Failed to place ' .. name)
        end
    end

    set('cloth_tshirt', 8, 36, 'Undershirt', 'tshirt_1')
    set('cloth_torso', 11, 40, 'Torso', 'torso_1')
    set('cloth_arms', 3, 41, 'Arms', 'arms')
    set('cloth_pants', 4, 43, 'Pants', 'pants_1')
    set('cloth_shoes', 6, 44, 'Shoes', 'shoes_1')
    set('cloth_chain', 7, 35, 'Accessories', 'accessories')
    set('cloth_decals', 10, 39, 'Decals', 'decals_1')
    set('cloth_mask', 1, 32, 'Mask', 'mask_1')
    set('cloth_bags', 5, 42, 'Bags', 'bags_1')
    set('cloth_bproof', 9, 37, 'Bproof', 'bproof_1')
    
    -- Add prop-based clothing items
    setProp('cloth_helmet', 0, 31, 'Helmet', 'helmet')
    setProp('cloth_glasses', 1, 33, 'Glasses', 'glasses_1')
    setProp('cloth_ears', 2, 34, 'Ears', 'ears_1')
    setProp('cloth_watches', 6, 45, 'Watches', 'watches_1')
    setProp('cloth_bracelets', 7, 46, 'Bracelets', 'bracelets_1')

    if #updates > 0 then
        TriggerClientEvent('ox_inventory:updateSlots', inv.id, updates, { left = inv.weight })
    end

    return true
end)

exports('GetWeightItems', function(nameItems, count)
	local weight = 0
	local item = Items(nameItems)
	if item then
		weight = weight + item.weight * count
	end
	return weight
end)

RegisterNetEvent('ox_inventory:equipArmour', function(drawable, texture)
    local source = source
    local inventory = Inventory(source)
    if not inventory then return end

    -- Add cloth_bproof to slot 37 (Gilet pare-balles)
    -- Note: Inventory.AddItem with specific slot will replace existing item if any
    Inventory.AddItem(inventory, 'cloth_bproof', 1, {
        component = 9,
        drawable = drawable or 111,
        texture = texture or 0,
        description = "Gilet pare-balles équipé"
    }, 37)
end)

exports('useBag', function(event, item, inventory, slot, data)
    if event == 'usingItem' then
        TriggerClientEvent('ox_lib:notify', inventory.id, {
            type = 'inform',
            description = 'Glissez le sac dans l\'emplacement dédié (Slot 42) pour l\'équiper.'
        })
        return false
    end
end)


CreateThread(function()
    Wait(1000)
    exports[GetCurrentResourceName()]:registerHook('swapItems', function(payload)
        local source = payload.source
        local toSlot = payload.toSlot
        local fromSlot = payload.fromSlot
        
        local toSlotId = type(toSlot) == 'number' and toSlot or toSlot.slot
        local fromSlotId = fromSlot.slot
        
        if toSlotId == 42 or fromSlotId == 42 then
             SetTimeout(100, function()
                local inventory = Inventory(source)
                if not inventory then return end
                
                local item = inventory.items[42]
                local hasBag = item and (item.name == 'cloth_bags' or item.name == 'bag')
                local player = Player(source)
                local state = player.state
                
                print(string.format('DEBUG HOOK: Slot 42 update. Item: %s, HasBag: %s, StateHasBag: %s, MaxWeight: %s', 
                    item and item.name or 'nil', 
                    tostring(hasBag), 
                    tostring(state.hasBag), 
                    tostring(inventory.maxWeight)
                ))

                if hasBag and not state.hasBag then
                    Inventory.SetMaxWeight(inventory.id, inventory.maxWeight + 10000)
                    state:set('hasBag', true, true)
                  --  TriggerClientEvent('ox_lib:notify', source, { type = 'success', description = 'Sac équipé : +10kg' })
                    if server.syncInventory then server.syncInventory(inventory) end
                elseif not hasBag and state.hasBag then
                    Inventory.SetMaxWeight(inventory.id, inventory.maxWeight - 10000)
                    state:set('hasBag', false, true)
                    --TriggerClientEvent('ox_lib:notify', source, { type = 'inform', description = 'Sac retiré' })
                    if server.syncInventory then server.syncInventory(inventory) end
                end
             end)
        end
        return true
    end)
end)