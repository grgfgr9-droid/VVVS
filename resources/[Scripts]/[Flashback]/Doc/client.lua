-- Variables de tracking pour le focus NUI
local nuiFocusActive = false

-- Variables pour le médecin NPC d'animation
local reviveMedicPed = nil
local isReviveAnimationInProgress = false
local reviveMedicSpawnCoords = nil
local reviveMedicSpawnHeading = nil

-- Fonction pour obtenir l'état du focus NUI
function lotsoGetNuiFocus()
    return nuiFocusActive
end

-- Override des fonctions SetNuiFocus pour tracking
local originalSetNuiFocus = SetNuiFocus
function lotsoSetNuiFocus(hasKeyboard, hasMouse)
    nuiFocusActive = hasKeyboard or hasMouse
    return originalSetNuiFocus(hasKeyboard, hasMouse)
end

ESX = nil
local doctorPed = nil
local doctorBlip = nil
local isDoctorSpawned = false
local currentDoctorPosition = nil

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
    
    -- ESX chargé avec succès côté client pour le script Docteur
    
    -- Vérifier si ox_target est disponible
    if Config.UseOxTarget then
        if GetResourceState('ox_target') ~= 'started' then
            -- ox_target n'est pas démarré mais Config.UseOxTarget est activé
            -- Basculement vers le système d'interaction classique
            Config.UseOxTarget = false
        else
            -- ox_target détecté et activé pour le script Docteur
        end
    end
    
    -- Attendre un peu puis spawner automatiquement le docteur
    Citizen.Wait(2000)
    if Config.Debug then
        -- Spawn automatique du docteur au démarrage
    end
    lotsoSpawnDoctor()
end)

-- Fonction pour créer le blip du docteur
function lotsoCreateDoctorBlip(coords)
    if doctorBlip then
        RemoveBlip(doctorBlip)
    end
    
    doctorBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(doctorBlip, 61) -- Icône docteur
    SetBlipDisplay(doctorBlip, 4)
    SetBlipScale(doctorBlip, 0.8)
    SetBlipColour(doctorBlip, 1) -- Rouge
    SetBlipAsShortRange(doctorBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Docteur Clandestin")
    EndTextCommandSetBlipName(doctorBlip)
end

-- Fonction pour ajouter la target sur le docteur
function lotsoAddDoctorTarget()
    if not Config.UseOxTarget then return end
    
    if not doctorPed or not DoesEntityExist(doctorPed) then return end
    
    exports.ox_target:addLocalEntity(doctorPed, {
        {
            name = 'doctor_revive',
            icon = Config.TargetOptions.icon,
            label = Config.TargetOptions.label,
            distance = Config.TargetOptions.distance,
            onSelect = function()
                lotsoOpenReviveMenu()
            end
        }
    })
end

-- Fonction pour retirer la target du docteur
function lotsoRemoveDoctorTarget()
    if not Config.UseOxTarget then return end
    
    if doctorPed and DoesEntityExist(doctorPed) then
        exports.ox_target:removeLocalEntity(doctorPed, 'doctor_revive')
    end
end

-- Fonction pour spawner le docteur
function lotsoSpawnDoctor()
    if isDoctorSpawned then return end
    
    -- Choisir une position aléatoire
    local randomIndex = math.random(1, #Config.DoctorPositions)
    currentDoctorPosition = Config.DoctorPositions[randomIndex]
    
    -- Charger le modèle
    RequestModel(GetHashKey(Config.Doctor.model))
    while not HasModelLoaded(GetHashKey(Config.Doctor.model)) do
        Citizen.Wait(1)
    end
    
    -- Créer le PED
    doctorPed = CreatePed(4, GetHashKey(Config.Doctor.model), 
        currentDoctorPosition.x, currentDoctorPosition.y, currentDoctorPosition.z, 
        currentDoctorPosition.h, false, true)
    
    -- Configuration du PED
    SetEntityHealth(doctorPed, 200)
    SetPedArmour(doctorPed, 100)
    SetEntityInvincible(doctorPed, true)
    SetBlockingOfNonTemporaryEvents(doctorPed, true)
    SetPedDiesWhenInjured(doctorPed, false)
    SetPedCanPlayAmbientAnims(doctorPed, false)
    SetPedCanRagdollFromPlayerImpact(doctorPed, false)
    SetEntityCanBeDamaged(doctorPed, false)
    FreezeEntityPosition(doctorPed, true)
    SetEntityCollision(doctorPed, true, true)
    SetPedCanBeTargetted(doctorPed, false)
    SetPedCanBeDraggedOut(doctorPed, false)
    SetPedCanBeKnockedOffVehicle(doctorPed, 1)
    
    -- Créer le blip
    -- lotsoCreateDoctorBlip(currentDoctorPosition) -- BLIP DÉSACTIVÉ
    
    -- Ajouter la target ox_target
    if Config.UseOxTarget then
        Citizen.SetTimeout(100, function() -- Petit délai pour s'assurer que l'entité est complètement créée
            lotsoAddDoctorTarget()
        end)
    end
    
    -- Spawner le médecin d'animation de manière permanente
    Citizen.SetTimeout(500, function() -- Petit délai pour éviter les conflits
        if lotsoSpawnReviveMedicPermanent() then
            if Config.Debug then
                -- Médecin d'animation spawné avec succès
            end
        else
            if Config.Debug then
                -- Échec du spawn du médecin d'animation
            end
        end
    end)
    
    isDoctorSpawned = true
    
    if Config.Debug then
        -- Docteur spawné à la position
    end
    
    -- Programmer le despawn et respawn automatique
    Citizen.SetTimeout(Config.Doctor.despawnTime, function()
        lotsoDespawnDoctor()
        
        -- Respawn automatique après un délai
        Citizen.SetTimeout(5000, function() -- 5 secondes après le despawn
            if Config.Debug then
                -- Respawn automatique du docteur
            end
            lotsoSpawnDoctor()
        end)
    end)
end

-- Fonction pour despawn le docteur
function lotsoDespawnDoctor()
    if not isDoctorSpawned then return end
    
    -- Retirer la target ox_target
    lotsoRemoveDoctorTarget()
    
    -- Nettoyer le médecin d'animation permanent
    lotsoRemoveReviveMedic()
    
    if DoesEntityExist(doctorPed) then
        DeleteEntity(doctorPed)
    end
    
    if doctorBlip then
        RemoveBlip(doctorBlip)
        doctorBlip = nil
    end
    
    doctorPed = nil
    currentDoctorPosition = nil
    isDoctorSpawned = false
    
    if Config.Debug then
        -- Docteur despawné
    end
end

-- Fonction pour trouver les joueurs inconscients à proximité (asynchrone)
function lotsoGetUnconsciousPlayersNearby()
    local players = {}
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local pendingPlayers = 0
    local foundPlayers = {}
    
    if Config.Debug then
        -- Recherche de joueurs inconscients à proximité
    end
    
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local targetPed = GetPlayerPed(player)
            
            if targetPed and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local distance = #(playerCoords - targetCoords)
                
                if distance <= Config.ReviveDistance then
                    local playerId = GetPlayerServerId(player)
                    local playerName = GetPlayerName(player)
                    local health = GetEntityHealth(targetPed)
                    
                    -- Méthodes multiples pour détecter l'état inconscient
                    local isDead = IsEntityDead(targetPed)
                    local isFatallyInjured = IsPedFatallyInjured(targetPed)
                    local isInjured = IsPedInjured(targetPed)
                    local lowHealth = health <= 100
                    
                    -- Vérifications supplémentaires pour wasabi_ambulance ou esx_ambulancejob
                    local isDownedWasabi = false
                    local isDownedESX = false
                    
                    -- Vérifier avec wasabi_ambulance si disponible
                    if GetResourceState('wasabi_ambulance') == 'started' then
                        local success, result = pcall(function()
                            return exports.wasabi_ambulance:isPlayerDead(playerId)
                        end)
                        if success and result then
                            isDownedWasabi = true
                        end
                    end
                    
                    -- Vérifier avec esx_ambulancejob si disponible
                    if GetResourceState('esx_ambulancejob') == 'started' then
                        local success, result = pcall(function()
                            return exports.esx_ambulancejob:isPlayerDead(playerId)
                        end)
                        if success and result then
                            isDownedESX = true
                        end
                    end
                    
                    local isUnconscious = isDead or isFatallyInjured or isInjured or lowHealth or isDownedWasabi or isDownedESX
                    
                    if Config.Debug then
                        -- Joueur analysé pour état inconscient
                    end
                    
                    if isUnconscious then
                        pendingPlayers = pendingPlayers + 1
                        
                        -- Demander les informations du personnage au serveur
                        ESX.TriggerServerCallback('doc:getPlayerCharacterInfo', function(characterInfo)
                            local rpName = characterInfo.rpName or playerName
                            local avatarUrl = characterInfo.avatar or nil
                            
                            -- Avatar par défaut basé sur le nom RP
                            local fallbackAvatar = "https://ui-avatars.com/api/?name=" .. rpName .. "&background=ff4757&color=fff&size=64&font-size=0.6"
                            
                            -- Utiliser l'avatar du personnage ou le fallback
                            local finalAvatar = avatarUrl or fallbackAvatar
                            
                            table.insert(foundPlayers, {
                                id = playerId,
                                name = rpName, -- Utiliser le nom RP au lieu du nom Steam/Discord
                                distance = math.floor(distance),
                                avatar = finalAvatar,
                                fallbackAvatar = fallbackAvatar,
                                health = health,
                                steamName = playerName -- Garder le nom Steam pour référence
                            })
                            
                            pendingPlayers = pendingPlayers - 1
                            
                            if Config.Debug then
                                -- Joueur inconscient ajouté
                            end
                        end, playerId)
                    end
                end
            end
        end
    end
    
    -- Attendre que toutes les requêtes soient terminées
    while pendingPlayers > 0 do
        Citizen.Wait(10)
    end
    
    if Config.Debug then
        -- Total de joueurs inconscients trouvés
    end
    
    return foundPlayers
end

-- Fonction pour fermer l'UI proprement avec fixui intégré
function lotsoCloseUI()
    -- Envoyer le message de fermeture à l'UI
    SendNUIMessage({
        type = 'hideUI'
    })
    
    -- APPLIQUER IMMÉDIATEMENT LA LOGIQUE FIXUI (sans attendre)
    lotsoApplyFixUI()
end

-- Fonction fixUI robuste et indépendante
function lotsoApplyFixUI()
    -- Ne pas forcer les contrôles si le système deathscreen est actif et le joueur est mort
    local function lotsoIsDeathscreenActiveAndDead()
        if GetResourceState('deathscreen') ~= 'started' then return false end
        local ok, dead = pcall(function()
            return exports.deathscreen:isDead()
        end)
        return ok and dead or false
    end

    if lotsoIsDeathscreenActiveAndDead() then
        if Config.Debug then
            -- FixUI ignoré: joueur mort via deathscreen
        end
        return
    end
    if Config.Debug then
        -- Application du fixUI automatique
    end
    
    -- Désactiver le focus NUI de manière agressive avec plusieurs tentatives
    for attempts = 1, 5 do
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
        Citizen.Wait(10)
    end
    
    -- Forcer la réactivation de TOUS les contrôles
    for i = 0, 350 do
        EnableControlAction(0, i, true)
    end
    
    -- Repositionner le curseur au centre de l'écran
    SetCursorLocation(0.5, 0.5)
    
    -- Thread de sécurité renforcé avec vérifications supplémentaires
    Citizen.CreateThread(function()
        for j = 1, 25 do -- Encore plus d'itérations pour une sécurité maximale
            -- Désactiver le focus à nouveau
            SetNuiFocus(false, false)
            SetNuiFocusKeepInput(false)
            
            -- Réactiver tous les contrôles
            for i = 0, 350 do
                EnableControlAction(0, i, true)
            end
            
            -- Vérifications supplémentaires périodiques
            if j % 5 == 0 then
                -- Forcer la désactivation du focus encore une fois
                for k = 1, 3 do
                    SetNuiFocus(false, false)
                    Citizen.Wait(5)
                end
                
                -- Contrôles spéciaux
                EnableControlAction(0, 1, true)   -- Souris X
                EnableControlAction(0, 2, true)   -- Souris Y
                EnableControlAction(0, 24, true)  -- Attaque
                EnableControlAction(0, 25, true)  -- Viser
                EnableControlAction(0, 200, true) -- ESC
                EnableControlAction(0, 202, true) -- Retour
            end
            
            Citizen.Wait(40)
        end
        
        -- Vérification finale et notification
        local finalFocus = lotsoGetNuiFocus()
        if Config.Debug then
            -- FixUI terminé avec succès
        end
        
        -- Si le focus est encore actif après toutes ces tentatives, forcer une dernière fois
        if finalFocus then
            for final = 1, 10 do
                SetNuiFocus(false, false)
                SetNuiFocusKeepInput(false)
                Citizen.Wait(10)
            end
        end
    end)
end

-- Commande d'urgence pour débloquer complètement
RegisterCommand('fixui', function()
    SendNUIMessage({ type = 'hideUI' }) -- Forcer la fermeture de l'UI d'abord
    lotsoApplyFixUI()
end, false)

-- Menu de revive avec UI moderne
function lotsoOpenReviveMenu()
    if Config.Debug then
        -- Ouverture du menu de revive
    end
    
    -- Attendre un petit moment pour s'assurer que tout est bien synchronisé
    Citizen.Wait(100)
    
    local unconsciousPlayers = lotsoGetUnconsciousPlayersNearby()
    
    if Config.Debug then
        -- Ouverture du menu - Patients trouvés
        for i, patient in ipairs(unconsciousPlayers) do
            -- Patient trouvé
        end
    end
    
    -- Obtenir l'argent sale du joueur
    ESX.TriggerServerCallback('doc:getPlayerMoney', function(blackMoney)
        -- Envoyer les données à l'UI
        SendNUIMessage({
            type = 'showUI',
            patients = unconsciousPlayers,
            playerMoney = blackMoney,
            price = Config.Doctor.revivePrice
        })
        
        -- Activer le focus NUI
        SetNuiFocus(true, true)
        
        if Config.Debug then
            -- UI ouverte avec patients et argent sale
        end
    end)
end

-- Callbacks NUI
RegisterNUICallback('closeUI', function(data, cb)
    lotsoApplyFixUI() -- Application directe du fixUI
    if Config.Debug then
        -- UI fermée par callback - fixUI appliqué
    end
    cb('ok')
end)

RegisterNUICallback('revivePlayer', function(data, cb)
    local playerId = data.playerId
    
    if Config.Debug then
        -- Tentative de revive du joueur ID
    end
    
    if playerId and playerId > 0 then
        TriggerServerEvent('doc:requestRevive', playerId)
        ESX.ShowNotification("~b~Demande de réanimation envoyée...", 4000)
    else
        ESX.ShowNotification("~r~Erreur: ID joueur invalide!", 4000)
    end
    
    -- Fermer l'UI après avoir envoyé la demande avec fixUI
    lotsoApplyFixUI()
    cb('ok')
end)

RegisterNUICallback('refreshData', function(data, cb)
    if Config.Debug then
        -- Rafraîchissement des données demandé
    end
    
    -- Attendre un petit moment pour s'assurer que tout est synchronisé
    Citizen.Wait(50)
    
    local unconsciousPlayers = lotsoGetUnconsciousPlayersNearby()
    
    ESX.TriggerServerCallback('doc:getPlayerMoney', function(blackMoney)
        -- Envoyer toutes les données en une fois pour éviter les conflits
        SendNUIMessage({
            type = 'refreshComplete',
            patients = unconsciousPlayers,
            playerMoney = blackMoney,
            price = Config.Doctor.revivePrice
        })
        
        if Config.Debug then
            -- Données rafraîchies: patients, argent sale
            for i, patient in ipairs(unconsciousPlayers) do
                -- Patient rafraîchi
            end
        end
        
        cb('ok')
    end)
end)

-- Callback pour gérer les erreurs d'UI
RegisterNUICallback('error', function(data, cb)
    -- Erreur UI
    lotsoApplyFixUI() -- Appliquer fixUI en cas d'erreur
    cb('ok')
end)

-- Boucle de sécurité renforcée pour surveiller l'état NUI
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2000) -- Vérifier toutes les 2 secondes
        
        -- Vérifications de sécurité
        local hasFocus = lotsoGetNuiFocus()
        local isDeadDeathscreen = false
        if GetResourceState('deathscreen') == 'started' then
            local ok, dead = pcall(function()
                return exports.deathscreen:isDead()
            end)
            isDeadDeathscreen = ok and dead or false
        end
        
        -- Si aucun docteur n'est spawné mais que le focus NUI est actif, corriger
        if not isDoctorSpawned and hasFocus then
            if Config.Debug then
                -- Focus NUI détecté sans docteur actif - Application du fixUI
            end
            if not isDeadDeathscreen then
                lotsoApplyFixUI()
            end
        end
        
        -- Vérification périodique de l'état des contrôles
        if not hasFocus and not isDeadDeathscreen then
            for i = 0, 350 do
                EnableControlAction(0, i, true)
            end
        end
    end
end)

-- Boucle principale d'interaction (seulement si ox_target n'est pas utilisé)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- Touches d'urgence pour fermer l'UI et appliquer fixui (selon configuration)
        if Config.EnableEmergencyKeys and (not Config.EmergencyKeysRequireUIFocus or lotsoGetNuiFocus()) then
            -- Éviter les touches d'urgence si le joueur est mort (deathscreen)
            local skipEmergency = false
            if GetResourceState('deathscreen') == 'started' then
                local ok, dead = pcall(function()
                    return exports.deathscreen:isDead()
                end)
                skipEmergency = ok and dead or false
            end
            if not skipEmergency then
            if IsControlJustPressed(0, 288) then -- F1
                SendNUIMessage({ type = 'hideUI' })
                lotsoApplyFixUI()
                if Config.ShowEmergencyNotifications then
                    ESX.ShowNotification("~g~UI fermée avec F1 (fixUI appliqué)!", 3000)
                end
            end

            if IsControlJustPressed(0, 289) then -- F2 - Super urgence
                SendNUIMessage({ type = 'hideUI' })
                
                -- Double application du fixUI pour les cas extrêmes
                lotsoApplyFixUI()
                Citizen.Wait(100)
                lotsoApplyFixUI()
                
                if Config.ShowEmergencyNotifications then
                    ESX.ShowNotification("~g~Déblocage d'urgence F2 (double fixUI)!", 3000)
                end
            end
            end
        end
        
        -- Utiliser le système classique seulement si ox_target est désactivé
        if not Config.UseOxTarget and isDoctorSpawned and DoesEntityExist(doctorPed) then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local doctorCoords = GetEntityCoords(doctorPed)
            local distance = #(playerCoords - doctorCoords)
            
            if distance <= Config.InteractionDistance then
                -- Afficher le texte d'aide
                ESX.ShowHelpNotification(Config.Text['revive_prompt'])
                
                -- Vérifier l'input
                if IsControlJustReleased(0, 38) then -- E key
                    lotsoOpenReviveMenu()
                end
            end
        else
            Citizen.Wait(500)
        end
    end
end)

-- Events
RegisterNetEvent('doc:spawnDoctor')
AddEventHandler('doc:spawnDoctor', function()
    lotsoSpawnDoctor()
end)

RegisterNetEvent('doc:despawnDoctor')
AddEventHandler('doc:despawnDoctor', function()
    SendNUIMessage({ type = 'hideUI' })
    lotsoApplyFixUI()
    lotsoDespawnDoctor()
end)

RegisterNetEvent('doc:closeUI')
AddEventHandler('doc:closeUI', function()
    SendNUIMessage({ type = 'hideUI' })
    lotsoApplyFixUI()
end)

RegisterNetEvent('doc:revivePlayer')
AddEventHandler('doc:revivePlayer', function()
    local playerPed = PlayerPedId()
    
    -- Animation de revive
    RequestAnimDict("mini@cpr@char_a@cpr_str")
    while not HasAnimDictLoaded("mini@cpr@char_a@cpr_str") do
        Citizen.Wait(1)
    end
    
    -- Restaurer la santé
    SetEntityHealth(playerPed, 200)
    
    -- Clear toute animation de mort
    ClearPedTasksImmediately(playerPed)
    SetPlayerInvincible(PlayerId(), false)
    FreezeEntityPosition(playerPed, false)
end)

-- Fonction pour retirer le médecin NPC d'animation
function lotsoRemoveReviveMedic()
    if reviveMedicPed and DoesEntityExist(reviveMedicPed) then
        if Config.Debug then
            -- Suppression du médecin de réanimation permanent
        end
        DeleteEntity(reviveMedicPed)
        reviveMedicPed = nil
        isReviveAnimationInProgress = false
        reviveMedicSpawnCoords = nil
        reviveMedicSpawnHeading = nil
        
        if Config.Debug then
            -- Médecin de réanimation permanent nettoyé avec succès
        end
    else
        if Config.Debug then
            -- Aucun médecin de réanimation à nettoyer
        end
    end
end

-- Fonction pour spawner le médecin NPC d'animation de manière permanente
function lotsoSpawnReviveMedicPermanent()
    -- Ne pas respawner s'il existe déjà
    if reviveMedicPed and DoesEntityExist(reviveMedicPed) then
        if Config.Debug then
            -- Médecin d'animation déjà existant, pas de respawn
        end
        return reviveMedicPed
    end
    
    -- Utiliser les coordonnées fixes pour spawner le NPC d'animation
    if Config.ReviveMedic and Config.ReviveMedic.useFixedCoords and Config.ReviveMedic.fixedSpawnCoords then
        local randomIndex = math.random(1, #Config.ReviveMedic.fixedSpawnCoords)
        local fixedCoords = Config.ReviveMedic.fixedSpawnCoords[randomIndex]
        
        reviveMedicSpawnCoords = vector3(fixedCoords.x, fixedCoords.y, fixedCoords.z)
        reviveMedicSpawnHeading = fixedCoords.h or 0.0
        
        if Config.Debug then
            -- Spawn permanent du médecin NPC aux coordonnées fixes
        end
    else
        -- Fallback près du docteur principal si pas de coordonnées fixes
        if currentDoctorPosition then
            reviveMedicSpawnCoords = vector3(currentDoctorPosition.x + 3.0, currentDoctorPosition.y + 3.0, currentDoctorPosition.z)
            reviveMedicSpawnHeading = currentDoctorPosition.h or 0.0
            
            if Config.Debug then
                -- Spawn permanent du médecin NPC près du docteur principal
            end
        else
            if Config.Debug then
                -- Pas de position disponible pour le médecin d'animation
            end
            return nil
        end
    end
    
    -- Charger le modèle de médecin
    local medicModel = Config.ReviveMedic and Config.ReviveMedic.model or 's_m_m_paramedic_01'
    RequestModel(GetHashKey(medicModel))
    
    -- Attendre le chargement du modèle avec timeout
    local modelTimeout = 0
    while not HasModelLoaded(GetHashKey(medicModel)) and modelTimeout < 100 do
        Citizen.Wait(10)
        modelTimeout = modelTimeout + 1
    end
    
    if not HasModelLoaded(GetHashKey(medicModel)) then
        if Config.Debug then
            -- Impossible de charger le modèle du médecin
        end
        return false
    end
    
    -- Créer le PED médecin permanent
    reviveMedicPed = CreatePed(4, GetHashKey(medicModel), 
        reviveMedicSpawnCoords.x, reviveMedicSpawnCoords.y, reviveMedicSpawnCoords.z, 
        reviveMedicSpawnHeading, false, true)
    
    if not reviveMedicPed or not DoesEntityExist(reviveMedicPed) then
        if Config.Debug then
            -- Échec de la création du médecin d'animation
        end
        return false
    end
    
    -- Configuration du PED
    SetEntityHealth(reviveMedicPed, 200)
    SetEntityInvincible(reviveMedicPed, true)
    SetBlockingOfNonTemporaryEvents(reviveMedicPed, true)
    SetPedCanPlayAmbientAnims(reviveMedicPed, false)
    SetPedCanRagdollFromPlayerImpact(reviveMedicPed, false)
    SetEntityCanBeDamaged(reviveMedicPed, false)
    FreezeEntityPosition(reviveMedicPed, true)
    SetEntityCollision(reviveMedicPed, true, true)
    SetPedCanBeTargetted(reviveMedicPed, false)
    SetPedCanBeDraggedOut(reviveMedicPed, false)
    SetPedCanBeKnockedOffVehicle(reviveMedicPed, 1)
    SetPedFleeAttributes(reviveMedicPed, 0, 0)
    SetPedCombatAttributes(reviveMedicPed, 17, 1)
    SetPedRandomComponentVariation(reviveMedicPed, false)
    SetEntityAsMissionEntity(reviveMedicPed, true, true)
    
    if Config.Debug then
        -- Médecin NPC d'animation spawné de manière permanente
        -- Position et Heading
    end
    
    return true
end

-- Fonction pour trouver une position sûre à côté du joueur pour l'animation
function lotsoGetSafeSpawnCoordsForAnimation(targetCoords)
    -- Si des coordonnées fixes sont configurées, les utiliser
    if Config.ReviveMedic and Config.ReviveMedic.useFixedCoords and Config.ReviveMedic.fixedSpawnCoords then
        -- Choisir une position aléatoire parmi les coordonnées fixes
        local randomIndex = math.random(1, #Config.ReviveMedic.fixedSpawnCoords)
        local fixedCoords = Config.ReviveMedic.fixedSpawnCoords[randomIndex]
        
        if Config.Debug then
            -- Utilisation de coordonnées fixes pour le médecin d'animation
        end
        
        return vector3(fixedCoords.x, fixedCoords.y, fixedCoords.z), fixedCoords.h or 0.0
    end
    
    -- Sinon, calculer une position sûre autour du joueur
    local attempts = 0
    local maxAttempts = 8
    local radius = Config.ReviveMedic and Config.ReviveMedic.spawnDistance or 3.0
    
    while attempts < maxAttempts do
        local angle = (attempts * 45.0) * (math.pi / 180.0) -- Convertir en radians
        local x = targetCoords.x + (math.cos(angle) * radius)
        local y = targetCoords.y + (math.sin(angle) * radius)
        local z = targetCoords.z
        
        -- Vérifier si la position est valide
        local groundZ = GetGroundZFor_3dCoord(x, y, z + 10.0, false)
        if groundZ and groundZ > 0 then
            if Config.Debug then
                -- Position sûre trouvée pour le médecin d'animation
            end
            return vector3(x, y, groundZ), math.random(0, 360)
        end
        
        attempts = attempts + 1
    end
    
    -- Fallback : utiliser les coordonnées originales avec un petit décalage
    if Config.Debug then
        -- Utilisation des coordonnées fallback pour le médecin d'animation
    end
    return vector3(targetCoords.x + 2.0, targetCoords.y + 2.0, targetCoords.z), 0.0
end

-- Fonction pour faire l'animation de réanimation
function lotsoPerformReviveAnimation(targetPlayerId)
    if isReviveAnimationInProgress then
        if Config.Debug then
            -- Animation déjà en cours, ignorée
        end
        return
    end
    
    -- Vérifier si le médecin d'animation existe
    if not reviveMedicPed or not DoesEntityExist(reviveMedicPed) then
        if Config.Debug then
            -- Aucun médecin d'animation disponible
        end
        return
    end
    
    isReviveAnimationInProgress = true
    local targetPed = GetPlayerPed(GetPlayerFromServerId(targetPlayerId))
    
    if not targetPed or not DoesEntityExist(targetPed) then
        if Config.Debug then
            -- Joueur cible introuvable pour l'animation
        end
        isReviveAnimationInProgress = false
        return
    end
    
    local targetCoords = GetEntityCoords(targetPed)
    
    if Config.Debug then
        -- Début de l'animation de réanimation pour le joueur ID
        -- Position du joueur
    end
    
    -- Utiliser les coordonnées de spawn sauvegardées au lieu des coordonnées actuelles
    local originalCoords = reviveMedicSpawnCoords
    local originalHeading = reviveMedicSpawnHeading
    
    if not originalCoords or not originalHeading then
        if Config.Debug then
            -- Coordonnées d'origine du médecin non définies
        end
        isReviveAnimationInProgress = false
        return
    end
    
    if Config.Debug then
        -- Coordonnées d'origine du médecin
        local currentCoords = GetEntityCoords(reviveMedicPed)
        -- Position actuelle du médecin
    end
    
    -- Arrêter toutes les tâches en cours et débloquer temporairement le médecin
    ClearPedTasksImmediately(reviveMedicPed)
    FreezeEntityPosition(reviveMedicPed, false)
    
    -- Faire marcher le médecin vers le joueur
    local walkSpeed = Config.ReviveMedic and Config.ReviveMedic.walkSpeed or 1.0
    if Config.Debug then
        -- Le médecin se dirige vers le joueur
    end
    
    TaskGoToEntity(reviveMedicPed, targetPed, -1, 1.5, walkSpeed, 1073741824, 0)
    
    -- Attendre que le médecin arrive avec un système de surveillance amélioré
    local timeout = 0
    local maxTimeout = 150 -- 15 secondes
    local lastDistance = 999.0
    
    while timeout < maxTimeout do
        Citizen.Wait(100)
        timeout = timeout + 1
        
        local currentDistance = GetDistanceBetweenCoords(GetEntityCoords(reviveMedicPed), targetCoords, true)
        
        -- Vérifier si le médecin est arrivé
        if currentDistance < 2.0 then
            if Config.Debug then
                -- Médecin arrivé près du joueur
            end
            break
        end
        
        -- Debug périodique
        if Config.Debug and timeout % 20 == 0 then
            -- Médecin en route
        end
        
        -- Vérifier si le médecin est bloqué
        if timeout > 50 and math.abs(currentDistance - lastDistance) < 0.1 then
            if Config.Debug then
                -- Médecin semble bloqué - Nouvelle tentative
            end
            ClearPedTasksImmediately(reviveMedicPed)
            TaskGoToEntity(reviveMedicPed, targetPed, -1, 1.5, walkSpeed, 1073741824, 0)
        end
        
        lastDistance = currentDistance
    end
    
    if timeout >= maxTimeout then
        if Config.Debug then
            -- Timeout atteint - Le médecin n'a pas pu atteindre le joueur
        end
    end
    
    -- Faire regarder le médecin vers le joueur
    TaskTurnPedToFaceEntity(reviveMedicPed, targetPed, 2000)
    Citizen.Wait(1000)
    
    -- Charger l'animation de réanimation
    RequestAnimDict("mini@cpr@char_a@cpr_str")
    while not HasAnimDictLoaded("mini@cpr@char_a@cpr_str") do
        Citizen.Wait(1)
    end
    
    if Config.Debug then
        -- Début de l'animation de réanimation
    end
    
    -- Faire l'animation de réanimation
    TaskPlayAnim(reviveMedicPed, "mini@cpr@char_a@cpr_str", "cpr_pumpchest", 8.0, 8.0, -1, 1, 0, false, false, false)
    
    -- Notification de début
    ESX.ShowNotification("~b~Le médecin commence la réanimation...", 4000)
    
    -- Attendre l'animation (durée configurable)
    local animationDuration = Config.ReviveMedic and Config.ReviveMedic.animationDuration or 5000
    Citizen.Wait(animationDuration)
    
    -- Arrêter l'animation
    ClearPedTasksImmediately(reviveMedicPed)
    
    -- Faire une animation de succès
    TaskPlayAnim(reviveMedicPed, "mp_common", "givetake1_a", 8.0, 8.0, 2000, 1, 0, false, false, false)
    
    -- Notification de succès
    ESX.ShowNotification("~g~Réanimation terminée avec succès!", 5000)
    
    if Config.Debug then
        -- Animation de réanimation terminée
    end
    
    -- Attendre un peu puis faire retourner le médecin à sa position d'origine
    Citizen.Wait(2000)
    
    -- Arrêter toutes les animations et préparer le retour
    ClearPedTasksImmediately(reviveMedicPed)
    
    if Config.Debug then
        -- Le médecin retourne à sa position d'origine
        local currentCoords = GetEntityCoords(reviveMedicPed)
        -- Position actuelle et destination
    end
    
    -- Méthode robuste de retour - Créer un thread séparé pour le retour
    Citizen.CreateThread(function()
        -- S'assurer que le médecin est débloqué
        FreezeEntityPosition(reviveMedicPed, false)
        
        if Config.Debug then
            -- Démarrage du retour du médecin
        end
        
        -- Première tentative : TaskGoToCoordAnyMeans avec coordonnées précises
        TaskGoToCoordAnyMeans(reviveMedicPed, originalCoords.x, originalCoords.y, originalCoords.z, walkSpeed, 0, 0, 786603, 0xbf800000)
        
        -- Surveillance du retour avec mécanismes de sauvetage
        local returnTimeout = 0
        local maxReturnTimeout = 200 -- 20 secondes
        local lastDistance = 999.0
        local stuckCounter = 0
        
        while returnTimeout < maxReturnTimeout do
            Citizen.Wait(100)
            returnTimeout = returnTimeout + 1
            
            local currentDistance = GetDistanceBetweenCoords(GetEntityCoords(reviveMedicPed), originalCoords, true)
            
            -- Si assez proche, arrêter
            if currentDistance < 1.5 then
                if Config.Debug then
                    -- Médecin arrivé à destination
                end
                break
            end
            
            -- Détecter si le médecin est bloqué
            if math.abs(currentDistance - lastDistance) < 0.1 then
                stuckCounter = stuckCounter + 1
            else
                stuckCounter = 0
            end
            
            -- Si bloqué pendant trop longtemps, relancer la tâche
            if stuckCounter > 20 then -- 2 secondes bloqué
                if Config.Debug then
                    -- Médecin bloqué détecté - Nouvelle tentative
                end
                ClearPedTasksImmediately(reviveMedicPed)
                TaskGoToCoordAnyMeans(reviveMedicPed, originalCoords.x, originalCoords.y, originalCoords.z, walkSpeed * 1.5, 0, 0, 786603, 0xbf800000)
                stuckCounter = 0
            end
            
            -- Debug de progression
            if Config.Debug and returnTimeout % 30 == 0 then
                -- Retour en cours
            end
            
            lastDistance = currentDistance
        end
        
        -- Fallback final : toujours repositionner le médecin parfaitement
        if returnTimeout >= maxReturnTimeout then
            if Config.Debug then
                -- Timeout atteint - Téléportation forcée du médecin
            end
        end
        
        -- Dans tous les cas, repositionner parfaitement le médecin à sa position d'origine
        ClearPedTasksImmediately(reviveMedicPed)
        SetEntityCoords(reviveMedicPed, originalCoords.x, originalCoords.y, originalCoords.z, false, false, false, true)
        SetEntityHeading(reviveMedicPed, originalHeading)
        FreezeEntityPosition(reviveMedicPed, true)
        
        if Config.Debug then
            -- Médecin repositionné à sa position d'origine
            local finalCoords = GetEntityCoords(reviveMedicPed)
            -- Position finale
        end
        
        -- Marquer la fin de l'animation
        isReviveAnimationInProgress = false
        
        if Config.Debug then
            -- Animation de réanimation complètement terminée
        end
    end)
end

-- Commande de test pour l'animation de réanimation
RegisterCommand('testanimation', function(source, args, rawCommand)
    if Config.Debug then
        local targetId = tonumber(args[1]) or GetPlayerServerId(PlayerId())
        -- Test d'animation de réanimation pour le joueur ID
        
        -- Vérifier si le médecin d'animation existe
        if not reviveMedicPed or not DoesEntityExist(reviveMedicPed) then
            -- Médecin d'animation non disponible
            return
        end
        
        -- Médecin d'animation trouvé, lancement de l'animation
        lotsoPerformReviveAnimation(targetId)
    else
        -- Le mode debug doit être activé pour utiliser cette commande
    end
end, false)

-- Commande de debug pour afficher l'état du médecin d'animation
RegisterCommand('medicstatus', function(source, args, rawCommand)
    if Config.Debug then
        -- État du médecin d'animation
        -- Médecin existe, Animation en cours
        
        if reviveMedicPed and DoesEntityExist(reviveMedicPed) then
            local coords = GetEntityCoords(reviveMedicPed)
            local heading = GetEntityHeading(reviveMedicPed)
            -- Position actuelle, Heading actuel, Frozen
        end
        
        if reviveMedicSpawnCoords then
            -- Coordonnées de spawn, Heading de spawn
        end
        -- Fin du status
    else
        -- Le mode debug doit être activé pour utiliser cette commande
    end
end, false)

-- Commande de test pour spawner le NPC d'animation (désactivée)
RegisterCommand('spawnmedic', function(source, args, rawCommand)
    if Config.Debug then
        print("^3[DEBUG] Commande spawnmedic désactivée - Le médecin d'animation est maintenant temporaire")
        print("^3[DEBUG] Utilisez /testanimation [ID] pour tester l'animation avec un médecin temporaire")
    end
end, false)

-- Nettoyage lors du déchargement de la ressource
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        lotsoRemoveDoctorTarget()
        lotsoDespawnDoctor()
        SendNUIMessage({ type = 'hideUI' })
        lotsoApplyFixUI()
        lotsoRemoveReviveMedic()
    end
end)

-- Auto-spawn du docteur lors du démarrage de la ressource
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        Citizen.SetTimeout(3000, function() -- Délai pour s'assurer que tout est chargé
            if Config.Debug then
                print("^2[DEBUG] Auto-spawn du docteur au démarrage de la ressource...")
            end
            lotsoSpawnDoctor()
        end)
    end
end)

-- Event pour quand un joueur spawne (s'assurer que le docteur est là)
AddEventHandler('playerSpawned', function()
    if not isDoctorSpawned then
        Citizen.SetTimeout(2000, function()
            if Config.Debug then
                print("^2[DEBUG] Joueur spawné - Vérification du docteur...")
            end
            if not isDoctorSpawned then
                lotsoSpawnDoctor()
            end
        end)
    end
end)

RegisterNetEvent('doc:startReviveAnimation')
AddEventHandler('doc:startReviveAnimation', function(targetPlayerId)
    lotsoPerformReviveAnimation(targetPlayerId)
end)