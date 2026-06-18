ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('Kazuya:server:BuyClothes')
AddEventHandler('Kazuya:server:BuyClothes', function(clothes, outfitName)
    exports.ox_inventory:AddItem(source, "cloth_outfit", 1, clothes)
end)

-- Décomposer une tenue en items individuels dans l'inventaire
RegisterNetEvent('Kazuya:server:OutfitToItems')
AddEventHandler('Kazuya:server:OutfitToItems', function(clothes)
    local src = source
    if type(clothes) ~= 'table' then return end

    local function addItem(name, meta)
        if not meta then return end
        -- drawable >= 0 signifie un composant valide; pour certains props l'index peut être -1 (rien)
        if (meta.drawable ~= nil and meta.drawable >= 0) or (meta.texture ~= nil) then
            exports.ox_inventory:AddItem(src, name, 1, meta)
        end
    end

    -- Composants de tenue
    addItem('mask', clothes.Mask)
    addItem('hat', clothes.Hair)
    addItem('gloves', clothes.Arms)
    addItem('jacket', clothes.Torso)
    addItem('pants', clothes.Pants)
    addItem('bag', clothes.Bag)
    addItem('shoes', clothes.Shoes)
    addItem('cloth_accessories', clothes.Accessories)
    addItem('undershirt', clothes.Undershirt)
    addItem('bodyarmor', clothes.Armor)
    addItem('cloth_decals', clothes.Decals)

    -- Props (accessoires attachés)
    if clothes.Props then
        addItem('prop_hat', clothes.Props.Hat)
        addItem('prop_glasses', clothes.Props.Glasses)
        addItem('prop_ears', clothes.Props.Ears)
        addItem('watch', clothes.Props.Watch)
        addItem('prop_bracelet', clothes.Props.Bracelet)
    end
end)

