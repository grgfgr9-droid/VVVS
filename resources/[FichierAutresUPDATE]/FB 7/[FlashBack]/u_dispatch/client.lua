local ESX = nil
local QBCore = nil
local PlayerData = {}
local PlayerProfile = {}
local isDispatchOpen = false
local currentData = {}
local currentJob = nil
local dispatchBlip = nil
local backupBlips = {}
local positionBlips = {}
local isInService = false
local isJobDuty = false -- Variable pour le service ZoneIllegales
local notificationsEnabled = true
local lastMenuTab = nil
local animationPlayed = {}
local lastGunshotAlert = 0
local lastVehicleTheftAlert = 0
local lastJobCheck = 0
-- Ajout : détection du vol de véhicule classique (entrée dans véhicule verrouillé)
local lastClassicTheftAlert = 0
local lastBackupTime = 0
local BACKUP_COOLDOWN = 30 -- secondes
local lastTheftAlert = 0

-- Variable pour stocker le dernier appel reçu
local lastAlert = nil

-- Table pour stocker les blips de notifications
local notificationBlips = {}

-- Table pour stocker les blips des véhicules de service
local serviceVehicleBlips = {}
local lastServiceVehicleUpdate = 0
local lastRefreshTime = 0
local REFRESH_COOLDOWN = 5000 -- 5 secondes de cooldown

-- Fonction pour créer un blip selon le type de notification
function CreateNotificationBlip(notification)
    if not notification.coords then return end
    
    local blipConfig = GetBlipConfigForNotification(notification)
    if not blipConfig then return end

    ----------------------------------------
    -- 1) BLIP PRINCIPAL (icône pistolet)
    ----------------------------------------
    local blip = AddBlipForCoord(notification.coords.x, notification.coords.y, notification.coords.z)
    SetBlipSprite(blip, blipConfig.sprite) 
    SetBlipColour(blip, blipConfig.color)
    SetBlipScale(blip, blipConfig.scale)
    SetBlipAsShortRange(blip, false)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(blipConfig.name)
    EndTextCommandSetBlipName(blip)

    ----------------------------------------
    -- 2) CERCLE AUTOUR DE L'ALERTE (comme backup)
    ----------------------------------------
    local radius = 60.0  -- modifie la taille si besoin
    local zone = AddBlipForRadius(notification.coords.x, notification.coords.y, notification.coords.z, radius)
    SetBlipColour(zone, blipConfig.color)
    SetBlipAlpha(zone, 255)  -- transparence
    SetBlipAsShortRange(zone, false)

    -- STOCKER LES 2 BLIPS
    notificationBlips[notification.id] = {
        icon = blip,
        zone = zone
    }

    -- Suppression auto
    Citizen.SetTimeout(blipConfig.duration, function()
        if notificationBlips[notification.id] then
            if DoesBlipExist(blip) then RemoveBlip(blip) end
            if DoesBlipExist(zone) then RemoveBlip(zone) end
            notificationBlips[notification.id] = nil
        end
    end)
end


-- Fonction pour obtenir la configuration de blip selon le type de notification
function GetBlipConfigForNotification(notification)
    if not Config.Blips.notifications.enabled then
        return nil
    end
    
    local title = notification.title:lower()
    local icon = notification.icon or "fas fa-bell"
    
    -- Chercher une correspondance dans la config
    for key, config in pairs(Config.Blips.notifications.types) do
        if title:find(key) or icon:find(key) then
            return {
                sprite = config.sprite,
                color = config.color,
                scale = config.scale,
                duration = config.duration,
                name = config.name
            }
        end
    end
    
    -- Correspondance spéciale pour les demandes de renfort (backup)
    if icon == 'fas fa-shield-alt' then
        local renfortConfig = Config.Blips.notifications.types['renfort']
        if renfortConfig then
            return {
                sprite = renfortConfig.sprite,
                color = renfortConfig.color,
                scale = renfortConfig.scale,
                duration = renfortConfig.duration,
                name = renfortConfig.name
            }
        end
    end
    
    -- Retourner la config par défaut si aucune correspondance
    local default = Config.Blips.notifications.default
    return {
        sprite = default.sprite,
        color = default.color,
        scale = default.scale,
        duration = default.duration,
        name = default.name
    }
end

-- Fonction pour supprimer un blip de notification
function RemoveNotificationBlip(notificationId)
    if notificationBlips[notificationId] and DoesBlipExist(notificationBlips[notificationId]) then
        RemoveBlip(notificationBlips[notificationId])
        notificationBlips[notificationId] = nil
    end
end

-- Fonction pour supprimer tous les blips de notifications
function ClearAllNotificationBlips()
    for notificationId, blip in pairs(notificationBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    notificationBlips = {}
end

-- Fonction pour créer un blip de véhicule de service
function CreateServiceVehicleBlip(vehicleData)
    if not vehicleData.coords then return end
    
    -- Convertir le hash en nom de véhicule
    local vehicleName = GetDisplayNameFromVehicleModel(vehicleData.vehicleHash)
    if not vehicleName or vehicleName == '' then 
        return 
    end
    
    -- Convertir en minuscules pour la comparaison
    local vehicleNameLower = string.lower(vehicleName)
    
    -- Debug pour voir le nom du véhicule
    
    -- Vérifier si c'est un véhicule de service
    local vehicleConfig = Config.Blips.service_vehicles.vehicle_types[vehicleNameLower]
    if not vehicleConfig then 
        return 
    end
    
    
    local blip = AddBlipForCoord(vehicleData.coords.x, vehicleData.coords.y, vehicleData.coords.z)
    
    SetBlipSprite(blip, vehicleConfig.sprite)
    SetBlipColour(blip, vehicleConfig.color)
    SetBlipScale(blip, Config.Blips.service_vehicles.scale)
    SetBlipAsShortRange(blip, true)
    
    -- Nom du blip sans le nom du joueur
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(vehicleConfig.name)
    EndTextCommandSetBlipName(blip)
    
    -- Stocker le blip avec l'ID du véhicule
    serviceVehicleBlips[vehicleData.netId] = {
        blip = blip,
        data = vehicleData,
        config = vehicleConfig
    }
end

-- Fonction pour mettre à jour un blip de véhicule de service
function UpdateServiceVehicleBlip(vehicleData)
    if not vehicleData.coords then return end
    
    local existingBlip = serviceVehicleBlips[vehicleData.netId]
    if existingBlip and DoesBlipExist(existingBlip.blip) then
        -- Mettre à jour la position
        SetBlipCoords(existingBlip.blip, vehicleData.coords.x, vehicleData.coords.y, vehicleData.coords.z)
        
        -- Mettre à jour les données
        existingBlip.data = vehicleData
    else
        -- Créer un nouveau blip si il n'existe pas
        CreateServiceVehicleBlip(vehicleData)
    end
end

-- Fonction pour supprimer un blip de véhicule de service
function RemoveServiceVehicleBlip(netId)
    local existingBlip = serviceVehicleBlips[netId]
    if existingBlip and DoesBlipExist(existingBlip.blip) then
        RemoveBlip(existingBlip.blip)
        serviceVehicleBlips[netId] = nil
    end
end

-- Fonction pour nettoyer tous les blips de véhicules de service
function ClearAllServiceVehicleBlips()
    for netId, blipData in pairs(serviceVehicleBlips) do
        if DoesBlipExist(blipData.blip) then
            RemoveBlip(blipData.blip)
        end
    end
    serviceVehicleBlips = {}
end

-- Événement pour recevoir les véhicules de service
RegisterNetEvent('dispatch:receiveServiceVehicles')
AddEventHandler('dispatch:receiveServiceVehicles', function(vehicles)
    if not Config.Blips.service_vehicles.enabled then return end
    
    -- Nettoyer les anciens blips
    ClearAllServiceVehicleBlips()
    
    -- Créer les nouveaux blips
    for _, vehicleData in ipairs(vehicles) do
        CreateServiceVehicleBlip(vehicleData)
    end
    
    lastServiceVehicleUpdate = GetGameTimer()
end)

-- Événement pour mettre à jour les véhicules de service
RegisterNetEvent('dispatch:updateServiceVehicles')
AddEventHandler('dispatch:updateServiceVehicles', function(vehicles)
    if not Config.Blips.service_vehicles.enabled then return end
    
    -- Créer une table des véhicules actuels
    local currentVehicles = {}
    for _, vehicleData in ipairs(vehicles) do
        currentVehicles[vehicleData.netId] = vehicleData
    end
    
    -- Supprimer les blips des véhicules qui ne sont plus présents
    for netId, blipData in pairs(serviceVehicleBlips) do
        if not currentVehicles[netId] then
            RemoveServiceVehicleBlip(netId)
        end
    end
    
    -- Créer ou mettre à jour les blips des véhicules actuels
    for _, vehicleData in ipairs(vehicles) do
        UpdateServiceVehicleBlip(vehicleData)
    end
    
    lastServiceVehicleUpdate = GetGameTimer()
end)

-- Thread pour demander périodiquement les véhicules de service
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.Blips.service_vehicles.refresh_rate)
        
        if Config.Blips.service_vehicles.enabled and currentJob then
            -- Vérifier si le joueur a un job autorisé
            local hasAllowedJob = false
            for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
                if currentJob == allowedJob then
                    hasAllowedJob = true
                    break
                end
            end
            
            if hasAllowedJob then
                TriggerServerEvent('dispatch:requestServiceVehicles')
            end
        end
    end
end)

-- Événement pour forcer la réactualisation des blips véhicules
RegisterNetEvent('dispatch:refreshServiceVehicles')
AddEventHandler('dispatch:refreshServiceVehicles', function()
    if Config.Blips.service_vehicles.enabled and currentJob then
        -- Vérifier si le joueur a un job autorisé
        local hasAllowedJob = false
        for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
            if currentJob == allowedJob then
                hasAllowedJob = true
                break
            end
        end
        
        if hasAllowedJob then
            -- Nettoyer les blips existants
            ClearAllServiceVehicleBlips()
            -- Demander une nouvelle liste
            TriggerServerEvent('dispatch:requestServiceVehicles')
        else
        end
    else
    end
end)

-- Événement pour gérer les actions du JavaScript
RegisterNUICallback('refreshServiceVehicles', function(data, cb)
    local currentTime = GetGameTimer()
    
    -- Vérifier le cooldown
    if currentTime - lastRefreshTime < REFRESH_COOLDOWN then
        local remainingTime = math.ceil((REFRESH_COOLDOWN - (currentTime - lastRefreshTime)) / 1000)
        if ESX then 
            ESX.ShowNotification('~r~Veuillez attendre ' .. remainingTime .. ' seconde(s) avant de réactualiser à nouveau.')
        elseif QBCore then 
            QBCore.Functions.Notify('Veuillez attendre ' .. remainingTime .. ' seconde(s) avant de réactualiser à nouveau.', 'error')
        end
        if cb then cb('cooldown') end
        return
    end
    
    lastRefreshTime = currentTime
    
    if Config.Blips.service_vehicles.enabled and currentJob then
        -- Vérifier si le joueur a un job autorisé
        local hasAllowedJob = false
        for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
            if currentJob == allowedJob then
                hasAllowedJob = true
                break
            end
        end
        
        if hasAllowedJob then
            -- Nettoyer les blips existants
            ClearAllServiceVehicleBlips()
            -- Demander une nouvelle liste
            TriggerServerEvent('dispatch:requestServiceVehicles')
            
            -- Notification de succès
            if ESX then 
                ESX.ShowNotification('~g~Blips véhicules réactualisés avec succès!')
            elseif QBCore then 
                QBCore.Functions.Notify('Blips véhicules réactualisés avec succès!', 'success')
            end
        else
            -- Notification d'erreur
            if ESX then 
                ESX.ShowNotification('~r~Vous n\'avez pas accès aux blips véhicules.')
            elseif QBCore then 
                QBCore.Functions.Notify('Vous n\'avez pas accès aux blips véhicules.', 'error')
            end
        end
    else
        -- Notification d'erreur
        if ESX then 
            ESX.ShowNotification('~r~Service véhicules désactivé.')
        elseif QBCore then 
            QBCore.Functions.Notify('Service véhicules désactivé.', 'error')
        end
    end
    
    if cb then cb('ok') end
end)

-- Nettoyer les blips quand le joueur change de job ou se déconnecte
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        ClearAllServiceVehicleBlips()
    end
end)

-- Fonction pour obtenir les données d'un joueur (à adapter selon votre framework)
function GetPlayerData(playerId)
    -- Pour l'instant, on retourne une valeur par défaut
    -- Cette fonction devrait être améliorée pour récupérer les vraies données du serveur
    return { job = 'police' } -- Exemple
end

-- Fonction pour récupérer les données des joueurs depuis le serveur
function RequestPlayerData(playerId)
    TriggerServerEvent('dispatch:requestPlayerData', playerId)
end

-- Événement pour recevoir les données d'un joueur
RegisterNetEvent('dispatch:receivePlayerData')
AddEventHandler('dispatch:receivePlayerData', function(playerId, playerData)
    -- Stocker les données du joueur temporairement
    if not playerDataCache then playerDataCache = {} end
    playerDataCache[playerId] = playerData
end)

Citizen.CreateThread(function()
    if Config.Framework == 'auto' then
        if GetResourceState('es_extended') == 'started' then
            Config.Framework = 'esx'
        elseif GetResourceState('qb-core') == 'started' then
            Config.Framework = 'qbcore'
        end
    end
    
    if Config.Framework == 'esx' then
        ESX = exports['es_extended']:getSharedObject() 

        while ESX.GetPlayerData().job == nil do
            Citizen.Wait(10)
        end
        
        PlayerData = ESX.GetPlayerData()
        currentJob = PlayerData.job.name
    elseif Config.Framework == 'qbcore' then
        QBCore = exports['qb-core']:GetCoreObject()
        
        while QBCore.Functions.GetPlayerData().job == nil do
            Citizen.Wait(10)
        end
        
        PlayerData = QBCore.Functions.GetPlayerData()
        currentJob = PlayerData.job.name
    end

    TriggerServerEvent('dispatch:requestProfile')
    CreateDispatchBlip()
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        local newJob = GetPlayerJob()
        if newJob and newJob ~= currentJob then
            currentJob = newJob
            
            if isDispatchOpen then
                SendNUIMessage({
                    type = 'updateJob',
                    job = currentJob
                })
            end
            
            CreateDispatchBlip()
            -- Nettoyer les blips véhicules lors du changement de job
            ClearAllServiceVehicleBlips()
            TriggerServerEvent('dispatch:requestProfile')
        end
        
        lastJobCheck = GetGameTimer()
    end
end)

function GetPlayerJob()
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerData()
        return xPlayer and xPlayer.job and xPlayer.job.name or nil
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayerData()
        return Player and Player.job and Player.job.name or nil
    end
    return nil
end

if Config.Framework == 'esx' then
    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function(xPlayer)
        PlayerData = xPlayer
        currentJob = PlayerData.job.name
        CreateDispatchBlip()
    end)

    RegisterNetEvent('esx:setJob')
    AddEventHandler('esx:setJob', function(job)
        PlayerData.job = job
        currentJob = job.name
        
        if isDispatchOpen then
            SendNUIMessage({
                type = 'updateJob',
                job = currentJob
            })
            
            Citizen.Wait(100)
            
            TriggerServerEvent('dispatch:requestUnits')
            TriggerServerEvent('dispatch:requestVehicles')
            TriggerServerEvent('dispatch:requestCitizens')
            TriggerServerEvent('dispatch:requestBracelets')
            TriggerServerEvent('dispatch:requestPatients')
            TriggerServerEvent('dispatch:requestRapports')
            TriggerServerEvent('dispatch:requestProfile')
        end
        
        CreateDispatchBlip()
        ClearAllServiceVehicleBlips()
    end)
elseif Config.Framework == 'qbcore' then
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded')
    AddEventHandler('QBCore:Client:OnPlayerLoaded', function()
        PlayerData = QBCore.Functions.GetPlayerData()
        currentJob = PlayerData.job.name
        CreateDispatchBlip()
    end)

    RegisterNetEvent('QBCore:Client:OnJobUpdate')
    AddEventHandler('QBCore:OnJobUpdate', function(JobInfo)
        PlayerData.job = JobInfo
        currentJob = JobInfo.name
        
        if isDispatchOpen then
            SendNUIMessage({
                type = 'updateJob',
                job = currentJob
            })
            
            Citizen.Wait(100)
            
            TriggerServerEvent('dispatch:requestUnits')
            TriggerServerEvent('dispatch:requestVehicles')
            TriggerServerEvent('dispatch:requestCitizens')
            TriggerServerEvent('dispatch:requestBracelets')
            TriggerServerEvent('dispatch:requestPatients')
            TriggerServerEvent('dispatch:requestRapports')
            TriggerServerEvent('dispatch:requestProfile')
        end
        
        CreateDispatchBlip()
        ClearAllServiceVehicleBlips()
    end)
end

function CreateDispatchBlip()
    if dispatchBlip then
        RemoveBlip(dispatchBlip)
        dispatchBlip = nil
    end
end

function HasJobAccess()
    if not Config.Blips.dispatch.jobs then return false end

    for _, job in pairs(Config.Blips.dispatch.jobs) do
        if job == currentJob then
            return true
        end
    end

    return false
end

function IsPoliceJob()
    if not Config.Detection.gunshot.police_jobs then return false end
    
    for _, job in pairs(Config.Detection.gunshot.police_jobs) do
        if job == currentJob then
            return true
        end
    end
    
    return false
end

function ClearPositionBlips()
    for _, blip in pairs(positionBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    positionBlips = {}
end

function CreatePositionBlips(players)
    ClearPositionBlips()

    if not Config.Blips.position.enabled then return end

    for _, player in pairs(players) do
        -- Ignorer si le joueur est en backup
        if player.backupActive then goto continue end

        if player.coords and player.playerId ~= GetPlayerServerId(PlayerId()) then
            local blip = AddBlipForCoord(player.coords.x, player.coords.y, player.coords.z)

            SetBlipSprite(blip, Config.Blips.position.sprite)
            SetBlipColour(blip, Config.Blips.position.color)
            SetBlipScale(blip, Config.Blips.position.scale)
            SetBlipAsShortRange(blip, false)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(player.name .. " - " .. player.badge)
            EndTextCommandSetBlipName(blip)

            table.insert(positionBlips, blip)
        end

        ::continue::
    end

    if Config.Blips.position.duration > 0 then
        Citizen.SetTimeout(Config.Blips.position.duration, function()
            ClearPositionBlips()
        end)
    end
end



RegisterNetEvent('dispatch:backupRequest')
AddEventHandler('dispatch:backupRequest', function(backup)
    CreateBackupBlip(backup)
end)

local activeBackupMarkers = {}

-- =============================
--  BACKUP BLIP FIX VERSION
-- =============================
function CreateBackupBlip(backup)
    print("DEBUG BACKUP COLOR = ", backup.config.blip.color, " SPRITE = ", backup.config.blip.sprite)


    --backup.alertType = "renfort"

    -- SÉCURITÉ : supprimer l'ancien blip si existe
    if backupBlips[backup.id] then
        if DoesBlipExist(backupBlips[backup.id].flag) then
            RemoveBlip(backupBlips[backup.id].flag)
        end
        if DoesBlipExist(backupBlips[backup.id].zone) then
            RemoveBlip(backupBlips[backup.id].zone)
        end
    end

 local cfg = backup.config.blip



    -- =============================
    -- 1️⃣ BLIP DRAPEAU (CENTRE)
    -- =============================
    local flag = AddBlipForCoord(backup.coords.x, backup.coords.y, backup.coords.z)
    SetBlipSprite(flag, cfg.sprite)
    SetBlipColour(flag, cfg.color)
    SetBlipScale(flag, cfg.scale)
    SetBlipAsShortRange(flag, false)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(backup.config.label)
    EndTextCommandSetBlipName(flag)

    -- =============================
    -- 2️⃣ CERCLE REMPLI (OPAQUE)
    -- =============================
    local radius = 60.0 -- taille du cercle (changeable)

    local zone = AddBlipForRadius(backup.coords.x, backup.coords.y, backup.coords.z, radius)
    SetBlipColour(zone, cfg.color)
    SetBlipAlpha(zone, 255)   -- opacité (100 = good / 255 = opaque)
    SetBlipAsShortRange(zone, true)

    -- Enregistrer les deux
    backupBlips[backup.id] = {
        flag = flag,
        zone = zone
    }

    -- Suppression auto après durée
    if cfg.duration > 0 then
        Citizen.SetTimeout(cfg.duration, function()
            if backupBlips[backup.id] then
                if DoesBlipExist(backupBlips[backup.id].flag) then RemoveBlip(backupBlips[backup.id].flag) end
                if DoesBlipExist(backupBlips[backup.id].zone) then RemoveBlip(backupBlips[backup.id].zone) end
                backupBlips[backup.id] = nil
            end
        end)
    end
end

function CreateGunshotBlip(alert)

    -- Supprimer ancien blip si existe
    if notificationBlips[alert.id] then
        local old = notificationBlips[alert.id]
        if DoesBlipExist(old.flag) then RemoveBlip(old.flag) end
        if DoesBlipExist(old.zone) then RemoveBlip(old.zone) end
    end

    local sprite = 110        -- icône "coup de feu"
    local color  = 3          -- rouge ou bleu selon tes choix
    local scale  = 0.9
    local radius = 45.0       -- taille du cercle

    ----------------------------------------
    -- 1) BLIP ICÔNE ARMÉ
    ----------------------------------------
    local flag = AddBlipForCoord(alert.coords.x, alert.coords.y, alert.coords.z)
    SetBlipSprite(flag, sprite)
    SetBlipColour(flag, color)
    SetBlipScale(flag, scale)
    SetBlipAsShortRange(flag, false)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Coup de feu")
    EndTextCommandSetBlipName(flag)

    ----------------------------------------
    -- 2) CERCLE AUTOUR (RADIUS)
    ----------------------------------------
    local zone = AddBlipForRadius(alert.coords.x, alert.coords.y, alert.coords.z, radius)
    SetBlipColour(zone, color)
    SetBlipAlpha(zone, 100)
    SetBlipAsShortRange(zone, false)

    ----------------------------------------
    -- STOCKAGE POUR SUPPRESSION
    ----------------------------------------
    notificationBlips[alert.id] = {
        flag = flag,
        zone = zone
    }

    ----------------------------------------
    -- SUPPRESSION AUTOMATIQUE
    ----------------------------------------
    Citizen.SetTimeout(60000, function()
        if notificationBlips[alert.id] then
            if DoesBlipExist(flag) then RemoveBlip(flag) end
            if DoesBlipExist(zone) then RemoveBlip(zone) end
            notificationBlips[alert.id] = nil
        end
    end)
end






RegisterNetEvent('dispatch:setWaypoint')
AddEventHandler('dispatch:setWaypoint', function(coords)
    SetNewWaypoint(coords.x, coords.y)
end)

RegisterNetEvent('dispatch:updateProfile')
AddEventHandler('dispatch:updateProfile', function(profile)
    PlayerProfile = profile
    notificationsEnabled = profile.notificationsEnabled ~= false
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updatePlayer',
            player = {
                name = PlayerData.name or (Config.Framework == 'qbcore' and PlayerData.charinfo.firstname .. ' ' .. PlayerData.charinfo.lastname) or 'Unknown',
                grade = PlayerData.job.grade_label or PlayerData.job.label,
                badge = profile.badge,
                phone = profile.phone,
                playerId = GetPlayerServerId(PlayerId()),
                notificationsEnabled = notificationsEnabled
            }
        })
    end
end)

RegisterNetEvent('dispatch:receiveUnits')
AddEventHandler('dispatch:receiveUnits', function(jobUnits)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateUnits',
            units = jobUnits
        })
    end
end)

RegisterNetEvent('dispatch:receiveVehicles')
AddEventHandler('dispatch:receiveVehicles', function(jobVehicles)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateVehicles',
            vehicles = jobVehicles
        })
    end
end)

RegisterNetEvent('dispatch:receiveCitizens')
AddEventHandler('dispatch:receiveCitizens', function(jobCitizens)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateCitizens',
            citizens = jobCitizens
        })
    end
end)

RegisterNetEvent('dispatch:receiveBracelets')
AddEventHandler('dispatch:receiveBracelets', function(jobBracelets)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateBracelets',
            bracelets = jobBracelets
        })
    end
end)

RegisterNetEvent('dispatch:receivePatients')
AddEventHandler('dispatch:receivePatients', function(jobPatients)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updatePatients',
            patients = jobPatients
        })
    end
end)

RegisterNetEvent('dispatch:receiveRapports')
AddEventHandler('dispatch:receiveRapports', function(jobRapports)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateRapports',
            rapports = jobRapports
        })
    end
end)

function HasPermission()
    if not Config.Permissions[currentJob] then
        return false
    end

    for _, job in pairs(Config.Permissions[currentJob]) do
        if job == currentJob then
            return true
        end
    end

    return false
end

function OpenDispatch()
    if not HasPermission() then
        if Config.Framework == 'esx' then
          --  ESX.ShowNotification(Config.Locales[Config.Locale].no_access)
        end
        return
    end

    if not isJobDuty then
        if Config.Framework == 'esx' then
            ESX.ShowNotification("Vous devez être en service pour accéder au dispatch.")
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify("Vous devez être en service pour accéder au dispatch.", 'error')
        end
        return
    end

    TriggerServerEvent('dispatch:clearData')

    isDispatchOpen = true
    SetNuiFocus(true, true)

    -- Correction : demander explicitement toutes les données EMS à l'ouverture
    TriggerServerEvent('dispatch:requestData')

    local playerName = PlayerData.name or (Config.Framework == 'qbcore' and PlayerData.charinfo.firstname .. ' ' .. PlayerData.charinfo.lastname) or 'Unknown'

    SendNUIMessage({
        type = 'openDispatch',
        job = currentJob,
        player = {
            name = playerName,
            grade = PlayerData.job.grade_label or PlayerData.job.label,
            badge = PlayerProfile.badge or PlayerData.job.grade_name,
            phone = PlayerProfile.phone or '555-0000',
            playerId = GetPlayerServerId(PlayerId()),
            notificationsEnabled = notificationsEnabled
        },
        config = {
            UnitCodes = Config.UnitCodes,
            Locales = Config.Locales[Config.Locale],
            Notifications = Config.Notifications,
            EMS = Config.EMS
        },
        isInService = isInService
    })
    animationPlayed = {}
    lastMenuTab = nil
end

function CloseDispatch()
    isDispatchOpen = false
    SetNuiFocus(false, false)

    SendNUIMessage({
        type = 'closeDispatch'
    })
    
    ClearPositionBlips()
end

RegisterNUICallback('closeDispatch', function(data, cb)
    CloseDispatch()
    cb('ok')
end)

RegisterNUICallback('requestBackup', function(data, cb)
    local now = GetGameTimer() / 1000
    if now - lastBackupTime < BACKUP_COOLDOWN then
        if ESX then ESX.ShowNotification('Vous devez attendre avant de demander un nouveau backup.')
        elseif QBCore then QBCore.Functions.Notify('Vous devez attendre avant de demander un nouveau backup.', 'error')
        end
        cb('ok')
        return
    end
    lastBackupTime = now
    local coords = GetEntityCoords(PlayerPedId())
    
    PlayRadioAnimation()
    TriggerServerEvent('dispatch:requestBackup', data.level, coords)
    cb('ok')
end)

RegisterNUICallback('toggleService', function(data, cb)
    isInService = data.inService
    TriggerServerEvent('dispatch:toggleService', data.inService)
    cb('ok')
end)

RegisterNUICallback('toggleNotifications', function(data, cb)
    TriggerServerEvent('dispatch:toggleNotifications')
    cb('ok')
end)

RegisterNUICallback('createUnit', function(data, cb)
    TriggerServerEvent('dispatch:createUnit', Config.Locales[Config.Locale].new_unit, 'patrol', data.playerId)
    cb('ok')
end)

RegisterNUICallback('assignPlayerToUnit', function(data, cb)
    TriggerServerEvent('dispatch:assignPlayerToUnit', data.playerId, data.unitId)
    cb('ok')
end)

RegisterNUICallback('removePlayerFromUnit', function(data, cb)
    TriggerServerEvent('dispatch:removePlayerFromUnit', data.playerId)
    cb('ok')
end)

RegisterNUICallback('updateUnitName', function(data, cb)
    TriggerServerEvent('dispatch:updateUnitName', data.unitId, data.name)
    cb('ok')
end)

RegisterNUICallback('deleteUnit', function(data, cb)
    TriggerServerEvent('dispatch:deleteUnit', data.unitId)
    cb('ok')
end)

RegisterNUICallback('updateUnitCode', function(data, cb)
    TriggerServerEvent('dispatch:updateUnitCode', data.unitId, data.code)
    cb('ok')
end)

RegisterNUICallback('contextAction', function(data, cb)
    TriggerServerEvent('dispatch:contextAction', data.action, data.targetId, data.targetType)
    cb('ok')
end)

RegisterNUICallback('addNotification', function(data, cb)
    TriggerServerEvent('dispatch:addNotification', data.message, data.type)
    cb('ok')
end)

RegisterNUICallback('addVehicle', function(data, cb)
    TriggerServerEvent('dispatch:addVehicle', data.plate, data.model, data.reason, data.location, data.color)
    cb('ok')
end)

RegisterNUICallback('updateVehicle', function(data, cb)
    TriggerServerEvent('dispatch:updateVehicle', data.vehicleId, data.plate, data.model, data.reason, data.location, data.color)
    cb('ok')
end)

RegisterNUICallback('deleteVehicle', function(data, cb)
    TriggerServerEvent('dispatch:deleteVehicle', data.vehicleId)
    cb('ok')
end)

RegisterNUICallback('addCitizen', function(data, cb)
    TriggerServerEvent('dispatch:addCitizen', data.firstName, data.lastName, data.reason, data.description, data.color)
    cb('ok')
end)

RegisterNUICallback('updateCitizen', function(data, cb)
    TriggerServerEvent('dispatch:updateCitizen', data.citizenId, data.firstName, data.lastName, data.reason, data.description, data.color)
    cb('ok')
end)


RegisterNUICallback('deleteCitizen', function(data, cb)
    exports['fb_ui']:displayPrompt("Dispatch", "Supprimer le citoyen ?", false, {
        {
            text = 'Supprimer',
            style = { color = 'green', active = true, icon = 'trash' },
            cb = function()
                TriggerServerEvent('dispatch:deleteCitizen', data.citizenId)
                cb('ok')
            end
        },
        {
            text = 'Annuler',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function()
                cb('cancel')
            end
        }
    })
end)

RegisterNUICallback('addBracelet', function(data, cb)
    -- data doit contenir playerId (cible), name, location, description, color
    local targetId = data.playerId or GetPlayerServerId(PlayerId())
    
    -- Continue logique existante (ajout base de données, etc.)
    TriggerServerEvent('dispatch:addBracelet', data.name, data.location, data.description, data.color, targetId)
    cb('ok')
end)

RegisterNUICallback('updateBracelet', function(data, cb)
    TriggerServerEvent('dispatch:updateBracelet', data.braceletId, data.name, data.location, data.description, data.color)
    cb('ok')
end)

RegisterNUICallback('deleteBracelet', function(data, cb)
    TriggerServerEvent('dispatch:deleteBracelet', data.braceletId)
    cb('ok')
end)

RegisterNUICallback('updateProfile', function(data, cb)
    TriggerServerEvent('dispatch:updateProfile', data.badge, data.phone)
    cb('ok')
end)

RegisterNUICallback('alertAction', function(data, cb)
    TriggerServerEvent('dispatch:alertAction', data.alertId, data.action)
    cb('ok')
end)

RegisterNUICallback('showPositions', function(data, cb)
    TriggerServerEvent('dispatch:requestPositions')
    cb('ok')
end)

RegisterNUICallback('tabChanged', function(data, cb)
    if lastMenuTab ~= data.tab then
        SendNUIMessage({
            type = 'playAnimation',
            tab = data.tab
        })
        lastMenuTab = data.tab
    end
    cb('ok')
end)

RegisterNUICallback('requestNearbyPlayers', function(data, cb)
    local players = {}
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local myId = GetPlayerServerId(PlayerId())
    for i = 0, 255 do
        if NetworkIsPlayerActive(i) then
            local ped = GetPlayerPed(i)
            if ped ~= 0 then
                local coords = GetEntityCoords(ped)
                local dist = #(myCoords - coords)
                local serverId = GetPlayerServerId(i)
                if dist <= 5.0 then
                    local name = GetPlayerName(i)
                    local model = GetEntityModel(ped)
                    local gender = (model == GetHashKey('mp_m_freemode_01')) and 'male' or (model == GetHashKey('mp_f_freemode_01') and 'female' or 'other')
                    table.insert(players, {
                        id = serverId,
                        name = name,
                        distance = math.floor(dist),
                        gender = gender,
                        isSelf = (serverId == myId)
                    })
                end
            end
        end
    end
    cb(players)
end)

RegisterNUICallback('pingBracelet', function(data, cb)
    TriggerServerEvent('dispatch:pingBracelet', data.braceletId)
    cb({ success = true })
end)

RegisterNetEvent('Exost:client:PublicService:DutyState')
AddEventHandler('Exost:client:PublicService:DutyState', function(state)
    isJobDuty = state
    -- Synchronisation avec le service du dispatch
    if state ~= isInService then
        isInService = state
        TriggerServerEvent('dispatch:toggleService', state)
        
        -- Si le dispatch est ouvert, on met à jour l'interface
        if isDispatchOpen then
            SendNUIMessage({
                type = 'openDispatch', -- On rafraichit les données
                job = currentJob,
                isInService = isInService
            })
        end
    end
end)

Citizen.CreateThread(function()
    Citizen.Wait(2000)
    TriggerServerEvent('Exost:server:PublicService:CheckDuty')
end)

RegisterNetEvent('dispatch:updateData')
AddEventHandler('dispatch:updateData', function(data)
    -- Correction : stocker toutes les données reçues (patients, rapports, etc.)
    for k, v in pairs(data) do
        currentData[k] = v
    end
    if isDispatchOpen then
        SendNUIMessage({
            type = 'updateData',
            data = currentData
        })
    else
        if data and data.notifications and #data.notifications > 0 then
            local notif = data.notifications[#data.notifications]
            notif.author = notif.author or "Système"
            notif.timestamp = notif.timestamp or os.time()
            notif.icon = notif.icon or "fas fa-bell"
            notif.color = notif.color or "#e67e22"
            notif.type = notif.type or "alert"
            
            -- Stocker le dernier appel pour les keymappings
            lastAlert = notif
            
            CreateNotificationBlip(notif)
            SendNUIMessage({
                type = 'showAlert',
                notification = notif
            })
        end
    end
end)

RegisterNUICallback('addPatient', function(data, cb)
    TriggerServerEvent('dispatch:addPatient', data)
    cb('ok')
end)
RegisterNUICallback('updatePatient', function(data, cb)
    TriggerServerEvent('dispatch:updatePatient', data)
    cb('ok')
end)
RegisterNUICallback('deletePatient', function(data, cb)
    TriggerServerEvent('dispatch:deletePatient', data.patientId)
    cb('ok')
end)
RegisterNUICallback('addRapport', function(data, cb)
    TriggerServerEvent('dispatch:addRapport', data)
    cb('ok')
end)
RegisterNUICallback('updateRapport', function(data, cb)
    TriggerServerEvent('dispatch:updateRapport', data)
    cb('ok')
end)
RegisterNUICallback('deleteRapport', function(data, cb)
    exports['fb_ui']:displayPrompt("Dispatch", "Supprimer le rapport ?", false, {
        {
            text = 'Supprimer',
            style = { color = 'green', active = true, icon = 'trash' },
            cb = function()
                TriggerServerEvent('dispatch:deleteRapport', data.rapportId)
                cb('ok')
            end
        },
        {
            text = 'Annuler',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function()
                cb('cancel')
            end
        }
    })
end)

RegisterNetEvent('dispatch:showPositions')
AddEventHandler('dispatch:showPositions', function(players)
    CreatePositionBlips(players)
end)



RegisterNetEvent('dispatch:notification')
AddEventHandler('dispatch:notification', function(message, type)
    if isDispatchOpen then
        SendNUIMessage({
            type = 'notification',
            message = message,
            notificationType = type
        })
    end
end)

RegisterNetEvent('dispatch:newAlert')
AddEventHandler('dispatch:newAlert', function(alert)
    -- Stocker le dernier appel pour les keymappings
    lastAlert = alert
end)

RegisterCommand('dispatch', function()
    if isDispatchOpen then
        CloseDispatch()
    else
        OpenDispatch()
    end
end)

RegisterCommand('take_last_alert', function()
    if lastAlert then
        TriggerServerEvent('dispatch:alertAction', lastAlert.id, 'take')
        if Config.Framework == 'esx' then
            ESX.ShowNotification('🚔 Prise du dernier appel')
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify('🚔 Prise du dernier appel', 'success')
        end
    else
        if Config.Framework == 'esx' then
            ESX.ShowNotification('🚔 Aucun appel récent')
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify('🚔 Aucun appel récent', 'error')
        end
    end
end)

RegisterCommand('refuse_last_alert', function()
    if lastAlert then
        TriggerServerEvent('dispatch:alertAction', lastAlert.id, 'refuse')
        if Config.Framework == 'esx' then
            ESX.ShowNotification('🚔 Refus du dernier appel')
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify('🚔 Refus du dernier appel', 'error')
        end
    else
        if Config.Framework == 'esx' then
            ESX.ShowNotification('🚔 Aucun appel récent')
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify('🚔 Aucun appel récent', 'error')
        end
    end
end)
Citizen.CreateThread(function()
    Citizen.Wait(5000)
    TriggerServerEvent('dispatch:requestProfile')
end)

RegisterKeyMapping('dispatch', '🚔 ' .. Config.Locales[Config.Locale].open_dispatch, 'keyboard', 'F6')
RegisterKeyMapping('take_last_alert', '🚔 Prendre le dernier appel', 'keyboard', 'F7')
RegisterKeyMapping('refuse_last_alert', '🚔 Refuser le dernier appel', 'keyboard', 'F8')

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.Blips.position.refresh_rate or 15000)

        if isDispatchOpen and isInService then
            local coords = GetEntityCoords(PlayerPedId())
            local street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
            local inVehicle = IsPedInAnyVehicle(PlayerPedId(), false)
            
            TriggerServerEvent('dispatch:updatePosition', coords, street, inVehicle)
        end
    end
end)

Citizen.CreateThread(function()
    if not Config.Detection.gunshot.enabled then 
        if Config.Framework == 'esx' then
            ESX.ShowNotification('❌ Détection des coups de feu désactivée')
        elseif Config.Framework == 'qbcore' then
            QBCore.Functions.Notify('❌ Détection des coups de feu désactivée', 'error')
        end
        return 
    end
    
    if Config.Framework == 'esx' then
        ESX.ShowNotification('✅ Détection des coups de feu activée')
    elseif Config.Framework == 'qbcore' then
        QBCore.Functions.Notify('✅ Détection des coups de feu activée', 'success')
    end
    
    while true do
        Citizen.Wait(100)
        local playerPed = PlayerPedId()
        
        if IsPedShooting(playerPed) then
            local currentTime = GetGameTimer()
            
            if currentTime - lastGunshotAlert < Config.Detection.gunshot.delay_between_alerts then
                goto continue
            end
            
            local weapon = GetSelectedPedWeapon(playerPed)
            
            if IsWeaponExcluded(weapon) then
                goto continue
            end
            
            local isSilenced = Config.Detection.gunshot.silenced_weapons_ignored and IsPedCurrentWeaponSilenced(playerPed)
            if isSilenced then
                goto continue
            end
            
            if Config.Detection.gunshot.exclude_police_jobs and IsPoliceJob() then
                goto continue
            end
            
            local playerCoords = GetEntityCoords(playerPed)
            local witnessed = false
            
            if Config.Detection.gunshot.witness_required then
                for _, ped in ipairs(GetGamePool('CPed')) do
                    if DoesEntityExist(ped) and not IsPedAPlayer(ped) and not IsPedDeadOrDying(ped) then
                        local pedCoords = GetEntityCoords(ped)
                        local distance = #(playerCoords - pedCoords)
                        
                        if distance <= Config.Detection.gunshot.witness_range then
                            if HasEntityClearLosToEntity(ped, playerPed, 17) then
                                witnessed = true
                                break
                            end
                        end
                    end
                end
            else
                witnessed = true
            end
            
            if witnessed then
                local weaponNames = {
                    [`WEAPON_PISTOL`] = "Pistolet",
                    [`WEAPON_COMBATPISTOL`] = "Pistolet de combat",
                    [`WEAPON_ASSAULTRIFLE`] = "Fusil d'assaut",
                    [`WEAPON_SMG`] = "SMG",
                    [`WEAPON_MICROSMG`] = "Micro SMG",
                    [`WEAPON_CARBINERIFLE`] = "Carabine",
                    [`WEAPON_ADVANCEDRIFLE`] = "Fusil avancé",
                    [`WEAPON_MG`] = "Mitrailleuse",
                    [`WEAPON_COMBATMG`] = "Mitrailleuse de combat",
                    [`WEAPON_PUMPSHOTGUN`] = "Fusil à pompe",
                    [`WEAPON_SAWNOFFSHOTGUN`] = "Fusil à canon scié",
                    [`WEAPON_ASSAULTSHOTGUN`] = "Fusil d'assaut",
                    [`WEAPON_BULLPUPSHOTGUN`] = "Fusil bullpup",
                    [`WEAPON_MUSKET`] = "Mousquet",
                    [`WEAPON_HEAVYSHOTGUN`] = "Fusil lourd",
                    [`WEAPON_DBSHOTGUN`] = "Fusil double canon",
                    [`WEAPON_AUTOSHOTGUN`] = "Fusil automatique",
                    [`WEAPON_MACHETE`] = "Machette",
                    [`WEAPON_SWITCHBLADE`] = "Couteau à cran d'arrêt",
                    [`WEAPON_REVOLVER`] = "Revolver",
                    [`WEAPON_SNSPISTOL`] = "Pistolet SNS",
                    [`WEAPON_HEAVYPISTOL`] = "Pistolet lourd",
                    [`WEAPON_VINTAGEPISTOL`] = "Pistolet vintage",
                    [`WEAPON_FLAREGUN`] = "Pistolet à fusée éclairante",
                    [`WEAPON_MARKSMANPISTOL`] = "Pistolet de précision",
                    [`WEAPON_PISTOL50`] = "Pistolet .50",
                    [`WEAPON_APPISTOL`] = "Pistolet AP",
                    [`WEAPON_STUNGUN`] = "Pistolet paralysant",
                    [`WEAPON_PETROLCAN`] = "Bidon d'essence",
                    [`WEAPON_MINIGUN`] = "Minigun",
                    [`WEAPON_GRENADE`] = "Grenade",
                    [`WEAPON_STICKYBOMB`] = "Bombe collante",
                    [`WEAPON_SMOKEGRENADE`] = "Grenade fumigène",
                    [`WEAPON_BZGAS`] = "Gaz BZ",
                    [`WEAPON_MOLOTOV`] = "Cocktail Molotov",
                    [`WEAPON_FIREEXTINGUISHER`] = "Extincteur",
                    [`WEAPON_PETROLCAN`] = "Bidon d'essence",
                    [`WEAPON_FLARE`] = "Fusée éclairante",
                    [`WEAPON_DOUBLEACTION`] = "Revolver double action"
                }
                
                local weaponLabel = weaponNames[weapon] or "Arme inconnue"
                local streetHash = GetStreetNameAtCoord(playerCoords.x, playerCoords.y, playerCoords.z)
                local streetName = GetStreetNameFromHashKey(streetHash)
                
                local description = string.format("<span class=\"bold-text\">%s</span>", streetName)
                TriggerServerEvent("dispatch:sendDispatchNotification", {
                    job = "police",
                    title = Config.Locales[Config.Locale].gunshot,
                    description = description,
                    icon = "fas fa-gun",
                    color = "#2196F3",
                    coords = playerCoords
                })
                lastGunshotAlert = currentTime
                Citizen.Wait(Config.Detection.gunshot.delay_between_alerts)
            end
        end
        
        ::continue::
    end
end)

-- Thread carjacking (menace d'un PNJ dans un véhicule)
Citizen.CreateThread(function()
    if not Config.Detection.vehicle_theft.enabled then return end
    while true do
        Citizen.Wait(100)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local weapon = GetSelectedPedWeapon(playerPed)
        if weapon ~= GetHashKey("WEAPON_UNARMED") and IsPlayerFreeAiming(PlayerId()) then
            local isAiming, targetEntity = GetEntityPlayerIsFreeAimingAt(PlayerId())
            if isAiming and DoesEntityExist(targetEntity) and IsPedInAnyVehicle(targetEntity, false) then
                if not IsPedAPlayer(targetEntity) and not IsPedDeadOrDying(targetEntity) then
                    local vehicle = GetVehiclePedIsIn(targetEntity, false)
                    local vehicleCoords = GetEntityCoords(vehicle)
                    local distance = #(playerCoords - vehicleCoords)
                    if distance <= Config.Detection.vehicle_theft.detection_range then
                        local currentTime = GetGameTimer()
                        if currentTime - lastTheftAlert >= 30000 then
                            ProcessVehicleTheft(targetEntity, vehicle, playerCoords)
                            lastTheftAlert = currentTime
                        end
                    end
                end
            end
        end
    end
end)

-- Thread vol classique (entrée dans véhicule verrouillé)
Citizen.CreateThread(function()
    if not Config.Detection.vehicle_theft.enabled then return end
    while true do
        Citizen.Wait(200)
        local playerPed = PlayerPedId()
        if IsPedTryingToEnterALockedVehicle(playerPed) then
            local vehicle = GetVehiclePedIsTryingToEnter(playerPed)
            if DoesEntityExist(vehicle) then
                local lockStatus = GetVehicleDoorLockStatus(vehicle)
                if lockStatus == 2 or lockStatus == 4 or lockStatus == 7 then -- locked states
                    local currentTime = GetGameTimer()
                    if currentTime - lastTheftAlert > 30000 then -- anti-spam 30s
                        local vehicleModel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
                        local plate = GetVehicleNumberPlateText(vehicle)
                        local playerCoords = GetEntityCoords(playerPed)
                        local streetHash = GetStreetNameAtCoord(playerCoords.x, playerCoords.y, playerCoords.z)
                        local streetName = GetStreetNameFromHashKey(streetHash)
                        local description = string.format("Modèle <span class=\"bold-text\">%s</span> Plaque <span class=\"bold-text\">%s</span> <span class=\"bold-text\">%s</span>", vehicleModel, plate, streetName)
                        local job = "police"
                        TriggerServerEvent("dispatch:sendDispatchNotification", {
                            job = job,
                            title = Config.Locales[Config.Locale].armed_car_theft,
                            description = description,
                            icon = "fas fa-car",
                            color = "#dc3545",
                            coords = playerCoords
                        })
                        lastTheftAlert = currentTime
                    end
                end
            end
        end
    end
end)

function ProcessVehicleTheft(npc, vehicle, playerCoords)
    local vehicleModel = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    local plate = GetVehicleNumberPlateText(vehicle)
    local streetHash = GetStreetNameAtCoord(playerCoords.x, playerCoords.y, playerCoords.z)
    local streetName = GetStreetNameFromHashKey(streetHash)
    
    Citizen.CreateThread(function()
        local playerPed = PlayerPedId()
        
        TaskVehicleTempAction(npc, vehicle, 27, 1000)
        Citizen.Wait(1000)
        
        TaskLeaveVehicle(npc, vehicle, 256)
        Citizen.Wait(2000)
        
        local npcCoords = GetEntityCoords(npc)
        local distanceToPlayer = #(npcCoords - playerCoords)
        
        if distanceToPlayer < 10.0 then
            local chance = math.random(1, 100)
            if chance <= 30 then
                GiveWeaponToPed(npc, GetHashKey("WEAPON_PISTOL"), 100, false, true)
                SetPedCombatAbility(npc, 100)
                SetPedCombatRange(npc, 2)
                SetPedCombatAttributes(npc, 46, true)
                SetPedCombatAttributes(npc, 5, true)
                SetPedFleeAttributes(npc, 0, 0)
                SetBlockingOfNonTemporaryEvents(npc, true)
                
                TaskCombatPed(npc, playerPed, 0, 16)
                
                Citizen.Wait(5000)
                
                if DoesEntityExist(npc) and IsPedInCombat(npc, playerPed) then
                    local shootChance = math.random(1, 100)
                    if shootChance <= 70 then
                        TaskShootAtEntity(npc, playerPed, 1000, GetHashKey("FIRING_PATTERN_SINGLE_SHOT"))
                    end
                end
                
                Citizen.Wait(10000)
                
                if DoesEntityExist(npc) then
                    TaskSmartFleePed(npc, playerPed, 500.0, -1, false, false)
                    Citizen.Wait(5000)
                    SetPedAsNoLongerNeeded(npc)
                end
            else
                RemoveAllPedWeapons(npc, true)
                SetPedCombatAbility(npc, 0)
                SetPedFleeAttributes(npc, 0, 0)
                SetBlockingOfNonTemporaryEvents(npc, true)
                ClearPedTasks(npc)
                TaskSmartFleePed(npc, playerPed, 500.0, -1, false, false)
                SetPedAsNoLongerNeeded(npc)
            end
        else
            RemoveAllPedWeapons(npc, true)
            SetPedCombatAbility(npc, 0)
            SetPedFleeAttributes(npc, 0, 0)
            SetBlockingOfNonTemporaryEvents(npc, true)
            ClearPedTasks(npc)
            TaskSmartFleePed(npc, playerPed, 500.0, -1, false, false)
            SetPedAsNoLongerNeeded(npc)
        end
    end)
    
    local description = string.format("Modèle <span class=\"bold-text\">%s</span> Plaque <span class=\"bold-text\">%s</span> <span class=\"bold-text\">%s</span>", vehicleModel, plate, streetName)
    local job = 'police'
    TriggerServerEvent('dispatch:sendDispatchNotification', {
        job = job,
        title = Config.Locales[Config.Locale].armed_car_theft,
        description = description,
        icon = 'fas fa-car',
        color = '#dc3545',
        coords = playerCoords
    })
end

function IsWeaponExcluded(weapon)
    if not Config.Detection.gunshot.excluded_weapons then return false end
    
    for _, excludedWeapon in pairs(Config.Detection.gunshot.excluded_weapons) do
        if weapon == GetHashKey(excludedWeapon) then
            return true
        end
    end
    
    return false
end

function SendDispatchNotification(job, title, description, icon, color, coords)
    -- On suppose que description est déjà formatée avec <span class="bold-text">...</span>
    TriggerServerEvent('dispatch:sendDispatchNotification', {
        job = job,
        title = title,
        description = description,
        icon = icon or 'fas fa-bell',
        color = color or '#e74c3c',
        coords = coords
    })
end

exports('SendNotification', SendDispatchNotification)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        ClearPositionBlips()
        ClearAllNotificationBlips()
        if dispatchBlip then
            RemoveBlip(dispatchBlip)
        end
        for _, blip in pairs(backupBlips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
    end
end)

function ApplyBraceletUniversal()
    local ped = PlayerPedId()
    local model = GetEntityModel(ped)
    local isMale = (model == GetHashKey('mp_m_freemode_01'))
    local chain_1 = isMale and 11 or 8
    local chain_2 = 0
    SetPedComponentVariation(ped, 7, chain_1, chain_2, 0)
    if exports['illenium-appearance'] then
        exports['illenium-appearance']:setPedComponent(ped, {component_id = 7, drawable = chain_1, texture = chain_2})
    end
end

RegisterNetEvent('dispatch:applyBracelet')
AddEventHandler('dispatch:applyBracelet', function()
    local ped = PlayerPedId()
    local model = GetEntityModel(ped)
    ApplyBraceletUniversal()
end)

if ESX and exports['esx_skin'] then
    AddEventHandler('skinchanger:modelLoaded', function()
        local ped = PlayerPedId()
        local model = GetEntityModel(ped)
        local isMale = (model == GetHashKey('mp_m_freemode_01'))
        local chain_1 = isMale and 11 or 8
        if GetPedDrawableVariation(ped, 7) ~= chain_1 then
            ApplyBraceletUniversal()
        end
    end)
    AddEventHandler('skinchanger:loadSkin', function()
        local ped = PlayerPedId()
        local model = GetEntityModel(ped)
        local isMale = (model == GetHashKey('mp_m_freemode_01'))
        local chain_1 = isMale and 11 or 8
        if GetPedDrawableVariation(ped, 7) ~= chain_1 then
            ApplyBraceletUniversal()
        end
    end)
end

if exports['illenium-appearance'] then
    RegisterNetEvent('illenium-appearance:appearanceChanged')
    AddEventHandler('illenium-appearance:appearanceChanged', function()
        local ped = PlayerPedId()
        local model = GetEntityModel(ped)
        local isMale = (model == GetHashKey('mp_m_freemode_01'))
        local chain_1 = isMale and 11 or 8
        if GetPedDrawableVariation(ped, 7) ~= chain_1 then
            ApplyBraceletUniversal()
        end
    end)
    RegisterNetEvent('illenium-appearance:outfitEquipped')
    AddEventHandler('illenium-appearance:outfitEquipped', function()
        local ped = PlayerPedId()
        local model = GetEntityModel(ped)
        local isMale = (model == GetHashKey('mp_m_freemode_01'))
        local chain_1 = isMale and 11 or 8
        if GetPedDrawableVariation(ped, 7) ~= chain_1 then
            ApplyBraceletUniversal()
        end
    end)
end

Citizen.CreateThread(function()
    Citizen.Wait(5000)
    TriggerServerEvent('dispatch:checkBracelet')
end)

-- Thread de démarrage : attend que ESX soit chargé et que le joueur soit loaded
Citizen.CreateThread(function()
    if ESX then
        while ESX == nil do Citizen.Wait(100) end
        while not ESX.IsPlayerLoaded() do Citizen.Wait(100) end
    end
    Citizen.Wait(2000)
    TriggerServerEvent('dispatch:checkBracelet')
end)

-- Sur onResourceStart, attends 5 secondes avant de demander la vérification du bracelet
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Citizen.Wait(5000)
        TriggerServerEvent('dispatch:checkBracelet')
    end
end)

RegisterNetEvent('dispatch:showBraceletMarker')
AddEventHandler('dispatch:showBraceletMarker', function(coords)
    -- Crée un blip temporaire sur la map
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 280) -- Icône de pin
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.2)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Bracelet localisé")
    EndTextCommandSetBlipName(blip)
    Citizen.SetTimeout(30000, function()
        if blip and DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end)
end)

function PlayRadioAnimation()
    local playerPed = PlayerPedId()
    
    if not IsPedInAnyVehicle(playerPed, false) then
        RequestAnimDict("random@arrests")
        while not HasAnimDictLoaded("random@arrests") do
            Citizen.Wait(100)
        end
        
        TaskPlayAnim(playerPed, "random@arrests", "generic_radio_chatter", 8.0, -8.0, -1, 49, 0, false, false, false)
        
        Citizen.Wait(3000)
        
        ClearPedTasks(playerPed)
        RemoveAnimDict("random@arrests")
    else
        local vehicle = GetVehiclePedIsIn(playerPed, false)
        if vehicle ~= 0 then
            RequestAnimDict("amb@code_human_police_investigate@idle_a")
            while not HasAnimDictLoaded("amb@code_human_police_investigate@idle_a") do
                Citizen.Wait(100)
            end
            
            TaskPlayAnim(playerPed, "amb@code_human_police_investigate@idle_a", "idle_b", 8.0, -8.0, -1, 49, 0, false, false, false)
            
            Citizen.Wait(3000)
            
            ClearPedTasks(playerPed)
            RemoveAnimDict("amb@code_human_police_investigate@idle_a")
        end
    end
end

RegisterCommand('backup1', function()
    local now = GetGameTimer() / 1000
    if now - lastBackupTime < BACKUP_COOLDOWN then
        if ESX then ESX.ShowNotification('Vous devez attendre avant de demander un nouveau backup.')
        elseif QBCore then QBCore.Functions.Notify('Vous devez attendre avant de demander un nouveau backup.', 'error')
        end
        return
    end
    lastBackupTime = now
    local coords = GetEntityCoords(PlayerPedId())
    
    PlayRadioAnimation()
    TriggerServerEvent('dispatch:requestBackup', 1, coords)
end, false)

RegisterCommand('backup2', function()
    local now = GetGameTimer() / 1000
    if now - lastBackupTime < BACKUP_COOLDOWN then
        if ESX then ESX.ShowNotification('Vous devez attendre avant de demander un nouveau backup.')
        elseif QBCore then QBCore.Functions.Notify('Vous devez attendre avant de demander un nouveau backup.', 'error')
        end
        return
    end
    lastBackupTime = now
    local coords = GetEntityCoords(PlayerPedId())
    
    PlayRadioAnimation()
    TriggerServerEvent('dispatch:requestBackup', 2, coords)
end, false)

RegisterCommand('backup3', function()
    local now = GetGameTimer() / 1000
    if now - lastBackupTime < BACKUP_COOLDOWN then
        if ESX then ESX.ShowNotification('Vous devez attendre avant de demander un nouveau backup.')
        elseif QBCore then QBCore.Functions.Notify('Vous devez attendre avant de demander un nouveau backup.', 'error')
        end
        return
    end
    lastBackupTime = now
    local coords = GetEntityCoords(PlayerPedId())
    
    PlayRadioAnimation()
    TriggerServerEvent('dispatch:requestBackup', 3, coords)
end, false)

-- Thread obsolète supprimé - remplacé par le nouveau système de blips véhicules

RegisterNetEvent('dispatch:unitDeleteFailed')
AddEventHandler('dispatch:unitDeleteFailed', function(unitId)
    if ESX then ESX.ShowNotification('Suppression de l\'unité impossible (ID: '..tostring(unitId)..').')
    elseif QBCore then QBCore.Functions.Notify('Suppression de l\'unité impossible (ID: '..tostring(unitId)..').', 'error')
    else
    end
end)

RegisterNetEvent('dispatch:playBackupSoundForPlayer')
AddEventHandler('dispatch:playBackupSoundForPlayer', function(coords)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local distance = #(coords - playerCoords)
    
    if distance <= 50.0 then
        local volume = math.max(0.1, 1.0 - (distance / 50.0))
        PlaySoundFrontend(-1, "Beep_Red", "DLC_HEIST_HACKING_SNAKE_SOUNDS", 1)
        PlaySoundFrontend(-1, "Beep_Green", "DLC_HEIST_HACKING_SNAKE_SOUNDS", 1)
    end
end)


local backupActive = false

RegisterNetEvent("dispatch:setBackupActive")
AddEventHandler("dispatch:setBackupActive", function(state)
    backupActive = state
end)

function IsBackupActive()
    return backupActive
end
