-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc

local spawnedNPCs = {} -- Tableau pour suivre les PNJ créés
local currentTrainJob = nil -- Objet contenant toutes les informations du travail en cours
local helpNotificationShown = {} -- Tableau pour savoir si la notification d'aide a été affichée
local lastJobStartTime = 0 -- Timer pour éviter le spam de démarrage de travail

local function preloadTrainModels()
    local trainModels = {
        "freight",
        "metrotrain",
        "freightcont1",
        "freightcar",
        "freightcar2",
        "freightcont2",
        "tankercar",
        "freightgrain"
    }
    
    for _, modelName in ipairs(trainModels) do
        local modelHash = GetHashKey(modelName)
        RequestModel(modelHash)
        
        while not HasModelLoaded(modelHash) do
            Citizen.Wait(500)
        end
    end
end

-- Exécuter le préchargement au démarrage
preloadTrainModels()

local function manageNPC(mode, distance)
    if distance < 200.0 then
        -- Si le PNJ existe déjà, ne rien faire
        if spawnedNPCs[mode] then
            return
        end
        
        local playerPed = PlayerPedId()
        local npcConfig = Config.Positions[mode].NPC
        local npcCoords = npcConfig.coords
        local npcHeading = npcConfig.heading
        local npcModel = GetHashKey(npcConfig.model)
        
        -- Demander le modèle
        RequestModel(npcModel)
        while not HasModelLoaded(npcModel) do
            Citizen.Wait(500)
        end
        
        -- Créer le PNJ
        spawnedNPCs[mode] = CreatePed(4, npcModel, npcCoords.x, npcCoords.y, npcCoords.z - 1.0, npcHeading, false, false)
        
        -- Configurer le PNJ
        SetEntityInvincible(spawnedNPCs[mode], true)
        SetEntityAsMissionEntity(spawnedNPCs[mode], true, true)
        FreezeEntityPosition(spawnedNPCs[mode], true)
        SetBlockingOfNonTemporaryEvents(spawnedNPCs[mode], true)
        SetPedFleeAttributes(spawnedNPCs[mode], 0, 0)
        
        -- Ajouter la cible si le système de cible est activé
        if Config.TargetSystem then
            addTarget(spawnedNPCs[mode], "saltytrains_target_" .. mode, mode)
        end
    else
        -- Si le PNJ existe mais que nous sommes trop loin, supprimez-le
        if not spawnedNPCs[mode] then
            return
        end
        
        if spawnedNPCs[mode] then
            SetEntityAsMissionEntity(spawnedNPCs[mode], false, false)
            DeleteEntity(spawnedNPCs[mode])
            spawnedNPCs[mode] = nil
            
            -- Supprimer la cible si le système de cible est activé
            if Config.TargetSystem then
                exports.ox_target:removeLocalEntity(spawnedNPCs[mode], "saltytrains_target_" .. mode, mode)
            end
        end
    end
end

-- ============================================
-- Thread pour initialiser le système de trains
-- ============================================
Citizen.CreateThread(function()
    -- Attendre que la session réseau ait démarré
    while not NetworkIsSessionStarted() do
        Wait(500)
    end
    
    -- Désactiver l'ouverture forcée des portes de train
    SetTrainsForceDoorsOpen(false)
end)

-- ============================================
-- Thread pour créer les blips sur la carte
-- ============================================
Citizen.CreateThread(function()
    for mode, position in pairs(Config.Positions) do
        local blip = AddBlipForCoord(position.NPC.coords)
        
        SetBlipSprite(blip, Config.Blips[mode] and Config.Blips[mode].sprite or 795)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.Blips[mode] and Config.Blips[mode].scale or 0.8)
        SetBlipColour(blip, Config.Blips[mode] and Config.Blips[mode].color or 5)
        SetBlipAsShortRange(blip, true)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Blips[mode] and Config.Blips[mode].name or "Conducteur de Train")
        EndTextCommandSetBlipName(blip)
    end
end)

-- ============================================
-- Fonction pour créer un objet TrainJob
-- ============================================
local function createTrainJob(mode)
    local jobData = {}
    
    -- Informations de base du travail
    jobData.startTime = GetCloudTimeAsInt()
    jobData.mode = mode
    jobData.startPos = Config.Positions[mode].coords
    jobData.railPos = Config.Positions[mode].railPos
    
    -- Sélectionner une variation aléatoire du train
    local trainVariations = Config.Trains[mode].variations
    local randomVariation = trainVariations[math.random(1, #trainVariations)]
    jobData.trainVariation = randomVariation
    
    -- Créer le train
    jobData.train = CreateMissionTrain(
        jobData.trainVariation,
        jobData.railPos.x,
        jobData.railPos.y,
        jobData.railPos.z,
        Config.Positions[mode].direction,
        true,
        true
    )
    
    -- Configurer le train
    SetTrainSpeed(jobData.train, 0)
    SetTrainCruiseSpeed(jobData.train, 0)
    SetEntityAsMissionEntity(jobData.train, true, false)
    SetTrainState(jobData.train, 0)
    SetVehicleFuelLevel(jobData.train, 100.0)
    DecorSetFloat(jobData.train, "_FUEL_LEVEL", GetVehicleFuelLevel(jobData.train))
    
    -- Enregistrer les wagons du train
    local trainNetworkIds = {}
    for i = 1, 6 do
        local carriage = GetTrainCarriage(jobData.train, i)
        if carriage and DoesEntityExist(carriage) then
            NetworkRegisterEntityAsNetworked(carriage)
            pcall(function()
                SetNetworkVehicleAsGhost(carriage, true)
            end)
            -- Attendre une frame pour s'assurer que l'entité est enregistrée
            Wait(0)
            if DoesEntityExist(carriage) then
                local networkId = NetworkGetNetworkIdFromEntity(carriage)
                if networkId and networkId ~= 0 then
                    table.insert(trainNetworkIds, networkId)
                end
            end
        end
    end
    
    -- Ajouter aussi le train principal
    if DoesEntityExist(jobData.train) then
        Wait(0) -- Attendre une frame pour s'assurer que l'entité est enregistrée
        if DoesEntityExist(jobData.train) then
            local trainNetworkId = NetworkGetNetworkIdFromEntity(jobData.train)
            if trainNetworkId and trainNetworkId ~= 0 then
                table.insert(trainNetworkIds, trainNetworkId)
            end
        end
    end
    
    -- Notifier le serveur
    TriggerServerEvent("nc_trains:createNetTrain", trainNetworkIds)
    
    -- Calculer la vitesse maximale (de km/h en m/s)
    jobData.maxSpeed = math.floor(Config.Trains[mode].maxSpeed / 3.6)
    jobData.emergencyBrake = false
    jobData.isInsideTrain = false
    jobData.isDoorOpen = false
    jobData.speed = 0
    jobData.currentStation = 1
    jobData.isStopping = false
    jobData.cam = nil
    
    -- ============================================
    -- Fonction pour entrer dans le train
    -- ============================================
    function jobData.enterTrain()
        local playerPed = PlayerPedId()
        TaskWarpPedIntoVehicle(playerPed, jobData.train, -1)
        jobData.isInsideTrain = true
        notify(Config.Language.job_started, "primary")
    end
    
    -- ============================================
    -- Fonction pour activer/désactiver la caméra
    -- ============================================
    function jobData.toggleCamera()
        if jobData.cam then
            DestroyAllCams(true)
            RenderScriptCams(false, false, 0, true, true)
            SetFollowPedCamViewMode(1)
            jobData.cam = nil
        else
            jobData.cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
            SetCamActive(jobData.cam, true)
            RenderScriptCams(true, false, 0, true, true)
        end
    end
    
    -- ============================================
    -- Fonction pour définir la vitesse maximale
    -- ============================================
    function jobData.setMaxSpeed(newMaxSpeed)
        if newMaxSpeed then
            jobData.maxSpeed = math.floor(newMaxSpeed / 3.6)
            if jobData.speed > jobData.maxSpeed then
                jobData.speed = jobData.maxSpeed
                SetTrainCruiseSpeed(jobData.train, jobData.speed)
            end
            SendNUIMessage({
                action = "train:updateMaxSpeed",
                data = jobData.maxSpeed
            })
        else
            jobData.maxSpeed = math.floor(Config.Trains[mode].maxSpeed / 3.6)
            SendNUIMessage({
                action = "train:updateMaxSpeed",
                data = jobData.maxSpeed
            })
        end
    end
    
    -- ============================================
    -- Fonction pour augmenter la vitesse
    -- ============================================
    function jobData.increaseSpeed()
        if jobData.isDoorOpen or jobData.emergencyBrake or jobData.isStopping then
            return
        end
        
        local speedRatio = jobData.speed / jobData.maxSpeed
        local acceleration = 0.2 * (1 - speedRatio)
        jobData.speed = jobData.speed + acceleration
        
        if jobData.speed > jobData.maxSpeed then
            jobData.speed = jobData.maxSpeed
        end
        
        SetTrainCruiseSpeed(jobData.train, jobData.speed)
    end
    
    -- ============================================
    -- Fonction pour diminuer la vitesse
    -- ============================================
    function jobData.decreaseSpeed()
        if jobData.isDoorOpen or jobData.emergencyBrake or jobData.isStopping then
            return
        end
        
        local speedRatio = jobData.speed / jobData.maxSpeed
        local deceleration = 0.04 + (speedRatio * 0.1)
        jobData.speed = jobData.speed - deceleration
        
        if jobData.speed < 0 then
            jobData.speed = 0
        end
        
        SetTrainCruiseSpeed(jobData.train, jobData.speed)
    end
    
    -- ============================================
    -- Fonction pour activer/désactiver le frein d'urgence
    -- ============================================
    function jobData.toggleEmergencyBrake()
        if jobData.isDoorOpen or jobData.isStopping then
            return
        end
        
        jobData.emergencyBrake = not jobData.emergencyBrake
        
        if jobData.emergencyBrake then
            SetTrainCruiseSpeed(jobData.train, 0)
            PlaySound(-1, "TIMER_STOP", "HUD_MINI_GAME_SOUNDSET", 0, 0, 1)
        else
            SetTrainCruiseSpeed(jobData.train, jobData.speed)
            PlaySound(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", 0, 0, 1)
        end
    end
    
    -- ============================================
    -- Fonction pour ouvrir/fermer les portes
    -- ============================================
    jobData.isDoorInMotion = false
    function jobData.toggleDoors()
        if jobData.isStopping or jobData.isDoorInMotion then
            return
        end
        
        local trainSpeed = GetEntitySpeed(jobData.train)
        if trainSpeed > 0.1 then
            return
        end
        
        if jobData.isDoorOpen then
            -- Fermer les portes
            SetTrainState(jobData.train, 4)
            Wait(5000)
            PlaySound(-1, "TIMER_STOP", "HUD_MINI_GAME_SOUNDSET", 0, 0, 1)
            jobData.isDoorOpen = false
            jobData.isDoorInMotion = false
        else
            -- Ouvrir les portes
            jobData.isDoorInMotion = true
            jobData.isDoorOpen = true
            SetTrainState(jobData.train, 2)
            Wait(2000)
            jobData.isDoorInMotion = false
            TriggerEvent("nc_trains:doorsOpened")
        end
    end
    
    return jobData
end

-- ============================================
-- Thread principal pour gérer les PNJ et l'interaction
-- ============================================
Citizen.CreateThread(function()
    SetGhostedEntityAlpha(254)
    
    -- Attendre que la session réseau ait démarré
    while not NetworkIsSessionStarted() do
        Wait(500)
    end
    
    -- Faire apparaître tous les PNJ au démarrage (dans les 200 mètres)
    Wait(2000) -- Attendre 2 secondes pour s'assurer que tout est chargé
    local playerCoords = GetEntityCoords(PlayerPedId())
    for mode, position in pairs(Config.Positions) do
        local distance = #(playerCoords - position.NPC.coords)
        if distance < 200.0 then
            manageNPC(mode, distance)
        end
    end
    
    while true do
        local waitTime = 5000 -- Réduit de 10000 à 5000 pour des contrôles plus fréquents
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        for mode, position in pairs(Config.Positions) do
            local distance = #(playerCoords - position.NPC.coords)
            
            -- Gérer le PNJ en fonction de la distance (augmenté à 200 mètres pour un spawn plus rapide)
            if distance < 200.0 then
                manageNPC(mode, distance)
            end
            
            -- Optimiser le temps d'attente en fonction de la distance
            if distance < 50.0 then
                waitTime = 1000
            end
            if distance < 10.0 then
                waitTime = 0
            end
            
            -- Gérer l'interaction si le système de cible n'est pas activé
            if not Config.TargetSystem then
                if distance < 2.0 then
                    if not helpNotificationShown[mode] then
                        helpNotificationShown[mode] = true
                        showHelpNotification(Config.Language.npc_help_notification)
                    end
                    
                    if IsControlJustPressed(0, 38) then -- E
                        local currentTime = GetGameTimer()
                        if lastJobStartTime + 3000 < currentTime then
                            StartTrainJob(mode, position.NPC.coords)
                            lastJobStartTime = currentTime
                        end
                    end
                else
                    if helpNotificationShown[mode] then
                        helpNotificationShown[mode] = false
                        hideHelpNotification()
                    end
                end
            end
        end
        
        Wait(waitTime)
    end
end)

-- ============================================
-- Fonction pour terminer le travail de train
-- ============================================
function EndTrainJob(completed)
    if currentTrainJob then
        TriggerServerEvent("nc_trains:completedMetroLine", currentTrainJob.mode, completed)
        
        SetLocalPlayerAsGhost(false)
        DestroyAllCams(true)
        RenderScriptCams(false, false, 0, true, true)
        SetFollowPedCamViewMode(1)
        
        SetEntityAsMissionEntity(currentTrainJob.train, false, false)
        DeleteMissionTrain(currentTrainJob.train)
        
        SetEntityCoords(PlayerPedId(), Config.Positions[currentTrainJob.mode].endPos)
        
        currentTrainJob = nil
        
        SendNUIMessage({
            action = "train:toggle",
            data = false
        })
        
        notify(Config.Language.job_ended, "primary")
    end
end

-- ============================================
-- Gestionnaire d'événements pour démarrer le travail
-- ============================================
AddEventHandler("saltytrains:startJob", function(mode)
    StartTrainJob(mode)
end)

-- ============================================
-- Fonction principale pour démarrer le travail de train
-- ============================================
function StartTrainJob(mode, npcCoords)
    -- S'il y a déjà un travail actif, le terminer
    if currentTrainJob then
        EndTrainJob()
        return
    end
    
    -- Notifier le serveur
    TriggerServerEvent("nc_trains:initiateNetTrain")
    
    -- Fondu sortant
    DoScreenFadeOut(800)
    Wait(1000)
    
    -- Créer le travail
    currentTrainJob = createTrainJob(mode)
    
    if not currentTrainJob then
        DoScreenFadeIn(800)
        return
    end
    
    -- Entrer dans le train
    currentTrainJob.enterTrain()
    Wait(800)
    DoScreenFadeIn(800)
    
    -- Initialiser l'UI
    local stations = Config.Stations[mode]
    SendNUIMessage({
        action = "train:updateCurrentStation",
        data = stations[currentTrainJob.currentStation].name
    })
    
    currentTrainJob.setMaxSpeed(stations[currentTrainJob.currentStation].newMaxSpeed)
    
    SendNUIMessage({
        action = "train:toggle",
        data = true
    })
    
    SetLocalPlayerAsGhost(true)
    
    -- Variables pour le thread principal du travail
    local missedStationCheck = false
    local frameCount = 0
    local stationArrivalTimes = {}
    local idleTime = 0
    
    -- ============================================
    -- Thread principal pour gérer le travail de train
    -- ============================================
    Citizen.CreateThread(function()
        while currentTrainJob do
            if currentTrainJob.currentStation > #stations then
                break
            end
            
            Wait(0)
            
            if not currentTrainJob then
                return
            end
            
            frameCount = frameCount + 1
            
            -- Obtenir la position de la station actuelle
            local stationPos = stations[currentTrainJob.currentStation].pos
            local trainFrontPos = GetOffsetFromEntityInWorldCoords(currentTrainJob.train, 0.0, -30.0, 0.0)
            local trainCoords = GetEntityCoords(currentTrainJob.train)
            local distanceToStation = #(trainCoords - stationPos)
            local frontDistanceToStation = #(trainFrontPos - stationPos)
            
            -- Vérifier si c'est la station finale
            if distanceToStation <= 10.0 then
                local currentStationData = Config.Stations[mode][currentTrainJob.currentStation]
                if currentStationData.isEnd then
                    EndTrainJob(true)
                    return
                end
            end
            
            -- Gérer les stations qui sont sautées automatiquement
            if distanceToStation <= 10.0 then
                local currentStationData = Config.Stations[mode][currentTrainJob.currentStation]
                if currentStationData.isSkipping then
                    currentTrainJob.currentStation = currentTrainJob.currentStation + 1
                    local nextStationData = Config.Stations[mode][currentTrainJob.currentStation]
                    currentTrainJob.setMaxSpeed(currentStationData.newMaxSpeed)
                    SendNUIMessage({
                        action = "train:updateCurrentStation",
                        data = nextStationData.name
                    })
                end
            end
            
            -- Suivre l'arrivée à la station
            if distanceToStation <= 10.0 then
                if not stationArrivalTimes[currentTrainJob.currentStation] then
                    stationArrivalTimes[currentTrainJob.currentStation] = GetCloudTimeAsInt()
                end
            end
            
            -- Vérifier si la station a été manquée
            if stationArrivalTimes[currentTrainJob.currentStation] then
                local arrivalTime = stationArrivalTimes[currentTrainJob.currentStation]
                if arrivalTime + 10 < GetCloudTimeAsInt() then
                    if not missedStationCheck then
                        local currentStationData = Config.Stations[mode][currentTrainJob.currentStation]
                        if not currentStationData.isSkipping then
                            missedStationCheck = true
                            SetTimeout(2000, function()
                                if not currentTrainJob then
                                    return
                                end
                                
                                if not currentTrainJob.isStopping then
                                    local trainCurrentPos = GetEntityCoords(currentTrainJob.train)
                                    local distanceFromStation = #(trainCurrentPos - stationPos)
                                    
                                    if distanceFromStation >= 50.0 then
                                        local stationData = Config.Stations[currentTrainJob.mode][currentTrainJob.currentStation]
                                        if not stationData.isSkipping then
                                            currentTrainJob.currentStation = currentTrainJob.currentStation + 1
                                            local nextStationData = Config.Stations[currentTrainJob.mode][currentTrainJob.currentStation]
                                            
                                            if not nextStationData then
                                                currentTrainJob.currentStation = currentTrainJob.currentStation - 1
                                                return
                                            end
                                            
                                            currentTrainJob.setMaxSpeed(stationData.newMaxSpeed)
                                            SendNUIMessage({
                                                action = "train:updateCurrentStation",
                                                data = nextStationData.name or "N/A"
                                            })
                                            notify(Config.Language.missed_station, "primary")
                                            missedStationCheck = false
                                        end
                                    else
                                        missedStationCheck = false
                                    end
                                else
                                    missedStationCheck = false
                                end
                            end)
                        end
                    end
                end
            end
            
            -- Dessiner le marqueur de la station (seulement si ce n'est pas une station à sauter)
            local currentStationData = Config.Stations[mode][currentTrainJob.currentStation]
            if not currentStationData.isSkipping then
                local stationX = stationPos.x
                local stationY = stationPos.y
                local stationZ = stationPos.z
                local markerWidth = 3.0
                local markerLength = 55.0
                
                -- Calculer les 4 coins du marqueur
                local corners = {
                    vector3(stationX - markerWidth / 2, stationY - markerLength / 2, stationZ - 0.9),
                    vector3(stationX + markerWidth / 2, stationY - markerLength / 2, stationZ - 0.9),
                    vector3(stationX + markerWidth / 2, stationY + markerLength / 2, stationZ - 0.9),
                    vector3(stationX - markerWidth / 2, stationY + markerLength / 2, stationZ - 0.9)
                }
                
                -- Faire pivoter les points en fonction de l'orientation de la station
                local stationHeading = currentStationData.heading or 0.0
                for i = 1, 4 do
                    corners[i] = rotatePoint(stationPos, corners[i], stationHeading)
                end
                
                -- Déterminer la couleur du marqueur (vert si proche, rouge si loin)
                local markerColor
                if frontDistanceToStation <= 25.0 then
                    markerColor = {0, 255, 0, 40} -- Vert
                else
                    markerColor = {255, 0, 0, 40} -- Rouge
                end
                
                -- Créer les points supérieurs du marqueur
                local topCorners = {
                    vector3(corners[1].x, corners[1].y, corners[1].z + 0.4),
                    vector3(corners[2].x, corners[2].y, corners[2].z + 0.4),
                    vector3(corners[3].x, corners[3].y, corners[3].z + 0.4),
                    vector3(corners[4].x, corners[4].y, corners[4].z + 0.4)
                }
                
                -- Fonction utilitaire pour dessiner un polygone
                local function drawPolygon(p1, p2, p3, color)
                    DrawPoly(p1.x, p1.y, p1.z, p2.x, p2.y, p2.z, p3.x, p3.y, p3.z, color[1], color[2], color[3], color[4])
                    DrawPoly(p3.x, p3.y, p3.z, p2.x, p2.y, p2.z, p1.x, p1.y, p1.z, color[1], color[2], color[3], color[4])
                end
                
                -- Dessiner le marqueur (boîte 3D)
                drawPolygon(corners[1], corners[3], corners[2], markerColor)
                drawPolygon(corners[1], corners[4], corners[3], markerColor)
                drawPolygon(topCorners[1], topCorners[2], topCorners[3], markerColor)
                drawPolygon(topCorners[1], topCorners[3], topCorners[4], markerColor)
                drawPolygon(corners[1], corners[2], topCorners[2], markerColor)
                drawPolygon(corners[1], topCorners[2], topCorners[1], markerColor)
                drawPolygon(corners[4], corners[3], topCorners[3], markerColor)
                drawPolygon(corners[4], topCorners[3], topCorners[4], markerColor)
                drawPolygon(corners[4], topCorners[1], corners[1], markerColor)
                drawPolygon(corners[4], topCorners[4], topCorners[1], markerColor)
                drawPolygon(corners[2], topCorners[3], corners[3], markerColor)
                drawPolygon(corners[2], topCorners[2], topCorners[3], markerColor)
            end
            
            -- Mettre à jour la distance à la station dans l'UI toutes les 100 frames
            if frameCount % 100 == 0 then
                SendNUIMessage({
                    action = "train:updateDistanceToStation",
                    data = distanceToStation
                })
            end
            
            -- Réinitialiser le compteur de frames toutes les 2000 frames
            if frameCount >= 2000 then
                frameCount = 0
            end
        end
    end)
    
    -- ============================================
    -- Thread pour gérer les messages de mission et le délai d'attente
    -- ============================================
    Citizen.CreateThread(function()
        while currentTrainJob do
            if currentTrainJob.currentStation > #stations then
                break
            end
            
            if not currentTrainJob then
                return
            end
            
            -- Afficher le message de contrôle si le train est arrêté et que le joueur est à l'intérieur
            if currentTrainJob.isInsideTrain then
                local trainSpeed = GetEntitySpeed(currentTrainJob.train)
                if trainSpeed < 5.0 then
                    local startTimePlus30 = currentTrainJob.startTime + 30
                    if startTimePlus30 > GetCloudTimeAsInt() then
                        if not helpNotificationShown.w_s then
                            helpNotificationShown.w_s = true
                            PlaySound(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", 0, 0, 1)
                        end
                        DrawMissionText(Config.Language.mission_text_2, 1000)
                    end
                end
            end
            
            -- Afficher le message pour ouvrir les portes lorsque vous êtes près de la station
            local trainSpeed = GetEntitySpeed(currentTrainJob.train)
            if trainSpeed < 1.0 then
                if not currentTrainJob.isStopping then
                    local trainCoords = GetEntityCoords(currentTrainJob.train)
                    local stationPos = stations[currentTrainJob.currentStation].pos
                    local distanceToStation = #(trainCoords - stationPos)
                    
                    if distanceToStation < 30.0 then
                        DrawMissionText(Config.Language.mission_text_1, 1000)
                    end
                end
            end
            
            -- Vérifier le délai d'attente (si le train est arrêté pendant 120 secondes, terminer le travail)
            local trainSpeed = GetEntitySpeed(currentTrainJob.train)
            if trainSpeed < 0.1 then
                idleTime = idleTime + 1
                if idleTime >= 120 then
                    EndTrainJob()
                    return
                end
            else
                idleTime = 0
            end
            
            Wait(1000)
        end
    end)
    
    -- ============================================
    -- Thread pour gérer les commandes du train
    -- ============================================
    Citizen.CreateThread(function()
        local trainModel = GetEntityModel(currentTrainJob.train)
        local exitPressCount = 0
        local lastExitPressTime = 0
        
        while currentTrainJob do
            if currentTrainJob.currentStation > #stations then
                break
            end
            
            local waitTime = 1000
            
            if not currentTrainJob then
                return
            end
            
            if currentTrainJob.isInsideTrain then
                if IsPedInAnyTrain(PlayerPedId()) then
                    waitTime = 0
                    
                    -- Désactiver les commandes de sortie standard
                    DisableControlAction(0, 75, true) -- Exit vehicle
                    DisableControlAction(0, 86, true) -- Vehicle horn
                    
                    -- Commandes d'accélération et de freinage
                    if IsControlPressed(0, 32) then -- W
                        currentTrainJob.increaseSpeed()
                    end
                    
                    if IsControlPressed(0, 31) then -- S
                        currentTrainJob.decreaseSpeed()
                    end
                    
                    -- Commande pour ouvrir/fermer les portes
                    if IsControlJustPressed(0, 38) then -- E
                        currentTrainJob.toggleDoors()
                    end
                    
                    -- Double F pour quitter le travail
                    if IsDisabledControlJustPressed(0, 75) then -- F
                        exitPressCount = exitPressCount + 1
                        local currentTime = GetGameTimer()
                        if currentTime - lastExitPressTime > 1000 then
                            exitPressCount = 0
                        end
                        
                        if exitPressCount >= 2 then
                            EndTrainJob()
                            exitPressCount = 0
                        end
                        
                        lastExitPressTime = currentTime
                    end
                end
            end
            
            Wait(waitTime)
        end
    end)
end

-- ============================================
-- Fonction pour faire pivoter un point autour d'un centre
-- ============================================
function rotatePoint(center, point, angle)
    local rad = math.rad(angle)
    local cos = math.cos(rad)
    local sin = math.sin(rad)
    
    local dx = point.x - center.x
    local dy = point.y - center.y
    
    local rotatedX = center.x + (dx * cos - dy * sin)
    local rotatedY = center.y + (dx * sin + dy * cos)
    
    return vector3(rotatedX, rotatedY, point.z)
end

-- ============================================
-- Gestionnaire d'événements pour l'ouverture des portes
-- ============================================
AddEventHandler("nc_trains:doorsOpened", function()
    local trainCoords = GetEntityCoords(currentTrainJob.train)
    local stations = Config.Stations[currentTrainJob.mode]
    local currentStationData = stations[currentTrainJob.currentStation]
    
    -- Vérifier si c'est la station finale
    if currentStationData.isEnd then
        return
    end
    
    -- Vérifier si c'est une station à sauter
    if currentStationData.isSkipping then
        return
    end
    
    -- Vérifier la distance à la station
    local distanceToStation = #(trainCoords - currentStationData.pos)
    if distanceToStation <= 30.0 then
        local trainSpeed = GetEntitySpeed(currentTrainJob.train)
        if trainSpeed < 0.1 then
            -- Commencer le processus d'attente à la station
            currentTrainJob.isStopping = true
            
            -- Spawn NPCs (seulement pour le métro)
            if SpawnStationNPCs and currentTrainJob.mode == "metro" then
                SpawnStationNPCs(currentTrainJob.train)
            end
            
            startProgress(Config.WaitTime[currentTrainJob.mode] + 4, Config.Language.waiting_at_station)
            Wait(Config.WaitTime[currentTrainJob.mode] * 1000)
            currentTrainJob.isStopping = false
            
            -- Passer à la prochaine station
            currentTrainJob.currentStation = currentTrainJob.currentStation + 1
            currentTrainJob.toggleDoors()
            
            -- Mettre à jour la vitesse maximale si nécessaire
            local nextStationData = Config.Stations[currentTrainJob.mode][currentTrainJob.currentStation]
            currentTrainJob.setMaxSpeed(currentStationData.newMaxSpeed)
            
            -- Mettre à jour l'UI
            SendNUIMessage({
                action = "train:updateCurrentStation",
                data = nextStationData.name
            })
            
            -- Notifier le serveur
            TriggerServerEvent("nc_trains:completedStation", currentTrainJob.mode)
        end
    else
        -- Vous n'êtes pas à la gare, fermez les portes
        notify(Config.Language.not_at_station, "error")
        currentTrainJob.toggleDoors()
    end
end)

-- ============================================
-- Gestionnaire d'événements pour l'arrêt de la ressource
-- ============================================
AddEventHandler("onClientResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end
    
    if currentTrainJob then
        EndTrainJob()
    end
end)

-- ============================================
-- Thread pour gérer le rappel NUI
-- ============================================
Citizen.CreateThread(function()
    local nuiReady = false
    local maxWaitTime = 30000 -- 30 secondes
    local waitTime = 0
    
    RegisterNUICallback("nuiReady", function(data, cb)
        nuiReady = true
        SendNUIMessage({
            action = "train:getConfig",
            data = Config.UI
        })
        cb({})
    end)
    
    -- Attendre que le NUI soit prêt, avec délai d'attente
    while not nuiReady and waitTime < maxWaitTime do
        Wait(1000)
        waitTime = waitTime + 1000
    end
    
    -- Si le NUI ne répond pas, envoyer quand même la config (il le NUI pourrait être déjà chargé)
    if not nuiReady then
        SendNUIMessage({
            action = "train:getConfig",
            data = Config.UI
        })
    end
end)
