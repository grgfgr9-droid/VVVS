-- okokCrafting Server Script
-- Système de crafting pour FiveM - Côté serveur

local framework, ESX
local resourceName, craftingData, oxInventory
local noSession = {}

-- Initialisation ESX
framework = Config.Framework
local frameworkExports = _G.exports[framework]
ESX = frameworkExports.getSharedObject(frameworkExports)

-- Variables globales
resourceName = ""
craftingData = {}
oxInventory = _G.exports.ox_inventory

-- Fonction pour charger les données de crafting depuis le fichier JSON
function LoadCraftingData()
    local data = LoadResourceFile(GetCurrentResourceName(), "crafts.json")
    if data then
        local decoded = json.decode(data)
        if decoded then
            return decoded
        end
    end
    return {}
end

-- Fonction pour normaliser les ingrédients
function NormalizeIngredients(ingredients, fallback)
    local normalized = {}
    
    if type(ingredients) == "table" then
        for _, ingredient in ipairs(ingredients) do
            if type(ingredient) == "table" then
                if ingredient.item then
                    table.insert(normalized, {
                        ingredient.item,
                        ingredient.quantity or ingredient.count or ingredient.amount or ingredient[2] or 1,
                        ingredient.remove ~= false
                    })
                else
                    table.insert(normalized, {
                        ingredient[1],
                        ingredient[2] or 1,
                        ingredient[3] ~= false
                    })
                end
            end
        end
    end
    
    if #normalized == 0 and type(fallback) == "table" then
        for _, ingredient in ipairs(fallback) do
            if type(ingredient) == "table" then
                table.insert(normalized, {
                    ingredient[1],
                    ingredient[2] or 1,
                    ingredient[3] ~= false
                })
            end
        end
    end
    
    return normalized
end

-- Fonction pour normaliser un craft
function NormalizeCraft(craft, fallback)
    local normalized = {}
    
    normalized.item = craft.item
    normalized.label = craft.label or (fallback and fallback.label) or craft.item
    normalized.amount = craft.quantity or craft.amount or (fallback and fallback.amount) or 1
    normalized.time = craft.time or (fallback and fallback.time) or 80
    normalized.successCraftPercentage = craft.successRate or craft.successCraftPercentage or (fallback and fallback.successCraftPercentage) or 100
    normalized.hideSuccessRate = craft.hideSuccessRate
    normalized.isItem = craft.isItem ~= nil and craft.isItem or (fallback and fallback.isItem) or true
    normalized.recipe = {}
    normalized.job = craft.job or (fallback and fallback.job) or {""}
    normalized.personalDailyLimit = craft.personalDailyLimit or (fallback and fallback.personalDailyLimit)
    normalized.globalDailyLimit = craft.globalDailyLimit or (fallback and fallback.globalDailyLimit)
    normalized.personalWeeklyLimit = craft.personalWeeklyLimit or (fallback and fallback.personalWeeklyLimit)
    normalized.globalWeeklyLimit = craft.globalWeeklyLimit or (fallback and fallback.globalWeeklyLimit)
    
    if normalized.hideSuccessRate == nil then
        normalized.hideSuccessRate = (fallback and fallback.hideSuccessRate) or false
    end
    
    normalized.recipe = NormalizeIngredients(craft.ingredients or craft.recipe, fallback and fallback.recipe)
    
    return normalized
end

-- Fonction pour vérifier si un joueur a les ingrédients nécessaires
function HasRequiredItems(source, recipe)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    for _, ingredient in ipairs(recipe) do
        local itemName = ingredient[1]
        local requiredAmount = ingredient[2]
        
        if oxInventory then
            local count = oxInventory:GetItem(source, itemName).count
            if count < requiredAmount then
                return false
            end
        else
            local item = xPlayer.getInventoryItem(itemName)
            if item.count < requiredAmount then
                return false
            end
        end
    end
    
    return true
end

-- Fonction pour retirer les ingrédients de l'inventaire
function RemoveIngredients(source, recipe)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    for _, ingredient in ipairs(recipe) do
        local itemName = ingredient[1]
        local amount = ingredient[2]
        
        if ingredient[3] ~= false then -- Ne retirer que si remove n'est pas false
            if oxInventory then
                oxInventory:RemoveItem(source, itemName, amount)
            else
                xPlayer.removeInventoryItem(itemName, amount)
            end
        end
    end
    
    return true
end

-- Fonction pour donner l'item crafté au joueur
function GiveCraftedItem(source, craft)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    if craft.isItem then
        if oxInventory then
            return oxInventory:AddItem(source, craft.item, craft.amount)
        else
            xPlayer.addInventoryItem(craft.item, craft.amount)
            return true
        end
    else
        -- Pour les armes ou autres
        if oxInventory then
            return oxInventory:AddItem(source, craft.item, 1)
        else
            xPlayer.addWeapon(craft.item, craft.amount)
            return true
        end
    end
end

-- Fonction pour vérifier les limites de crafting
function CheckCraftingLimits(source, craft)
    -- Implémentation des limites quotidiennes/hebdomadaires si nécessaire
    -- Pour l'instant, retourne true (pas de limites)
    return true
end

-- Fonction pour envoyer une notification au joueur
function NotifyPlayer(source, message, type)
    if Config.UseCustomNotification then
        TriggerClientEvent('okokCrafting:ShowNotification', source, message, type)
    else
        TriggerClientEvent('esx:showNotification', source, message)
    end
end

-- Fonction pour logger le crafting
function LogCrafting(source, craft, success)
    if Config.EnableLogging then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            local playerName = GetPlayerName(source)
            local identifier = xPlayer.identifier
            
            print(string.format("[okokCrafting] %s (%s) a essayé de crafter %s: %s", 
                playerName, identifier, craft.item, success and "SUCCÈS" or "ÉCHEC"))
        end
    end
end

-- Fonction pour envoyer un webhook Discord
function SendDiscordWebhook(source, craft, success)
    if not Config.WebhookURL or Config.WebhookURL == "" then return end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local playerName = GetPlayerName(source)
    local identifier = xPlayer.identifier
    
    local embed = {
        {
            ["title"] = "Crafting " .. (success and "Réussi" or "Échoué"),
            ["description"] = string.format("**Joueur:** %s\n**Identifier:** %s\n**Item:** %s\n**Quantité:** %d\n**Temps:** %ds", 
                playerName, identifier, craft.label or craft.item, craft.amount, craft.time),
            ["color"] = success and 65280 or 16711680, -- Vert ou Rouge
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S")
        }
    }
    
    PerformHttpRequest(Config.WebhookURL, function(errorCode, resultData, resultHeaders)
        -- Gestion des erreurs si nécessaire
    end, 'POST', json.encode({
        username = Config.BotName,
        embeds = embed
    }), {['Content-Type'] = 'application/json'})
end

-- Événement principal de crafting
RegisterServerEvent('okokCrafting:CraftItem')
AddEventHandler('okokCrafting:CraftItem', function(tableID, craftIndex)
    local source = source
    
    -- Vérifier si le joueur est en session
    if noSession[source] then
        NotifyPlayer(source, "Vous ne pouvez pas crafter actuellement", "error")
        return
    end
    
    -- Obtenir les données de la table
    local tableData = nil
    for _, table in ipairs(Config.Crafting or {}) do
        if table.tableID == tableID then
            tableData = table
            break
        end
    end
    
    if not tableData then
        NotifyPlayer(source, "Table de crafting invalide", "error")
        return
    end
    
    -- Vérifier si le craft existe
    if not tableData.crafts or not tableData.crafts[craftIndex] then
        NotifyPlayer(source, "Craft invalide", "error")
        return
    end
    
    local craft = tableData.crafts[craftIndex]
    
    -- Vérifier les permissions de job
    if tableData.job and #tableData.job > 0 then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local hasJob = false
        for _, job in ipairs(tableData.job) do
            if job == "" or job == xPlayer.job.name then
                hasJob = true
                break
            end
        end
        
        if not hasJob then
            NotifyPlayer(source, "Vous n'avez pas le métier requis", "error")
            return
        end
    end
    
    -- Vérifier les limites
    if not CheckCraftingLimits(source, craft) then
        NotifyPlayer(source, "Vous avez atteint la limite de crafting pour cet item", "error")
        return
    end
    
    -- Vérifier les ingrédients
    if not HasRequiredItems(source, craft.recipe) then
        NotifyPlayer(source, "Vous n'avez pas les ingrédients nécessaires", "error")
        return
    end
    
    -- Marquer le joueur comme en session de crafting
    noSession[source] = true
    
    -- Démarrer l'animation de crafting
    TriggerClientEvent('okokCrafting:StartCrafting', source, craft.time)
    
    -- Simuler le temps de crafting
    SetTimeout(craft.time * 1000, function()
        -- Calculer le succès
        local success = math.random(1, 100) <= craft.successCraftPercentage
        
        if success then
            -- Retirer les ingrédients
            if RemoveIngredients(source, craft.recipe) then
                -- Donner l'item crafté
                if GiveCraftedItem(source, craft) then
                    NotifyPlayer(source, string.format("Craft réussi: %s x%d", craft.label or craft.item, craft.amount), "success")
                    LogCrafting(source, craft, true)
                    SendDiscordWebhook(source, craft, true)
                else
                    -- Rembourser les ingrédients en cas d'échec d'ajout
                    for _, ingredient in ipairs(craft.recipe) do
                        if ingredient[3] ~= false then
                            if oxInventory then
                                oxInventory:AddItem(source, ingredient[1], ingredient[2])
                            else
                                local xPlayer = ESX.GetPlayerFromId(source)
                                if xPlayer then
                                    xPlayer.addInventoryItem(ingredient[1], ingredient[2])
                                end
                            end
                        end
                    end
                    NotifyPlayer(source, "Erreur: inventaire plein", "error")
                end
            end
        else
            NotifyPlayer(source, "Craft échoué", "error")
            LogCrafting(source, craft, false)
            SendDiscordWebhook(source, craft, false)
        end
        
        -- Libérer le joueur de la session de crafting
        noSession[source] = nil
    end)
end)

-- Événement pour rafraîchir les tables de crafting
RegisterServerEvent('okokCrafting:RequestRefreshCraftTables')
AddEventHandler('okokCrafting:RequestRefreshCraftTables', function()
    local source = source
    craftingData = LoadCraftingData()
    TriggerClientEvent('okokCrafting:ReceiveCraftTables', source, craftingData)
end)

-- Événement pour synchroniser les données de crafting
RegisterServerEvent('okokCrafting:SyncCraftData')
AddEventHandler('okokCrafting:SyncCraftData', function(data)
    if type(data) == "table" then
        craftingData = data
        TriggerClientEvent('okokCrafting:ReceiveCraftTables', -1, craftingData)
    end
end)

-- Événement pour rafraîchir les marqueurs
RegisterServerEvent('okokCrafting:RefreshMarkers')
AddEventHandler('okokCrafting:RefreshMarkers', function()
    TriggerClientEvent('okokCrafting:RefreshMarkers', -1)
end)

-- Initialisation au démarrage de la ressource
Citizen.CreateThread(function()
    craftingData = LoadCraftingData()
    
    -- Charger les données de crafting depuis la base de données si nécessaire
    if Config.UseDatabase then
        -- Implémentation de la base de données si nécessaire
    end
    
    print("[okokCrafting] Système de crafting initialisé avec succès")
end)

-- Nettoyage à l'arrêt de la ressource
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Nettoyage si nécessaire
        print("[okokCrafting] Ressource arrêtée")
    end
end)

-- Export pour les autres ressources
exports('GetCraftingData', function()
    return craftingData
end)

exports('IsPlayerCrafting', function(source)
    return noSession[source] or false
end)

exports('CanPlayerCraft', function(source, itemName)
    -- Vérifier si le joueur peut crafter un item spécifique
    for _, table in ipairs(Config.Crafting or {}) do
        for _, craft in ipairs(table.crafts or {}) do
            if craft.item == itemName then
                return HasRequiredItems(source, craft.recipe)
            end
        end
    end
    return false
end)

-- Commandes admin (si activées)
if Config.EnableAdminCommands then
    RegisterCommand('craft_reload', function(source, args, rawCommand)
        if source == 0 or ESX.GetPlayerFromId(source).group == 'admin' then
            craftingData = LoadCraftingData()
            TriggerClientEvent('okokCrafting:ReceiveCraftTables', -1, craftingData)
            print("[okokCrafting] Données de crafting rechargées")
        end
    end, false)
    
    RegisterCommand('craft_give', function(source, args, rawCommand)
        if source == 0 or ESX.GetPlayerFromId(source).group == 'admin' then
            if #args >= 3 then
                local targetId = tonumber(args[1])
                local itemName = args[2]
                local amount = tonumber(args[3]) or 1
                
                local xPlayer = ESX.GetPlayerFromId(targetId)
                if xPlayer then
                    if oxInventory then
                        oxInventory:AddItem(targetId, itemName, amount)
                    else
                        xPlayer.addInventoryItem(itemName, amount)
                    end
                    print(string.format("[okokCrafting] Item %s x%d donné au joueur %d", itemName, amount, targetId))
                end
            end
        end
    end, false)
end
