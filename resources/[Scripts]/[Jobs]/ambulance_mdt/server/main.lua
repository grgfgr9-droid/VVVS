ESX = exports["es_extended"]:getSharedObject()

print("[Ambulance MDT] Server script loaded")

-- Auto-update database schema if needed (optional)
MySQL.ready(function()
    -- Ensure mugshot_url is longtext in citizen_data
    MySQL.query("ALTER TABLE ambulance_mdt_citizen_data MODIFY mugshot_url LONGTEXT", {}, function(result) end)
    
    -- Ensure officer_info table exists and has mugshot_url
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `ambulance_mdt_officer_info` (
          `identifier` varchar(60) NOT NULL,
          `matricule` varchar(50) DEFAULT NULL,
          `note` text,
          `mugshot_url` LONGTEXT DEFAULT NULL,
          PRIMARY KEY (`identifier`)
        );
    ]], {}, function()
        -- Safely check if column exists before adding it (migration support)
        MySQL.query("SELECT * FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ambulance_mdt_officer_info' AND COLUMN_NAME = 'mugshot_url'", {}, function(cols)
            if not cols or #cols == 0 then
                MySQL.query("ALTER TABLE ambulance_mdt_officer_info ADD COLUMN mugshot_url LONGTEXT", {})
                print("[Ambulance MDT] Added mugshot_url column to officer_info")
            end
        end)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getOfficerInfo', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb({}) end

    -- Fetch matricule/mugshot from officer_info
    MySQL.query('SELECT * FROM ambulance_mdt_officer_info WHERE identifier = ?', {xPlayer.identifier}, function(result)
        local data = {
            matricule = 'EMS-' .. math.random(100, 999), -- Default if not found
            mugshot_url = nil,
            firstname = 'Inconnu',
            lastname = 'Inconnu',
            phone = 'Inconnu'
        }
        
        if result and #result > 0 then
            if result[1].matricule then data.matricule = result[1].matricule end
            if result[1].mugshot_url then data.mugshot_url = result[1].mugshot_url end
            if result[1].note then data.note = result[1].note end
        end

        -- Fetch name/phone from users table
        MySQL.query('SELECT firstname, lastname, phone_number FROM users WHERE identifier = ?', {xPlayer.identifier}, function(userResult)
            if userResult and #userResult > 0 then
                data.firstname = userResult[1].firstname
                data.lastname = userResult[1].lastname
                data.phone = userResult[1].phone_number
            end
            cb(data)
        end)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:updateOfficerInfo', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end

    -- Update officer info (matricule, mugshot)
    MySQL.insert('INSERT INTO ambulance_mdt_officer_info (identifier, mugshot_url, matricule) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE mugshot_url = ?, matricule = ?',
    {xPlayer.identifier, data.url, data.matricule, data.url, data.matricule}, function(affected)
        
        -- Update phone number in users table
        if data.phone then
            MySQL.update('UPDATE users SET phone_number = ? WHERE identifier = ?', {data.phone, xPlayer.identifier}, function(row)
                cb(true)
            end)
        else
            cb(true)
        end
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:saveOfficerNote', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end
    
    local note = data.note
    MySQL.insert('INSERT INTO ambulance_mdt_officer_info (identifier, note) VALUES (?, ?) ON DUPLICATE KEY UPDATE note = ?',
    {xPlayer.identifier, note, note}, function()
        cb(true)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:updateCitizenData', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end
    
    local identifier = data.identifier
    
    -- Update citizen data (blood, allergies, notes)
    MySQL.insert('INSERT INTO ambulance_mdt_citizen_data (identifier, blood_type, allergies, medical_notes) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE blood_type = ?, allergies = ?, medical_notes = ?',
    {identifier, data.blood_type, data.allergies, data.medical_notes, data.blood_type, data.allergies, data.medical_notes}, function()
        
        -- Update phone number in users table if provided
        if data.phone then
            MySQL.update('UPDATE users SET phone_number = ? WHERE identifier = ?', {data.phone, identifier}, function()
                cb(true)
            end)
        else
            cb(true)
        end
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:login', function(source, cb, username, password)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.query('SELECT * FROM ambulance_mdt_users WHERE username = ? AND password = ?', {username, password}, function(result)
        if result and #result > 0 then
            cb(true, result[1].username, result[1].rank)
        else
            cb(false, nil, nil, "Identifiants incorrects")
        end
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getReport', function(source, cb, id)
    MySQL.query('SELECT * FROM ambulance_mdt_reports WHERE id = ?', {id}, function(result)
        if result and #result > 0 then
            cb(result[1])
        else
            cb(nil)
        end
    end)
end)

RegisterNetEvent('ambulance_mdt:duplicateReport')
AddEventHandler('ambulance_mdt:duplicateReport', function(data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local description = "Rapport #" .. data.id .. " (" .. (data.type or "Inconnu") .. ")"
    if data.title then
        description = data.title .. " (" .. (data.type or "Rapport") .. ")"
    end

    local metadata = {
        reportId = data.id,
        reportType = data.type,
        description = description,
        _created = os.time()
    }

    if GetResourceState('ox_inventory') == 'started' or exports.ox_inventory then
        if xPlayer.canCarryItem('mdt_paper', 1) then
            local success, response = pcall(function() 
                return exports.ox_inventory:AddItem(source, 'mdt_paper', 1, metadata) 
            end)
            
            if success then
                TriggerClientEvent('esx:showNotification', source, 'Vous avez dupliqué le rapport.')
            else
                print("[Ambulance MDT] Error adding item: " .. tostring(response))
                xPlayer.addInventoryItem('mdt_paper', 1)
                TriggerClientEvent('esx:showNotification', source, 'Rapport dupliqué (Erreur métadonnées).')
            end
        else
            TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas assez de place.')
        end 
    end
end)

RegisterNetEvent('ambulance_mdt:duplicateMdt')
AddEventHandler('ambulance_mdt:duplicateMdt', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local mdtItem = xPlayer.getInventoryItem('mdt') -- Or ambulance_tablet
    if mdtItem and mdtItem.count > 0 then
        if xPlayer.canCarryItem('mdt_paper', 1) then
            xPlayer.addInventoryItem('mdt_paper', 1)
            TriggerClientEvent('esx:showNotification', source, 'Vous avez dupliqué le dossier.')
        else
            TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas assez de place.')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'Vous avez besoin d\'une tablette pour faire cela.')
    end
end)

ESX.RegisterServerCallback('ambulance_mdt:getPaperMetadata', function(source, cb, slot)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(nil) end
    
    if GetResourceState('ox_inventory') == 'started' then
        local item = exports.ox_inventory:GetSlot(source, slot)
        if item then
            cb(item.metadata)
        else
            cb(nil)
        end
    else
        cb(nil)
    end
end)

ESX.RegisterServerCallback('ambulance_mdt:searchPerson', function(source, cb, query)
    local search = '%' .. query .. '%'
    MySQL.query('SELECT u.identifier, u.firstname, u.lastname, u.dateofbirth, u.sex, u.height, c.mugshot_url FROM users u INNER JOIN ambulance_mdt_citizen_data c ON u.identifier = c.identifier WHERE u.firstname LIKE ? OR u.lastname LIKE ? ORDER BY u.lastname ASC, u.firstname ASC', {search, search}, function(result)
        cb(result)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:searchUnregisteredPerson', function(source, cb, query)
    local search = '%' .. query .. '%'
    MySQL.query('SELECT u.identifier, u.firstname, u.lastname, u.dateofbirth, u.sex, u.height FROM users u LEFT JOIN ambulance_mdt_citizen_data c ON u.identifier = c.identifier WHERE (u.firstname LIKE ? OR u.lastname LIKE ?) AND c.identifier IS NULL ORDER BY u.lastname ASC, u.firstname ASC LIMIT 20', {search, search}, function(result)
        cb(result)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getCitizenData', function(source, cb, identifier)
    local data = {}
    local count = 0
    local MAX = 2

    local function checkDone()
        count = count + 1
        if count == MAX then 
            cb(data)
        end
    end

    -- 1. MDT Data (Ambulance specific)
    MySQL.query('SELECT blood_type, allergies, medical_notes, mugshot_url FROM ambulance_mdt_citizen_data WHERE identifier = ?', {identifier}, function(result)
        if result and #result > 0 then
            data.blood_type = result[1].blood_type
            data.allergies = result[1].allergies
            data.medical_notes = result[1].medical_notes
            data.mugshot_url = result[1].mugshot_url
        end
        checkDone()
    end)

    -- 2. ESX User Data
    MySQL.query('SELECT job, job_grade, phone_number, firstname, lastname, dateofbirth, sex, height FROM users WHERE identifier = ?', {identifier}, function(result)
        if result and #result > 0 then
            data.phone_number = result[1].phone_number
            data.firstname = result[1].firstname
            data.lastname = result[1].lastname
            data.dateofbirth = result[1].dateofbirth
            data.sex = result[1].sex
            data.height = result[1].height
            
            -- Job info might be useful but less critical than for police
            data.job = result[1].job
        end
        checkDone()
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getAdditionalCitizenData', function(source, cb, identifier)
    local data = {}
    -- Could add previous medical reports here
    cb(data)
end)

ESX.RegisterServerCallback('ambulance_mdt:updateMugshot', function(source, cb, identifier, url)
    MySQL.update('UPDATE ambulance_mdt_citizen_data SET mugshot_url = ? WHERE identifier = ?', {url, identifier}, function(affectedRows)
        cb(affectedRows > 0)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:registerCitizen', function(source, cb, data)
    -- Update USERS table (phone)
    MySQL.update('UPDATE users SET phone_number = ? WHERE identifier = ?',
        {data.phone, data.identifier},
        function(affected)
        end
    )

    MySQL.insert('INSERT INTO `ambulance_mdt_citizen_data` (`identifier`, `blood_type`, `allergies`, `medical_notes`, `mugshot_url`) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `blood_type` = ?, `allergies` = ?, `medical_notes` = ?, `mugshot_url` = ?', 
    {data.identifier, data.blood_type, data.allergies, data.medical_notes, data.url,
    data.blood_type, data.allergies, data.medical_notes, data.url}, function(id)
        cb(true)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:createReport', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    local author = xPlayer.getName()
    
    MySQL.insert('INSERT INTO ambulance_mdt_reports (author, title, description) VALUES (?, ?, ?)', {author, data.title, data.description}, function(id)
        cb(id)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:updateReport', function(source, cb, data)
    MySQL.update('UPDATE ambulance_mdt_reports SET title = ?, description = ? WHERE id = ?', {data.title, data.description, data.id}, function(affectedRows)
        cb(affectedRows > 0)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:deleteReport', function(source, cb, id)
    MySQL.update('DELETE FROM ambulance_mdt_reports WHERE id = ?', {id}, function(affectedRows)
        cb(affectedRows > 0)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getReports', function(source, cb, limit)
    local query = 'SELECT * FROM ambulance_mdt_reports ORDER BY created_at DESC'
    if limit then
        query = query .. ' LIMIT ' .. limit
    end
    MySQL.query(query, {}, function(result)
        cb(result or {})
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getAmbulanceForce', function(source, cb)
    -- Fetch all users with ambulance job from database to show full roster, not just online players
    MySQL.query('SELECT u.identifier, u.firstname, u.lastname, u.phone_number, u.job_grade, o.matricule FROM users u LEFT JOIN ambulance_mdt_officer_info o ON u.identifier = o.identifier WHERE u.job = ? ORDER BY u.job_grade DESC', {'ambulance'}, function(result)
        local officers = {}
        
        for i=1, #result do
            local row = result[i]
            
            table.insert(officers, {
                identifier = row.identifier,
                firstname = row.firstname,
                lastname = row.lastname,
                grade = row.job_grade, 
                phone = row.phone_number,
                matricule = row.matricule or "N/A",
                status = 'Hors Service' -- Default
            })
        end
        
        -- Check online status
        local xPlayers = ESX.GetPlayers()
        for i=1, #xPlayers do
            local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
            if xPlayer.job.name == 'ambulance' then
                -- Find in officers list
                for _, off in ipairs(officers) do
                    if off.identifier == xPlayer.getIdentifier() then
                        off.status = 'En Service'
                        off.grade = xPlayer.job.grade_label -- Use label for online players
                    end
                end
            end
        end
        
        cb(officers)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getOfficerProfile', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(nil) return end
    
    local identifier = xPlayer.getIdentifier()
    
    MySQL.query('SELECT * FROM ambulance_mdt_officer_info WHERE identifier = ?', {identifier}, function(result)
        local data = {
            firstname = xPlayer.get('firstName'),
            lastname = xPlayer.get('lastName'),
            dateofbirth = xPlayer.get('dateofbirth'), -- Requires ESX identity usually
            matricule = "N/A",
            note = ""
        }
        
        if result and #result > 0 then
            data.matricule = result[1].matricule
            data.note = result[1].note
        end
        
        cb(data)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:updateOfficerProfile', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.getIdentifier()
    
    MySQL.insert('INSERT INTO ambulance_mdt_officer_info (identifier, matricule, note) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE matricule = ?, note = ?',
    {identifier, data.matricule, data.note, data.matricule, data.note}, function(id)
        cb(true)
    end)
end)

ESX.RegisterServerCallback('ambulance_mdt:getRegisteredCitizens', function(source, cb)
    MySQL.query('SELECT u.firstname, u.lastname, c.mugshot_url, c.identifier FROM ambulance_mdt_citizen_data c JOIN users u ON c.identifier = u.identifier ORDER BY u.lastname ASC LIMIT 50', {}, function(result)
        cb(result or {})
    end)
end)

-- Broadcast paper item to nearby players
RegisterNetEvent('ambulance_mdt:broadcastPaperItem')
AddEventHandler('ambulance_mdt:broadcastPaperItem', function(targetIds, metadata)
    local source = source
    -- print("[Ambulance MDT] Server: Broadcast request from " .. source .. " to " .. json.encode(targetIds))
    
    for _, targetId in ipairs(targetIds) do
        -- print("[Ambulance MDT] Server: Triggering client event for " .. targetId)
        TriggerClientEvent('ambulance_mdt:usePaperItem', targetId, metadata, false)
    end
end)

RegisterCommand('ems_mdt_adduser', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'superadmin' or (xPlayer.job.name == 'ambulance' and xPlayer.job.grade_name == 'boss') then
        local targetId = tonumber(args[1])
        local username = args[2]
        local password = args[3]
        
        if targetId and username and password then
            local targetPlayer = ESX.GetPlayerFromId(targetId)
            if targetPlayer then
                local identifier = targetPlayer.getIdentifier()
                MySQL.insert('INSERT INTO ambulance_mdt_users (identifier, username, password, rank) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE username = ?, password = ?, rank = ?',
                {identifier, username, password, targetPlayer.job.grade_label, username, password, targetPlayer.job.grade_label}, function()
                    xPlayer.showNotification('Utilisateur MDT créé pour ' .. targetPlayer.getName())
                end)
            else
                xPlayer.showNotification('Joueur introuvable')
            end
        else
            xPlayer.showNotification('Usage: /ems_mdt_adduser [id] [username] [password]')
        end
    else
        xPlayer.showNotification('Vous n\'avez pas la permission.')
    end
end, false)
