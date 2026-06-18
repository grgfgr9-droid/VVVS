local ESX = exports.es_extended:getSharedObject()
local ox_inventory = exports.ox_inventory

-- Enregistrement des animaux comme items utilisables
if Config.Animals then
    for item, data in pairs(Config.Animals) do
        ESX.RegisterUsableItem(item, function(source, name, itemData)
            print("[DEBUG] Server: Utilisation de l'item " .. tostring(name))
            
            if not itemData and ox_inventory then
                print("[DEBUG] Server: itemData est nil, recherche dans l'inventaire ox...")
                local inventory = ox_inventory:GetInventory(source)
                if inventory then
                    for _, invItem in pairs(inventory.items or inventory) do
                        if invItem and invItem.name == name then
                            itemData = invItem
                            print("[DEBUG] Server: Item trouvé dans le slot " .. tostring(invItem.slot))
                            break
                        end
                    end
                end
            end

            if itemData then
                TriggerClientEvent('fb_animals:useAnimalItem', source, itemData)
            else
                print("[ERROR] Server: Impossible de trouver les données de l'item " .. tostring(name))
                TriggerClientEvent('esx:showNotification', source, "~r~Erreur: Impossible de trouver l'animal dans votre inventaire.")
            end
        end)
    end
end

-- Enregistrement des consommables/items d'interaction
if Config.Items then
    for item, data in pairs(Config.Items) do
        ESX.RegisterUsableItem(item, function(source, name, itemData)
            TriggerClientEvent('fb_animals:client:useItem', source, name, data)
        end)
    end
end

-- Event pour consommer un item (nourriture/boisson)
RegisterNetEvent('fb_animals:consumeItem')
AddEventHandler('fb_animals:consumeItem', function(itemName, netId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local itemConfig = Config.Items[itemName]

    if not itemConfig then return end

    local success = false
    if ox_inventory then
        success = ox_inventory:RemoveItem(source, itemName, 1)
    else
        xPlayer.removeInventoryItem(itemName, 1)
        success = true
    end

    if success then
        -- On envoie l'info au client pour jouer l'anim et appliquer les effets
        -- On doit trouver l'entité côté client, donc on renvoie le netId si valide, ou on laisse le client gérer
        -- Le client a envoyé le netId, donc on peut le renvoyer pour confirmation
        local entity = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(entity) then
             TriggerClientEvent('fb_animals:startItemAnimation', source, netId, itemConfig)
        end
    end
end)

-- Event pour nommer un animal avec un collier
RegisterNetEvent('fb_animals:setAnimalName')
AddEventHandler('fb_animals:setAnimalName', function(netId, name, itemName)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local entity = NetworkGetEntityFromNetworkId(netId)
    local itemConfig = Config.Items[itemName]

    if not itemConfig or itemConfig.effect ~= "collar" then return end

    local success = false
    if ox_inventory then
        success = ox_inventory:RemoveItem(source, itemName, 1)
    else
        xPlayer.removeInventoryItem(itemName, 1)
        success = true
    end

    if success then
        -- On met à jour les métadonnées de l'entité
        -- Note: On ne peut pas facilement accéder aux métadonnées stockées dans spawnedAnimals côté serveur car c'est client-side
        -- Mais on peut dire au client de mettre à jour.
        -- Cependant, pour la persistance, on devrait idéalement mettre à jour l'item dans l'inventaire si l'animal est rentré.
        -- Ici, on va envoyer un event au client pour qu'il mette à jour ses métadonnées locales.
        
        TriggerClientEvent('fb_animals:updateMetadata', -1, netId, { customName = name })
        TriggerClientEvent('esx:showNotification', source, "~g~Vous avez nommé votre animal : " .. name)
        
        -- Animation
        if DoesEntityExist(entity) then
             TriggerClientEvent('fb_animals:startItemAnimation', source, netId, itemConfig)
        end
    else
        TriggerClientEvent('esx:showNotification', source, "~r~Impossible d'utiliser le collier.")
    end
end)

-- Callback pour récupérer les métadonnées (utilisé par le client avant le spawn)
ESX.RegisterServerCallback('fb_animals:getItemMetadata', function(source, cb, itemName, slot)
    local metadata = {}
    
    if ox_inventory then
        local item = ox_inventory:GetSlot(source, slot)
        if item and item.name == itemName then
            metadata = item.metadata or {}
        end
    else
        -- Fallback ESX standard (moins précis pour les métadonnées spécifiques au slot)
        local xPlayer = ESX.GetPlayerFromId(source)
        local item = xPlayer.getInventoryItem(itemName)
        if item and item.info then -- Dépend de la version ESX
            metadata = item.info
        end
    end
    
    -- Initialisation de l'ID animal si inexistant
    if not metadata.animalId then
        metadata.animalId = tostring(math.random(100000, 999999))
    end
    
    cb(metadata)
end)

-- Callback pour consommer l'item animal (le retirer de l'inventaire lors du spawn)
ESX.RegisterServerCallback('fb_animals:consumeAnimalItem', function(source, cb, itemName, slot, metadata)
    local xPlayer = ESX.GetPlayerFromId(source)
    local success = false
    
    if ox_inventory then
        -- ox_inventory:RemoveItem renvoie true/false
        success = ox_inventory:RemoveItem(source, itemName, 1, nil, slot)
    else
        xPlayer.removeInventoryItem(itemName, 1)
        success = true
    end

    if success then
        -- Sauvegarder l'animal comme "sorti" dans la DB
        local identifier = xPlayer.identifier
        local metadataStr = json.encode(metadata)
        
        MySQL.Async.insert('INSERT INTO fb_animals_deployed (identifier, item_name, metadata) VALUES (@identifier, @item_name, @metadata)', {
            ['@identifier'] = identifier,
            ['@item_name'] = itemName,
            ['@metadata'] = metadataStr
        })
    end
    
    cb(success, {metadata = metadata})
end)

-- Événement pour récupérer l'animal (le remettre dans l'inventaire)
RegisterNetEvent('fb_animals:retrieveAnimal')
AddEventHandler('fb_animals:retrieveAnimal', function(itemName, metadata)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if ox_inventory then
        if ox_inventory:CanCarryItem(source, itemName, 1, metadata) then
            ox_inventory:AddItem(source, itemName, 1, metadata)
            
            -- Supprimer de la DB car l'animal est rentré
            local animalId = metadata.animalId
            if animalId then
                MySQL.Async.execute('DELETE FROM fb_animals_deployed WHERE identifier = @identifier AND JSON_EXTRACT(metadata, "$.animalId") = @animalId', {
                    ['@identifier'] = xPlayer.identifier,
                    ['@animalId'] = animalId
                })
            end
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas assez de place !")
        end
    else
        xPlayer.addInventoryItem(itemName, 1)
        -- Note: ESX standard gère mal les métadonnées complexes sans addon
        
        -- Tentative de suppression basique pour ESX standard (moins précis sans animalId strict)
        local animalId = metadata.animalId
        if animalId then
             MySQL.Async.execute('DELETE FROM fb_animals_deployed WHERE identifier = @identifier AND JSON_EXTRACT(metadata, "$.animalId") = @animalId', {
                ['@identifier'] = xPlayer.identifier,
                ['@animalId'] = animalId
            })
        end
    end
end)

-- Événement pour synchroniser les métadonnées (sauvegarde périodique ou update)
RegisterNetEvent('fb_animals:syncAnimalMetadata')
AddEventHandler('fb_animals:syncAnimalMetadata', function(itemName, metadata)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local animalId = metadata.animalId
    
    if animalId then
        local metadataStr = json.encode(metadata)
        MySQL.Async.execute('UPDATE fb_animals_deployed SET metadata = @metadata WHERE identifier = @identifier AND JSON_EXTRACT(metadata, "$.animalId") = @animalId', {
            ['@metadata'] = metadataStr,
            ['@identifier'] = xPlayer.identifier,
            ['@animalId'] = animalId
        })
    end
end)

-- Callbacks pour le système de récupération (Recovery)
ESX.RegisterServerCallback('fb_animals:getRecoverableAnimals', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    MySQL.Async.fetchAll('SELECT * FROM fb_animals_deployed WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        local animals = {}
        for i=1, #result do
            local row = result[i]
            local meta = json.decode(row.metadata) or {}
            table.insert(animals, {
                animalId = meta.animalId or tostring(row.id),
                itemName = row.item_name,
                metadata = meta,
                updatedAt = row.created_at
            })
        end
        cb(animals)
    end)
end)

ESX.RegisterServerCallback('fb_animals:recoverAnimal', function(source, cb, animalId, paymentType, accountData)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    -- Vérifier si l'animal existe en DB
    MySQL.Async.fetchAll('SELECT * FROM fb_animals_deployed WHERE identifier = @identifier AND JSON_EXTRACT(metadata, "$.animalId") = @animalId', {
        ['@identifier'] = xPlayer.identifier,
        ['@animalId'] = animalId
    }, function(result)
        if result and #result > 0 then
            local row = result[1]
            local itemName = row.item_name
            local metadata = json.decode(row.metadata) or {}
            
            -- Gestion du paiement
            local price = Config.Recovery and Config.Recovery.Price or 0
            local canPay = false
            
            if paymentType == "free" or price <= 0 then
                canPay = true
            elseif paymentType == "cash" then
                if xPlayer.getMoney() >= price then
                     xPlayer.removeMoney(price)
                     canPay = true
                else
                     TriggerClientEvent('esx:showNotification', source, "~r~Pas assez d'argent liquide !")
                end
            elseif paymentType == "bank" then
                if xPlayer.getAccount('bank').money >= price then
                     xPlayer.removeAccountMoney('bank', price)
                     canPay = true
                else
                     TriggerClientEvent('esx:showNotification', source, "~r~Pas assez d'argent en banque !")
                end
            end
            
            -- Pour simplifier, on assume que le paiement a été géré par le client ou on l'ajoute plus tard
            -- Ici on se concentre sur la récupération
            
            if canPay then
                 if ox_inventory then
                    if ox_inventory:CanCarryItem(source, itemName, 1, metadata) then
                        ox_inventory:AddItem(source, itemName, 1, metadata)
                        
                        -- Supprimer de la DB
                        MySQL.Async.execute('DELETE FROM fb_animals_deployed WHERE id = @id', {
                            ['@id'] = row.id
                        })
                        
                        cb(true)
                    else
                        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas assez de place !")
                        cb(false)
                    end
                else
                    xPlayer.addInventoryItem(itemName, 1)
                    MySQL.Async.execute('DELETE FROM fb_animals_deployed WHERE id = @id', {
                        ['@id'] = row.id
                    })
                    cb(true)
                end
            else
                 cb(false)
            end
        else
            cb(false)
        end
    end)
end)

-- Gestion de l'événement updateItemMetadata (appelé lors du despawn sans retrieve ?)
RegisterNetEvent('fb_animals:updateItemMetadata')
AddEventHandler('fb_animals:updateItemMetadata', function(itemName, slot, metadata)
    -- Si l'item est dans l'inventaire (ex: update stats sans spawn/despawn), on le met à jour
    -- Mais si l'animal est despawned, il faut le give ?
    -- D'après le client, despawnAnimal(..., saveToInventory=true) appelle cet event.
    -- Donc c'est similaire à retrieveAnimal mais peut-être pour mettre à jour un item existant ?
    -- Dans le doute, on traite comme un retrieve si l'item n'existe pas, ou update si existe.
    
    -- Simplification : on ne fait rien ici pour l'instant car retrieveAnimal gère le retour.
end)

-- Événement pour utiliser un item sur un animal via le menu contextuel
RegisterNetEvent('fb_animals:useItemOnAnimal')
AddEventHandler('fb_animals:useItemOnAnimal', function(pedNetId, itemName, animalType)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local itemConfig = Config.Items[itemName]
    
    if not itemConfig then 
        TriggerClientEvent('esx:showNotification', source, "~r~Item inconnu")
        return 
    end
    
    -- Vérifier si l'animal accepte cet item
    local allowed = false
    if itemConfig.allowedTypes then
        for _, type in ipairs(itemConfig.allowedTypes) do
            if type == animalType then
                allowed = true
                break
            end
        end
    end
    
    if not allowed then
        TriggerClientEvent('esx:showNotification', source, "~r~Cet animal n'aime pas ça")
        return
    end
    
    local success = false
    if ox_inventory then
        success = ox_inventory:RemoveItem(source, itemName, 1)
    else
        xPlayer.removeInventoryItem(itemName, 1)
        success = true
    end
    
    if success then
        -- On envoie l'info au client pour jouer l'anim et appliquer les effets
        TriggerClientEvent('fb_animals:startItemAnimation', source, pedNetId, itemConfig)
    else
        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas cet item")
    end
end)
