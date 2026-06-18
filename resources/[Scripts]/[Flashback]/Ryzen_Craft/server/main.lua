--[[
    Ryzen Craft - Server
    Gestion des crafts côté serveur (QBX + ox_inventory)
]]

local ox_inventory = exports.ox_inventory

-- ═══════════════════════════════════════════════════════════════════════════
-- UTILITAIRES
-- ═══════════════════════════════════════════════════════════════════════════

-- Récupérer les items requis depuis la nouvelle structure
local function GetRequiredItems(recipe)
    local items = {}
    
    if recipe.requirements then
        for _, req in ipairs(recipe.requirements) do
            if req.item and req.quantity then
                items[req.item] = req.quantity
            end
        end
    end
    
    return items
end

-- Vérifier si le joueur a tous les items requis
local function HasRequiredItems(source, recipe)
    local required = GetRequiredItems(recipe)
    local missing = {}
    
    for item, quantity in pairs(required) do
        local count = ox_inventory:GetItemCount(source, item) or 0
        if count < quantity then
            table.insert(missing, ('%s (%d/%d)'):format(item, count, quantity))
        end
    end
    
    if #missing > 0 then
        return false, table.concat(missing, ', ')
    end
    
    return true, nil
end

-- Retirer les items requis
local function RemoveRequiredItems(source, recipe)
    local required = GetRequiredItems(recipe)
    
    for item, quantity in pairs(required) do
        ox_inventory:RemoveItem(source, item, quantity)
    end
end

-- Rembourser les items (en cas d'erreur)
local function RefundItems(source, recipe)
    local required = GetRequiredItems(recipe)
    
    for item, quantity in pairs(required) do
        ox_inventory:AddItem(source, item, quantity)
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- CALLBACK : VÉRIFICATION DES INGRÉDIENTS
-- ═══════════════════════════════════════════════════════════════════════════

lib.callback.register('ryzen_craft:checkIngredients', function(source, recipeKey)
    local recipe = Config.Recipes[recipeKey]
    
    if not recipe then
        return false, 'Recette introuvable'
    end
    
    -- Debug temporaire pour vérifier les items
    local required = GetRequiredItems(recipe)
    print(('[Ryzen_Craft] Vérification items pour %s (%s)'):format(recipe.label, GetPlayerName(source)))
    for item, qty in pairs(required) do
        local count = ox_inventory:GetItemCount(source, item) or 0
        print(('[Ryzen_Craft] - %s : Requis %d | Possédé %d'):format(item, qty, count))
    end
    
    local hasItems, missing = HasRequiredItems(source, recipe)
    return hasItems, missing
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- EVENT : COMPLÉTER LE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

RegisterNetEvent('ryzen_craft:completeCraft', function(recipeKey)
    local src = source
    local recipe = Config.Recipes[recipeKey]
    
    if not recipe then
        print(('[Ryzen_Craft] Joueur %s a tenté un craft invalide: %s'):format(GetPlayerName(src), recipeKey))
        return
    end
    
    -- Vérifier la proximité d'une table
    local playerPed = GetPlayerPed(src)
    local playerCoords = GetEntityCoords(playerPed)
    local nearTable = false
    
    for _, loc in ipairs(Config.Locations) do
        if #(playerCoords - loc.coords) < 5.0 then
            nearTable = true
            break
        end
    end
    
    if not nearTable then
        print(('[Ryzen_Craft] Joueur %s trop loin de la table de craft'):format(GetPlayerName(src)))
        return
    end
    
    -- Vérifier les items une dernière fois
    local hasItems, missing = HasRequiredItems(src, recipe)
    
    if not hasItems then
        lib.notify(src, {
            title = 'Craft impossible',
            description = 'Items manquants: ' .. (missing or 'Inconnu'),
            type = 'error',
        })
        return
    end
    
    -- Retirer les items
    RemoveRequiredItems(src, recipe)
    
    -- Donner l'arme
    local weaponItem = recipe.weaponGive or recipeKey
    local success = ox_inventory:AddItem(src, weaponItem, 1)
    
    if success then
        lib.notify(src, {
            title = 'Craft réussi',
            description = recipe.label .. ' assemblé !',
            type = 'success',
            icon = 'hammer',
        })
        
        if Config.Debug then
            print(('[Ryzen_Craft] %s a crafté: %s'):format(GetPlayerName(src), recipe.label))
        end
    else
        -- Inventaire plein : rembourser
        RefundItems(src, recipe)
        
        lib.notify(src, {
            title = 'Inventaire plein',
            description = 'Impossible de recevoir l\'arme',
            type = 'error',
        })
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- COMMANDE DEBUG (Admin only)
-- ═══════════════════════════════════════════════════════════════════════════

if Config.Debug then
    RegisterCommand('debugcraft', function(source)
        local src = source
        if src <= 0 then return end
        
        -- Vérifier si admin
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
        
        -- Donner tous les items de craft
        for _, recipe in pairs(Config.Recipes) do
            local required = GetRequiredItems(recipe)
            for item, quantity in pairs(required) do
                ox_inventory:AddItem(src, item, quantity)
            end
        end
        
        lib.notify(src, {
            title = 'Debug Craft',
            description = 'Tous les items de craft ajoutés',
            type = 'success',
        })
    end, true) -- restricted = true (admin only)
end
