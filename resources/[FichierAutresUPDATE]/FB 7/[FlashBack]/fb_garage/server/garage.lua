local ESX = exports[Config.Framework]:getSharedObject()

local function GetPlayerGroupId(xPlayer)
    if not xPlayer then return nil end
    if Config.Groups and Config.Groups.Mode == 'export' and Config.Groups.Export and Config.Groups.Export.resource and Config.Groups.Export.functionName then
        local resource = Config.Groups.Export.resource
        local fn = Config.Groups.Export.functionName
        local ok, groupId = pcall(function()
            return exports[resource][fn](xPlayer.source)
        end)
        if ok and groupId ~= nil and groupId ~= '' then
            return tostring(groupId)
        end
    end

    local dbCfg = (Config.Groups and Config.Groups.Database) or {}
    local tableName = dbCfg.table or 'ex_GroupsPlayer'
    local idCol = dbCfg.identifierColumn or 'identifier'
    local groupCol = dbCfg.groupIdColumn or 'group_id'
    local query = ('SELECT %s FROM %s WHERE %s = ?'):format(groupCol, tableName, idCol)
    local result = MySQL.Sync.fetchAll(query, {xPlayer.identifier})
    if result and #result > 0 and result[1][groupCol] ~= nil then
        return tostring(result[1][groupCol])
    end
    return nil
end

local function GetPlayerVehicles(source, garageName, exactOnly)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.identifier
    local job = xPlayer.job.name
    local orgaValue = nil
    
    if Config.OrgaType == 'job2' and xPlayer.job2 then
        orgaValue = xPlayer.job2.name
    elseif Config.OrgaType == 'gang' and xPlayer.gang then
        orgaValue = xPlayer.gang.name
    elseif Config.OrgaType == 'ex_gang' then
        orgaValue = GetPlayerGroupId(xPlayer)
    end
    
    local garageType = 'car'
    if garageName then
        local garageResult = MySQL.Sync.fetchAll('SELECT type FROM garages WHERE name = ?', {garageName})
        if garageResult and #garageResult > 0 then
            garageType = garageResult[1].type
        end
    end
    
    local query = [[
        SELECT 
            ov.*,
            CASE 
                WHEN ov.stolen = 1 OR ov.stolen = true THEN 'Véhicule Volé'
                WHEN ov.job IS NOT NULL AND ov.job != '' THEN CONCAT('Entreprise:', ov.job)
                WHEN ov.job2 IS NOT NULL AND ov.job2 != '' THEN CONCAT('Organisation:', ov.job2)
                ELSE 'Personnel'
            END as owner_display
        FROM owned_vehicles ov
        WHERE (
            (ov.owner = ? OR (ov.stolen = 1 AND ov.owner = ?))
    ]]
    local params = {identifier, identifier}
    if job and job ~= 'unemployed' then
        query = query .. " OR (ov.job = ?)"
        table.insert(params, job)
    end
    if orgaValue and orgaValue ~= 'nogang' and orgaValue ~= 'unemployed2' then
        query = query .. " OR (ov.job2 = ?)"
        table.insert(params, orgaValue)
    end
    query = query .. ")"
    if garageType == 'car' then
        query = query .. " AND (ov.type = 'car' OR ov.type = 'automobile' OR ov.type IS NULL OR ov.type = '')"
    elseif garageType == 'boat' then
        query = query .. " AND ov.type = 'boat'"
    elseif garageType == 'plane' then
        query = query .. " AND (ov.type = 'plane' OR ov.type = 'helicopter')"
    end
    if garageName then
        if Config.Garage.GarageUnique or exactOnly then
            if exactOnly then
                query = query .. " AND ov.garage_name = ?"
            else
                query = query .. " AND (ov.garage_name = ? OR ov.garage_name IS NULL)"
            end
            table.insert(params, garageName)
        end
    end
    
    local result = MySQL.Sync.fetchAll(query, params)
    
    for i, vehicle in ipairs(result) do
        vehicle.owner = vehicle.owner_display
        
        if vehicle.stolen == true then
            vehicle.stolen = 1
        elseif vehicle.stolen == false then
            vehicle.stolen = 0
        end
        
        if not vehicle.id then
            vehicle.id = tostring(os.time()) .. tostring(math.random(100, 999))
        end
        
        if not vehicle.plate or vehicle.plate == '' then
            vehicle.plate = 'TEMP' .. vehicle.id:sub(-4)
        end
        
        if not vehicle.type or vehicle.type == '' then
            vehicle.type = 'automobile'
        end

        vehicle.stored = vehicle.stored == 1 or vehicle.stored == true
    end
    
    return result
end

RegisterNetEvent('garage:requestVehicles')
AddEventHandler('garage:requestVehicles', function(garageName, exactOnly)
    local source = source
    local vehicles = GetPlayerVehicles(source, garageName, exactOnly)
    TriggerClientEvent('garage:receiveVehicles', source, vehicles)
end)

RegisterNetEvent('garage:requestVehicleSpawn')
AddEventHandler('garage:requestVehicleSpawn', function(vehicleId, spawnPoint)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local result = MySQL.Sync.fetchAll('SELECT * FROM owned_vehicles WHERE id = ?', {vehicleId})
    
    if #result > 0 then
        local vehicle = result[1]
        
        local isStored = false
        if type(vehicle.stored) == "number" then
            isStored = vehicle.stored == 1
        else
            isStored = vehicle.stored == true
        end
        
        if not isStored then
            TriggerClientEvent('esx:showNotification', source, 'Ce véhicule est déjà sorti')
            return
        end
        
        local isStolen = false
        if type(vehicle.stolen) == "number" then
            isStolen = vehicle.stolen == 1
        elseif type(vehicle.stolen) == "boolean" then
            isStolen = vehicle.stolen == true
        elseif type(vehicle.stolen) == "string" then
            isStolen = vehicle.stolen == "1" or vehicle.stolen:lower() == "true"
        end
        
        local hasPermission = false
        
        if vehicle.owner == xPlayer.identifier then
            hasPermission = true
        elseif isStolen then
            if vehicle.owner == xPlayer.identifier then
                hasPermission = true
            else
                hasPermission = false
            end
        elseif vehicle.job and vehicle.job ~= '' and vehicle.job == xPlayer.job.name then
            hasPermission = true
        elseif vehicle.job2 and vehicle.job2 ~= '' and xPlayer.job2 and vehicle.job2 == xPlayer.job2.name then
            hasPermission = true
        elseif vehicle.job2 and vehicle.job2 ~= '' and Config.OrgaType == 'ex_gang' then
            local grp = GetPlayerGroupId(xPlayer)
            if grp and vehicle.job2 == grp then
                hasPermission = true
            end
        end
        
        if not hasPermission then
            TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas accès à ce véhicule')
            return
        end
        
        if isStolen then
            if vehicle.owner == xPlayer.identifier then
                TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                
                local query = string.format('DELETE FROM owned_vehicles WHERE id = %d AND (stolen = 1 OR stolen = true) AND owner = ?', vehicleId)
                
                local deleted = MySQL.Sync.execute(query, {xPlayer.identifier})
                
                if deleted == 0 then
                    local deleted2 = MySQL.Sync.execute('DELETE FROM owned_vehicles WHERE id = ? AND plate = ? AND (stolen = 1 OR stolen = true) AND owner = ?', {
                        vehicleId,
                        vehicle.plate,
                        xPlayer.identifier
                    })
                end
                
                Wait(500)
                local updatedVehicles = GetPlayerVehicles(source, vehicle.garage_name)
                TriggerClientEvent('garage:receiveVehicles', source, updatedVehicles)
                TriggerClientEvent('garage:closeUI', source)
            else
                TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas accès à ce véhicule', 'error')
            end
        else
            local updateResult = MySQL.Sync.execute('UPDATE owned_vehicles SET stored = 0 WHERE id = ?', {vehicleId})
            
            if updateResult > 0 then
            end
            
            MySQL.Sync.execute('UPDATE owned_vehicles SET last_out_time = CURRENT_TIMESTAMP WHERE id = ?', {vehicleId})
            
            local checkResult = MySQL.Sync.fetchScalar('SELECT stored FROM owned_vehicles WHERE id = ?', {vehicleId})
            
            TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'Véhicule non trouvé', 'error')
    end
end)

RegisterNetEvent('garage:updateVehicleLabel')
AddEventHandler('garage:updateVehicleLabel', function(vehicleId, newLabel)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    MySQL.Async.execute('UPDATE owned_vehicles SET label = ? WHERE id = ?', {
        newLabel,
        vehicleId
    })
end)

ESX.RegisterServerCallback('garage:checkPlayerInGroup', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end
    
    if Config.OrgaType == 'ex_gang' then
        local grp = GetPlayerGroupId(xPlayer)
        cb(grp ~= nil)
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('garage:checkVehicleOwner', function(source, cb, plate)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end
    
    local result = MySQL.Sync.fetchAll('SELECT owner FROM owned_vehicles WHERE plate = ? AND (owner = ? OR job = ? OR job2 = ?)', {
        plate, 
        xPlayer.identifier, 
        xPlayer.job.name,
        (xPlayer.job2 and xPlayer.job2.name) or nil
    })
    
    cb(#result > 0)
end)

ESX.RegisterServerCallback('garage:isVehicleStolen', function(source, cb, plate)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end

    local identifier = xPlayer.identifier
    local job = xPlayer.job and xPlayer.job.name or nil
    local orgaValue = nil
    if Config.OrgaType == 'job2' and xPlayer.job2 then
        orgaValue = xPlayer.job2.name
    elseif Config.OrgaType == 'gang' and xPlayer.gang then
        orgaValue = xPlayer.gang.name
    elseif Config.OrgaType == 'ex_gang' then
        orgaValue = GetPlayerGroupId(xPlayer)
    end

    local res = MySQL.Sync.fetchAll('SELECT id FROM owned_vehicles WHERE plate = ? AND (owner = ? OR job = ? OR job2 = ?)', {
        plate,
        identifier,
        job,
        orgaValue
    })

    cb(#res == 0)
end)

RegisterNetEvent('garage:storeVehicle')
AddEventHandler('garage:storeVehicle', function(data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local model = data.model
    if type(model) == "number" then
        model = tostring(model)
    end
    
    local garageName = data.garageName or "Garage Central"
    
    local vehicleType = data.vehicleType or "car"
    
    local garageType = "car"
    local garageResult = MySQL.Sync.fetchAll('SELECT type FROM garages WHERE name = ?', {garageName})
    if garageResult and #garageResult > 0 then
        garageType = garageResult[1].type
    end
    
    if garageType ~= vehicleType then
        if garageType == "car" and vehicleType == "boat" then
            TriggerClientEvent('esx:showNotification', source, 'Les bateaux doivent être rangés dans un port', 'error')
            return
        elseif garageType == "car" and vehicleType == "plane" then
            TriggerClientEvent('esx:showNotification', source, 'Les aéronefs doivent être rangés dans un hangar', 'error')
            return
        elseif garageType == "boat" and vehicleType ~= "boat" then
            TriggerClientEvent('esx:showNotification', source, 'Seuls les bateaux peuvent être rangés ici', 'error')
            return
        elseif garageType == "plane" and vehicleType ~= "plane" then
            TriggerClientEvent('esx:showNotification', source, 'Seuls les aéronefs peuvent être rangés ici', 'error')
            return
        end
    end
    
    local existingVehicle = MySQL.Sync.fetchAll('SELECT * FROM owned_vehicles WHERE plate = ?', {data.plate})
    
    local currentJob = xPlayer.job.name
    local currentOrgaValue = nil
    
    if Config.OrgaType == 'job2' and xPlayer.job2 then
        currentOrgaValue = xPlayer.job2.name
    elseif Config.OrgaType == 'gang' and xPlayer.gang then
        currentOrgaValue = xPlayer.gang.name
    elseif Config.OrgaType == 'ex_gang' then
        currentOrgaValue = GetPlayerGroupId(xPlayer)
    end
    
    if #existingVehicle > 0 then
        local vehicle = existingVehicle[1]
        
        local canModify = false
        
        if data.isStolen then
            canModify = true
        elseif vehicle.owner == xPlayer.identifier then
            canModify = true
        elseif vehicle.job and vehicle.job == currentJob then
            canModify = true
        elseif vehicle.job2 and vehicle.job2 == currentOrgaValue then
            canModify = true
        end
        
        if not canModify then
            TriggerClientEvent('esx:showNotification', source, 'Vous ne pouvez pas ranger ce véhicule', 'error')
            return
        end
        
        if data.isStolen then
            MySQL.Async.execute([[
                UPDATE owned_vehicles 
                SET stored = 1, 
                    displayname = ?, 
                    label = ?,
                    mods = ?,
                    etat = ?,
                    garage_name = ?,
                    owner = ?,
                    stolen = 1,
                    type = ?
                WHERE plate = ?
            ]], {
                data.displayName,
                data.label,
                data.mods,
                data.etat,
                garageName,
                xPlayer.identifier,
                vehicleType,
                data.plate
            })
            
            TriggerClientEvent('esx:showNotification', source, 'Véhicule volé rangé dans le garage')
        else
            local params = {
                data.displayName,
                data.label,
                data.mods,
                data.etat,
                garageName,
                vehicleType,
                data.plate
            }
            
            local updateQuery
            
            if data.isOrgVehicle and currentOrgaValue and currentOrgaValue ~= 'nogang' and currentOrgaValue ~= 'unemployed2' then
                updateQuery = [[
                    UPDATE owned_vehicles 
                    SET stored = 1, 
                        displayname = ?, 
                        label = ?,
                        mods = ?,
                        etat = ?,
                        garage_name = ?,
                        type = ?,
                        job2 = ?
                    WHERE plate = ?
                ]]
                table.insert(params, 7, currentOrgaValue)
            elseif vehicle.job and vehicle.job == currentJob then
                updateQuery = [[
                    UPDATE owned_vehicles 
                    SET stored = 1, 
                        displayname = ?, 
                        label = ?,
                        mods = ?,
                        etat = ?,
                        garage_name = ?,
                        type = ?
                    WHERE plate = ?
                ]]
            else
                updateQuery = [[
                    UPDATE owned_vehicles 
                    SET stored = 1, 
                        displayname = ?, 
                        label = ?,
                        mods = ?,
                        etat = ?,
                        garage_name = ?,
                        type = ?,
                        owner = ?
                    WHERE plate = ?
                ]]
                table.insert(params, 7, xPlayer.identifier)
            end
            
            MySQL.Async.execute(updateQuery, params)
            
            TriggerClientEvent('esx:showNotification', source, 'Véhicule rangé dans le garage')
        end
    else
        local owner = xPlayer.identifier
        local stolen = data.isStolen and 1 or 0

        -- Detect presence of legacy 'vehicle' column to avoid NOT NULL insert errors
        local hasVehicleColumn = false
        do
            local cols = MySQL.Sync.fetchAll("SHOW COLUMNS FROM owned_vehicles LIKE 'vehicle'", {})
            hasVehicleColumn = (cols and #cols > 0)
        end
        
        local query
        local params
        
        if hasVehicleColumn then
            -- Include 'vehicle' column; reuse mods JSON to satisfy legacy schema
            params = {
                data.plate,
                model,
                data.displayName,
                data.label,
                owner,
                vehicleType,
                stolen,
                data.mods,      -- mods
                data.mods,      -- vehicle (legacy props JSON)
                garageName,
                data.etat
            }
            
            if data.isOrgVehicle and currentOrgaValue and currentOrgaValue ~= 'nogang' and currentOrgaValue ~= 'unemployed2' then
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, vehicle, garage_name, etat, job2) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, ?)
                ]]
                table.insert(params, currentOrgaValue)
            elseif data.isOrgVehicle and currentJob and currentJob ~= 'unemployed' then
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, vehicle, garage_name, etat, job) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, ?)
                ]]
                table.insert(params, currentJob)
            else
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, vehicle, garage_name, etat) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?)
                ]]
            end
        else
            -- Original insert without 'vehicle' column
            params = {
                data.plate,
                model,
                data.displayName,
                data.label,
                owner,
                vehicleType,
                stolen,
                data.mods,
                garageName,
                data.etat
            }
            
            if data.isOrgVehicle and currentOrgaValue and currentOrgaValue ~= 'nogang' and currentOrgaValue ~= 'unemployed2' then
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, garage_name, etat, job2) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?)
                ]]
                table.insert(params, currentOrgaValue)
            elseif data.isOrgVehicle and currentJob and currentJob ~= 'unemployed' then
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, garage_name, etat, job) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?)
                ]]
                table.insert(params, currentJob)
            else
                query = [[
                    INSERT INTO owned_vehicles 
                    (plate, model, displayname, label, owner, type, stored, stolen, mods, garage_name, etat) 
                    VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)
                ]]
            end
        end
        
        MySQL.Async.execute(query, params, function(rowsChanged)
            if rowsChanged > 0 then
                if stolen == 1 then
                    TriggerClientEvent('esx:showNotification', source, 'Véhicule volé rangé dans le garage')
                else
                    TriggerClientEvent('esx:showNotification', source, 'Nouveau véhicule rangé dans le garage')
                end
            else
                TriggerClientEvent('esx:showNotification', source, 'Erreur lors du rangement du véhicule', 'error')
            end
        end)
    end
end)

CreateThread(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS owned_vehicles (
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner VARCHAR(60),
            plate VARCHAR(12),
            model VARCHAR(60),
            displayname VARCHAR(100),
            label VARCHAR(100),
            type VARCHAR(20),
            job VARCHAR(20),
            job2 VARCHAR(20),
            stored TINYINT(1) DEFAULT 1,
            stolen TINYINT(1) DEFAULT 0,
            mods TEXT,
            garage_name VARCHAR(50),
            etat TEXT DEFAULT '{"engine_health":1000.0,"body_health":1000.0,"fuel_level":100.0}',
            last_out_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY plate_unique (plate)
        )
    ]])
    
    MySQL.Async.execute([[
        ALTER TABLE owned_vehicles MODIFY COLUMN stored TINYINT(1) DEFAULT 1
    ]])

    -- Ensure legacy 'vehicle' column exists for compatibility, if MySQL supports IF NOT EXISTS
    MySQL.Async.execute([[
        ALTER TABLE owned_vehicles ADD COLUMN IF NOT EXISTS vehicle LONGTEXT
    ]])
end)

RegisterNetEvent('garage:giveKeys')
AddEventHandler('garage:giveKeys', function(plate)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
end)

CreateThread(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS garages (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(50) NOT NULL,
            position JSON NOT NULL,
            heading FLOAT NOT NULL,
            spawn_points JSON NOT NULL,
            store_point JSON NOT NULL,
            type VARCHAR(20) DEFAULT 'car'
        )
    ]])
    
    MySQL.Async.execute([[
        ALTER TABLE garages ADD COLUMN IF NOT EXISTS type VARCHAR(20) DEFAULT 'car'
    ]])
end)

ESX.RegisterServerCallback('garages:getGarages', function(source, cb)
    local result = MySQL.Sync.fetchAll('SELECT * FROM garages')
    if result then
        for i, garage in ipairs(result) do
            garage.position = json.decode(garage.position)
            garage.spawn_points = json.decode(garage.spawn_points)
            garage.store_point = json.decode(garage.store_point)
        end
    end
    cb(result)
end)

local function HasAdminAccess(xPlayer)
    if Config.Locker.AdminGroups[xPlayer.getGroup()] then
        return true
    end
    
    local playerIdentifier = xPlayer.identifier
    if Config.Locker.AuthorizedIdentifiers[playerIdentifier] then
        return true
    end
    
    return false
end

ESX.RegisterServerCallback('garages:createGarage', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then cb(false) return end

    MySQL.Async.execute([[
        INSERT INTO garages (name, position, heading, spawn_points, store_point, type)
        VALUES (?, ?, ?, ?, ?, ?)
    ]], {
        data.name,
        json.encode({x = data.position.x, y = data.position.y, z = data.position.z}),
        data.heading,
        json.encode(data.spawnPoints),
        json.encode({x = data.storePoint.x, y = data.storePoint.y, z = data.storePoint.z}),
        data.type or 'car'
    }, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)

ESX.RegisterServerCallback('garages:updateGarage', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then cb(false) return end
    
    local storePointData = data.store_point or data.storePoint
    
    MySQL.Async.execute([[
        UPDATE garages 
        SET name = ?, position = ?, heading = ?, spawn_points = ?, store_point = ?, type = ?
        WHERE id = ?
    ]], {
        data.name,
        json.encode({x = data.position.x, y = data.position.y, z = data.position.z}),
        data.heading,
        json.encode(data.spawn_points or data.spawnPoints),
        json.encode({x = storePointData.x, y = storePointData.y, z = storePointData.z}),
        data.type or 'car',
        data.id
    }, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)

ESX.RegisterServerCallback('garages:deleteGarage', function(source, cb, garageId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then cb(false) return end

    MySQL.Async.execute('DELETE FROM garages WHERE id = ?', {garageId}, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)
