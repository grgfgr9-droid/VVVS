ESX = exports["es_extended"]:getSharedObject()

-- Variables serveur pour suivre les séchoirs
local serverSechoirs = {}

-- Événement pour placer les plantes sur le séchoir
RegisterNetEvent('fb_drugs:placeWeedOnSechoir', function(sechoirNetId, plantCount, sechoirData)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    -- Vérifier que le joueur a assez de cannabis
    local weedCount = exports.ox_inventory:GetItemCount(src, 'weed')
    if weedCount < plantCount then
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas assez de cannabis.")
        return
    end
    
    -- Retirer les items du joueur
    exports.ox_inventory:RemoveItem(src, 'weed', plantCount)
    
    -- Vérifier les données reçues
    if not sechoirData then
        print(string.format("[fb_context] ERREUR: sechoirData est nil pour sechoirNetId %s (joueur %s)", tostring(sechoirNetId), GetPlayerName(src)))
        return
    end

    -- Enregistrer l'état du séchoir
    serverSechoirs[sechoirNetId] = {
        owner = src,
        plantCount = plantCount,
        startTime = os.time(),
        coords = sechoirData.coords,
        heading = sechoirData.heading,
        config = sechoirData.config
    }
    
    -- Diffuser aux autres joueurs
    TriggerClientEvent('fb_drugs:placeWeedOnSechoir', -1, sechoirNetId, plantCount, sechoirData)
    
    TriggerClientEvent('esx:showNotification', src, string.format("~g~Vous avez placé %d cannabis sur le séchoir.", plantCount))
end)

-- Événement pour appliquer un ventilateur
RegisterNetEvent('fb_drugs:applyFanToSechoir', function(sechoirNetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local sechoirData = serverSechoirs[sechoirNetId]
    if not sechoirData then
        TriggerClientEvent('esx:showNotification', src, "~r~Ce séchoir n'est pas actif.")
        return
    end

    if sechoirData.fanApplied then
        TriggerClientEvent('esx:showNotification', src, "~r~Un ventilateur est déjà installé sur ce séchoir.")
        return
    end

    -- Vérifier si le joueur a un ventilateur
    if xPlayer.getInventoryItem('fan').count < 1 then
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas de ventilateur.")
        return
    end

    -- Retirer le ventilateur
    xPlayer.removeInventoryItem('fan', 1)

    -- Appliquer la réduction de temps
    sechoirData.fanApplied = true
    
    -- Calculer le temps original et réduit
    local originalDuration = (Config and Config.WeedDrying and Config.WeedDrying.dryingTime) or 3000
    sechoirData.duration = originalDuration / 2

    -- Diffuser la mise à jour
    TriggerClientEvent('fb_drugs:updateSechoirData', -1, sechoirNetId, {
        fanApplied = true,
        duration = sechoirData.duration
    })

    TriggerClientEvent('esx:showNotification', src, "~g~Ventilateur installé ! Temps de séchage réduit de moitié.")
end)

-- Événement pour récolter les plantes séchées
RegisterNetEvent('fb_drugs:harvestDriedWeed', function(sechoirNetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local sechoirData = serverSechoirs[sechoirNetId]
    if not sechoirData then
        TriggerClientEvent('esx:showNotification', src, "~r~Ce séchoir est vide.")
        return
    end
    
    -- Vérifier si le séchage est terminé
    local dryingTime = sechoirData.duration or ((Config and Config.WeedDrying and Config.WeedDrying.dryingTime) or 3000)
    local timeElapsed = os.time() - sechoirData.startTime
    if timeElapsed < dryingTime then
        local timeLeft = dryingTime - timeElapsed
        TriggerClientEvent('esx:showNotification', src, string.format("~r~Le séchage n'est pas terminé. Encore %d secondes.", timeLeft))
        return
    end
    
    -- Donner les items séchés au joueur    
    for i = 1, sechoirData.plantCount do
        exports.ox_inventory:AddItem(src, 'weedseche', 1)
    end
    
    -- Supprimer l'enregistrement du séchoir
    serverSechoirs[sechoirNetId] = nil
    
    -- Diffuser aux autres joueurs
    TriggerClientEvent('fb_drugs:harvestDriedWeed', -1, sechoirNetId)
    
    TriggerClientEvent('esx:showNotification', src, string.format("~g~Vous avez récolté %d cannabis séchés.", sechoirData.plantCount))
end)

-- Événement pour récupérer un séchoir
RegisterNetEvent('fb_drugs:pickupSechoir', function(sechoirNetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local entity = NetworkGetEntityFromNetworkId(sechoirNetId)
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
    
    -- Supprimer les données du séchoir si elles existent
    if serverSechoirs[sechoirNetId] then
        serverSechoirs[sechoirNetId] = nil
    end
    
    exports.ox_inventory:AddItem(src, 'sechoir', 1)
    TriggerClientEvent('esx:showNotification', src, "~g~Vous avez récupéré le séchoir.")
end)

-- Événement pour donner l'item séchoir (cas non networké)
RegisterNetEvent('fb_drugs:giveSechoirItem', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        exports.ox_inventory:AddItem(src, 'sechoir', 1)
        TriggerClientEvent('esx:showNotification', src, "~g~Vous avez récupéré le séchoir.")
    end
end)

-- Fonction pour obtenir l'état d'un séchoir
ESX.RegisterServerCallback('fb_drugs:getSechoirStatus', function(source, cb, sechoirNetId)
    local sechoirData = serverSechoirs[sechoirNetId]
    if sechoirData then
        local timeElapsed = os.time() - sechoirData.startTime
        local progress = math.min(100, (timeElapsed / 30) * 100)
        cb({
            hasPlants = true,
            plantCount = sechoirData.plantCount,
            progress = progress,
            ready = progress >= 100
        })
    else
        cb({ hasPlants = false })
    end
end)

-- Nettoyer les séchoirs lorsque le serveur démarre
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        serverSechoirs = {}
    end
end)
