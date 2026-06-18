-- Variables globales
local activeCooks = {}
local ammoniaStocks = {}
local simpleLootCooldowns = {}

print("^2[KQ_METH]^7 Server script loaded. Checking dependencies...")
if PlayerHasItem then
    print("^2[KQ_METH]^7 PlayerHasItem function is available.")
else
    print("^1[KQ_METH ERROR]^7 PlayerHasItem function is MISSING! Utils not loaded correctly.")
end

-- CORRECTION CRITIQUE: Ne pas utiliser de cache, utiliser Config directement
-- Cela évite les problèmes de synchronisation

-- Initialisation des stocks d'ammoniaque
Citizen.CreateThread(function()
    -- Attendre que Config soit chargé
    Citizen.Wait(1000)
    
    if Config.itemCollection and Config.itemCollection.ammonia then
        for tankIndex, _ in pairs(Config.itemCollection.ammonia.locations) do
            ammoniaStocks[tankIndex] = {
                amount = Config.itemCollection.ammonia.ammoniaAmount or 4,
                refilling = false
            }
        end
    end
    
    -- Vérifier que la config est bien chargée
    if Config and Config.production then
        print("^2[KQ_METH]^7 Configuration chargée:")
        print("  - maxItemAmountPerBatch:", Config.production.maxItemAmountPerBatch)
        print("  - itemPerPurity count:", #Config.production.itemPerPurity)
        print("  - Seuils de pureté:")
        for i, purityConfig in ipairs(Config.production.itemPerPurity) do
            print(string.format("    [%d] >= %d%% => %s", i, purityConfig.minimumPurity, purityConfig.item))
        end
    else
        print("^1[KQ_METH ERROR]^7 Config.production non trouvé!")
    end
end)

-- Gestion du début de cuisson
RegisterNetEvent("kq_meth:server:startedCooking")
AddEventHandler("kq_meth:server:startedCooking", function(vehicleNetId)
    local source = source
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if not DoesEntityExist(vehicle) then
        return
    end
    
    activeCooks[vehicleNetId] = {
        player = source,
        startTime = os.time()
    }
    
    Entity(vehicle).state:set("kq_meth_cook", source, true)
    TriggerClientEvent("kq_meth:client:freezeEntity", -1, vehicleNetId, true)
end)

-- Gestion de l'arrêt de cuisson
RegisterNetEvent("kq_meth:server:stoppedCooking")
AddEventHandler("kq_meth:server:stoppedCooking", function(vehicleNetId)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if DoesEntityExist(vehicle) then
        Entity(vehicle).state:set("kq_meth_cook", nil, true)
        TriggerClientEvent("kq_meth:client:freezeEntity", -1, vehicleNetId, false)
    end
    
    activeCooks[vehicleNetId] = nil
end)

-- Détection des types de drogue disponibles
RegisterNetEvent("kq_meth:server:detectDrugCookTypes")
AddEventHandler("kq_meth:server:detectDrugCookTypes", function()
    local source = source
    local items = {}
    
    -- Vérifier si le joueur a les items nécessaires
    items.meth_lab_kit = PlayerHasItem(source, Config.items.meth_lab_kit, 1)
    items.amphetamines_lab_kit = PlayerHasItem(source, 'kq_amphetamines_lab_kit', 1)
    
    TriggerClientEvent("kq_meth:client:detectDrugCookTypes", source, items)
end)

-- Prise des ressources de base pour la méthamphétamine
RegisterNetEvent("kq_meth:server:takeBaseMethResources")
AddEventHandler("kq_meth:server:takeBaseMethResources", function()
    local source = source
    local items = {}
    
    -- Retirer les items du joueur
    Debug("^3[KQ_METH DEBUG]^7 Starting to take base meth resources for source: " .. source)
    
    if RemovePlayerItem(source, Config.items.meth_lab_kit, 1) then
        items.meth_lab_kit = true
        Debug("^2[KQ_METH DEBUG]^7 Took meth_lab_kit")
    else
        Debug("^1[KQ_METH DEBUG]^7 Failed to take meth_lab_kit")
    end
    
    if PlayerHasItem(source, Config.items.acetone, 1) then
        if RemovePlayerItem(source, Config.items.acetone, 1) then
            items.acetone = true
            Debug("^2[KQ_METH DEBUG]^7 Took acetone")
        else
            Debug("^1[KQ_METH DEBUG]^7 Failed to remove acetone despite having it")
        end
    else
        Debug("^3[KQ_METH DEBUG]^7 Player missing acetone")
    end
    
    if PlayerHasItem(source, Config.items.pills, 1) then
        if RemovePlayerItem(source, Config.items.pills, 1) then
            items.pills = true
            Debug("^2[KQ_METH DEBUG]^7 Took pills")
        else
            Debug("^1[KQ_METH DEBUG]^7 Failed to remove pills despite having it")
        end
    else
        Debug("^3[KQ_METH DEBUG]^7 Player missing pills")
    end

    if PlayerHasItem(source, Config.items.ammonia, 1) then
        if RemovePlayerItem(source, Config.items.ammonia, 1) then
            items.ammonia = true
            Debug("^2[KQ_METH DEBUG]^7 Took ammonia")
        else
            Debug("^1[KQ_METH DEBUG]^7 Failed to remove ammonia despite having it")
        end
    else
        -- On garde ce log visible même sans debug car c'est une erreur de configuration fréquente
        print("^3[KQ_METH WARNING]^7 Player missing ammonia (Expected item: " .. tostring(Config.items.ammonia) .. ")")
    end

    if PlayerHasItem(source, Config.items.ethanol, 1) then
        if RemovePlayerItem(source, Config.items.ethanol, 1) then
            items.ethanol = true
            Debug("^2[KQ_METH DEBUG]^7 Took ethanol")
        else
            Debug("^1[KQ_METH DEBUG]^7 Failed to remove ethanol despite having it")
        end
    else
        Debug("^3[KQ_METH DEBUG]^7 Player missing ethanol")
    end

    local lithiumAmount = GetPlayerItemAmount(source, Config.items.lithium)
    if lithiumAmount > 0 then
        if lithiumAmount > 3 then lithiumAmount = 3 end
        if RemovePlayerItem(source, Config.items.lithium, lithiumAmount) then
            items.lithium = {
                amount = lithiumAmount
            }
            Debug("^2[KQ_METH DEBUG]^7 Took lithium: " .. lithiumAmount)
        else
            Debug("^1[KQ_METH DEBUG]^7 Failed to remove lithium despite having it")
        end
    else
        Debug("^3[KQ_METH DEBUG]^7 Player missing lithium")
    end
    
    Debug("^3[KQ_METH DEBUG]^7 Sending spawn event to client with items: " .. json.encode(items))
    TriggerClientEvent("kq_meth:client:spawnBaseMethResources", source, items, os.time())
end)

-- Prise des ressources de base pour les amphétamines
RegisterNetEvent("kq_meth:server:takeBaseAmphetaminesResources")
AddEventHandler("kq_meth:server:takeBaseAmphetaminesResources", function()
    local source = source
    local items = {}
    
    if RemovePlayerItem(source, 'kq_amphetamines_lab_kit', 1) then
        items.amphetamines_lab_kit = true
    end
    
    if PlayerHasItem(source, Config.items.acetone, 1) and RemovePlayerItem(source, Config.items.acetone, 1) then
        items.acetone = true
    end
    
    if PlayerHasItem(source, Config.items.lithium, 1) and RemovePlayerItem(source, Config.items.lithium, 1) then
        items.lithium = true
    end
    
    TriggerClientEvent("kq_meth:client:spawnBaseAmphetaminesResources", source, items, os.time())
end)


-- Succès de la cuisson (validation et récompense)
RegisterNetEvent("kq_meth:server:cookingSuccess")
AddEventHandler("kq_meth:server:cookingSuccess", function(vehicleNetId, amount, purity, timeCheck, drugType)
    local source = source
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    
    if not activeCooks[vehicleNetId] or activeCooks[vehicleNetId].player ~= source then
        print("^1[KQ_METH ALERT]^7 Joueur " .. GetCharacterName(source) .. " a tenté de valider une cuisson sans être le propriétaire!")
        return
    end
    
    -- Normalisation de la pureté (max 100%)
    local normalizedPurity = math.min(100, math.max(0, purity))
    
    -- TRAITEMENT METH
    if not drugType or drugType == "meth" then
        
        -- Calcul quantité
        local maxAmount = Config.production.maxItemAmountPerBatch or 10
        local itemAmount = math.floor(amount / 100) -- Ex: 1000g => 10 items
        
        if itemAmount > maxAmount then
            itemAmount = maxAmount
        end
        
        if itemAmount < 1 and amount > 0 then
            itemAmount = 1 -- Minimum 1 item si quantité > 0
        end
        
        -- Trouver l'item correspondant à la pureté
        print("\n^5[SÉLECTION ITEM]^7")
        print("Recherche pour pureté: " .. normalizedPurity .. "%")
        
        if not Config.production.itemPerPurity then
            print("^1[ERROR]^7 Config.production.itemPerPurity manquant!")
            return
        end
        
        print("Nombre de seuils configurés: " .. #Config.production.itemPerPurity)
        
        -- Trier par pureté décroissante
        local sortedItems = {}
        for _, purityConfig in ipairs(Config.production.itemPerPurity) do
            table.insert(sortedItems, {
                minPurity = purityConfig.minimumPurity,
                item = purityConfig.item
            })
        end
        
        table.sort(sortedItems, function(a, b)
            return a.minPurity > b.minPurity
        end)
        
        -- Afficher les seuils
        print("\nSeuils disponibles (du plus élevé au plus bas):")
        for i, config in ipairs(sortedItems) do
            print(string.format("  [%d] Pureté >= %d%% => %s", i, config.minPurity, config.item))
        end
        
        -- Trouver le premier match
        local rewardItem = nil
        for _, config in ipairs(sortedItems) do
            if normalizedPurity >= config.minPurity then
                rewardItem = config.item
                print(string.format("  -> MATCH: %d%% >= %d%%", normalizedPurity, config.minPurity))
                break
            end
        end
        
        if rewardItem then
            AddPlayerItem(source, rewardItem, itemAmount)
            TriggerClientEvent('kq_meth:client:notify', source, 'Cuisson terminée: ' .. itemAmount .. 'x ' .. rewardItem .. ' (' .. normalizedPurity .. '%)', 'success')
            print("^2[KQ_METH SUCCESS]^7 Given " .. itemAmount .. "x " .. rewardItem .. " to player " .. source)
        else
            TriggerClientEvent('kq_meth:client:notify', source, 'Échec de la cuisson (pureté trop faible)', 'error')
            print("^1[KQ_METH FAIL]^7 No item found for purity " .. normalizedPurity)
        end
    end
    
    -- Nettoyage
    if DoesEntityExist(vehicle) then
        Entity(vehicle).state:set("kq_meth_cook", nil, true)
    end
    activeCooks[vehicleNetId] = nil
end)


RegisterNetEvent("kq_meth:server:refundResources")
AddEventHandler("kq_meth:server:refundResources", function(resources)
    local source = source
    
    -- TODO: Vérifier anti-cheat (distance, cooldown, etc.)
    
    if resources.meth_lab_kit then
        AddPlayerItem(source, Config.items.meth_lab_kit, 1)
    end
    
    if resources.acetone then
        AddPlayerItem(source, Config.items.acetone, 1)
    end
    
    if resources.pills then
        AddPlayerItem(source, Config.items.pills, 1)
    end
    
    if resources.ammonia then
        AddPlayerItem(source, Config.items.ammonia, 1)
    end
    
    if resources.ethanol then
        AddPlayerItem(source, Config.items.ethanol, 1)
    end
    
    if resources.lithium then
        AddPlayerItem(source, Config.items.lithium, 1)
    end
end)


function GetItemLabel(itemKey)
    local mapping = {
        ['kq_meth_lab_kit'] = 'Kit Labo Meth',
        ['kq_ammonia'] = 'Ammoniac',
        ['kq_acetone'] = 'Acétone',
        ['kq_ethanol'] = 'Éthanol',
        ['kq_lithium'] = 'Lithium',
        ['kq_meth_pills'] = 'Comprimés',
    }
    return mapping[itemKey]
end

function Debug(...)
    if Config.debug then
        print(...)
    end
end

function L(key)
    if Locale and Locale[key] then
        return Locale[key]
        end
    return key
end

-- Enregistrement de l'item Hazmat (Tenue de protection)
Citizen.CreateThread(function()
    Citizen.Wait(2000) -- Attendre que le framework soit chargé
    
    local itemName = Config.items.hazmat_suit or 'kq_hazmat_suit'
    
    if FrameworkName == "esx" and ESX then
        ESX.RegisterUsableItem(itemName, function(source)
            TriggerClientEvent('kq_meth:client:toggleHazmat', source)
        end)
        print("^2[KQ_METH]^7 Registered usable item: " .. itemName .. " (ESX)")
    elseif FrameworkName == "qbcore" and QBCore then
        QBCore.Functions.CreateUseableItem(itemName, function(source, item)
            TriggerClientEvent('kq_meth:client:toggleHazmat', source)
        end)
        print("^2[KQ_METH]^7 Registered usable item: " .. itemName .. " (QBCore)")
    end
end)