local ESX = nil
local QBCore = nil
local units = {}
local players = {}
local profiles = {}
local notifications = {}
local vehicles = {}
local citizens = {}
local bracelets = {}
local backupRequests = {}
local notificationIdCounter = 1
local unitIdCounter = 1
local playerBracelets = {}
local lastVehicleTheftNotif = {}
local patients = {}
local rapports = {}

if Config.Framework == 'auto' then
    if GetResourceState('es_extended') == 'started' then
        Config.Framework = 'esx'
    elseif GetResourceState('qb-core') == 'started' then
        Config.Framework = 'qbcore'
    end
end

if Config.Framework == 'esx' then
    ESX = exports['es_extended']:getSharedObject() 
elseif Config.Framework == 'qbcore' then
    QBCore = exports['qb-core']:GetCoreObject()
end

function GetPlayerBadge(source)
    local playerData = GetPlayerData(source)
   if not playerData then return 'N/A' end
    
    local profile = profiles[playerData.identifier]
    return profile and profile.badge or playerData.grade or 'N/A'
end

function LoadPlayerProfile(identifier)
    if not Config.Database.enabled then return nil end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM ' .. Config.Database.profiles_table .. ' WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    })

    if result[1] then
        return {
            badge = result[1].badge,
            phone = result[1].phone,
            notificationsEnabled = result[1].notifications_enabled or 1
        }
    end

    return nil
end

function SavePlayerProfile(identifier, badge, phone, notificationsEnabled)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('INSERT INTO ' .. Config.Database.profiles_table .. ' (identifier, badge, phone, notifications_enabled) VALUES (@identifier, @badge, @phone, @notifications) ON DUPLICATE KEY UPDATE badge = @badge, phone = @phone, notifications_enabled = @notifications', {
        ['@identifier'] = identifier,
        ['@badge'] = badge,
        ['@phone'] = phone,
        ['@notifications'] = notificationsEnabled and 1 or 0
    })
end

function LoadVehicles(job)
    if not Config.Database.enabled then return {} end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM ' .. Config.Database.vehicles_table .. ' WHERE job = @job', {
        ['@job'] = job
    })
    
    local loadedVehicles = {}
    for _, vehicle in pairs(result) do
        table.insert(loadedVehicles, {
            id = vehicle.id,
            plate = vehicle.plate,
            model = vehicle.model,
            reason = vehicle.reason,
            location = vehicle.location,
            color = vehicle.color or '#3498db',
            author = vehicle.author,
            timestamp = vehicle.created_at and os.time() or os.time()
        })
    end
    
    return loadedVehicles
end

function SaveVehicle(job, plate, model, reason, location, color, author)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('INSERT INTO ' .. Config.Database.vehicles_table .. ' (job, plate, model, reason, location, color, author) VALUES (@job, @plate, @model, @reason, @location, @color, @author)', {
        ['@job'] = job,
        ['@plate'] = plate,
        ['@model'] = model,
        ['@reason'] = reason,
        ['@location'] = location,
        ['@color'] = color or '#3498db',
        ['@author'] = author
    })
end

function UpdateVehicle(vehicleId, plate, model, reason, location, color)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('UPDATE ' .. Config.Database.vehicles_table .. ' SET plate = @plate, model = @model, reason = @reason, location = @location, color = @color WHERE id = @id', {
        ['@id'] = vehicleId,
        ['@plate'] = plate,
        ['@model'] = model,
        ['@reason'] = reason,
        ['@location'] = location,
        ['@color'] = color or '#3498db'
    })
end

function DeleteVehicle(vehicleId)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('DELETE FROM ' .. Config.Database.vehicles_table .. ' WHERE id = @id', {
        ['@id'] = vehicleId
    })
end

function LoadCitizens(job)
    if not Config.Database.enabled then return {} end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM ' .. Config.Database.citizens_table .. ' WHERE job = @job', {
        ['@job'] = job
    })
    
    local loadedCitizens = {}
    for _, citizen in pairs(result) do
        table.insert(loadedCitizens, {
            id = citizen.id,
            firstName = citizen.first_name,
            lastName = citizen.last_name,
            reason = citizen.reason,
            description = citizen.description,
            color = citizen.color or '#e74c3c',
            author = citizen.author,
            timestamp = citizen.created_at and os.time() or os.time()
        })
    end
    
    return loadedCitizens
end

function SaveCitizen(job, firstName, lastName, reason, description, color, author)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('INSERT INTO ' .. Config.Database.citizens_table .. ' (job, first_name, last_name, reason, description, color, author) VALUES (@job, @firstName, @lastName, @reason, @description, @color, @author)', {
        ['@job'] = job,
        ['@firstName'] = firstName,
        ['@lastName'] = lastName,
        ['@reason'] = reason,
        ['@description'] = description,
        ['@color'] = color or '#e74c3c',
        ['@author'] = author
    })
end

function UpdateCitizen(citizenId, firstName, lastName, reason, description, color)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('UPDATE ' .. Config.Database.citizens_table .. ' SET first_name = @firstName, last_name = @lastName, reason = @reason, description = @description, color = @color WHERE id = @id', {
        ['@id'] = citizenId,
        ['@firstName'] = firstName,
        ['@lastName'] = lastName,
        ['@reason'] = reason,
        ['@description'] = description,
        ['@color'] = color or '#e74c3c'
    })
end

function DeleteCitizen(citizenId)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('DELETE FROM ' .. Config.Database.citizens_table .. ' WHERE id = @id', {
        ['@id'] = citizenId
    })
end

function LoadBracelets(job)
    if not Config.Database.enabled then return {} end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM ' .. Config.Database.bracelets_table .. ' WHERE job = @job', {
        ['@job'] = job
    })
    
    local loadedBracelets = {}
    for _, bracelet in pairs(result) do
        table.insert(loadedBracelets, {
            id = bracelet.id,
            name = bracelet.name,
            location = bracelet.location,
            description = bracelet.description,
            color = bracelet.color or '#f39c12',
            author = bracelet.author,
            timestamp = bracelet.created_at and os.time() or os.time()
        })
    end
    
    return loadedBracelets
end

function SaveBracelet(job, name, location, description, color, author)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('INSERT INTO ' .. Config.Database.bracelets_table .. ' (job, name, location, description, color, author) VALUES (@job, @name, @location, @description, @color, @author)', {
        ['@job'] = job,
        ['@name'] = name,
        ['@location'] = location,
        ['@description'] = description,
        ['@color'] = color or '#f39c12',
        ['@author'] = author
    })
end

function UpdateBracelet(braceletId, name, location, description, color)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('UPDATE ' .. Config.Database.bracelets_table .. ' SET name = @name, location = @location, description = @description, color = @color WHERE id = @id', {
        ['@id'] = braceletId,
        ['@name'] = name,
        ['@location'] = location,
        ['@description'] = description,
        ['@color'] = color or '#f39c12'
    })
end

function DeleteBracelet(braceletId)
    if not Config.Database.enabled then return end
    
    MySQL.Async.execute('DELETE FROM ' .. Config.Database.bracelets_table .. ' WHERE id = @id', {
        ['@id'] = braceletId
    })
end

function LoadPatients(job)
    if not Config.Database.enabled then return {} end
    local result = MySQL.Sync.fetchAll('SELECT * FROM dispatch_patients WHERE job = @job', {
        ['@job'] = job
    })
    local loadedPatients = {}
    for _, patient in pairs(result) do
        table.insert(loadedPatients, {
            id = patient.id,
            firstName = patient.first_name,
            lastName = patient.last_name,
            injury = patient.injury,
            diagnosis = patient.diagnosis,
            treatment = patient.treatment,
            urgency = patient.urgency,
            color = patient.color or '#e67e22',
            author = patient.author,
            timestamp = patient.created_at and os.time() or os.time()
        })
    end
    return loadedPatients
end

function SavePatient(job, firstName, lastName, injury, diagnosis, treatment, urgency, color, author)
    if not Config.Database.enabled then return end
    
    -- Validation des champs requis
    if not firstName or firstName == "" then
        firstName = "Prénom inconnu"
    end
    if not lastName or lastName == "" then
        lastName = "Nom inconnu"
    end
    if not injury or injury == "" then
        injury = "Blessure non spécifiée"
    end
    if not urgency or urgency == "" then
        urgency = "Moyen"
    end
    
    MySQL.Async.execute('INSERT INTO dispatch_patients (job, first_name, last_name, injury, diagnosis, treatment, urgency, color, author) VALUES (@job, @firstName, @lastName, @injury, @diagnosis, @treatment, @urgency, @color, @author)', {
        ['@job'] = job,
        ['@firstName'] = firstName,
        ['@lastName'] = lastName,
        ['@injury'] = injury,
        ['@diagnosis'] = diagnosis or "",
        ['@treatment'] = treatment or "",
        ['@urgency'] = urgency,
        ['@color'] = color or '#e67e22',
        ['@author'] = author
    })
end

function UpdatePatient(patientId, firstName, lastName, injury, diagnosis, treatment, urgency, color)
    if not Config.Database.enabled then return end
    MySQL.Async.execute('UPDATE dispatch_patients SET first_name = @firstName, last_name = @lastName, injury = @injury, diagnosis = @diagnosis, treatment = @treatment, urgency = @urgency, color = @color WHERE id = @id', {
        ['@id'] = patientId,
        ['@firstName'] = firstName,
        ['@lastName'] = lastName,
        ['@injury'] = injury,
        ['@diagnosis'] = diagnosis,
        ['@treatment'] = treatment,
        ['@urgency'] = urgency,
        ['@color'] = color or '#e67e22'
    })
end

function DeletePatient(patientId)
    if not Config.Database.enabled then return end
    MySQL.Async.execute('DELETE FROM dispatch_patients WHERE id = @id', {
        ['@id'] = patientId
    })
end

function LoadRapports(job)
    if not Config.Database.enabled then return {} end
    local result = MySQL.Sync.fetchAll('SELECT * FROM dispatch_rapports WHERE job = @job', {
        ['@job'] = job
    })
    local loadedRapports = {}
    for _, rapport in pairs(result) do
        table.insert(loadedRapports, {
            id = rapport.id,
            patient = rapport.patient,
            date = rapport.date,
            description = rapport.description,
            medic = rapport.medic,
            color = rapport.color or '#e74c3c',
            author = rapport.author,
            timestamp = rapport.created_at and os.time() or os.time()
        })
    end
    return loadedRapports
end

function SaveRapport(job, patient, date, description, medic, color, author)
    if not Config.Database.enabled then return end
    
    -- Validation des champs requis
    if not patient or patient == "" then
        patient = "Patient inconnu"
    end
    if not date or date == "" then
        date = os.date("%Y-%m-%d")
    end
    if not description or description == "" then
        description = "Aucune description"
    end
    if not medic or medic == "" then
        medic = "Médecin inconnu"
    end
    
    MySQL.Async.execute('INSERT INTO dispatch_rapports (job, patient, date, description, medic, color, author) VALUES (@job, @patient, @date, @description, @medic, @color, @author)', {
        ['@job'] = job,
        ['@patient'] = patient,
        ['@date'] = date,
        ['@description'] = description,
        ['@medic'] = medic,
        ['@color'] = color or '#e74c3c',
        ['@author'] = author
    })
end

function UpdateRapport(rapportId, patient, date, description, medic, color)
    if not Config.Database.enabled then return end
    MySQL.Async.execute('UPDATE dispatch_rapports SET patient = @patient, date = @date, description = @description, medic = @medic, color = @color WHERE id = @id', {
        ['@id'] = rapportId,
        ['@patient'] = patient,
        ['@date'] = date,
        ['@description'] = description,
        ['@medic'] = medic,
        ['@color'] = color or '#e74c3c'
    })
end

function DeleteRapport(rapportId)
    if not Config.Database.enabled then return end
    MySQL.Async.execute('DELETE FROM dispatch_rapports WHERE id = @id', {
        ['@id'] = rapportId
    })
end

function GetPlayerJob(source)
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer and xPlayer.job.name or nil
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayer(source)
        return Player and Player.PlayerData.job.name or nil
    end
    return nil
end

function IsPlayerPolice(source)
    local job = GetPlayerJob(source)
    if not job or not Config.Detection.gunshot.police_jobs then return false end
    
    for _, policeJob in pairs(Config.Detection.gunshot.police_jobs) do
        if job == policeJob then
            return true
        end
    end
    
    return false
end

function GetPlayerData(source)
    local playerData = nil
    
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return nil end
        
        playerData = {
            name = xPlayer.getName(),
            job = xPlayer.job.name,
            grade = xPlayer.job.grade_label,
            identifier = xPlayer.identifier
        }
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayer(source)
        if not Player then return nil end
        
        playerData = {
            name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
            job = Player.PlayerData.job.name,
            grade = Player.PlayerData.job.grade.name,
            identifier = Player.PlayerData.citizenid
        }
    end
    
    if not playerData then return nil end

    local profile = profiles[playerData.identifier] or LoadPlayerProfile(playerData.identifier) or {
        badge = playerData.grade,
        phone = '555-0000',
        notificationsEnabled = true
    }

    if not profiles[playerData.identifier] then
        profiles[playerData.identifier] = profile
    end

    return {
        name = playerData.name,
        job = playerData.job,
        grade = playerData.grade,
        badge = profile.badge,
        identifier = playerData.identifier,
        phone = profile.phone,
        playerId = source,
        notificationsEnabled = profile.notificationsEnabled
    }
end

function BroadcastToJob(job, event, data)
    local players = {}
    
    if Config.Framework == 'esx' then
        players = ESX.GetPlayers()
    elseif Config.Framework == 'qbcore' then
        players = QBCore.Functions.GetPlayers()
    end

    for _, playerId in pairs(players) do
        local playerJob = GetPlayerJob(playerId)
        if playerJob and Config.Permissions[playerJob] then
            for _, allowedJob in pairs(Config.Permissions[playerJob]) do
                if allowedJob == job then
                    local playerData = GetPlayerData(playerId)
                    if playerData and playerData.notificationsEnabled then
                        TriggerClientEvent(event, playerId, data)
                    end
                    break
                end
            end
        end
    end
end

function BroadcastUpdateData(job)
    local data = {
        units = units[job] or {},
        players = players[job] or {},
        notifications = notifications[job] or {},
        vehicles = vehicles[job] or {},
        citizens = citizens[job] or {},
        bracelets = bracelets[job] or {}
    }
    
    if job:find('ambulance') then
        data.patients = patients[job] or {}
        data.rapports = rapports[job] or {}
    end
    
    BroadcastToJob(job, 'dispatch:updateData', data)
end

function BroadcastBlipsUpdate(job)
    if not players[job] then return end
    
    local serviceVehicles = GetServiceVehicles()
    
    for _, playerId in ipairs(GetPlayers()) do
        local playerData = GetPlayerData(tonumber(playerId))
        if playerData and playerData.job == job then
            -- Filtrer les véhicules selon la configuration show_only_job
            local filteredVehicles = serviceVehicles
            if Config.Blips.service_vehicles.show_only_job then
                filteredVehicles = {}
                for _, vehicle in ipairs(serviceVehicles) do
                    if vehicle.job == job then
                        table.insert(filteredVehicles, vehicle)
                    end
                end
            end
            
            TriggerClientEvent('dispatch:updateServiceVehicles', tonumber(playerId), filteredVehicles)
        end
    end
end

function AddNotificationToJob(job, title, description, icon, color, coords, author)
    if title and description and (title:lower():find('vol de voiture') or title:lower():find('car theft')) then
        lastVehicleTheftNotif[job] = lastVehicleTheftNotif[job] or {}
        local now = os.time()
        for _, notif in ipairs(lastVehicleTheftNotif[job]) do
            if notif.title == title and notif.description == description and now - notif.time < 10 then
                return nil
            end
        end
        table.insert(lastVehicleTheftNotif[job], {title=title, description=description, time=now})
        for i=#lastVehicleTheftNotif[job],1,-1 do
            if now - lastVehicleTheftNotif[job][i].time > 15 then table.remove(lastVehicleTheftNotif[job], i) end
        end
    end
    if not notifications[job] then
        notifications[job] = {}
    end

    local notification = {
        id = 'notif_' .. os.time() .. '_' .. math.random(1000, 9999),
        sequentialId = notificationIdCounter,
        title = title,
        description = description or '',
        icon = icon or 'fas fa-bell',
        color = color or '#e74c3c',
        coords = coords,
        author = author or 'Système',
        timestamp = os.time(),
        type = 'alert'
    }

    notificationIdCounter = notificationIdCounter + 1
    table.insert(notifications[job], notification)

    BroadcastUpdateData(job)
    
    -- Envoyer le dernier appel à tous les joueurs du job
    for _, playerId in ipairs(GetPlayers()) do
        if GetPlayerJob(playerId) == job then
            TriggerClientEvent('dispatch:newAlert', playerId, notification)
        end
    end

    return notification.id
end

function CreateBackupRequest(job, level, coords, requesterId)
    local backupId = 'backup_' .. os.time() .. '_' .. math.random(1000, 9999)
    local requesterData = GetPlayerData(requesterId)

    if not backupRequests[job] then
        backupRequests[job] = {}
    end

    local backupConfig = Config.Backup[job] and Config.Backup[job]['level' .. level]
    if not backupConfig then return nil end

    local backup = {
        id = backupId,
        level = level,
        coords = coords,
        requester = requesterData.name,
        requesterId = requesterId,
        timestamp = os.time(),
        config = backupConfig
    }

    table.insert(backupRequests[job], backup)

    BroadcastToJob(job, 'dispatch:backupRequest', backup)

    -- Marquer les joueurs du job comme étant en backup
for _, playerSrc in pairs(GetPlayers()) do
    local pdata = GetPlayerData(tonumber(playerSrc))
    if pdata and pdata.job == job then
        TriggerClientEvent("dispatch:setBackupActive", tonumber(playerSrc), true)
    end
end


    local alertTitle = backupConfig.label .. ' ' .. Config.Locales[Config.Locale].requested
    local alertDescription = Config.Locales[Config.Locale].requested_by .. ' ' .. requesterData.badge .. ' - ' .. requesterData.name

    AddNotificationToJob(job, alertTitle, alertDescription, 'fas fa-shield-alt', backupConfig.color, coords, requesterData.name)

    return backupId
end

RegisterNetEvent('dispatch:sendDispatchNotification')
AddEventHandler('dispatch:sendDispatchNotification', function(data)
    local source = source
    local playerData = GetPlayerData(source)
    
    if not data.job or not data.title or not playerData then return end
    
    AddNotificationToJob(
        data.job,
        data.title,
        data.description or '',
        data.icon or 'fas fa-bell',
        data.color or '#e74c3c',
        data.coords,
        playerData.name
    )
end)

RegisterNetEvent('dispatch:clearData')
AddEventHandler('dispatch:clearData', function()
    local source = source
    local job = GetPlayerJob(source)
    if not job then return end
    backupRequests[job] = {}
end)

RegisterNetEvent('dispatch:sendFormattedNotification')
AddEventHandler('dispatch:sendFormattedNotification', function(job, message, type)
    local source = source
    local playerData = GetPlayerData(source)

    if not job or not playerData then return end

    AddNotificationToJob(job, type or 'Notification', message, 'fas fa-info-circle', '#3498db', nil, playerData.name)
end)

RegisterNetEvent('dispatch:requestBackup')
AddEventHandler('dispatch:requestBackup', function(level, coords)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not Config.Backup[job] then return end

    local backupId = CreateBackupRequest(job, level, coords, source)

    -- /me demande de renfort
TriggerClientEvent('3dme:doMe', -1, source, "demande des renforts (" .. level .. ")")


    if Config.Framework == 'esx' then
        TriggerClientEvent('esx:showNotification', source, Config.Locales[Config.Locale].backup_sent)
    elseif Config.Framework == 'qbcore' then
        TriggerClientEvent('QBCore:Notify', source, Config.Locales[Config.Locale].backup_sent, 'success')
    end
end)

RegisterNetEvent('dispatch:requestData')
AddEventHandler('dispatch:requestData', function()
    local source = source
    local job = GetPlayerJob(source)

    if not job or not Config.Permissions[job] then
        return
    end

    if not vehicles[job] then
        vehicles[job] = LoadVehicles(job)
    end
    
    if not citizens[job] then
        citizens[job] = LoadCitizens(job)
    end
    
    if not bracelets[job] then
        bracelets[job] = LoadBracelets(job)
    end

    local data = {
        units = units[job] or {},
        players = players[job] or {},
        notifications = notifications[job] or {},
        vehicles = vehicles[job],
        citizens = citizens[job],
        bracelets = bracelets[job],
    }
    if job:find('ambulance') then
        if not patients[job] then patients[job] = LoadPatients(job) end
        if not rapports[job] then rapports[job] = LoadRapports(job) end
        data.patients = patients[job]
        data.rapports = rapports[job]
    end
    local playerData = GetPlayerData(source)
    data.notificationsEnabled = playerData and playerData.notificationsEnabled or true
    TriggerClientEvent('dispatch:updateData', source, data)
end)

RegisterNetEvent('dispatch:requestPositions')
AddEventHandler('dispatch:requestPositions', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.job.name
    if not players[job] then return end

    -- 🔥 Envoi au client de la liste des unités du même job
    TriggerClientEvent('dispatch:showPositions', src, players[job])
end)



RegisterNetEvent('dispatch:removeNotification')
AddEventHandler('dispatch:removeNotification', function(notificationId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not notifications[job] then return end

    for i, notification in ipairs(notifications[job]) do
        if notification.id == notificationId then
            table.remove(notifications[job], i)
            break
        end
    end

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:removeAllNotifications')
AddEventHandler('dispatch:removeAllNotifications', function()
    local source = source
    local job = GetPlayerJob(source)

    if not job then return end

    notifications[job] = {}

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:alertAction')
AddEventHandler('dispatch:alertAction', function(alertId, action)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job or not notifications[job] or not playerData then return end

    local notification = nil
    for _, n in ipairs(notifications[job]) do
        if n.id == alertId then
            notification = n
            break
        end
    end

    if action == 'take' then
        if notification then
            notification.takenBy = playerData.badge or playerData.name
            notification.takenAt = os.time()
            notification.status = 'taken'
            
            local message = (playerData.badge or playerData.name) .. ' a pris l\'appel ' .. (notification.sequentialId or alertId)
            
            if Config.Framework == 'esx' then
                for _, playerId in ipairs(ESX.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('esx:showNotification', playerId, message)
                        if notification.coords then
                            TriggerClientEvent('dispatch:setWaypoint', playerId, notification.coords)
                        end
                    end
                end
            elseif Config.Framework == 'qbcore' then
                for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('QBCore:Notify', playerId, message, 'success')
                        if notification.coords then
                            TriggerClientEvent('dispatch:setWaypoint', playerId, notification.coords)
                        end
                    end
                end
            end
        end
        BroadcastUpdateData(job)
    elseif action == 'refuse' then
        if notification then
            notification.refusedBy = playerData.badge or playerData.name
            notification.refusedAt = os.time()
            notification.status = 'refused'
            
            local message = (playerData.badge or playerData.name) .. ' a refusé l\'appel ' .. (notification.sequentialId or alertId)
            
            if Config.Framework == 'esx' then
                for _, playerId in ipairs(ESX.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('esx:showNotification', playerId, message)
                    end
                end
            elseif Config.Framework == 'qbcore' then
                for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('QBCore:Notify', playerId, message, 'error')
                    end
                end
            end
        end
        BroadcastUpdateData(job)
    elseif action == 'assign-all' then
        if notification then
            local message = 'Toutes les unités ont été assignées à l\'appel ' .. (notification.sequentialId or alertId)
            
            if Config.Framework == 'esx' then
                for _, playerId in ipairs(ESX.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('esx:showNotification', playerId, message)
                        if notification.coords then
                            TriggerClientEvent('dispatch:setWaypoint', playerId, notification.coords)
                        end
                    end
                end
            elseif Config.Framework == 'qbcore' then
                for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
                    if GetPlayerJob(playerId) == job then
                        TriggerClientEvent('QBCore:Notify', playerId, message, 'primary')
                        if notification.coords then
                            TriggerClientEvent('dispatch:setWaypoint', playerId, notification.coords)
                        end
                    end
                end
            end
            
            notification.assignedToAll = true
            notification.assignedAt = os.time()
            notification.status = 'assigned-all'
        end
        BroadcastUpdateData(job)
    elseif action == 'remove' then
        for i, n in ipairs(notifications[job]) do
            if n.id == alertId then
                table.remove(notifications[job], i)
                break
            end
        end
        
        local message = 'Alerte supprimée par ' .. (playerData.badge or playerData.name)
        if Config.Framework == 'esx' then
            for _, playerId in ipairs(ESX.GetPlayers()) do
                if GetPlayerJob(playerId) == job then
                    TriggerClientEvent('esx:showNotification', playerId, message)
                end
            end
        elseif Config.Framework == 'qbcore' then
            for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
                if GetPlayerJob(playerId) == job then
                    TriggerClientEvent('QBCore:Notify', playerId, message, 'error')
                end
            end
        end
        
        BroadcastUpdateData(job)
    elseif action == 'remove-all' then
        notifications[job] = {}
        
        local message = 'Toutes les alertes ont été supprimées par ' .. (playerData.badge or playerData.name)
        if Config.Framework == 'esx' then
            for _, playerId in ipairs(ESX.GetPlayers()) do
                if GetPlayerJob(playerId) == job then
                    TriggerClientEvent('esx:showNotification', playerId, message)
                end
            end
        elseif Config.Framework == 'qbcore' then
            for _, playerId in ipairs(QBCore.Functions.GetPlayers()) do
                if GetPlayerJob(playerId) == job then
                    TriggerClientEvent('QBCore:Notify', playerId, message, 'error')
                end
            end
        end
        
        BroadcastUpdateData(job)
    end
end)

RegisterNetEvent('dispatch:requestProfile')
AddEventHandler('dispatch:requestProfile', function()
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then return end

    local profile = profiles[playerData.identifier] or LoadPlayerProfile(playerData.identifier) or {
        badge = playerData.grade,
        phone = '555-0000',
        notificationsEnabled = true
    }

    profiles[playerData.identifier] = profile

    TriggerClientEvent('dispatch:updateProfile', source, profile)
end)

RegisterNetEvent('dispatch:requestUnits')
AddEventHandler('dispatch:requestUnits', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobUnits = units[playerData.job] or {}
        TriggerClientEvent('dispatch:receiveUnits', source, jobUnits)
    end
end)

RegisterNetEvent('dispatch:requestVehicles')
AddEventHandler('dispatch:requestVehicles', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobVehicles = vehicles[playerData.job] or {}
        TriggerClientEvent('dispatch:receiveVehicles', source, jobVehicles)
    end
end)

RegisterNetEvent('dispatch:requestCitizens')
AddEventHandler('dispatch:requestCitizens', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobCitizens = citizens[playerData.job] or {}
        TriggerClientEvent('dispatch:receiveCitizens', source, jobCitizens)
    end
end)

RegisterNetEvent('dispatch:requestBracelets')
AddEventHandler('dispatch:requestBracelets', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobBracelets = bracelets[playerData.job] or {}
        TriggerClientEvent('dispatch:receiveBracelets', source, jobBracelets)
    end
end)

RegisterNetEvent('dispatch:requestPatients')
AddEventHandler('dispatch:requestPatients', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobPatients = patients[playerData.job] or {}
        TriggerClientEvent('dispatch:receivePatients', source, jobPatients)
    end
end)

RegisterNetEvent('dispatch:requestRapports')
AddEventHandler('dispatch:requestRapports', function()
    local source = source
    local playerData = GetPlayerData(source)
    if playerData and playerData.job then
        local jobRapports = rapports[playerData.job] or {}
        TriggerClientEvent('dispatch:receiveRapports', source, jobRapports)
    end
end)

RegisterNetEvent('dispatch:updateProfile')
AddEventHandler('dispatch:updateProfile', function(badge, phone)
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then return end

    local currentProfile = profiles[playerData.identifier] or {}
    profiles[playerData.identifier] = {
        badge = badge,
        phone = phone,
        notificationsEnabled = currentProfile.notificationsEnabled ~= false
    }

    SavePlayerProfile(playerData.identifier, badge, phone, profiles[playerData.identifier].notificationsEnabled)

    TriggerClientEvent('dispatch:updateProfile', source, profiles[playerData.identifier])

    local job = playerData.job
    if job and players[job] then
        local playerId = 'player_' .. source
        if players[job][playerId] then
            players[job][playerId].badge = badge
            players[job][playerId].phone = phone
            
            BroadcastUpdateData(job)
        end
    end
end)

RegisterNetEvent('dispatch:toggleNotifications')
AddEventHandler('dispatch:toggleNotifications', function()
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then return end

    local profile = profiles[playerData.identifier] or {}
    profile.notificationsEnabled = not (profile.notificationsEnabled ~= false)
    profiles[playerData.identifier] = profile

    SavePlayerProfile(playerData.identifier, profile.badge or playerData.grade, profile.phone or '555-0000', profile.notificationsEnabled)

    TriggerClientEvent('dispatch:updateProfile', source, profile)
    
    local message = Config.Locales[Config.Locale].notifications .. ' ' .. (profile.notificationsEnabled and Config.Locales[Config.Locale].enabled or Config.Locales[Config.Locale].disabled)
    if Config.Framework == 'esx' then
        TriggerClientEvent('esx:showNotification', source, message)
    elseif Config.Framework == 'qbcore' then
        TriggerClientEvent('QBCore:Notify', source, message, 'primary')
    end
end)

RegisterNetEvent('dispatch:toggleService')
AddEventHandler('dispatch:toggleService', function(inService)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job or not playerData then return end

    if not players[job] then
        players[job] = {}
    end

    local playerId = 'player_' .. source

    if inService then
        players[job][playerId] = {
            id = playerId,
            name = playerData.name,
            badge = playerData.badge,
            phone = playerData.phone,
            position = Config.Locales[Config.Locale].waiting,
            coords = nil,
            playerId = playerData.playerId,
            inVehicle = false,
            unitId = nil,
            timestamp = os.time()
        }
        
        if Config.Framework == 'esx' then
            TriggerClientEvent('esx:showNotification', source, playerData.badge .. ' à pris son service')
        elseif Config.Framework == 'qbcore' then
            TriggerClientEvent('QBCore:Notify', source, playerData.badge .. ' à pris son service', 'success')
        end
    else
        if players[job][playerId] and players[job][playerId].unitId then
            local unitId = players[job][playerId].unitId
            if units[job] and units[job][unitId] then
                for i, pid in ipairs(units[job][unitId].players) do
                    if pid == playerId then
                        table.remove(units[job][unitId].players, i)
                        break
                    end
                end
            end
        end
        
        if Config.Framework == 'esx' then
            TriggerClientEvent('esx:showNotification', source, playerData.badge .. ' n\'est plus en service')
        elseif Config.Framework == 'qbcore' then
            TriggerClientEvent('QBCore:Notify', source, playerData.badge .. ' n\'est plus en service', 'error')
        end
        
        players[job][playerId] = nil
    end

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:updatePosition')
AddEventHandler('dispatch:updatePosition', function(coords, street, inVehicle)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not players[job] then return end

    local playerId = 'player_' .. source

    if players[job][playerId] then
        players[job][playerId].coords = coords
        players[job][playerId].position = street
        players[job][playerId].inVehicle = inVehicle
        
        BroadcastUpdateData(job)
    end
end)

RegisterNetEvent('dispatch:createUnit')
AddEventHandler('dispatch:createUnit', function(unitName, category, playerId)
    local source = source
    local job = GetPlayerJob(source)

    if not job then return end

    if not units[job] then
        units[job] = {}
    end

    local unitId = 'unit_' .. os.time() .. '_' .. math.random(1000, 9999)

    units[job][unitId] = {
        id = unitId,
        name = unitName or Config.Locales[Config.Locale].new_unit,
        code = 'N/A',
        category = category or 'patrol',
        players = {},
        timestamp = os.time()
    }

    if playerId and players[job] and players[job][playerId] then
        if players[job][playerId].unitId then
            local oldUnitId = players[job][playerId].unitId
            if units[job][oldUnitId] then
                for i, pid in ipairs(units[job][oldUnitId].players) do
                    if pid == playerId then
                        table.remove(units[job][oldUnitId].players, i)
                        break
                    end
                end
            end
        end
        
        table.insert(units[job][unitId].players, playerId)
        players[job][playerId].unitId = unitId
    end

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:assignPlayerToUnit')
AddEventHandler('dispatch:assignPlayerToUnit', function(playerId, unitId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not units[job] or not units[job][unitId] or not players[job] or not players[job][playerId] then return end

    if players[job][playerId].unitId then
        local oldUnitId = players[job][playerId].unitId
        if units[job][oldUnitId] then
            for i, pid in ipairs(units[job][oldUnitId].players) do
                if pid == playerId then
                    table.remove(units[job][oldUnitId].players, i)
                    break
                end
            end
        end
    end

    local alreadyInUnit = false
    for _, pid in ipairs(units[job][unitId].players) do
        if pid == playerId then
            alreadyInUnit = true
            break
        end
    end

    if not alreadyInUnit then
        table.insert(units[job][unitId].players, playerId)
    end
    players[job][playerId].unitId = unitId

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:removePlayerFromUnit')
AddEventHandler('dispatch:removePlayerFromUnit', function(playerId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not players[job] or not players[job][playerId] then return end

    local unitId = players[job][playerId].unitId

    if unitId and units[job] and units[job][unitId] then
        for i, pid in ipairs(units[job][unitId].players) do
            if pid == playerId then
                table.remove(units[job][unitId].players, i)
                break
            end
        end
    end

    players[job][playerId].unitId = nil

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:updateUnitName')
AddEventHandler('dispatch:updateUnitName', function(unitId, newName)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not units[job] or not units[job][unitId] then return end

    units[job][unitId].name = newName

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:updateUnitCode')
AddEventHandler('dispatch:updateUnitCode', function(unitId, newCode)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not units[job] or not units[job][unitId] then return end

    units[job][unitId].code = newCode

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:deleteUnit')
AddEventHandler('dispatch:deleteUnit', function(unitId)
    local source = source
    local job = GetPlayerJob(source)
    

    if not job or not units[job] or not units[job][unitId] then 
        TriggerClientEvent('dispatch:unitDeleteFailed', source, unitId)
        return 
    end

    for _, playerId in ipairs(units[job][unitId].players) do
        if players[job] and players[job][playerId] then
            players[job][playerId].unitId = nil
        end
    end

    units[job][unitId] = nil

    BroadcastUpdateData(job)
    
    if Config.Framework == 'esx' then
        TriggerClientEvent('esx:showNotification', source, 'Unité supprimée avec succès')
    elseif Config.Framework == 'qbcore' then
        TriggerClientEvent('QBCore:Notify', source, 'Unité supprimée avec succès', 'success')
    end
end)

RegisterNetEvent('dispatch:contextAction')
AddEventHandler('dispatch:contextAction', function(action, targetId, targetType)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job then return end

    if action == 'locate' then
        if targetType == 'player' and players[job] and players[job][targetId] then
            local player = players[job][targetId]
            if player.coords then
                TriggerClientEvent('dispatch:setWaypoint', source, player.coords)
                local message = Config.Locales[Config.Locale].waypoint_set_to .. ' ' .. player.name
                if Config.Framework == 'esx' then
                    TriggerClientEvent('esx:showNotification', source, message)
                elseif Config.Framework == 'qbcore' then
                    TriggerClientEvent('QBCore:Notify', source, message, 'success')
                end
            else
                if Config.Framework == 'esx' then
                    TriggerClientEvent('esx:showNotification', source, Config.Locales[Config.Locale].position_unavailable)
                elseif Config.Framework == 'qbcore' then
                    TriggerClientEvent('QBCore:Notify', source, Config.Locales[Config.Locale].position_unavailable, 'error')
                end
            end
        end

    elseif action == 'message' then
        if targetType == 'player' and players[job] and players[job][targetId] then
            local targetPlayer = players[job][targetId]
            local playerId = tonumber(targetId:match('player_(%d+)'))
            if playerId and playerData then
                TriggerClientEvent('chat:addMessage', playerId, {
                    template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(0, 100, 255, 0.6); border-radius: 3px;"><b>Radio Central:</b> Message de {0} ({1}): Veuillez vous rapporter</div>',
                    args = { playerData.name, playerData.badge }
                })
                local message = 'Message envoyé à ' .. targetPlayer.name
                if Config.Framework == 'esx' then
                    TriggerClientEvent('esx:showNotification', source, message)
                elseif Config.Framework == 'qbcore' then
                    TriggerClientEvent('QBCore:Notify', source, message, 'success')
                end
            end
        end

    elseif action == 'backup' then
        local coords = GetEntityCoords(GetPlayerPed(source))
        CreateBackupRequest(job, 1, coords, source)
        if Config.Framework == 'esx' then
            TriggerClientEvent('esx:showNotification', source, Config.Locales[Config.Locale].backup_sent)
        elseif Config.Framework == 'qbcore' then
            TriggerClientEvent('QBCore:Notify', source, Config.Locales[Config.Locale].backup_sent, 'success')
        end

    elseif action == 'priority' then
        if targetType == 'player' and players[job] and players[job][targetId] then
            local targetPlayer = players[job][targetId]
            local playerId = tonumber(targetId:match('player_(%d+)'))
            if playerId and playerData then
                TriggerClientEvent('chat:addMessage', playerId, {
                    template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(255, 0, 0, 0.6); border-radius: 3px;"><b>PRIORITÉ:</b> {0} ({1}) vous assigne en priorité haute</div>',
                    args = { playerData.name, playerData.badge }
                })
                local message = 'Priorité assignée à ' .. targetPlayer.name
                if Config.Framework == 'esx' then
                    TriggerClientEvent('esx:showNotification', source, message)
                elseif Config.Framework == 'qbcore' then
                    TriggerClientEvent('QBCore:Notify', source, message, 'success')
                end
            end
        end
    end
end)

RegisterNetEvent('dispatch:addNotification')
AddEventHandler('dispatch:addNotification', function(message, type)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job or not playerData then return end

    AddNotificationToJob(job, type or 'Notification', message, 'fas fa-info-circle', '#3498db', nil, playerData.name)
end)

RegisterNetEvent('dispatch:addVehicle')
AddEventHandler('dispatch:addVehicle', function(plate, model, reason, location, color)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job or not playerData then return end

    if not vehicles[job] then
        vehicles[job] = {}
    end

    local vehicleId = 'vehicle_' .. os.time() .. '_' .. math.random(1000, 9999)
    
    local vehicle = {
        id = vehicleId,
        plate = plate,
        model = model,
        reason = reason,
        location = location,
        color = color or '#3498db',
        author = playerData.name,
        timestamp = os.time()
    }
    
    table.insert(vehicles[job], vehicle)
    
    SaveVehicle(job, plate, model, reason, location, color, playerData.name)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:updateVehicle')
AddEventHandler('dispatch:updateVehicle', function(vehicleId, plate, model, reason, location, color)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not vehicles[job] then return end

    for _, vehicle in ipairs(vehicles[job]) do
        if vehicle.id == vehicleId then
            vehicle.plate = plate
            vehicle.model = model
            vehicle.reason = reason
            vehicle.location = location
            vehicle.color = color or '#3498db'
            break
        end
    end
    
    UpdateVehicle(vehicleId, plate, model, reason, location, color)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:deleteVehicle')
AddEventHandler('dispatch:deleteVehicle', function(vehicleId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not vehicles[job] then return end

    for i, vehicle in ipairs(vehicles[job]) do
        if vehicle.id == vehicleId then
            table.remove(vehicles[job], i)
            break
        end
    end
    
    DeleteVehicle(vehicleId)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:addCitizen')
AddEventHandler('dispatch:addCitizen', function(firstName, lastName, reason, description, color)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if not job or not playerData then return end

    if not citizens[job] then
        citizens[job] = {}
    end

    local citizenId = 'citizen_' .. os.time() .. '_' .. math.random(1000, 9999)
    
    local citizen = {
        id = citizenId,
        firstName = firstName,
        lastName = lastName,
        reason = reason,
        description = description,
        color = color or '#e74c3c',
        author = playerData.name,
        timestamp = os.time()
    }
    
    table.insert(citizens[job], citizen)
    
    SaveCitizen(job, firstName, lastName, reason, description, color, playerData.name)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:updateCitizen')
AddEventHandler('dispatch:updateCitizen', function(citizenId, firstName, lastName, reason, description, color)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not citizens[job] then return end

    for _, citizen in ipairs(citizens[job]) do
        if citizen.id == citizenId then
            citizen.firstName = firstName
            citizen.lastName = lastName
            citizen.reason = reason
            citizen.description = description
            citizen.color = color or '#e74c3c'
            break
        end
    end
    
    UpdateCitizen(citizenId, firstName, lastName, reason, description, color)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:deleteCitizen')
AddEventHandler('dispatch:deleteCitizen', function(citizenId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not citizens[job] then return end

    for i, citizen in ipairs(citizens[job]) do
        if citizen.id == citizenId then
            table.remove(citizens[job], i)
            break
        end
    end
    
    DeleteCitizen(citizenId)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:addBracelet')
AddEventHandler('dispatch:addBracelet', function(name, location, description, color, targetId)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)
    local target = tonumber(targetId) or source

    if not job or not playerData then return end

    if not bracelets[job] then
        bracelets[job] = {}
    end

    local braceletId = 'bracelet_' .. os.time() .. '_' .. math.random(1000, 9999)
    
    local bracelet = {
        id = braceletId,
        name = name,
        location = location,
        description = description,
        color = color or '#f39c12',
        author = playerData.name,
        timestamp = os.time()
    }
    
    table.insert(bracelets[job], bracelet)
    
    SaveBracelet(job, name, location, description, color, playerData.name)

    local targetIdentifier = GetPlayerIdentifier(target)
    if targetIdentifier then
        if MySQL and MySQL.Async then
            MySQL.Async.execute('INSERT INTO user_bracelets (identifier, has_bracelet) VALUES (@identifier, 1) ON DUPLICATE KEY UPDATE has_bracelet=1', {
                ['@identifier'] = targetIdentifier
            })
        end
        TriggerClientEvent('dispatch:applyBracelet', target)
        
        -- Notification pour le joueur qui pose le bracelet
        if target == source then
            if Config.Framework == 'esx' then
                TriggerClientEvent('esx:showNotification', source, 'Bracelet posé sur vous-même !')
            elseif Config.Framework == 'qbcore' then
                TriggerClientEvent('QBCore:Notify', source, 'Bracelet posé sur vous-même !', 'success')
            end
        else
            if Config.Framework == 'esx' then
                TriggerClientEvent('esx:showNotification', source, 'Bracelet posé sur le joueur !')
            elseif Config.Framework == 'qbcore' then
                TriggerClientEvent('QBCore:Notify', source, 'Bracelet posé sur le joueur !', 'success')
            end
        end
    end

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:checkBracelet')
AddEventHandler('dispatch:checkBracelet', function()
    local source = source
    local identifier = GetPlayerIdentifier(source)
    if identifier and MySQL and MySQL.Async then
        MySQL.Async.fetchScalar('SELECT has_bracelet FROM user_bracelets WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(has)
            if has and tonumber(has) == 1 then
                Citizen.SetTimeout(3000, function()
                    TriggerClientEvent('dispatch:applyBracelet', source)
                end)
            end
        end)
    end
end)

function GetPlayerIdentifier(src)
    if Config.Framework == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(src)
        return xPlayer and xPlayer.identifier
    elseif Config.Framework == 'qbcore' then
        local Player = QBCore.Functions.GetPlayer(src)
        return Player and Player.PlayerData and Player.PlayerData.citizenid
    end
    return nil
end

RegisterNetEvent('dispatch:updateBracelet')
AddEventHandler('dispatch:updateBracelet', function(braceletId, name, location, description, color)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not bracelets[job] then return end

    for _, bracelet in ipairs(bracelets[job]) do
        if bracelet.id == braceletId then
            bracelet.name = name
            bracelet.location = location
            bracelet.description = description
            bracelet.color = color or '#f39c12'
            break
        end
    end
    
    UpdateBracelet(braceletId, name, location, description, color)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:deleteBracelet')
AddEventHandler('dispatch:deleteBracelet', function(braceletId)
    local source = source
    local job = GetPlayerJob(source)

    if not job or not bracelets[job] then return end

    for i, bracelet in ipairs(bracelets[job]) do
        if bracelet.id == braceletId then
            table.remove(bracelets[job], i)
            break
        end
    end
    
    DeleteBracelet(braceletId)

    BroadcastUpdateData(job)
end)

RegisterNetEvent('dispatch:gunshotAlert')
AddEventHandler('dispatch:gunshotAlert', function(coords, weaponLabel, streetName)
    local source = source
    local playerData = GetPlayerData(source)
    
    if not Config.Detection.gunshot.enabled then return end
    
    if IsPlayerPolice(source) then return end
    
    local description = string.format("Tirs détectés avec %s. **%s**", weaponLabel, streetName or "Lieu inconnu")
    
    for _, job in pairs(Config.Detection.gunshot.police_jobs or {'police'}) do
        AddNotificationToJob(job, Config.Locales[Config.Locale].gunshot, description, 'fas fa-gun', '#ff0000', coords, playerData and playerData.name or 'Témoin')
    end
end)

RegisterNetEvent('dispatch:backupSound')
AddEventHandler('dispatch:backupSound', function(coords)
    local source = source
    local players = GetPlayers()
    for _, playerId in ipairs(players) do
        local player = tonumber(playerId)
        if player and player ~= source then
            TriggerClientEvent('dispatch:playBackupSound', player, coords)
        end
    end
end)

AddEventHandler('playerDropped', function(reason)
    local source = source
    local job = GetPlayerJob(source)
    local playerData = GetPlayerData(source)

    if job and players[job] and playerData then
        local playerId = 'player_' .. source
        if players[job][playerId] then
            local unitId = players[job][playerId].unitId
            if unitId and units[job] and units[job][unitId] then
                for i, pid in ipairs(units[job][unitId].players) do
                    if pid == playerId then
                        table.remove(units[job][unitId].players, i)
                        break
                    end
                end
            end
            
            players[job][playerId] = nil
            
            BroadcastUpdateData(job)
        end
    end
end)



RegisterNetEvent('dispatch:pingBracelet')
AddEventHandler('dispatch:pingBracelet', function(braceletId)
    local src = source
    local ped = GetPlayerPed(src)
    local coords = GetEntityCoords(ped)
    TriggerClientEvent('dispatch:showBraceletMarker', src, coords)
end)

Citizen.CreateThread(function()
    if Config.Performance.cleanup_interval > 0 then
        while true do
            Citizen.Wait(Config.Performance.cleanup_interval)
            
            for job, jobNotifications in pairs(notifications) do
                if #jobNotifications > Config.Performance.max_notifications then
                    for i = 1, #jobNotifications - Config.Performance.max_notifications do
                        table.remove(jobNotifications, 1)
                    end
                end
            end
            
            for job, jobVehicles in pairs(vehicles) do
                if #jobVehicles > Config.Performance.max_vehicles then
                    for i = 1, #jobVehicles - Config.Performance.max_vehicles do
                        table.remove(jobVehicles, 1)
                    end
                end
            end
            
            for job, jobCitizens in pairs(citizens) do
                if #jobCitizens > Config.Performance.max_citizens then
                    for i = 1, #jobCitizens - Config.Performance.max_citizens do
                        table.remove(jobCitizens, 1)
                    end
                end
            end
            
            for job, jobBracelets in pairs(bracelets) do
                if #jobBracelets > Config.Performance.max_bracelets then
                    for i = 1, #jobBracelets - Config.Performance.max_bracelets do
                        table.remove(jobBracelets, 1)
                    end
                end
            end
        end
    end
end)

if Config.Database.enabled then
    MySQL.ready(function()
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.profiles_table .. [[ (
                identifier VARCHAR(50) PRIMARY KEY,
                badge VARCHAR(50) NOT NULL,
                phone VARCHAR(15) NOT NULL,
                notifications_enabled TINYINT(1) DEFAULT 1,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
            )
        ]])
        
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.vehicles_table .. [[ (
                id INT AUTO_INCREMENT PRIMARY KEY,
                job VARCHAR(50) NOT NULL,
                plate VARCHAR(8) NOT NULL,
                model VARCHAR(50) NOT NULL,
                reason VARCHAR(100) NOT NULL,
                location VARCHAR(100),
                color VARCHAR(7) DEFAULT '#3498db',
                author VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])
        
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.citizens_table .. [[ (
                id INT AUTO_INCREMENT PRIMARY KEY,
                job VARCHAR(50) NOT NULL,
                first_name VARCHAR(50) NOT NULL,
                last_name VARCHAR(50) NOT NULL,
                reason VARCHAR(100) NOT NULL,
                description TEXT,
                color VARCHAR(7) DEFAULT '#e74c3c',
                author VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])
        
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.bracelets_table .. [[ (
                id INT AUTO_INCREMENT PRIMARY KEY,
                job VARCHAR(50) NOT NULL,
                name VARCHAR(50) NOT NULL,
                location VARCHAR(100) NOT NULL,
                description TEXT,
                color VARCHAR(7) DEFAULT '#f39c12',
                author VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.patients_table .. [[ (
                id INT AUTO_INCREMENT PRIMARY KEY,
                job VARCHAR(50) NOT NULL,
                first_name VARCHAR(50) NOT NULL,
                last_name VARCHAR(50) NOT NULL,
                injury VARCHAR(100) NOT NULL,
                diagnosis TEXT,
                treatment TEXT,
                urgency VARCHAR(50) NOT NULL,
                color VARCHAR(7) DEFAULT '#e67e22',
                author VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])

        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS ]] .. Config.Database.rapports_table .. [[ (
                id INT AUTO_INCREMENT PRIMARY KEY,
                job VARCHAR(50) NOT NULL,
                patient VARCHAR(100) NOT NULL,
                date VARCHAR(50) NOT NULL,
                description TEXT,
                medic VARCHAR(100) NOT NULL,
                color VARCHAR(7) DEFAULT '#e74c3c',
                author VARCHAR(100) NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
        ]])
    end)
end

exports('CreateNotification', function(job, title, description, icon, color, coords, author)
    return AddNotificationToJob(job, title, description, icon, color, coords, author)
end)

exports('SendAlert', function(job, title, description, icon, color, coords, author)
    return AddNotificationToJob(job, title, description, icon, color, coords, author)
end)

exports('SendDispatchAlert', function(job, data)
    return AddNotificationToJob(
        job,
        data.title or 'Alerte',
        data.description or '',
        data.icon or 'fas fa-bell',
        data.color or '#e74c3c',
        data.coords or nil,
        data.author or 'Système'
    )
end)

Citizen.CreateThread(function()
    if MySQL and MySQL.Async then
        MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS user_bracelets (
            identifier VARCHAR(64) PRIMARY KEY,
            has_bracelet TINYINT(1) DEFAULT 0
        )]], {}, function() end)
    end
end)

RegisterNetEvent('dispatch:addPatient')
AddEventHandler('dispatch:addPatient', function(data)
    local src = source
    local job = GetPlayerJob(src)
    local author = GetPlayerName(src)
    SavePatient(job, data.firstName, data.lastName, data.injury, data.diagnosis, data.treatment, data.urgency, data.color, author)
    patients[job] = LoadPatients(job)
    rapports[job] = LoadRapports(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)
RegisterNetEvent('dispatch:updatePatient')
AddEventHandler('dispatch:updatePatient', function(data)
    local src = source
    local job = GetPlayerJob(src)
    UpdatePatient(data.id, data.firstName, data.lastName, data.injury, data.diagnosis, data.treatment, data.urgency, data.color)
    patients[job] = LoadPatients(job)
    rapports[job] = LoadRapports(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)
RegisterNetEvent('dispatch:deletePatient')
AddEventHandler('dispatch:deletePatient', function(patientId)
    local src = source
    local job = GetPlayerJob(src)
    DeletePatient(patientId)
    patients[job] = LoadPatients(job)
    rapports[job] = LoadRapports(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)
RegisterNetEvent('dispatch:addRapport')
AddEventHandler('dispatch:addRapport', function(data)
    local src = source
    local job = GetPlayerJob(src)
    local author = GetPlayerName(src)
    SaveRapport(job, data.patient, data.date, data.description, data.medic, data.color, author)

    -- Integration MDT: Création automatique du rapport
    if job == 'ambulance' then
        local mdtDescription = string.format("Date: %s\nMédecin: %s\nDescription: %s", data.date, data.medic, data.description)
        MySQL.Async.execute('INSERT INTO ambulance_mdt_reports (author, title, description) VALUES (@author, @title, @description)', {
            ['@author'] = data.medic,
            ['@title'] = "Rapport Dispatch: " .. data.patient,
            ['@description'] = mdtDescription
        })
    end

    rapports[job] = LoadRapports(job)
    patients[job] = LoadPatients(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)
RegisterNetEvent('dispatch:updateRapport')
AddEventHandler('dispatch:updateRapport', function(data)
    local src = source
    local job = GetPlayerJob(src)
    UpdateRapport(data.id, data.patient, data.date, data.description, data.medic, data.color)
    rapports[job] = LoadRapports(job)
    patients[job] = LoadPatients(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)
RegisterNetEvent('dispatch:deleteRapport')
AddEventHandler('dispatch:deleteRapport', function(rapportId)
    local src = source
    local job = GetPlayerJob(src)
    DeleteRapport(rapportId)
    rapports[job] = LoadRapports(job)
    patients[job] = LoadPatients(job)
    TriggerClientEvent('dispatch:updateData', -1, {
        patients = patients[job],
        rapports = rapports[job],
        job = job
    })
end)

-- Événement pour demander les données d'un joueur
RegisterNetEvent('dispatch:requestPlayerData')
AddEventHandler('dispatch:requestPlayerData', function(targetPlayerId)
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then return end
    
    local targetPlayerData = GetPlayerData(targetPlayerId)
    if targetPlayerData then
        TriggerClientEvent('dispatch:receivePlayerData', source, targetPlayerId, targetPlayerData)
    end
end)

-- Événement pour demander les véhicules de service
RegisterNetEvent('dispatch:requestServiceVehicles')
AddEventHandler('dispatch:requestServiceVehicles', function()
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then return end
    
    -- Vérifier si le joueur a le bon job
    local hasAllowedJob = false
    for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
        if playerData.job == allowedJob then
            hasAllowedJob = true
            break
        end
    end
    if not hasAllowedJob then return end
    
    local serviceVehicles = GetServiceVehicles()
    TriggerClientEvent('dispatch:receiveServiceVehicles', source, serviceVehicles)
end)

-- Événement pour forcer la réactualisation des blips véhicules
RegisterNetEvent('dispatch:refreshServiceVehicles')
AddEventHandler('dispatch:refreshServiceVehicles', function()
    local source = source
    local playerData = GetPlayerData(source)
    if not playerData then 
        return 
    end
    
    -- Vérifier si le joueur a le bon job
    local hasAllowedJob = false
    for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
        if playerData.job == allowedJob then
            hasAllowedJob = true
            break
        end
    end
    if not hasAllowedJob then 
        return 
    end
    
    local serviceVehicles = GetServiceVehicles()
    TriggerClientEvent('dispatch:receiveServiceVehicles', source, serviceVehicles)
end)

-- Fonction pour récupérer tous les véhicules de service
function GetServiceVehicles()
    local serviceVehicles = {}
    local players = GetPlayers()
    
    for _, playerId in ipairs(players) do
        local targetPlayerData = GetPlayerData(tonumber(playerId))
        if targetPlayerData then
            -- Vérifier si le joueur a un job autorisé
            for _, allowedJob in ipairs(Config.Blips.service_vehicles.allowed_jobs) do
                if targetPlayerData.job == allowedJob then
                    -- Récupérer le véhicule du joueur
                    local playerPed = GetPlayerPed(playerId)
                    if playerPed and playerPed ~= 0 then
                        local vehicle = GetVehiclePedIsIn(playerPed, false)
                        if vehicle and vehicle ~= 0 then
                            local vehicleModel = GetEntityModel(vehicle)
                            local vehicleCoords = GetEntityCoords(vehicle)
                            local vehicleHash = GetEntityModel(vehicle)
                            
                            -- Envoyer le hash au client pour obtenir le nom du véhicule
                            table.insert(serviceVehicles, {
                                netId = NetworkGetNetworkIdFromEntity(vehicle),
                                vehicleModel = vehicleModel,
                                vehicleHash = vehicleHash,
                                coords = vehicleCoords,
                                playerData = targetPlayerData,
                                job = targetPlayerData.job
                            })
                        end
                    end
                    break
                end
            end
        end
    end
    
    return serviceVehicles
end

-- Synchronisation automatique des véhicules de service toutes les 15 secondes
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.Blips.service_vehicles.refresh_rate)
        
        if Config.Blips.service_vehicles.enabled then
            for _, job in pairs(Config.Blips.service_vehicles.allowed_jobs) do
                BroadcastBlipsUpdate(job)
            end
        end
    end
end)

RegisterNetEvent('dispatch:playBackupSound')
AddEventHandler('dispatch:playBackupSound', function(coords)
    local source = source
    local players = GetPlayers()
    
    for _, playerId in ipairs(players) do
        local player = tonumber(playerId)
        if player and player ~= source then
            local playerPed = GetPlayerPed(player)
            if playerPed and playerPed ~= 0 then
                local playerCoords = GetEntityCoords(playerPed)
                local distance = #(coords - playerCoords)
                
                if distance <= 50.0 then
                    TriggerClientEvent('dispatch:playBackupSoundForPlayer', player, coords)
                end
            end
        end
    end
end)

function GetPlayerLogInfo(source)
    local playerData = GetPlayerData(source)
    if not playerData then return nil end
    
    local coords = GetEntityCoords(GetPlayerPed(source))
    local info = {
        name = playerData.name or "Inconnu",
        identifier = playerData.identifier or "Inconnu",
        job = playerData.job or "Aucun",
        grade = playerData.grade or "Aucun",
        badge = GetPlayerBadge(source),
        phone = playerData.phone or "Non défini",
        coords = coords,
        source = source
    }
    
    return info
end

function FormatCoordinates(coords)
    if not coords then return "Non disponible" end
    return string.format("X: %.2f, Y: %.2f, Z: %.2f", coords.x, coords.y, coords.z)
end

function CreateDiscordEmbed(action, playerInfo, additionalData)
    if not Config.Logs.enabled then return end
    
    local actionConfig = Config.Logs.actions[action]
    if not actionConfig or not actionConfig.enabled then return end
    
    local embed = {
        title = actionConfig.title,
        color = Config.Logs.colors[actionConfig.color] or Config.Logs.colors.info,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        fields = {},
        footer = {
            text = Config.Logs.server_name
        }
    }
    
    if playerInfo then
        local playerField = {
            name = "👤 Joueur",
            value = "",
            inline = false
        }
        
        if Config.Logs.include_info.player_name then
            playerField.value = playerField.value .. "**Nom:** " .. playerInfo.name .. "\n"
        end
        
        if Config.Logs.include_info.player_identifier then
            playerField.value = playerField.value .. "**Identifiant:** " .. playerInfo.identifier .. "\n"
        end
        
        if Config.Logs.include_info.player_job then
            playerField.value = playerField.value .. "**Job:** " .. playerInfo.job .. "\n"
        end
        
        if Config.Logs.include_info.player_grade then
            playerField.value = playerField.value .. "**Grade:** " .. playerInfo.grade .. "\n"
        end
        
        if Config.Logs.include_info.player_badge then
            playerField.value = playerField.value .. "**Matricule:** " .. playerInfo.badge .. "\n"
        end
        
        if Config.Logs.include_info.player_phone then
            playerField.value = playerField.value .. "**Téléphone:** " .. playerInfo.phone .. "\n"
        end
        
        if playerField.value ~= "" then
            table.insert(embed.fields, playerField)
        end
        
        if Config.Logs.include_info.coordinates and playerInfo.coords then
            table.insert(embed.fields, {
                name = "📍 Position",
                value = FormatCoordinates(playerInfo.coords),
                inline = true
            })
        end
    end
    
    if additionalData then
        for key, value in pairs(additionalData) do
            if type(value) == "table" then
                value = json.encode(value)
            end
            
            table.insert(embed.fields, {
                name = key,
                value = tostring(value),
                inline = true
            })
        end
    end
    
    if Config.Logs.include_info.timestamp then
        embed.description = "**Date:** " .. os.date(Config.Logs.timestamp_format)
    end
    
    return embed
end

function SendDiscordLog(action, playerInfo, additionalData)
    if not Config.Logs.enabled then return end
    
    local actionConfig = Config.Logs.actions[action]
    if not actionConfig or not actionConfig.enabled then return end
    
    local embed = CreateDiscordEmbed(action, playerInfo, additionalData)
    if not embed then return end
    
    local webhookUrl = actionConfig.webhook_url or Config.Logs.webhook_url
    if not webhookUrl or webhookUrl == "VOTRE_WEBHOOK_DISCORD_ICI" then
        if Config.Logs.debug then
        end
        return
    end
    
    local payload = {
        username = Config.Logs.bot_name,
        avatar_url = Config.Logs.bot_avatar,
        embeds = {embed}
    }
    
    PerformHttpRequest(webhookUrl, function(err, text, headers) end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
    
    if Config.Logs.debug then
    end
end

function LogAction(source, action, additionalData)
    if not Config.Logs.enabled then return end
    
    local playerInfo = GetPlayerLogInfo(source)
    SendDiscordLog(action, playerInfo, additionalData)
end

RegisterNetEvent('dispatch:createUnit')
AddEventHandler('dispatch:createUnit', function(unitData)
    local source = source
    LogAction(source, 'unit_created', {
        ['Unité'] = unitData.name or "Sans nom",
        ['Code'] = unitData.code or "N/A",
        ['Joueurs'] = #(unitData.players or {})
    })
end)

RegisterNetEvent('dispatch:deleteUnit')
AddEventHandler('dispatch:deleteUnit', function(unitId)
    local source = source
    local unit = units[unitId]
    if unit then
        LogAction(source, 'unit_deleted', {
            ['ID Unité'] = unitId,
            ['Nom Unité'] = unit.name or "Sans nom",
            ['Code'] = unit.code or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:updateUnitCode')
AddEventHandler('dispatch:updateUnitCode', function(unitId, newCode)
    local source = source
    local unit = units[unitId]
    if unit then
        LogAction(source, 'unit_code_changed', {
            ['ID Unité'] = unitId,
            ['Nom Unité'] = unit.name or "Sans nom",
            ['Ancien Code'] = unit.code or "N/A",
            ['Nouveau Code'] = newCode
        })
    end
end)

RegisterNetEvent('dispatch:editUnit')
AddEventHandler('dispatch:editUnit', function(unitId, oldData, newData)
    local source = source
    local unit = units[unitId]
    if unit then
        LogAction(source, 'unit_edited', {
            ['ID Unité'] = unitId,
            ['Nom Unité'] = unit.name or "Sans nom",
            ['Ancien Nom'] = oldData.name or "Sans nom",
            ['Nouveau Nom'] = newData.name or "Sans nom",
            ['Ancien Code'] = oldData.code or "N/A",
            ['Nouveau Code'] = newData.code or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:addPlayerToUnit')
AddEventHandler('dispatch:addPlayerToUnit', function(unitId, playerId)
    local source = source
    local unit = units[unitId]
    local playerData = GetPlayerData(playerId)
    if unit and playerData then
        LogAction(source, 'unit_edited', {
            ['ID Unité'] = unitId,
            ['Nom Unité'] = unit.name or "Sans nom",
            ['Action'] = "Joueur ajouté",
            ['Joueur Ajouté'] = playerData.name or "Inconnu"
        })
    end
end)

RegisterNetEvent('dispatch:removePlayerFromUnit')
AddEventHandler('dispatch:removePlayerFromUnit', function(unitId, playerId)
    local source = source
    local unit = units[unitId]
    local playerData = GetPlayerData(playerId)
    if unit and playerData then
        LogAction(source, 'unit_edited', {
            ['ID Unité'] = unitId,
            ['Nom Unité'] = unit.name or "Sans nom",
            ['Action'] = "Joueur retiré",
            ['Joueur Retiré'] = playerData.name or "Inconnu"
        })
    end
end)

RegisterNetEvent('dispatch:addVehicle')
AddEventHandler('dispatch:addVehicle', function(plate, model, reason, location, color)
    local source = source
    LogAction(source, 'search_created', {
        ['Type'] = "Véhicule",
        ['Plaque'] = plate,
        ['Modèle'] = model,
        ['Motif'] = reason,
        ['Lieu'] = location,
        ['Couleur'] = color or "Défaut"
    })
end)

RegisterNetEvent('dispatch:addCitizen')
AddEventHandler('dispatch:addCitizen', function(firstName, lastName, reason, location, color)
    local source = source
    LogAction(source, 'search_created', {
        ['Type'] = "Citoyen",
        ['Nom'] = firstName .. " " .. lastName,
        ['Motif'] = reason,
        ['Lieu'] = location,
        ['Couleur'] = color or "Défaut"
    })
end)

RegisterNetEvent('dispatch:editVehicle')
AddEventHandler('dispatch:editVehicle', function(vehicleId, oldData, newData)
    local source = source
    local vehicle = vehicles[currentJob] and vehicles[currentJob][vehicleId]
    if vehicle then
        LogAction(source, 'search_edited', {
            ['Type'] = "Véhicule",
            ['ID'] = vehicleId,
            ['Ancienne Plaque'] = oldData.plate or "N/A",
            ['Nouvelle Plaque'] = newData.plate or "N/A",
            ['Ancien Modèle'] = oldData.model or "N/A",
            ['Nouveau Modèle'] = newData.model or "N/A",
            ['Ancien Motif'] = oldData.reason or "N/A",
            ['Nouveau Motif'] = newData.reason or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:editCitizen')
AddEventHandler('dispatch:editCitizen', function(citizenId, oldData, newData)
    local source = source
    local citizen = citizens[currentJob] and citizens[currentJob][citizenId]
    if citizen then
        LogAction(source, 'search_edited', {
            ['Type'] = "Citoyen",
            ['ID'] = citizenId,
            ['Ancien Nom'] = (oldData.firstName or "") .. " " .. (oldData.lastName or ""),
            ['Nouveau Nom'] = (newData.firstName or "") .. " " .. (newData.lastName or ""),
            ['Ancien Motif'] = oldData.reason or "N/A",
            ['Nouveau Motif'] = newData.reason or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:deleteVehicle')
AddEventHandler('dispatch:deleteVehicle', function(vehicleId)
    local source = source
    local vehicle = vehicles[currentJob] and vehicles[currentJob][vehicleId]
    if vehicle then
        LogAction(source, 'search_deleted', {
            ['Type'] = "Véhicule",
            ['Plaque'] = vehicle.plate,
            ['Modèle'] = vehicle.model,
            ['Motif'] = vehicle.reason
        })
    end
end)

RegisterNetEvent('dispatch:deleteCitizen')
AddEventHandler('dispatch:deleteCitizen', function(citizenId)
    local source = source
    local citizen = citizens[currentJob] and citizens[currentJob][citizenId]
    if citizen then
        LogAction(source, 'search_deleted', {
            ['Type'] = "Citoyen",
            ['Nom'] = citizen.firstName .. " " .. citizen.lastName,
            ['Motif'] = citizen.reason
        })
    end
end)

RegisterNetEvent('dispatch:addBracelet')
AddEventHandler('dispatch:addBracelet', function(name, location, author, color)
    local source = source
    LogAction(source, 'bracelet_created', {
        ['Nom'] = name,
        ['Lieu'] = location,
        ['Auteur'] = author,
        ['Couleur'] = color or "Défaut"
    })
end)

RegisterNetEvent('dispatch:editBracelet')
AddEventHandler('dispatch:editBracelet', function(braceletId, oldData, newData)
    local source = source
    local bracelet = bracelets[currentJob] and bracelets[currentJob][braceletId]
    if bracelet then
        LogAction(source, 'bracelet_edited', {
            ['ID'] = braceletId,
            ['Ancien Nom'] = oldData.name or "N/A",
            ['Nouveau Nom'] = newData.name or "N/A",
            ['Ancien Lieu'] = oldData.location or "N/A",
            ['Nouveau Lieu'] = newData.location or "N/A",
            ['Ancienne Couleur'] = oldData.color or "N/A",
            ['Nouvelle Couleur'] = newData.color or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:deleteBracelet')
AddEventHandler('dispatch:deleteBracelet', function(braceletId)
    local source = source
    local bracelet = bracelets[currentJob] and bracelets[currentJob][braceletId]
    if bracelet then
        LogAction(source, 'bracelet_deleted', {
            ['Nom'] = bracelet.name,
            ['Lieu'] = bracelet.location,
            ['Auteur'] = bracelet.author
        })
    end
end)

RegisterNetEvent('dispatch:addPatient')
AddEventHandler('dispatch:addPatient', function(patientData)
    local source = source
    LogAction(source, 'patient_created', {
        ['Nom'] = patientData.firstName .. " " .. patientData.lastName,
        ['Blessure'] = patientData.injury,
        ['Urgence'] = patientData.urgency or "Non définie",
        ['Diagnostic'] = patientData.diagnosis or "Non défini"
    })
end)

RegisterNetEvent('dispatch:editPatient')
AddEventHandler('dispatch:editPatient', function(patientId, oldData, newData)
    local source = source
    local patient = patients[currentJob] and patients[currentJob][patientId]
    if patient then
        LogAction(source, 'patient_edited', {
            ['ID'] = patientId,
            ['Ancien Nom'] = (oldData.firstName or "") .. " " .. (oldData.lastName or ""),
            ['Nouveau Nom'] = (newData.firstName or "") .. " " .. (newData.lastName or ""),
            ['Ancienne Blessure'] = oldData.injury or "N/A",
            ['Nouvelle Blessure'] = newData.injury or "N/A",
            ['Ancienne Urgence'] = oldData.urgency or "N/A",
            ['Nouvelle Urgence'] = newData.urgency or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:deletePatient')
AddEventHandler('dispatch:deletePatient', function(patientId)
    local source = source
    local patient = patients[currentJob] and patients[currentJob][patientId]
    if patient then
        LogAction(source, 'patient_deleted', {
            ['Nom'] = patient.firstName .. " " .. patient.lastName,
            ['Blessure'] = patient.injury
        })
    end
end)

RegisterNetEvent('dispatch:addRapport')
AddEventHandler('dispatch:addRapport', function(rapportData)
    local source = source
    LogAction(source, 'rapport_created', {
        ['Patient'] = rapportData.patient,
        ['Médecin'] = rapportData.medic,
        ['Date'] = rapportData.date,
        ['Description'] = string.sub(rapportData.description, 1, 100) .. (string.len(rapportData.description) > 100 and "..." or "")
    })
end)

RegisterNetEvent('dispatch:editRapport')
AddEventHandler('dispatch:editRapport', function(rapportId, oldData, newData)
    local source = source
    local rapport = rapports[currentJob] and rapports[currentJob][rapportId]
    if rapport then
        LogAction(source, 'rapport_edited', {
            ['ID'] = rapportId,
            ['Ancien Patient'] = oldData.patient or "N/A",
            ['Nouveau Patient'] = newData.patient or "N/A",
            ['Ancien Médecin'] = oldData.medic or "N/A",
            ['Nouveau Médecin'] = newData.medic or "N/A",
            ['Ancienne Date'] = oldData.date or "N/A",
            ['Nouvelle Date'] = newData.date or "N/A"
        })
    end
end)

RegisterNetEvent('dispatch:deleteRapport')
AddEventHandler('dispatch:deleteRapport', function(rapportId)
    local source = source
    local rapport = rapports[currentJob] and rapports[currentJob][rapportId]
    if rapport then
        LogAction(source, 'rapport_deleted', {
            ['Patient'] = rapport.patient,
            ['Médecin'] = rapport.medic,
            ['Date'] = rapport.date
        })
    end
end)

RegisterNetEvent('dispatch:requestBackup')
AddEventHandler('dispatch:requestBackup', function(level, coords)
    local source = source
    local levelNames = {
        [1] = "Niveau 1",
        [2] = "Niveau 2", 
        [3] = "Niveau 3"
    }
    
    LogAction(source, 'backup_requested', {
        ['Niveau'] = levelNames[level] or "Inconnu",
        ['Position'] = FormatCoordinates(coords)
    })
end)

RegisterNetEvent('dispatch:alertAction')
AddEventHandler('dispatch:alertAction', function(alertId, action)
    local source = source
    local actionType = action == "take" and "alert_taken" or "alert_refused"
    LogAction(source, actionType, {
        ['ID Alerte'] = alertId,
        ['Action'] = action == "take" and "Pris en charge" or "Refusé"
    })
end)

RegisterNetEvent('dispatch:refreshServiceVehicles')
AddEventHandler('dispatch:refreshServiceVehicles', function()
    local source = source
    LogAction(source, 'vehicle_blips_refreshed', {
        ['Action'] = "Réactualisation manuelle des blips véhicules"
    })
end)

RegisterNetEvent('dispatch:updateProfile')
AddEventHandler('dispatch:updateProfile', function(badge, phone, notificationsEnabled)
    local source = source
    LogAction(source, 'profile_updated', {
        ['Nouveau Matricule'] = badge,
        ['Nouveau Téléphone'] = phone,
        ['Notifications'] = notificationsEnabled and "Activées" or "Désactivées"
    })
end)

RegisterNetEvent('dispatch:toggleNotifications')
AddEventHandler('dispatch:toggleNotifications', function(enabled)
    local source = source
    LogAction(source, 'notifications_toggled', {
        ['État'] = enabled and "Activées" or "Désactivées"
    })
end)

RegisterNetEvent('dispatch:togglePin')
AddEventHandler('dispatch:togglePin', function(itemId, type, pinned)
    local source = source
    if pinned then
        LogAction(source, 'search_pinned', {
            ['Type'] = type,
            ['ID'] = itemId,
            ['Action'] = "Épinglé"
        })
    end
end)


RegisterNetEvent('dispatch:requestPositions')
AddEventHandler('dispatch:requestPositions', function()
    local src = source
    local units = {}

    for _, playerId in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(playerId)
        if DoesEntityExist(ped) then
            local coords = GetEntityCoords(ped)
            local name   = GetPlayerName(playerId)

            table.insert(units, {
                playerId = tonumber(playerId),
                name = name,
                badge = "N/A",
                coords = { x = coords.x, y = coords.y, z = coords.z },
            })
        end
    end

    TriggerClientEvent("dispatch:showPositions", src, units)
end)

-- 🔥 Récupérer uniquement les véhicules sortis du garage (donc enregistrés en DB)
function GetServiceVehicles()
    local serviceVehicles = {}

    for job, vehList in pairs(vehicles) do
        for _, veh in ipairs(vehList) do
            if veh.plate and veh.model then
                -- On vérifie que le véhicule existe bien en jeu
                local entity = GetVehiclePedIsIn(GetPlayerPed(veh.author or 0), false)

                -- Chercher un véhicule avec la plaque
                local vehEntity = nil
                for _, v in ipairs(GetAllVehicles()) do
                    if DoesEntityExist(v) and GetVehicleNumberPlateText(v) == veh.plate then
                        vehEntity = v
                        break
                    end
                end

                if vehEntity then
                    local coords = GetEntityCoords(vehEntity)

                    table.insert(serviceVehicles, {
                        netId = NetworkGetNetworkIdFromEntity(vehEntity),
                        vehicleHash = GetEntityModel(vehEntity),
                        job = job,
                        coords = coords
                    })
                end
            end
        end
    end

    return serviceVehicles
end

-- 🔄 Envoi au client
RegisterNetEvent('dispatch:requestServiceVehicles')
AddEventHandler('dispatch:requestServiceVehicles', function()
    local src = source
    local job = GetPlayerJob(src)

    if not job then return end

    local veh = GetServiceVehicles()

    TriggerClientEvent('dispatch:receiveServiceVehicles', src, veh)
end)

-- ============================================
-- 🔥 DÉTECTION AUTOMATIQUE VENTE DE DROGUE
-- ============================================


RegisterNetEvent("dispatch:addServiceVehicle")
AddEventHandler("dispatch:addServiceVehicle", function(model, plate, coords)
    local src = source
    local job = GetPlayerJob(src)
    if not job then return end

    -- Sauvegarde DB
    SaveVehicle(
        job,
        plate,
        model,
        "Sorti du garage",
        json.encode({x = coords.x, y = coords.y, z = coords.z}),
        "#3498db",
        GetPlayerIdentifier(src)
    )

    -- 🔥 Mise à jour en mémoire (IMPORTANT !)
    vehicles[job] = vehicles[job] or {}
    table.insert(vehicles[job], {
        id = 'veh_' .. math.random(111111, 999999),
        plate = plate,
        model = model,
        reason = "Sorti du garage",
        location = json.encode({x = coords.x, y = coords.y, z = coords.z}),
        color = "#3498db",
        author = GetPlayerIdentifier(src),
        timestamp = os.time()
    })

    -- 🔥 Mise à jour immédiate des blips sans reload
    BroadcastBlipsUpdate(job)
end)


