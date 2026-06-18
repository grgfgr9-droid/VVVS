ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent("Kazuya:client:BuyClothes")
AddEventHandler("Kazuya:client:BuyClothes", function()
    local ped = PlayerPedId()

    local clothes = {
        Mask = {drawable = GetPedDrawableVariation(ped, 1), texture = GetPedTextureVariation(ped, 1)},
        Hair = {drawable = GetPedDrawableVariation(ped, 2), texture = GetPedTextureVariation(ped, 2)},
        Arms = {drawable = GetPedDrawableVariation(ped, 3), texture = GetPedTextureVariation(ped, 3)},
        Pants = {drawable = GetPedDrawableVariation(ped, 4), texture = GetPedTextureVariation(ped, 4)},
        Bag = {drawable = GetPedDrawableVariation(ped, 5), texture = GetPedTextureVariation(ped, 5)},
        Shoes = {drawable = GetPedDrawableVariation(ped, 6), texture = GetPedTextureVariation(ped, 6)},
        Accessories = {drawable = GetPedDrawableVariation(ped, 7), texture = GetPedTextureVariation(ped, 7)},
        Undershirt = {drawable = GetPedDrawableVariation(ped, 8), texture = GetPedTextureVariation(ped, 8)},
        Armor = {drawable = GetPedDrawableVariation(ped, 9), texture = GetPedTextureVariation(ped, 9)},
        Decals = {drawable = GetPedDrawableVariation(ped, 10), texture = GetPedTextureVariation(ped, 10)},
        Torso = {drawable = GetPedDrawableVariation(ped, 11), texture = GetPedTextureVariation(ped, 11)},
        Props = {
            Hat = { drawable = GetPedPropIndex(ped, 0), texture = GetPedPropTextureIndex(ped, 0) },
            Glasses = { drawable = GetPedPropIndex(ped, 1), texture = GetPedPropTextureIndex(ped, 1) },
            Ears = { drawable = GetPedPropIndex(ped, 2), texture = GetPedPropTextureIndex(ped, 2) },
            Watch = { drawable = GetPedPropIndex(ped, 6), texture = GetPedPropTextureIndex(ped, 6) },
            Bracelet = { drawable = GetPedPropIndex(ped, 7), texture = GetPedPropTextureIndex(ped, 7) },
        },
    }

    TriggerServerEvent('Kazuya:server:BuyClothes', clothes)
    ESX.ShowNotification("🎽 Tenue achetée avec succès !")
end)

RegisterCommand("tenue", function()
    TriggerEvent("Kazuya:client:BuyClothes")
end)

exports('clearSkin', clearSkin)

RegisterCommand("clearskin", function()
    local ped = PlayerPedId()

    -- Enlever le torse
    SetPedComponentVariation(ped, 11, 15, 0, 0) -- Torso
    -- Enlever le t-shirt
    SetPedComponentVariation(ped, 8, 15, 0, 0)  -- Undershirt
    -- Enlever les bras
    SetPedComponentVariation(ped, 3, 15, 0, 0)  -- Arms
    -- Enlever pantalon
    SetPedComponentVariation(ped, 4, 14, 0, 0)  -- Legs
    -- Enlever chaussures
    SetPedComponentVariation(ped, 6, 34, 0, 0)  -- Shoes
    -- Enlever accessoires
    SetPedComponentVariation(ped, 7, 0, 0, 0)   -- Accessories
    -- Enlever decals
    SetPedComponentVariation(ped, 10, 0, 0, 0)  -- Decals

    -- Enlever chapeau/masque/lunettes
    ClearPedProp(ped, 0) -- Hats
    ClearPedProp(ped, 1) -- Glasses
    ClearPedProp(ped, 2) -- Ears
    ClearPedProp(ped, 6) -- Watches
    ClearPedProp(ped, 7) -- Bracelets

    -- Petite notif native
    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName("👕 Vous avez retiré tous vos vêtements !")
    EndTextCommandThefeedPostTicker(false, false)
end, false)

-- Export pour appliquer les items de vêtements individuels
exports('applyClothingItem', function(data, slot)
    local ped = PlayerPedId()
    local metadata = slot.metadata
    
    if not metadata or not metadata.drawable then
        ESX.ShowNotification("❌ Item de vêtement invalide")
        return
    end

    -- Map des items vers les composants GTA
    local itemToComponent = {
        cloth_mask = 1,
        cloth_hair = 2,
        cloth_arms = 3,
        cloth_pants = 4,
        cloth_bag = 5,
        cloth_shoes = 6,
        cloth_accessories = 7,
        cloth_undershirt = 8,
        cloth_armor = 9,
        cloth_decals = 10,
        cloth_torso = 11,
    }

    -- Map des props
    local itemToProp = {
        prop_hat = 0,
        prop_glasses = 1,
        prop_ears = 2,
        prop_watch = 6,
        prop_bracelet = 7,
    }

    local itemName = slot.name
    local componentId = itemToComponent[itemName]
    local propId = itemToProp[itemName]

    if componentId then
        -- Appliquer composant de vêtement
        SetPedComponentVariation(ped, componentId, metadata.drawable or 0, metadata.texture or 0, 0)
        ESX.ShowNotification("👕 " .. (slot.label or itemName) .. " équipé(e)")
    elseif propId ~= nil then
        -- Appliquer prop (accessoire)
        if metadata.drawable and metadata.drawable >= 0 then
            SetPedPropIndex(ped, propId, metadata.drawable, metadata.texture or 0, true)
        else
            ClearPedProp(ped, propId)
        end
        ESX.ShowNotification("🎩 " .. (slot.label or itemName) .. " équipé(e)")
    else
        ESX.ShowNotification("❌ Type d'item non reconnu: " .. itemName)
        return
    end

    -- Sauvegarder l'apparence (optionnel, selon votre système)
    TriggerEvent('rcore_clothing:saveCurrentSkin')
end)