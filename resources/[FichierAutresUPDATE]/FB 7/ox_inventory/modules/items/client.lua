if not lib then return end

local Items = require 'modules.items.shared' --[[@as table<string, OxClientItem>]]

local function sendDisplayMetadata(data)
    SendNUIMessage({
		action = 'displayMetadata',
		data = data
	})
end

--- use array of single key value pairs to dictate order
---@param metadata string | table<string, string> | table<string, string>[]
---@param value? string
local function displayMetadata(metadata, value)
	local data = {}

	if type(metadata) == 'string' then
        if not value then return end

        data = { { metadata = metadata, value = value } }
	elseif table.type(metadata) == 'array' then
		for i = 1, #metadata do
			for k, v in pairs(metadata[i]) do
				data[i] = {
					metadata = k,
					value = v,
				}
			end
		end
	else
		for k, v in pairs(metadata) do
			data[#data + 1] = {
				metadata = k,
				value = v,
			}
		end
	end

    if client.uiLoaded then
        return sendDisplayMetadata(data)
    end

    CreateThread(function()
        repeat Wait(100) until client.uiLoaded

        sendDisplayMetadata(data)
    end)
end

exports('displayMetadata', displayMetadata)

---@param _ table?
---@param name string?
---@return table?
local function getItem(_, name)
    if not name then return Items end

	if type(name) ~= 'string' then return end

    name = name:lower()

    if name:sub(0, 7) == 'weapon_' then
        name = name:upper()
    end

    return Items[name]
end

setmetatable(Items --[[@as table]], {
	__call = getItem
})

---@cast Items +fun(itemName: string): OxClientItem
---@cast Items +fun(): table<string, OxClientItem>

local function Item(name, cb)
	local item = Items[name]
	if item then
		if not item.client?.export and not item.client?.event then
			item.effect = cb
		end
	end
end

local ox_inventory = exports[shared.resource]
-----------------------------------------------------------------------------------------------
-- Clientside item use functions
-----------------------------------------------------------------------------------------------

Item('bandage', function(data, slot)
	local maxHealth = GetEntityMaxHealth(cache.ped)
	local health = GetEntityHealth(cache.ped)
	ox_inventory:useItem(data, function(data)
		if data then
			SetEntityHealth(cache.ped, math.min(maxHealth, math.floor(health + maxHealth / 16)))
			lib.notify({ description = 'You feel better already' })
		end
	end)
end)



Item('armour', function(data, slot)
    if GetPedArmour(cache.ped) < 100 then
        ox_inventory:useItem(data, function(data)
            if data then
                -- Donne l'armure
                SetPlayerMaxArmour(PlayerId(), 100)
                SetPedArmour(cache.ped, 100)

                local ped = cache.ped
                local drawable = 111
                local texture = 0

                -- Vérifie si le composant 111 est valide pour ce ped (ex: femme)
                if not IsPedComponentVariationValid(ped, 9, drawable, texture) then
                    -- Essaye de trouver une alternative valide
                    local alts = {15, 11, 12, 10, 1}
                    local found = false
                    for _, d in ipairs(alts) do
                        if IsPedComponentVariationValid(ped, 9, d, texture) then
                            drawable = d
                            found = true
                            break
                        end
                    end
                    if not found then
                        print("Attention: Aucun drawable de gilet valide trouvé pour ce ped.")
                    end
                end

                -- Ajoute le gilet pare-balles dans le slot 37 via le serveur
                TriggerServerEvent('ox_inventory:equipArmour', drawable, texture)

                -- Ajoute le gilet pare-balles (visuel instantané)
                SetPedComponentVariation(ped, 9, drawable, texture, 0)

                -- Petite animation / feedback
                RequestAnimDict("clothingtie")
                while not HasAnimDictLoaded("clothingtie") do
                    Wait(10)
                end
                TaskPlayAnim(ped, "clothingtie", "try_tie_positive_a", 8.0, -8.0, 2000, 0, 0, false, false, false)

                -- Notif native
                BeginTextCommandThefeedPost("STRING")
                AddTextComponentSubstringPlayerName("🛡️ Vous avez équipé un gilet pare-balles.")
                EndTextCommandThefeedPostTicker(false, false)
            end
        end)
    end
end)

client.parachute = false
Item('parachute', function(data, slot)
	if not client.parachute then
		ox_inventory:useItem(data, function(data)
			if data then
				local chute = `GADGET_PARACHUTE`
				SetPlayerParachuteTintIndex(PlayerData.id, -1)
				GiveWeaponToPed(cache.ped, chute, 0, true, false)
				SetPedGadget(cache.ped, chute, true)
				lib.requestModel(1269906701)
				client.parachute = {CreateParachuteBagObject(cache.ped, true, true), slot?.metadata?.type or -1}
				if slot.metadata.type then
					SetPlayerParachuteTintIndex(PlayerData.id, slot.metadata.type)
				end
			end
		end)
	end
end)

Item('clothing', function(data, slot)
	local metadata = slot.metadata

	if not metadata.drawable then return print('Clothing is missing drawable in metadata') end
	if not metadata.texture then return print('Clothing is missing texture in metadata') end

	if metadata.prop then
		if not SetPedPreloadPropData(cache.ped, metadata.prop, metadata.drawable, metadata.texture) then
			return print('Clothing has invalid prop for this ped')
		end
	elseif metadata.component then
		if not IsPedComponentVariationValid(cache.ped, metadata.component, metadata.drawable, metadata.texture) then
			return print('Clothing has invalid component for this ped')
		end
	else
		return print('Clothing is missing prop/component id in metadata')
	end

	ox_inventory:useItem(data, function(data)
		if data then
			metadata = data.metadata

			if metadata.prop then
				local prop = GetPedPropIndex(cache.ped, metadata.prop)
				local texture = GetPedPropTextureIndex(cache.ped, metadata.prop)

				if metadata.drawable == prop and metadata.texture == texture then
					return ClearPedProp(cache.ped, metadata.prop)
				end

				-- { prop = 0, drawable = 2, texture = 1 } = grey beanie
				SetPedPropIndex(cache.ped, metadata.prop, metadata.drawable, metadata.texture, false);
			elseif metadata.component then
				local drawable = GetPedDrawableVariation(cache.ped, metadata.component)
				local texture = GetPedTextureVariation(cache.ped, metadata.component)

				if metadata.drawable == drawable and metadata.texture == texture then
					return -- item matches (setup defaults so we can strip?)
				end

				-- { component = 4, drawable = 4, texture = 1 } = jeans w/ belt
				SetPedComponentVariation(cache.ped, metadata.component, metadata.drawable, metadata.texture, 0);
			end
		end
	end)
end)

local function equipClothItem(data, slot)
    local metadata = slot.metadata
    if not metadata.drawable then return end
    if not metadata.texture then return end
    if metadata.prop then
        if not SetPedPreloadPropData(cache.ped, metadata.prop, metadata.drawable, metadata.texture) then
            return
        end
    elseif metadata.component then
        if not IsPedComponentVariationValid(cache.ped, metadata.component, metadata.drawable, metadata.texture) then
            return
        end
    else
        return
    end
    ox_inventory:useItem(data, function(data)
        if data then
            metadata = data.metadata
            if metadata.prop then
                local prop = GetPedPropIndex(cache.ped, metadata.prop)
                local texture = GetPedPropTextureIndex(cache.ped, metadata.prop)
                if metadata.drawable == prop and metadata.texture == texture then
                    return ClearPedProp(cache.ped, metadata.prop)
                end
                SetPedPropIndex(cache.ped, metadata.prop, metadata.drawable, metadata.texture, false)
            elseif metadata.component then
                local drawable = GetPedDrawableVariation(cache.ped, metadata.component)
                local texture = GetPedTextureVariation(cache.ped, metadata.component)
                if metadata.drawable == drawable and metadata.texture == texture then
                    return
                end
                SetPedComponentVariation(cache.ped, metadata.component, metadata.drawable, metadata.texture, 0)
            end
        end
    end)
end

Item('cloth_torso', equipClothItem)
Item('cloth_tshirt', equipClothItem)
Item('cloth_arms', equipClothItem)
Item('cloth_pants', equipClothItem)
Item('cloth_shoes', equipClothItem)
Item('cloth_chain', equipClothItem)
Item('cloth_mask', equipClothItem)
Item('cloth_bags', equipClothItem)
Item('cloth_glasses', equipClothItem)
Item('cloth_watches', equipClothItem)
Item('cloth_bracelets', equipClothItem)
Item('cloth_ears', equipClothItem)
Item('cloth_helmet', equipClothItem)

Item('cloth_bproof', function(data, slot)
    equipClothItem(data, slot)
    SetPlayerMaxArmour(PlayerId(), 100)
    SetPedArmour(cache.ped, 100)
    lib.notify({ type = 'success', description = 'Gilet pare-balles équipé' })
end)

Item('visite_card', function(data, slot)
    ox_inventory:useItem(data, function(data) 
        TriggerEvent('md_visitcard:useVisitCard', data.metadata)
    end)
end)

Item('visite_empty_card', function(data, slot)
    ox_inventory:useItem(data, function(data) 
        exports["md_visitcard"]:openVisitCardCreator(true)
    end)
end)

Item('carkeys', function(data, slot)
    print('Carkeys used')
    TriggerEvent('carkeys:client:useKey', slot)
end)

local function normPart(p)
    if not p then return { drawable = 0, texture = 0 } end
    local d = p.drawable ~= nil and p.drawable or p.index ~= nil and p.index or p.d ~= nil and p.d or p[1] or 0
    local t = p.texture ~= nil and p.texture or p.t ~= nil and p.t or p[2] or 0
    return { drawable = d or 0, texture = t or 0 }
end


local function normOutfit(meta)
    local o = {}
    o.Arms = normPart(meta.Arms or meta.arms or (meta.comp3 and { drawable = meta.comp3, texture = meta.comp3_2 }))
    o.Pants = normPart(meta.Pants or meta.pants_1 or meta.pants or (meta.comp4 and { drawable = meta.comp4, texture = meta.comp4_2 }))
    o.Shoes = normPart(meta.Shoes or meta.shoes_1 or meta.shoes or (meta.comp6 and { drawable = meta.comp6, texture = meta.comp6_2 }))
    o.Accessories = normPart(meta.Accessories or meta.accessories or (meta.comp7 and { drawable = meta.comp7, texture = meta.comp7_2 }))
    o.Undershirt = normPart(meta.Undershirt or meta.tshirt_1 or meta.tshirt or (meta.comp8 and { drawable = meta.comp8, texture = meta.comp8_2 }))
    o.Decals = normPart(meta.Decals or meta.decals_1 or meta.decals or (meta.comp10 and { drawable = meta.comp10, texture = meta.comp10_2 }))
    o.Torso = normPart(meta.Torso or meta.torso_1 or meta.torso or (meta.comp11 and { drawable = meta.comp11, texture = meta.comp11_2 }))
    
    o.Mask = normPart(meta.Mask or meta.mask_1 or meta.mask or (meta.comp1 and { drawable = meta.comp1, texture = meta.comp1_2 }))
    o.Bags = normPart(meta.Bags or meta.Bag or meta.bags_1 or meta.bags or (meta.comp5 and { drawable = meta.comp5, texture = meta.comp5_2 }))
    o.Bproof = normPart(meta.Bproof or meta.Armor or meta.bproof_1 or meta.bproof or (meta.comp9 and { drawable = meta.comp9, texture = meta.comp9_2 }))
    
    local helmet = meta.Helmet or (meta.Props and meta.Props.Hat) or meta.helmet or meta.helmet_1 or (meta.prop0 and { drawable = meta.prop0, texture = meta.prop0_2 })
    o.Helmet = helmet and normPart(helmet)

    local glasses = meta.Glasses or (meta.Props and meta.Props.Glasses) or meta.glasses_1 or (meta.prop1 and { drawable = meta.prop1, texture = meta.prop1_2 })
    o.Glasses = glasses and normPart(glasses)

    local ears = meta.Ears or (meta.Props and meta.Props.Ears) or meta.ears_1 or (meta.prop2 and { drawable = meta.prop2, texture = meta.prop2_2 })
    o.Ears = ears and normPart(ears)

    local watches = meta.Watches or (meta.Props and meta.Props.Watch) or meta.watches_1 or (meta.prop6 and { drawable = meta.prop6, texture = meta.prop6_2 })
    o.Watches = watches and normPart(watches)

    local bracelets = meta.Bracelets or (meta.Props and meta.Props.Bracelet) or meta.bracelets_1 or (meta.prop7 and { drawable = meta.prop7, texture = meta.prop7_2 })
    o.Bracelets = bracelets and normPart(bracelets)
    
    return o
end

Item('cloth_outfit', function(data, slot)
    ox_inventory:useItem(data, function(data)
        local ped = PlayerPedId()
        local clothes = normOutfit(data.metadata or {})

        local animDict = "clothingtie"
		local animName = "try_tie_neutral_b"
		RequestAnimDict(animDict)
		while not HasAnimDictLoaded(animDict) do
			Wait(10)
		end
		TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 2000, 0, 0, false, false, false)

		if GetResourceState('rprogress') == 'started' then
			exports.rprogress:Start(' ', 750)
		else
			Wait(750)
		end

		SetPedComponentVariation(ped, 3, clothes.Arms.drawable, clothes.Arms.texture, 0)
        SetPedComponentVariation(ped, 4, clothes.Pants.drawable, clothes.Pants.texture, 0)
        SetPedComponentVariation(ped, 6, clothes.Shoes.drawable, clothes.Shoes.texture, 0)
        SetPedComponentVariation(ped, 7, clothes.Accessories.drawable, clothes.Accessories.texture, 0)
        SetPedComponentVariation(ped, 8, clothes.Undershirt.drawable, clothes.Undershirt.texture, 0)
        SetPedComponentVariation(ped, 10, clothes.Decals.drawable, clothes.Decals.texture, 0)
        SetPedComponentVariation(ped, 11, clothes.Torso.drawable, clothes.Torso.texture, 0)
        
        if clothes.Mask then
            SetPedComponentVariation(ped, 1, clothes.Mask.drawable, clothes.Mask.texture, 0)
        end
        if clothes.Bags then
            SetPedComponentVariation(ped, 5, clothes.Bags.drawable, clothes.Bags.texture, 0)
        end
        if clothes.Bproof then
            SetPedComponentVariation(ped, 9, clothes.Bproof.drawable, clothes.Bproof.texture, 0)
        end

        if clothes.Helmet then
            if clothes.Helmet.drawable ~= -1 then
                SetPedPropIndex(ped, 0, clothes.Helmet.drawable, clothes.Helmet.texture, true)
            else
                ClearPedProp(ped, 0)
            end
        end

        if clothes.Glasses then
            if clothes.Glasses.drawable ~= -1 then
                SetPedPropIndex(ped, 1, clothes.Glasses.drawable, clothes.Glasses.texture, true)
            else
                ClearPedProp(ped, 1)
            end
        end

        if clothes.Ears then
            if clothes.Ears.drawable ~= -1 then
                SetPedPropIndex(ped, 2, clothes.Ears.drawable, clothes.Ears.texture, true)
            else
                ClearPedProp(ped, 2)
            end
        end

        if clothes.Watches then
            if clothes.Watches.drawable ~= -1 then
                SetPedPropIndex(ped, 6, clothes.Watches.drawable, clothes.Watches.texture, true)
            else
                ClearPedProp(ped, 6)
            end
        end

        if clothes.Bracelets then
            if clothes.Bracelets.drawable ~= -1 then
                SetPedPropIndex(ped, 7, clothes.Bracelets.drawable, clothes.Bracelets.texture, true)
            else
                ClearPedProp(ped, 7)
            end
        end
        


        ClearPedTasks(ped)
        lib.callback.await('ox_inventory:applyOutfitSlots', false, clothes)
        TriggerEvent('ox_inventory:saveCurrentSkin')
    end)
end)

Item('cloth', function(data, slot)
    ox_inventory:useItem(data, function(data)
        local ped = PlayerPedId()
        local clothes = normOutfit(data.metadata or {})

        local animDict = "clothingtie"
        local animName = "try_tie_neutral_b"
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(10)
        end
        TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 2000, 0, 0, false, false, false)
        
        if GetResourceState('rprogress') == 'started' then
            exports.rprogress:Start(' ', 750)
        else
            Wait(750)
        end
        
        SetPedComponentVariation(ped, 3, clothes.Arms.drawable, clothes.Arms.texture, 0)
        SetPedComponentVariation(ped, 4, clothes.Pants.drawable, clothes.Pants.texture, 0)
        SetPedComponentVariation(ped, 6, clothes.Shoes.drawable, clothes.Shoes.texture, 0)
        SetPedComponentVariation(ped, 7, clothes.Accessories.drawable, clothes.Accessories.texture, 0)
        SetPedComponentVariation(ped, 8, clothes.Undershirt.drawable, clothes.Undershirt.texture, 0)
        SetPedComponentVariation(ped, 10, clothes.Decals.drawable, clothes.Decals.texture, 0)
        SetPedComponentVariation(ped, 11, clothes.Torso.drawable, clothes.Torso.texture, 0)
        
        SetPedComponentVariation(ped, 1, clothes.Mask.drawable, clothes.Mask.texture, 0)
        SetPedComponentVariation(ped, 5, clothes.Bags.drawable, clothes.Bags.texture, 0)
        SetPedComponentVariation(ped, 9, clothes.Bproof.drawable, clothes.Bproof.texture, 0)

        if clothes.Helmet then
            if clothes.Helmet.drawable ~= -1 then
                SetPedPropIndex(ped, 0, clothes.Helmet.drawable, clothes.Helmet.texture, true)
            else
                ClearPedProp(ped, 0)
            end
        end

        if clothes.Glasses then
            if clothes.Glasses.drawable ~= -1 then
                SetPedPropIndex(ped, 1, clothes.Glasses.drawable, clothes.Glasses.texture, true)
            else
                ClearPedProp(ped, 1)
            end
        end

        if clothes.Ears then
            if clothes.Ears.drawable ~= -1 then
                SetPedPropIndex(ped, 2, clothes.Ears.drawable, clothes.Ears.texture, true)
            else
                ClearPedProp(ped, 2)
            end
        end

        if clothes.Watches then
            if clothes.Watches.drawable ~= -1 then
                SetPedPropIndex(ped, 6, clothes.Watches.drawable, clothes.Watches.texture, true)
            else
                ClearPedProp(ped, 6)
            end
        end

        if clothes.Bracelets then
            if clothes.Bracelets.drawable ~= -1 then
                SetPedPropIndex(ped, 7, clothes.Bracelets.drawable, clothes.Bracelets.texture, true)
            else
                ClearPedProp(ped, 7)
            end
        end

        ClearPedTasks(ped)
        
        -- Trigger save
        lib.callback.await('ox_inventory:applyOutfitSlots', false, clothes)
        TriggerEvent('ox_inventory:saveCurrentSkin')
    end)
end)

Item('notepad', function(data, slot)
    ox_inventory:useItem(data, function(data)

        local text = (data.metadata and data.metadata.text) and data.metadata.text or " "

        TriggerServerEvent('removeUsedNotepad', slot, data.metadata)

        TriggerEvent('nui:fb_notepad:open', text, false)
    end)
end)
-----------------------------------------------------------------------------------------------
exports('vineEffect', function(slot, item)
    local playerPed = PlayerPedId()

    -- Effet visuel alcoolisé
    SetTimecycleModifier("spectator5")
    SetPedMotionBlur(playerPed, true)
    SetPedIsDrunk(playerPed, true)
    ShakeGameplayCam("DRUNK_SHAKE", 1.0)

    -- Durée de l’effet (ex : 60 sec)
    CreateThread(function()
        Wait(60000)
        ClearTimecycleModifier()
        SetPedMotionBlur(playerPed, false)
        SetPedIsDrunk(playerPed, false)
        ShakeGameplayCam("DRUNK_SHAKE", 0.0)
    end)
end)

RegisterNetEvent('ox_inventory:saveCurrentSkin', function()
    if GetResourceState('illenium-appearance') == 'started' then
        Wait(100) -- Ensure variations are applied
        local appearance = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
        TriggerServerEvent('illenium-appearance:server:saveAppearance', appearance)
    end
end)

exports('Items', function(item) return getItem(nil, item) end)
exports('ItemList', function(item) return getItem(nil, item) end)


local function useAmmoBox(data, slot)
    local animDict = 'mp_arresting'
    local animName = 'a_uncuff'
    lib.requestAnimDict(animDict)
    TaskPlayAnim(cache.ped, animDict, animName, 8.0, -8.0, 3000, 49, 0, false, false, false)

    if GetResourceState('rprogress') == 'started' then
        exports.rprogress:Start('Vous ouvrez une boite de munition...', 3000)
    else
        lib.progressBar({
            duration = 3000,
            label = 'Vous ouvrez une boite de munition...',
            useWhileDead = false,
            canCancel = true,
        })
    end

    ClearPedTasks(cache.ped)

    ox_inventory:useItem(data, function(data)
    end)
end


local isUsingCarokit = false

Item('carokit', function(data, slot)
    local playerPed = PlayerPedId()
    local vehicle
    if not IsPedInAnyVehicle(playerPed, false) then
		ESX.ShowNotification("~r~Vous n'êtes pas dans un véhicule !")
        return false
    end

    vehicle = GetVehiclePedIsIn(playerPed, false)
    local vehiclePos = GetEntityCoords(vehicle)
    isUsingCarokit = true
    CreateThread(function()
        while isUsingCarokit do
            Wait(1000)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(vehiclePos - playerPos)
            
            if distance > 10.0 then
                isUsingCarokit = false
                exports.rprogress:Stop()
				ESX.ShowNotification("~r~Vous êtes trop loin !")
                break
            end
        end
    end)
    exports.rprogress:Start(" ", 90000)
    if isUsingCarokit then
        SetVehicleDeformationFixed(vehicle)
        SetVehicleFixed(vehicle)
        local engineHealth = GetVehicleEngineHealth(vehicle)
        SetVehicleEngineHealth(vehicle, engineHealth)
        isUsingCarokit = false
		ESX.ShowNotification("~r~Véhicule réparé avec succès !")
        
        return true
    end
    
    return false
end)

Item('cleaning_goods', function(data, slot)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    if not vehicle then
        vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
    end
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité !")
        return false
    end

    local isUsing = true
    local vehiclePos = GetEntityCoords(vehicle)

    CreateThread(function()
        while isUsing do
            Wait(1000)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(vehiclePos - playerPos)
            
            if distance > 10.0 then
                isUsing = false
                exports.rprogress:Stop()
                ESX.ShowNotification("~r~Vous êtes trop loin !")
                break
            end
        end
    end)

    exports.rprogress:Start(" ", 80000)

    if isUsing then
        SetVehicleDirtLevel(vehicle, 0.0)
        WashDecalsFromVehicle(vehicle, 1.0)
        ESX.ShowNotification("~g~Véhicule nettoyé avec succès !")
        return true
    end
    return false
end)

Item('advrepairkit', function(data, slot)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if not vehicle then
        vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
    end
    
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité !")
        return false
    end

    local isUsing = true
    local vehiclePos = GetEntityCoords(vehicle)

    CreateThread(function()
        while isUsing do
            Wait(1000)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(vehiclePos - playerPos)
            
            if distance > 10.0 then
                isUsing = false
                exports.rprogress:Stop()
                ESX.ShowNotification("~r~Vous êtes trop loin !")
                break
            end
        end
    end)
    exports.rprogress:Start(" ", 80000)
    if isUsing then
        local engineHealth = GetVehicleEngineHealth(vehicle)
        SetVehicleEngineHealth(vehicle, 1000.0)
        local body = GetVehicleBodyHealth(vehicle)
        SetVehicleBodyHealth(vehicle, body)
        ESX.ShowNotification("~g~Moteur réparé avec succès !")
        return true
    end
    return false
end)

Item('repair_toolkit', function(data, slot)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if not vehicle then
        vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
    end
    
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité !")
        return false
    end

    local isUsing = true
    local vehiclePos = GetEntityCoords(vehicle)

    CreateThread(function()
        while isUsing do
            Wait(1000)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(vehiclePos - playerPos)
            
            if distance > 10.0 then
                isUsing = false
                exports.rprogress:Stop()
                ESX.ShowNotification("~r~Vous êtes trop loin !")
                break
            end
        end
    end)
    exports.rprogress:Start(" ", 80000)
    if isUsing then
        local engineHealth = GetVehicleEngineHealth(vehicle)
        SetVehicleEngineHealth(vehicle, 1000.0)
        local body = GetVehicleBodyHealth(vehicle)
        SetVehicleBodyHealth(vehicle, body)
        ESX.ShowNotification("~g~Moteur réparé avec succès !")
        return true
    end
    return false
end)

Item('repair_toolkit', function(data, slot)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if not vehicle then
        vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
    end
    
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité !")
        return false
    end

    local isUsing = true
    local vehiclePos = GetEntityCoords(vehicle)

    CreateThread(function()
        while isUsing do
            Wait(1000)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(vehiclePos - playerPos)
            
            if distance > 10.0 then
                isUsing = false
                exports.rprogress:Stop()
                ESX.ShowNotification("~r~Vous êtes trop loin !")
                break
            end
        end
    end)
    exports.rprogress:Start("", 80000)
    if isUsing then
        SetVehicleDeformationFixed(vehicle) 
        SetVehicleFixed(vehicle)            
        ESX.ShowNotification("~g~Carrosserie réparée avec succès !")
        return true
    end
    return false
end)

Item('ammo_rifle_box', useAmmoBox)
Item('ammo_pistol_box', useAmmoBox)
Item('ammo_smg_box', useAmmoBox)
Item('ammo_shotgun_box', useAmmoBox)

return Items
