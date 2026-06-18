ESX = nil

-- Support pour les nouvelles et anciennes versions d'ESX
Citizen.CreateThread(function()
    -- Essayer la nouvelle méthode d'abord
    if GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
    end
    
    -- Si ça n'a pas fonctionné, essayer l'ancienne méthode
    if not ESX then
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        while ESX == nil do
            Citizen.Wait(100)
        end
    end
    
    -- Vérifier si wasabi_ambulance est disponible
    if GetResourceState('wasabi_ambulance') == 'started' then
        -- wasabi_ambulance détecté
    else
        -- wasabi_ambulance non détecté
    end
    
    -- Enregistrer les callbacks après que ESX soit chargé
    lotsoRegisterCallbacks()
end)

-- Fonction helper pour réanimer un joueur
function lotsoRevivePlayerSafely(targetId)
    -- Vérifier si wasabi_ambulance est disponible
    if GetResourceState('wasabi_ambulance') == 'started' then
        local success = pcall(function()
            exports.wasabi_ambulance:RevivePlayer(targetId)
        end)
        
        if success then
            if Config.Debug then
                -- Joueur ranimé avec wasabi_ambulance
            end
            return true
        else
            if Config.Debug then
                -- Échec de la réanimation avec wasabi_ambulance
            end
        end
    end
    
    -- Fallback: privilégier le système deathscreen s'il est démarré
    if GetResourceState('deathscreen') == 'started' then
        if Config.Debug then
            -- Fallback via deathscreen
        end
        TriggerClientEvent('death:revivePlayer', targetId, false)
        return true
    end

    -- Sinon, utiliser le revive interne du Doc
    if Config.Debug then
        -- Fallback via Doc (deathscreen non présent)
    end
    TriggerClientEvent('doc:revivePlayer', targetId)
    return true
end

-- Fonction pour enregistrer les callbacks
function lotsoRegisterCallbacks()
    -- Callback pour obtenir l'argent sale du joueur
    ESX.RegisterServerCallback('doc:getPlayerMoney', function(source, cb)
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if not xPlayer then
            cb(0)
            return
        end
        
        local blackMoney = 0
        
        if Config.InventorySystem == 'ox_inventory' then
            -- Utiliser ox_inventory - Plusieurs méthodes pour être sûr
            local success, result = pcall(function()
                -- Méthode 1: GetInventoryItems
                local items = exports.ox_inventory:GetInventoryItems(source)
                if items and items['money'] then
                    return items['money'].count or 0
                end
                
                -- Méthode 2: GetItemCount
                local count = exports.ox_inventory:GetItemCount(source, 'money')
                if count and count > 0 then
                    return count
                end
                
                -- Méthode 3: Search (alternative)
                local item = exports.ox_inventory:Search(source, 'count', 'money')
                if item and item > 0 then
                    return item
                end
                
                return 0
            end)
            
            if success and result then
                blackMoney = result
            else
                -- Erreur avec ox_inventory, fallback vers ESX classique
                for i = 1, #xPlayer.accounts do
                    if xPlayer.accounts[i].name == Config.Doctor.currency then
                        blackMoney = xPlayer.accounts[i].money
                        break
                    end
                end
            end
        else
            -- Utiliser ESX classique
            for i = 1, #xPlayer.accounts do
                if xPlayer.accounts[i].name == Config.Doctor.currency then
                    blackMoney = xPlayer.accounts[i].money
                    break
                end
            end
        end
        
        if Config.Debug then
            -- Argent sale récupéré pour le joueur
        end
        
        cb(blackMoney)
    end)
    
    -- Callback pour obtenir les informations RP du personnage
    ESX.RegisterServerCallback('doc:getPlayerCharacterInfo', function(source, cb, targetId)
        local xTarget = ESX.GetPlayerFromId(targetId)
        
        if not xTarget then
            cb({
                rpName = "Inconnu",
                avatar = nil
            })
            return
        end
        
        -- Récupérer le nom RP complet (prénom + nom)
        local firstName = xTarget.get('firstName') or "Prénom"
        local lastName = xTarget.get('lastName') or "Nom"
        local rpName = firstName .. " " .. lastName
        
        -- Essayer de récupérer l'avatar du personnage
        local avatarUrl = nil
        
        -- Méthode 1: Vérifier si le serveur a un système d'avatars personnalisés
        if xTarget.getMeta then
            avatarUrl = xTarget.getMeta('avatar') or xTarget.getMeta('character_avatar')
        end
        
        -- Méthode 2: Si le framework Illimunium a une fonction spécifique
        if not avatarUrl and xTarget.getCharacterData then
            local charData = xTarget.getCharacterData()
            if charData then
                avatarUrl = charData.avatar or charData.photo
            end
        end
        
        -- Méthode 3: Essayer avec les identifiants Discord/Steam pour fallback
        if not avatarUrl then
            local identifiers = GetPlayerIdentifiers(targetId)
            for _, identifier in ipairs(identifiers) do
                if string.find(identifier, "discord:") then
                    local discordId = string.gsub(identifier, "discord:", "")
                    avatarUrl = string.format("https://cdn.discordapp.com/avatars/%s/a_default.png?size=64", discordId)
                    break
                end
            end
        end
        
        if Config.Debug then
            -- Informations récupérées pour le joueur
        end
        
        cb({
            rpName = rpName,
            avatar = avatarUrl,
            firstName = firstName,
            lastName = lastName
        })
    end)
end

-- Variables globales
-- local doctorSpawnTimer = nil -- Plus utilisé - système de spawn automatique côté client
local isDoctorActive = false

-- ANCIEN SYSTÈME DE TIMER - DÉSACTIVÉ
-- Le docteur se spawne maintenant automatiquement côté client
--[[
function lotsoStartDoctorTimer()
    if doctorSpawnTimer then
        return
    end
    
    doctorSpawnTimer = SetTimeout(Config.Doctor.spawnInterval, function()
        lotsoSpawnDoctorForAll()
        doctorSpawnTimer = nil
        lotsoStartDoctorTimer() -- Redémarrer le timer pour le prochain spawn
    end)
    
    if Config.Debug then
        print("Timer du docteur démarré. Prochain spawn dans " .. (Config.Doctor.spawnInterval / 1000 / 60) .. " minutes")
    end
end
--]]

-- Fonction pour spawner le docteur pour tous les joueurs
function lotsoSpawnDoctorForAll()
    if isDoctorActive then
        return
    end
    
    isDoctorActive = true
    TriggerClientEvent('doc:spawnDoctor', -1)
    
    if Config.Debug then
        -- Docteur spawné pour tous les joueurs
    end
    
    -- Programmer le despawn automatique
    SetTimeout(Config.Doctor.despawnTime, function()
        lotsoDespawnDoctorForAll()
    end)
end

-- Fonction pour despawn le docteur pour tous les joueurs
function lotsoDespawnDoctorForAll()
    if not isDoctorActive then
        return
    end
    
    isDoctorActive = false
    TriggerClientEvent('doc:despawnDoctor', -1)
    
    if Config.Debug then
        -- Docteur despawné pour tous les joueurs
    end
end

-- Event pour la demande de revive
RegisterServerEvent('doc:requestRevive')
AddEventHandler('doc:requestRevive', function(targetId)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not xTarget then
        return
    end
    
    -- Vérifier si le joueur a assez d'argent sale
    local blackMoney = 0
    local hasEnoughMoney = false
    
    if Config.InventorySystem == 'ox_inventory' then
        -- Utiliser ox_inventory avec méthodes multiples
        local success, result = pcall(function()
            -- Méthode 1: GetInventoryItems
            local items = exports.ox_inventory:GetInventoryItems(_source)
            if items and items['money'] then
                return items['money'].count or 0
            end
            
            -- Méthode 2: GetItemCount
            local count = exports.ox_inventory:GetItemCount(_source, 'money')
            if count and count > 0 then
                return count
            end
            
            -- Méthode 3: Search
            local item = exports.ox_inventory:Search(_source, 'count', 'money')
            if item and item > 0 then
                return item
            end
            
            return 0
        end)
        
        if success and result then
            blackMoney = result
        else
            -- Erreur de vérification argent sale, fallback vers ESX
            for i = 1, #xPlayer.accounts do
                if xPlayer.accounts[i].name == Config.Doctor.currency then
                    blackMoney = xPlayer.accounts[i].money
                    break
                end
            end
        end
        
        if blackMoney >= Config.Doctor.revivePrice then
            hasEnoughMoney = true
            -- Retirer l'argent avec ox_inventory
            local removeSuccess = pcall(function()
                return exports.ox_inventory:RemoveItem(_source, 'money', Config.Doctor.revivePrice)
            end)
            
            if not removeSuccess then
                -- Erreur avec ox_inventory, fallback ESX
                xPlayer.removeAccountMoney(Config.Doctor.currency, Config.Doctor.revivePrice)
            else
                if Config.Debug then
                    -- Argent sale retiré avec ox_inventory
                end
            end
        end
    else
        -- Utiliser ESX classique
        for i = 1, #xPlayer.accounts do
            if xPlayer.accounts[i].name == Config.Doctor.currency then
                blackMoney = xPlayer.accounts[i].money
                break
            end
        end
        
        if blackMoney >= Config.Doctor.revivePrice then
            hasEnoughMoney = true
            -- Retirer l'argent avec ESX
            xPlayer.removeAccountMoney(Config.Doctor.currency, Config.Doctor.revivePrice)
            if Config.Debug then
                -- Argent sale retiré avec ESX
            end
        end
    end
    
    if not hasEnoughMoney then
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', _source, Config.Text['not_enough_money'], 4000)
        return
    end
    
    -- Déclencher l'animation de réanimation pour tous les joueurs proches
    TriggerClientEvent('doc:startReviveAnimation', -1, targetId)
    
    -- Fermer l'UI pour le joueur qui a payé
    TriggerClientEvent('doc:closeUI', _source)
    
    -- Attendre que l'animation se termine avant de revive (8 secondes)
    SetTimeout(8000, function()
        -- Revive le joueur cible avec wasabi_ambulance
        lotsoRevivePlayerSafely(targetId)
        
        -- Notifications après la réanimation
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', _source, Config.Text['revive_success'], 5000)
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', targetId, Config.Text['player_revived'], 5000)
        
        if Config.Debug then
            -- Joueur a ranimé un autre joueur (animation terminée)
        end
    end)
end)

-- Commande de debug pour tester la détection d'argent sale
RegisterCommand('testmoney', function(source, args, rawCommand)
    if Config.Debug then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end
        
        local blackMoney = 0
        
        if Config.InventorySystem == 'ox_inventory' then
            local success, result = pcall(function()
                local items = exports.ox_inventory:GetInventoryItems(source)
                if items then
                    -- Items trouvés
                    if items['money'] then
                        return items['money'].count or 0
                    end
                end
                
                local count = exports.ox_inventory:GetItemCount(source, 'money')
                -- GetItemCount result
                return count or 0
            end)
            
            if success then
                blackMoney = result
            else
                -- Erreur lors du test ox_inventory
                for i = 1, #xPlayer.accounts do
                    if xPlayer.accounts[i].name == 'money' then
                        blackMoney = xPlayer.accounts[i].money
                        break
                    end
                end
            end
        else
            for i = 1, #xPlayer.accounts do
                if xPlayer.accounts[i].name == 'money' then
                    blackMoney = xPlayer.accounts[i].money
                    break
                end
            end
        end
        
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "~b~Argent sale détecté: ~g~" .. blackMoney .. "$", 4000)
        -- Test argent sale pour joueur
    end
end, false)

-- Commande admin pour tester la réanimation
RegisterCommand('testrevive', function(source, args, rawCommand)
    if Config.Debug then
        local xPlayer = ESX.GetPlayerFromId(source)
        
        if xPlayer and xPlayer.getGroup() == 'admin' then
            local targetId = tonumber(args[1])
            
            if targetId and GetPlayerName(targetId) then
                lotsoRevivePlayerSafely(targetId)
                TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Réanimation de test envoyée au joueur ID: " .. targetId, 4000)
                TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', targetId, "Vous avez été ranimé par un admin (test)", 5000)
            else
                TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Utilisation: /testrevive [ID joueur]", 4000)
            end
        else
            TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Vous n'avez pas les permissions", 4000)
        end
    end
end, false)

-- Commande admin pour forcer le spawn du docteur
RegisterCommand('spawndoctor', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        lotsoSpawnDoctorForAll()
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Docteur forcé à apparaître", 4000)
    else
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Vous n'avez pas les permissions", 4000)
    end
end, false)

-- Commande admin pour forcer le despawn du docteur
RegisterCommand('despawndoctor', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        lotsoDespawnDoctorForAll()
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Docteur forcé à disparaître")
    else
        TriggerClientEvent('_DOLIRHUME:NOTIF:BULLETIN:SHOW', source, "Vous n'avez pas les permissions")
    end
end, false)

-- Commande de test pour vérifier les informations RP
RegisterCommand('testrp', function(source, args, rawCommand)
    if Config.Debug then
        local targetId = tonumber(args[1]) or source
        
        ESX.TriggerServerCallback('doc:getPlayerCharacterInfo', function(characterInfo)
            -- Informations du joueur récupérées
            
            TriggerClientEvent('esx:showNotification', source,
                "~b~Test RP~w~: " .. characterInfo.rpName ..
                (characterInfo.avatar and " ~g~(Avatar trouvé)" or " ~r~(Pas d'avatar)"))
        end, targetId)
    end
end, false)

-- Nettoyer lors de l'arrêt de la ressource
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        -- Plus de timer à nettoyer
        lotsoDespawnDoctorForAll()
        
        if Config.Debug then
            -- Système de docteur PED arrêté
        end
    end
end)

-- Event pour quand un joueur se connecte (les docteurs sont maintenant gérés côté client)
RegisterServerEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(source)
    -- Plus de vérification nécessaire - le client gère automatiquement le spawn
    if Config.Debug then
        -- Joueur connecté - Le spawn du docteur est géré automatiquement côté client
    end
end)