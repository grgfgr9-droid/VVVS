if not lib then return end

local Weapon = {}
local Items = require 'modules.items.client'
local Utils = require 'modules.utils.client'

-- generic group animation data
local anims = {}
anims[`GROUP_MELEE`] = { 'melee@holster', 'unholster', 200, 'melee@holster', 'holster', 600 }
anims[`GROUP_PISTOL`] = { 'reaction@intimidation@cop@unarmed', 'intro', 400, 'reaction@intimidation@cop@unarmed', 'outro', 450 }
anims[`GROUP_STUNGUN`] = anims[`GROUP_PISTOL`]

local function vehicleIsCycle(vehicle)
	local class = GetVehicleClass(vehicle)
	return class == 8 or class == 13
end

function Weapon.Equip(item, data, noWeaponAnim)
	local playerPed = cache.ped
	local coords = GetEntityCoords(playerPed, true)
    local sleep

	if client.weaponanims then
		if noWeaponAnim or (cache.vehicle and vehicleIsCycle(cache.vehicle)) then
			goto skipAnim
		end

		local anim = data.anim or anims[GetWeapontypeGroup(data.hash)]

		if anim == anims[`GROUP_PISTOL`] and not client.hasGroup(shared.police) then
			anim = nil
		end

		sleep = anim and anim[3] or 1200

		Utils.PlayAnimAdvanced(sleep, anim and anim[1] or 'reaction@intimidation@1h', anim and anim[2] or 'intro', coords.x, coords.y, coords.z, 0, 0, GetEntityHeading(playerPed), 8.0, 3.0, sleep*2, 50, 0.1)
	end

	::skipAnim::

	item.hash = data.hash
	item.ammo = data.ammoname
	item.melee = GetWeaponDamageType(data.hash) == 2 and 0
	item.timer = 0
	item.throwable = data.throwable
	item.group = GetWeapontypeGroup(item.hash)

	local ammoCount = 0
	if item.name == 'molotov_persistant' then ammoCount = 1 end
	GiveWeaponToPed(playerPed, data.hash, ammoCount, false, true)

	if item.metadata.tint then SetPedWeaponTintIndex(playerPed, data.hash, item.metadata.tint) end

	if item.metadata.components then
		for i = 1, #item.metadata.components do
			local components = Items[item.metadata.components[i]].client.component
			for v=1, #components do
				local component = components[v]
				if DoesWeaponTakeWeaponComponent(data.hash, component) then
					if not HasPedGotWeaponComponent(playerPed, data.hash, component) then
						GiveWeaponComponentToPed(playerPed, data.hash, component)
					end
				end
			end
		end
	end

	if item.metadata.specialAmmo then
		local clipComponentKey = ('%s_CLIP'):format(data.model:gsub('WEAPON_', 'COMPONENT_'))
		local specialClip = ('%s_%s'):format(clipComponentKey, item.metadata.specialAmmo:upper())

		if DoesWeaponTakeWeaponComponent(data.hash, specialClip) then
			GiveWeaponComponentToPed(playerPed, data.hash, specialClip)
		end
	end

	local ammo = item.metadata.ammo or item.throwable and 1 or 0

	SetCurrentPedWeapon(playerPed, data.hash, true)
	SetPedCurrentWeaponVisible(playerPed, true, false, false, false)
	SetWeaponsNoAutoswap(true)
	SetPedAmmo(playerPed, data.hash, ammo)

	if item.name ~= 'molotov_persistant' then
		SetTimeout(0, function() RefillAmmoInstantly(playerPed) end)
	end

	if item.group == `GROUP_PETROLCAN` or item.group == `GROUP_FIREEXTINGUISHER` then
		item.metadata.ammo = item.metadata.durability
		SetPedInfiniteAmmo(playerPed, true, data.hash)
	end

	TriggerEvent('ox_inventory:currentWeapon', item)

	if client.weaponnotify then
		Utils.ItemNotify({ item, 'ui_equipped' })
	end

	return item, sleep
end

function Weapon.Disarm(currentWeapon, noAnim)
	if currentWeapon?.timer then
		currentWeapon.timer = nil

        TriggerServerEvent('ox_inventory:updateWeapon')
		SetPedAmmo(cache.ped, currentWeapon.hash, 0)

		if client.weaponanims and not noAnim then
			if cache.vehicle and vehicleIsCycle(cache.vehicle) then
				goto skipAnim
			end

			ClearPedSecondaryTask(cache.ped)

			local item = Items[currentWeapon.name]
			local coords = GetEntityCoords(cache.ped, true)
			local anim = item.anim or anims[GetWeapontypeGroup(currentWeapon.hash)]

			if anim == anims[`GROUP_PISTOL`] and not client.hasGroup(shared.police) then
				anim = nil
			end

			local sleep = anim and anim[6] or 1400

			Utils.PlayAnimAdvanced(sleep, anim and anim[4] or 'reaction@intimidation@1h', anim and anim[5] or 'outro', coords.x, coords.y, coords.z, 0, 0, GetEntityHeading(cache.ped), 8.0, 3.0, sleep, 50, 0)
		end

		::skipAnim::

		if client.weaponnotify then
			Utils.ItemNotify({ currentWeapon, 'ui_holstered' })
		end

		TriggerEvent('ox_inventory:currentWeapon')
	end

	Utils.WeaponWheel()
	RemoveAllPedWeapons(cache.ped, true)

	if client.parachute then
		local chute = `GADGET_PARACHUTE`
		GiveWeaponToPed(cache.ped, chute, 0, true, false)
		SetPedGadget(cache.ped, chute, true)
		SetPlayerParachuteTintIndex(PlayerData.id, client.parachute?[2] or -1)
	end
end
 
function Weapon.ClearAll(currentWeapon)
	Weapon.Disarm(currentWeapon)

	if client.parachute then
		local chute = `GADGET_PARACHUTE`
		GiveWeaponToPed(cache.ped, chute, 0, true, false)
		SetPedGadget(cache.ped, chute, true)
	end
end

Utils.Disarm = Weapon.Disarm
Utils.ClearWeapons = Weapon.ClearAll

-- Accessories Menu
lib.registerContext({
    id = 'weapon_accessories_menu',
    title = 'Attachments',
    options = {}
})

local function openAccessoriesMenu(data)
    local weapon
    if type(data) == 'number' then
        weapon = PlayerData.inventory[data]
    elseif type(data) == 'table' and data.slot then
        weapon = PlayerData.inventory[data.slot]
    else
        weapon = exports[shared.resource]:getCurrentWeapon()
    end

    if not weapon then return lib.notify({type = 'error', description = 'No weapon found'}) end

    -- Close inventory to show context menu
    if exports[shared.resource]:isPlayerInventoryOpen() then
        exports[shared.resource]:closeInventory()
    end

    local weaponHash = weapon.hash
    local options = {}

    -- Find compatible components in inventory
    local inventory = PlayerData.inventory
    local compatibleItems = {}
    
    -- Also track attached components
    local attached = weapon.metadata.components or {}
    
    -- Scan inventory for components
    if inventory then
        for slot, item in pairs(inventory) do
             -- Check if item is a component and fits weapon
             local itemDef = Items[item.name]
             if itemDef and itemDef.client and itemDef.client.component then
                 for _, compHash in ipairs(itemDef.client.component) do
                     if DoesWeaponTakeWeaponComponent(weaponHash, compHash) then
                         table.insert(compatibleItems, {
                             label = item.label,
                             name = item.name,
                             slot = slot,
                             hash = compHash,
                             count = item.count
                         })
                         break -- Found compatibility
                     end
                 end
             end
        end
    end

    -- Add "Attached" section
    table.insert(options, { title = 'Attached', disabled = true })
    if #attached == 0 then
        table.insert(options, { title = 'None', disabled = true })
    else
        for i, compName in ipairs(attached) do
            local itemDef = Items[compName]
            local label = itemDef and itemDef.label or compName
            table.insert(options, {
                title = label,
                description = 'Click to remove',
                onSelect = function()
                    TriggerServerEvent('ox_inventory:updateWeapon', 'component', {
                        slot = weapon.slot,
                        component = compName
                    })
                    -- Re-open menu after action (optional, might need delay)
                    SetTimeout(200, function() openAccessoriesMenu(weapon.slot) end)
                end
            })
        end
    end

    -- Add "Available" section
    table.insert(options, { title = 'Available in Inventory', disabled = true })
    if #compatibleItems == 0 then
         table.insert(options, { title = 'None', disabled = true })
    else
        for _, comp in ipairs(compatibleItems) do
             table.insert(options, {
                 title = comp.label,
                 description = 'Click to install',
                 onSelect = function()
                      -- Must pass slot as string to trigger ADD logic
                      TriggerServerEvent('ox_inventory:updateWeapon', 'component', tostring(comp.slot), weapon.slot)
                      -- Re-open menu after action
                      SetTimeout(200, function() openAccessoriesMenu(weapon.slot) end)
                 end
             })
        end
    end

    lib.registerContext({
        id = 'weapon_accessories_menu',
        title = weapon.label or 'Weapon',
        options = options,
        onExit = function()
            -- Optional: Re-open inventory? User probably wants to go back to game.
        end
    })
    lib.showContext('weapon_accessories_menu')
end

RegisterNetEvent('ox_inventory:openAccessoriesMenu', openAccessoriesMenu)
RegisterCommand('accessories', openAccessoriesMenu)
RegisterKeyMapping('accessories', 'Open Weapon Accessories', 'keyboard', 'Z')

return Weapon
