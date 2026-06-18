ESX = exports['es_extended']:getSharedObject()

-- Fonction pour sauvegarder le temps de prison
local function SaveJailTime(identifier, time)
    MySQL.update('UPDATE users SET jail_time = ? WHERE identifier = ?', {time, identifier})
end

-- Fonction pour récupérer le temps de prison
local function GetJailTime(identifier, cb)
    MySQL.scalar('SELECT jail_time FROM users WHERE identifier = ?', {identifier}, function(result)
        if result then
            cb(result)
        else
            cb(0)
        end
    end)
end

local function ClearAndGiveJailItems(xPlayer)
    local isOxInventory = GetResourceState('ox_inventory') == 'started'
    local source = xPlayer.source

    if isOxInventory then
        -- Force clear everything first
        pcall(function()
            exports.ox_inventory:ClearInventory(source)
        end)

        -- Double check and force remove if items remain
        local checkInv = exports.ox_inventory:GetInventory(source)
        if checkInv and checkInv.items then
            for slot, item in pairs(checkInv.items) do
                if item and item.count > 0 then
                    exports.ox_inventory:RemoveItem(source, item.name, item.count, nil, slot)
                end
            end
        end

        -- Give jail items
        for _, item in ipairs(Config.JailItems) do
            exports.ox_inventory:AddItem(source, item.name, item.count)
        end
    else
        local currentInventory = xPlayer.getInventory()
        for i=1, #currentInventory, 1 do
            if currentInventory[i].count > 0 then
                xPlayer.removeInventoryItem(currentInventory[i].name, currentInventory[i].count)
            end
        end
        for _, item in ipairs(Config.JailItems) do
            xPlayer.addInventoryItem(item.name, item.count)
        end
    end
end

local function SaveAndClearInventory(xPlayer)
    MySQL.scalar('SELECT 1 FROM fb_jail_inventory WHERE identifier = ?', {xPlayer.identifier}, function(exists)
        if exists then
            ClearAndGiveJailItems(xPlayer)
            return
        end

        local itemsToSave = {}
        local isOxInventory = GetResourceState('ox_inventory') == 'started'
        
        if isOxInventory then
            local rawInventory = exports.ox_inventory:GetInventory(xPlayer.source)
            
            if rawInventory and rawInventory.items then
                for slot, item in pairs(rawInventory.items) do
                    if item and item.count > 0 then
                        table.insert(itemsToSave, {
                            name = item.name,
                            count = item.count,
                            metadata = item.metadata,
                            slot = slot
                        })
                    end
                end
            end
        else
            local inventory = xPlayer.getInventory()
            for i=1, #inventory, 1 do
                if inventory[i].count > 0 then
                    table.insert(itemsToSave, {
                        name = inventory[i].name,
                        count = inventory[i].count
                    })
                    xPlayer.removeInventoryItem(inventory[i].name, inventory[i].count)
                end
            end
        end

        local jsonItems = json.encode(itemsToSave)
        
        MySQL.insert('INSERT INTO fb_jail_inventory (identifier, inventory) VALUES (?, ?) ON DUPLICATE KEY UPDATE inventory = ?', {
            xPlayer.identifier,
            jsonItems,
            jsonItems
        })

        ClearAndGiveJailItems(xPlayer)
    end)
end

local function RestoreInventory(xPlayer)
    local isOxInventory = GetResourceState('ox_inventory') == 'started'

    -- Vider l'inventaire actuel (pain/eau restants)
    if isOxInventory then
        exports.ox_inventory:ClearInventory(xPlayer.source)
    else
        local currentInventory = xPlayer.getInventory()
        for i=1, #currentInventory, 1 do
            if currentInventory[i].count > 0 then
                xPlayer.removeInventoryItem(currentInventory[i].name, currentInventory[i].count)
            end
        end
    end

    MySQL.scalar('SELECT inventory FROM fb_jail_inventory WHERE identifier = ?', {xPlayer.identifier}, function(result)
        if result then
            local savedItems = json.decode(result)
            if savedItems then
                for _, item in ipairs(savedItems) do
                    if isOxInventory then
                        -- Restore with metadata and slot if available
                        local success, response = pcall(function() 
                            return exports.ox_inventory:AddItem(xPlayer.source, item.name, item.count, item.metadata, item.slot) 
                        end)
                        if success then
                            if not response then
                                -- Try without slot if specific slot failed
                                if item.slot then
                                    exports.ox_inventory:AddItem(xPlayer.source, item.name, item.count, item.metadata)
                                end
                            end
                        end
                    else
                        xPlayer.addInventoryItem(item.name, item.count)
                    end
                end
            end
            
            MySQL.query('DELETE FROM fb_jail_inventory WHERE identifier = ?', {xPlayer.identifier})
        end
    end)
end

RegisterNetEvent('fb_jail:server:jailPlayer')
AddEventHandler('fb_jail:server:jailPlayer', function(targetId, time)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer.job.name ~= 'police' then
        print(('[fb_jail] Tentative de jail non autorisée par %s'):format(xPlayer.identifier))
        DropPlayer(source, "Exploit detected")
        return
    end

    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if targetPlayer then
        TriggerClientEvent('fb_jail:jailPlayer', targetId, time)
        SaveJailTime(targetPlayer.identifier, time)
        SaveAndClearInventory(targetPlayer)
        xPlayer.showNotification("Joueur " .. targetPlayer.getName() .. " emprisonné pour " .. time .. " minutes.")
    else
        xPlayer.showNotification("Joueur introuvable.")
    end
end)

RegisterNetEvent('fb_jail:server:finishJail')
AddEventHandler('fb_jail:server:finishJail', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    SaveJailTime(xPlayer.identifier, 0)
    RestoreInventory(xPlayer)
    TriggerClientEvent('fb_jail:unjailPlayer', source)
    xPlayer.showNotification("Votre peine est terminée.")
end)

-- Commande pour mettre en prison (admin seulement)
RegisterCommand('jail', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer.getGroup() == 'user' then 
        xPlayer.showNotification("Vous n'avez pas la permission.")
        return 
    end

    local targetId = tonumber(args[1])
    local time = tonumber(args[2])

    if targetId and time then
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if targetPlayer then
            TriggerClientEvent('fb_jail:jailPlayer', targetId, time)
            SaveJailTime(targetPlayer.identifier, time)
            
            -- Sauvegarder et vider l'inventaire immédiatement
            SaveAndClearInventory(targetPlayer)
            
            xPlayer.showNotification("Joueur " .. targetPlayer.getName() .. " emprisonné pour " .. time .. " minutes.")
        else
            xPlayer.showNotification("Joueur introuvable.")
        end
    else
        xPlayer.showNotification("Usage: /jail [ID] [TEMPS_EN_MINUTES]")
    end
end, false)

-- Commande pour libérer (admin seulement)
RegisterCommand('unjail', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer.getGroup() == 'user' then 
        xPlayer.showNotification("Vous n'avez pas la permission.")
        return 
    end

    local targetId = tonumber(args[1])
    if targetId then
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if targetPlayer then
            TriggerClientEvent('fb_jail:unjailPlayer', targetId)
            SaveJailTime(targetPlayer.identifier, 0)
            
            -- Restaurer l'inventaire immédiatement
            RestoreInventory(targetPlayer)
            
            xPlayer.showNotification("Joueur libéré.")
        else
            xPlayer.showNotification("Joueur introuvable.")
        end
    else
        xPlayer.showNotification("Usage: /unjail [ID]")
    end
end, false)

-- Réduire le temps de prison (appelé depuis le client après une tâche)
RegisterNetEvent('fb_jail:reduceTime')
AddEventHandler('fb_jail:reduceTime', function(reduction)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then return end

    TriggerClientEvent('fb_jail:updateTime', _source, reduction)
    
    -- On récupère le temps actuel côté client (pourrait être sync serveur pour plus de sécu)
    -- Ici on fait confiance à l'update client qui va demander une save périodique ou on update en DB
    -- Pour simplifier, on update en DB :
    GetJailTime(xPlayer.identifier, function(currentTime)
        local newTime = currentTime - reduction
        if newTime < 0 then newTime = 0 end
        SaveJailTime(xPlayer.identifier, newTime)

        -- Si le temps atteint 0, on libère et restaure l'inventaire
        if newTime == 0 then
             TriggerClientEvent('fb_jail:unjailPlayer', _source)
             RestoreInventory(xPlayer)
        end
    end)
end)

local function CheckPlayerJailStatus(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then 
        return 
    end
    
    GetJailTime(xPlayer.identifier, function(time)
        if time > 0 then
            TriggerClientEvent('fb_jail:jailPlayer', source, time)
            
            MySQL.scalar('SELECT inventory FROM fb_jail_inventory WHERE identifier = ?', {xPlayer.identifier}, function(result)
                if not result then
                    SaveAndClearInventory(xPlayer)
                else
                    ClearAndGiveJailItems(xPlayer)
                end
            end)
        end
    end)
end

RegisterNetEvent('fb_jail:checkJailStatus')
AddEventHandler('fb_jail:checkJailStatus', function()
    local _source = source
    CheckPlayerJailStatus(_source)
end)

-- Event de connexion : Vérifier si le joueur doit être en prison
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerData, isNew, skin)
    local _source = source
    CheckPlayerJailStatus(_source)
end)

-- Sauvegarder périodiquement le temps (optionnel si on save à la déconnexion, mais plus sûr)
RegisterNetEvent('fb_jail:saveTime')
AddEventHandler('fb_jail:saveTime', function(time)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if xPlayer then
        SaveJailTime(xPlayer.identifier, time)
    end
end)

-- Sauvegarder à la déconnexion
AddEventHandler('playerDropped', function(reason)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if xPlayer then
        -- Idéalement le client envoie son temps restant avant de quitter, mais si crash/alt+f4 c'est dur.
        -- Donc on compte sur le serveur pour avoir une idée ou sur les updates régulières.
        -- Dans cette version simple, on compte sur les updates faites par reduceTime et le /jail initial.
        -- Si on veut un décompte précis serveur, il faut une boucle serveur par joueur, ce qui est lourd.
        -- Compromis : Le client envoie un update toutes les minutes.
    end
end)
