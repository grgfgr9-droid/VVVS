-- ============================================
-- SaltyTrains - Script Principal Serveur
-- Gestion des événements serveur et système de récompenses
-- ============================================

-- URL Webhook pour les journaux (modifiez ceci avec votre webhook Discord)
local WEBHOOK_URL = "" -- Insérez votre URL de webhook Discord ici


local activeJobs = {}

local function SendWebhook(title, description, color)
    if WEBHOOK_URL == "" or WEBHOOK_URL == nil then
        return
    end
    
    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["type"] = "rich",
            ["color"] = color or 3066993,
            ["footer"] = {
                ["text"] = "SaltyTrains",
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }
    
    PerformHttpRequest(WEBHOOK_URL, function(err, text, headers) end, 'POST', json.encode({
        username = "SaltyTrains",
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

-- ============================================
-- Gestionnaire d'événements : Initialiser le travail de train
-- ============================================
RegisterNetEvent("nc_trains:initiateNetTrain")
AddEventHandler("nc_trains:initiateNetTrain", function()
    local source = source
    local player = GetPlayerFromSource(source)
    
    if not player then
        return
    end
    
    -- Le travail sera suivi lorsqu'il terminera la première station
end)

-- ============================================
-- Gestionnaire d'événements : Créer le train en réseau
-- ============================================
RegisterNetEvent("nc_trains:createNetTrain")
AddEventHandler("nc_trains:createNetTrain", function(trainNetworkIds)
    local source = source
    
    -- Synchronise le train avec tous les clients
    -- Le train est déjà créé côté client
end)

-- ============================================
-- Gestionnaire d'événements : Station terminée
-- ============================================
RegisterNetEvent("nc_trains:completedStation")
AddEventHandler("nc_trains:completedStation", function(mode)
    local source = source
    local player = GetPlayerFromSource(source)
    
    if not player then
        return
    end
    
    -- Initialise le travail s'il n'existe pas
    if not activeJobs[source] then
        activeJobs[source] = {
            mode = mode,
            stationsCompleted = 0,
            startTime = os.time()
        }
    end
    
    -- Incrémente le compteur de stations terminées
    activeJobs[source].stationsCompleted = activeJobs[source].stationsCompleted + 1
    
    -- Calcule la récompense pour cette station
    local rewardConfig = Config.Rewards[mode]
    if rewardConfig then
        local stationReward = math.random(rewardConfig.min, rewardConfig.max)
        
        -- Ajouter l'argent au joueur
        AddMoney(player, stationReward, "cash")
        
        -- Notifier le joueur
        NotifyPlayer(source, string.format("Station terminée ! Vous avez gagné %d$", stationReward), "success")
    end
end)

-- ============================================
-- Gestionnaire d'événements : Ligne terminée
-- ============================================
RegisterNetEvent("nc_trains:completedMetroLine")
AddEventHandler("nc_trains:completedMetroLine", function(mode, completed)
    local source = source
    local player = GetPlayerFromSource(source)
    
    if not player then
        return
    end
    
    local jobData = activeJobs[source]
    
    if not jobData then
        -- Si le travail n'existe pas, le créer (cas où le joueur termine sans s'arrêter aux stations)
        jobData = {
            mode = mode,
            stationsCompleted = 0,
            startTime = os.time()
        }
    end
    
    local rewardConfig = Config.Rewards[mode]
    
    if completed then
        -- Calcule le bonus final
        local bonusAmount = 0
        if rewardConfig and jobData.stationsCompleted > 0 then
            bonusAmount = rewardConfig.bonus * jobData.stationsCompleted
        end
        
        -- Ajouter le bonus au joueur
        if bonusAmount > 0 then
            AddMoney(player, bonusAmount, "cash")
            NotifyPlayer(source, string.format("Ligne terminée ! Bonus final : %d$ (x%d stations)", 
                bonusAmount, jobData.stationsCompleted), "success")
        else
            NotifyPlayer(source, "Ligne terminée !", "success")
        end
        
        -- Calcule le temps total
        local totalTime = os.time() - jobData.startTime
        local minutes = math.floor(totalTime / 60)
        local seconds = totalTime % 60
        
        -- Webhook (seulement si configuré)
        if WEBHOOK_URL ~= "" and WEBHOOK_URL ~= nil then
            SendWebhook(
                "Ligne Terminée",
                string.format(
                    "**Joueur :** %s (%s)\n**Ligne :** %s\n**Stations Terminées :** %d\n**Temps :** %dm %ds\n**Bonus :** %d$",
                    GetPlayerName(source), source, mode, jobData.stationsCompleted, minutes, seconds, bonusAmount
                ),
                3066993 -- Vert
            )
        end
    else
        -- Travail terminé sans achèvement
        NotifyPlayer(source, "Travail terminé", "info")
    end
    
    -- Retirer le travail du tableau
    activeJobs[source] = nil
end)

-- ============================================
-- Gestionnaire d'événements : Joueur déconnecté
-- ============================================
AddEventHandler('playerDropped', function(reason)
    local source = source
    
    -- Retirer le travail s'il existe
    if activeJobs[source] then
        activeJobs[source] = nil
    end
end)

-- ============================================
-- Commande Admin : Réinitialiser le travail d'un joueur
-- ============================================
RegisterCommand("resettrainjob", function(source, args, rawCommand)
    local player = GetPlayerFromSource(source)
    
    if not player then
        return
    end
    
    -- Vérifie si c'est un admin (adaptez ce contrôle à votre système)
    local isAdmin = false
    
    if Config.Framework == "ESX" then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            isAdmin = xPlayer.getGroup() == "admin" or xPlayer.getGroup() == "superadmin"
        end
    elseif Config.Framework == "QBCore" then
        local Player = QBCore.Functions.GetPlayer(source)
        if Player then
            isAdmin = QBCore.Functions.HasPermission(source, "admin")
        end
    end
    
    if isAdmin then
        if args[1] then
            local targetSource = tonumber(args[1])
            if activeJobs[targetSource] then
                activeJobs[targetSource] = nil
                NotifyPlayer(source, string.format("Le travail du joueur %s a été réinitialisé", targetSource), "success")
                NotifyPlayer(targetSource, "Votre travail de train a été réinitialisé par un administrateur", "info")
            else
                NotifyPlayer(source, "Aucun travail actif trouvé pour ce joueur", "error")
            end
        else
            -- Réinitialisation de son propre travail
            if activeJobs[source] then
                activeJobs[source] = nil
                NotifyPlayer(source, "Votre travail a été réinitialisé", "success")
            end
        end
    else
        NotifyPlayer(source, "Vous n'avez pas la permission d'utiliser cette commande", "error")
    end
end, false)

-- ============================================
-- Commande : Vérifier l'état du travail
-- ============================================
RegisterCommand("trainjobstatus", function(source, args, rawCommand)
    local source = source
    local jobData = activeJobs[source]
    
    if jobData then
        local timeElapsed = os.time() - jobData.startTime
        local minutes = math.floor(timeElapsed / 60)
        local seconds = timeElapsed % 60
        
        NotifyPlayer(source, string.format(
            "Travail : %s | Stations : %d | Temps : %dm %ds",
            jobData.mode, jobData.stationsCompleted, minutes, seconds
        ), "info")
    else
        NotifyPlayer(source, "Aucun travail actif", "info")
    end
end, false)

-- ============================================
-- Export : Obtenir les données de travail d'un joueur
-- ============================================
exports('GetPlayerJobData', function(source)
    return activeJobs[source]
end)

-- ============================================
-- Export : Réinitialiser le travail d'un joueur
-- ============================================
exports('ResetPlayerJob', function(source)
    if activeJobs[source] then
        activeJobs[source] = nil
        return true
    end
    return false
end)

-- ============================================
-- Journal de démarrage
-- ============================================
Citizen.CreateThread(function()
    Wait(1000)
    -- Journal silencieux - messages de démarrage supprimés
end)

