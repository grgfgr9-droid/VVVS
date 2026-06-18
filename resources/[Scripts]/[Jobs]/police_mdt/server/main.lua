    ESX = exports["es_extended"]:getSharedObject()

    print("[Police MDT] Server script loaded - JSON fix applied")

    -- Auto-update database schema for mugshot_url if needed
    MySQL.ready(function()
        MySQL.query("ALTER TABLE mdt_citizen_data MODIFY mugshot_url LONGTEXT", {}, function(result)
            -- print("[Police MDT] Schema updated: mugshot_url is now LONGTEXT")
        end)

        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `mdt_vehicle_data` (
              `plate` varchar(12) NOT NULL,
              `image_url` longtext DEFAULT NULL,
              PRIMARY KEY (`plate`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]])

        MySQL.query([[
            CREATE TABLE IF NOT EXISTS `mdt_evidence` (
              `id` int(11) NOT NULL AUTO_INCREMENT,
              `report_id` int(11) NOT NULL,
              `url` varchar(255) DEFAULT NULL,
              `description` varchar(255) DEFAULT NULL,
              `type` varchar(50) DEFAULT 'photo',
              `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
              PRIMARY KEY (`id`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        ]])
    end)

    ESX.RegisterServerCallback('police_mdt:login', function(source, cb, username, password)
        local xPlayer = ESX.GetPlayerFromId(source)
        -- In a real scenario, you should hash passwords!
        MySQL.query('SELECT * FROM mdt_users WHERE username = ? AND password = ?', {username, password}, function(result)
            if result and #result > 0 then
                -- Pass the rank/permission back to client
                cb(true, result[1].username, result[1].rank)
            else
                cb(false, nil, nil, "Identifiants incorrects")
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getReport', function(source, cb, id)
        MySQL.query('SELECT * FROM mdt_reports WHERE id = ?', {id}, function(result)
            if result and #result > 0 then
                cb(result[1])
            else
                cb(nil)
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getTicket', function(source, cb, id)
        MySQL.query('SELECT * FROM mdt_tickets WHERE id = ?', {id}, function(result)
            if result and #result > 0 then
                cb(result[1])
            else
                cb(nil)
            end
        end)
    end)

    RegisterNetEvent('police_mdt:duplicateReport')
    AddEventHandler('police_mdt:duplicateReport', function(data)
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end

        local description = "Rapport #" .. data.id .. " (" .. (data.type or "Inconnu") .. ")"
        if data.type == 'criminal_record' then
            description = "Casier Judiciaire: " .. (data.title or "Inconnu")
        elseif data.title then
            description = data.title .. " (" .. (data.type or "Rapport") .. ")"
        end

        local metadata = {
            reportId = data.id,
            reportType = data.type,
            description = description,
            _created = os.time() -- Force unique metadata to prevent stacking with old broken items
        }

        -- Force check for ox_inventory export availability
        if GetResourceState('ox_inventory') == 'started' or exports.ox_inventory then
            if xPlayer.canCarryItem('mdt_paper', 1) then
                
                local success, response = pcall(function() 
                    return exports.ox_inventory:AddItem(source, 'mdt_paper', 1, metadata) 
                end)
                
                if success then
                    TriggerClientEvent('esx:showNotification', source, 'Vous avez dupliqué le rapport.')
                else
                    print("[Police MDT] Error adding item: " .. tostring(response))
                    -- Try fallback to standard add if export failed (unlikely if resource started)
                    xPlayer.addInventoryItem('mdt_paper', 1)
                    TriggerClientEvent('esx:showNotification', source, 'Rapport dupliqué (Erreur métadonnées, vérifiez logs serveur).')
                end
            else
                TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas assez de place.')
            end 
        end
    end)


    RegisterNetEvent('police_mdt:duplicateMdt')
    AddEventHandler('police_mdt:duplicateMdt', function()
        local source = source
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return end

        local mdtItem = xPlayer.getInventoryItem('mdt')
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



    ESX.RegisterServerCallback('police_mdt:getReport', function(source, cb, id)
        MySQL.query('SELECT * FROM mdt_reports WHERE id = ?', {id}, function(result)
            if result and result[1] then
                cb(result[1])
            else
                cb(nil)
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getPaperMetadata', function(source, cb, slot)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then return cb(nil) end
        
        -- Check Ox Inventory
        if GetResourceState('ox_inventory') == 'started' then
            local item = exports.ox_inventory:GetSlot(source, slot)
            if item then
                cb(item.metadata)
            else
                cb(nil)
            end
        else
            -- Fallback or other inventories
            cb(nil)
        end
    end)

    ESX.RegisterServerCallback('police_mdt:getTicket', function(source, cb, id)
        MySQL.query('SELECT * FROM mdt_tickets WHERE id = ?', {id}, function(result)
            if result and result[1] then
                cb(result[1])
            else
                cb(nil)
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:searchPerson', function(source, cb, query)
        local search = '%' .. query .. '%'
        -- Only show registered citizens (inner join with mdt_citizen_data)
        MySQL.query('SELECT u.identifier, u.firstname, u.lastname, u.dateofbirth, u.sex, u.height, c.mugshot_url FROM users u INNER JOIN mdt_citizen_data c ON u.identifier = c.identifier WHERE u.firstname LIKE ? OR u.lastname LIKE ? ORDER BY u.lastname ASC, u.firstname ASC', {search, search}, function(result)
            cb(result)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:searchUnregisteredPerson', function(source, cb, query)
        print("[Police MDT] Search Unregistered Request: " .. tostring(query))
        local search = '%' .. query .. '%'
        
        -- Use LEFT JOIN to find users NOT in mdt_citizen_data
        -- But we only want to RETURN those who are NOT in mdt_citizen_data.
        -- The most efficient way: SELECT * FROM users WHERE ... AND identifier NOT IN (SELECT identifier FROM mdt_citizen_data)
        -- But for simplicity with large datasets, we can do it via code or LEFT JOIN check IS NULL
        
        MySQL.query('SELECT u.identifier, u.firstname, u.lastname, u.dateofbirth, u.sex, u.height FROM users u LEFT JOIN mdt_citizen_data c ON u.identifier = c.identifier WHERE (u.firstname LIKE ? OR u.lastname LIKE ?) AND c.identifier IS NULL ORDER BY u.lastname ASC, u.firstname ASC LIMIT 20', {search, search}, function(result)
            cb(result)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getCitizenData', function(source, cb, identifier)
        local data = {}
        local count = 0
        local MAX = 2

        local function checkDone()
            count = count + 1
            if count == MAX then 
                cb(data)
            end
        end

        -- 1. MDT Data
        MySQL.query('SELECT job, licenses, height, weight, address, ethnicity, hair_color, eye_color, affiliation, is_dead, is_wanted, mugshot_url FROM mdt_citizen_data WHERE identifier = ?', {identifier}, function(result)
            if result and #result > 0 then
                data.mdt_job = result[1].job
                data.mdt_licenses = result[1].licenses
                data.height = result[1].height
                data.weight = result[1].weight
                data.address = result[1].address
                data.ethnicity = result[1].ethnicity
                data.hair_color = result[1].hair_color
                data.eye_color = result[1].eye_color
                data.affiliation = result[1].affiliation
                data.is_dead = result[1].is_dead == 1 or result[1].is_dead == true
                data.is_wanted = result[1].is_wanted == 1 or result[1].is_wanted == true
                data.mugshot_url = result[1].mugshot_url
            end
            checkDone()
        end)

        -- 2. ESX User Data & Warrants
        MySQL.query('SELECT job, job_grade, phone_number, firstname, lastname FROM users WHERE identifier = ?', {identifier}, function(result)
            if result and #result > 0 then
                data.phone_number = result[1].phone_number
                
                local jobName = result[1].job
                local grade = result[1].job_grade
                local label = jobName
                
                if ESX.GetJobs and ESX.GetJobs()[jobName] then
                    if ESX.GetJobs()[jobName].label then
                        label = ESX.GetJobs()[jobName].label
                    end
                    if ESX.GetJobs()[jobName].grades[tostring(grade)] and ESX.GetJobs()[jobName].grades[tostring(grade)].label then
                        label = label .. ' - ' .. ESX.GetJobs()[jobName].grades[tostring(grade)].label
                    else
                        label = label .. ' - ' .. grade
                    end
                else
                    label = jobName .. ' - ' .. grade
                end
                data.esx_job = label
                data.firstname = result[1].firstname
                data.lastname = result[1].lastname
            end
            checkDone()
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getAdditionalCitizenData', function(source, cb, identifier)
        local data = {}
        local count = 0
        local MAX = 3

        local function check()
            count = count + 1
            if count == MAX then cb(data) end
        end

        -- Vehicles
        MySQL.query('SELECT plate, vehicle FROM owned_vehicles WHERE owner = ?', {identifier}, function(result)
            data.vehicles = result or {}
            check()
        end)

        -- Houses (This is highly dependent on housing script, assuming standard esx_property or similar structure is hard. 
        -- We will skip housing for this demo or use a placeholder table if exists)
        data.houses = {}
        check()

        -- MDT Notes/History?
        -- We can fetch convictions here
        MySQL.query('SELECT * FROM mdt_convictions WHERE char_identifier = ? ORDER BY created_at DESC', {identifier}, function(result)
            data.convictions = result or {}
            check()
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:updateMugshot', function(source, cb, identifier, url)
        MySQL.update('UPDATE mdt_citizen_data SET mugshot_url = ? WHERE identifier = ?', {url, identifier}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:registerCitizen', function(source, cb, data)
        local is_dead = data.is_dead or 0
        local is_wanted = data.is_wanted or 0
        local height = data.height
        local weight = data.weight

        -- Update USERS table (phone)
        MySQL.update('UPDATE users SET phone_number = ? WHERE identifier = ?',
            {data.phone, data.identifier},
            function(affected)
            end
        )

        MySQL.insert('INSERT INTO `mdt_citizen_data` (`identifier`, `job`, `licenses`, `height`, `weight`, `address`, `ethnicity`, `hair_color`, `eye_color`, `affiliation`, `mugshot_url`, `is_dead`, `is_wanted`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `job` = ?, `licenses` = ?, `height` = ?, `weight` = ?, `address` = ?, `ethnicity` = ?, `hair_color` = ?, `eye_color` = ?, `affiliation` = ?, `mugshot_url` = ?, `is_dead` = ?, `is_wanted` = ?', 
        {data.identifier, data.job, data.licenses, height, weight, data.address, data.ethnicity, data.hair_color, data.eye_color, data.affiliation, data.url, is_dead, is_wanted,
        data.job, data.licenses, height, weight, data.address, data.ethnicity, data.hair_color, data.eye_color, data.affiliation, data.url, is_dead, is_wanted}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:searchPlate', function(source, cb, query)
        if query == nil or query == "" then
            MySQL.query('SELECT v.plate, v.vehicle, u.firstname, u.lastname FROM owned_vehicles v LEFT JOIN users u ON v.owner = u.identifier', {}, function(result)
                cb(result)
            end)
        else
            local search = '%' .. query .. '%'
            MySQL.query('SELECT v.plate, v.vehicle, u.firstname, u.lastname FROM owned_vehicles v LEFT JOIN users u ON v.owner = u.identifier WHERE v.plate LIKE ?', {search}, function(result)
                cb(result)
            end)
        end
    end)

    ESX.RegisterServerCallback('police_mdt:getVehicleDetails', function(source, cb, plate)
        print("[Police MDT] getVehicleDetails called for plate:", plate)
        -- Using v.* is safer than specifying columns that might not exist (like created_at, type, stored)
        -- We just want whatever is in owned_vehicles + owner info
        MySQL.query('SELECT v.*, u.firstname, u.lastname FROM owned_vehicles v LEFT JOIN users u ON v.owner = u.identifier WHERE v.plate = ?', {plate}, function(result)
            if result and #result > 0 then
                local vehicleData = result[1]
                print("[Police MDT] Vehicle found:", json.encode(vehicleData))
                
                -- Attempt to find price from 'vehicles' table using model from 'vehicle' JSON
                local vehicleProps = json.decode(vehicleData.vehicle)
                if vehicleProps and vehicleProps.model then
                    -- We can't easily get the model name from hash on server without a list or database
                    -- Assuming standard ESX vehicles table has 'model' column as string (e.g. 'adder') or hash?
                    -- Usually it's string. The problem is we only have hash in props usually.
                    -- Actually, standard ESX owned_vehicles stores props.
                    -- Let's try to see if we can get the model name if stored?
                    -- If not, we might be stuck without a price unless we query by hash (if stored as hash).
                    
                    -- Simple approach: If price is missing in owned_vehicles, check if we can join later.
                    -- But let's look for MDT specific data first.
                end

                -- Get MDT specific data (image)
                MySQL.query('SELECT image_url FROM mdt_vehicle_data WHERE plate = ?', {plate}, function(mdtResult)
                    if mdtResult and #mdtResult > 0 then
                        vehicleData.image_url = mdtResult[1].image_url
                    end
                    
                    -- If price is missing, try to fetch it from 'vehicles' table if it exists
                    if not vehicleData.price then
                        -- Try to match by model name if we can reverse hash or if 'vehicle' column has it?
                        -- Actually, let's just send what we have.
                        -- If the user wants price, they need 'price' column in owned_vehicles OR we query 'vehicles'.
                        -- Querying 'vehicles' is hard because we need the model NAME (adder), but props have HASH (-12345).
                        -- Unless 'vehicles' table has a 'hash' column (rare).
                        -- For now, let's leave price as is (v.*) and focus on image.
                    end
                    
                    cb(vehicleData)
                end)
            else
                print("[Police MDT] Vehicle NOT found for plate:", plate)
                cb(nil)
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:saveVehicleImage', function(source, cb, plate, url)
        MySQL.insert('INSERT INTO mdt_vehicle_data (plate, image_url) VALUES (?, ?) ON DUPLICATE KEY UPDATE image_url = ?', {plate, url, url}, function(id)
            cb(true)
        end)
    end)

    -- Event for external scripts (like Dealership) to save vehicle image
    RegisterNetEvent('police_mdt:saveVehicleImageExternal')
    AddEventHandler('police_mdt:saveVehicleImageExternal', function(plate, url)
        if not plate or not url then return end
        print("[Police MDT] External save image request for:", plate)
        MySQL.insert('INSERT INTO mdt_vehicle_data (plate, image_url) VALUES (?, ?) ON DUPLICATE KEY UPDATE image_url = ?', {plate, url, url})
    end)

    -- Evidence System
    ESX.RegisterServerCallback('police_mdt:addEvidence', function(source, cb, data)
        MySQL.insert('INSERT INTO mdt_evidence (report_id, url, description, type) VALUES (?, ?, ?, ?)', 
        {data.report_id, data.url, data.description, data.type}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getEvidence', function(source, cb, report_id)
        MySQL.query('SELECT * FROM mdt_evidence WHERE report_id = ? ORDER BY created_at DESC', {report_id}, function(result)
            cb(result or {})
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:deleteEvidence', function(source, cb, id)
        MySQL.update('DELETE FROM mdt_evidence WHERE id = ?', {id}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:createReport', function(source, cb, data)
        local xPlayer = ESX.GetPlayerFromId(source)
        local author = xPlayer.getName()
        
        MySQL.insert('INSERT INTO mdt_reports (char_identifier, author, title, description) VALUES (?, ?, ?, ?)', {data.char_identifier, author, data.title, data.description}, function(id)
            cb(id)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getArrestReports', function(source, cb, identifier)
        MySQL.query('SELECT * FROM mdt_reports WHERE char_identifier = ? ORDER BY created_at DESC', {identifier}, function(result)
            cb(result or {})
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:updateReport', function(source, cb, data)
        print("[Police MDT] Server: updateReport", json.encode(data))
        MySQL.update('UPDATE mdt_reports SET title = ?, description = ? WHERE id = ?', {data.title, data.description, data.id}, function(affectedRows)
            print("[Police MDT] Server: updateReport affectedRows", affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:deleteReport', function(source, cb, id)
        print("[Police MDT] Server: deleteReport id", id)
        MySQL.update('DELETE FROM mdt_reports WHERE id = ?', {id}, function(affectedRows)
            print("[Police MDT] Server: deleteReport affectedRows", affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:deleteTicket', function(source, cb, id)
        MySQL.update('DELETE FROM mdt_tickets WHERE id = ?', {id}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:createWarrant', function(source, cb, data)
        MySQL.insert('INSERT INTO mdt_warrants (target_name, reason) VALUES (?, ?)', {data.target, data.reason}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getReports', function(source, cb, limit)
        MySQL.query('SELECT * FROM mdt_reports ORDER BY created_at DESC LIMIT ?', {limit or 100}, function(result)
            cb(result)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getWarrants', function(source, cb, limit)
        MySQL.query('SELECT * FROM mdt_warrants ORDER BY created_at DESC LIMIT ?', {limit or 100}, function(result)
            cb(result)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getPoliceForce', function(source, cb)
        MySQL.query('SELECT u.firstname, u.lastname, u.job_grade, u.phone_number, m.matricule FROM users u LEFT JOIN mdt_officer_info m ON u.identifier = m.identifier WHERE u.job = ? ORDER BY u.job_grade DESC', {'police'}, function(result)
            local officers = {}
            
            for _, v in ipairs(result) do
                local gradeLabel = v.job_grade
                if ESX.GetJobs and ESX.GetJobs()['police'] and ESX.GetJobs()['police'].grades[tostring(v.job_grade)] then
                    gradeLabel = ESX.GetJobs()['police'].grades[tostring(v.job_grade)].label
                end

                table.insert(officers, {
                    matricule = v.matricule or v.job_grade,
                    grade_label = gradeLabel,
                    firstname = v.firstname,
                    lastname = v.lastname,
                    phone = v.phone_number or "N/A",
                    email = (v.firstname:lower() .. "." .. v.lastname:lower() .. "@lspd.sa"):gsub(" ", "")
                })
            end
            cb(officers)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getOfficerProfile', function(source, cb)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then cb({}) return end
        
        MySQL.query('SELECT u.firstname, u.lastname, u.dateofbirth, u.phone_number, u.job_grade, m.matricule, m.note FROM users u LEFT JOIN mdt_officer_info m ON u.identifier = m.identifier WHERE u.identifier = ?', {xPlayer.identifier}, function(result)
            if result and #result > 0 then
                local user = result[1]
                
                cb({
                    firstname = user.firstname,
                    lastname = user.lastname,
                    dob = user.dateofbirth,
                    phone = user.phone_number,
                    matricule = user.matricule or user.job_grade,
                    email = (user.firstname:lower() .. "." .. user.lastname:lower() .. "@lspd.sa"):gsub(" ", ""),
                    note = user.note or ""
                })
            else
                cb({})
            end
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:updateOfficerProfile', function(source, cb, data)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then cb(false) return end
        
        MySQL.insert('INSERT INTO mdt_officer_info (identifier, matricule) VALUES (?, ?) ON DUPLICATE KEY UPDATE matricule = ?',
        {xPlayer.identifier, data.matricule, data.matricule}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:saveOfficerNote', function(source, cb, note)
        local xPlayer = ESX.GetPlayerFromId(source)
        if not xPlayer then cb(false) return end

        MySQL.insert('INSERT INTO mdt_officer_info (identifier, note) VALUES (?, ?) ON DUPLICATE KEY UPDATE note = ?',
        {xPlayer.identifier, note, note}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:createTicket', function(source, cb, data)
        local xPlayer = ESX.GetPlayerFromId(source)
        local author = xPlayer.getName()
        
        MySQL.insert('INSERT INTO mdt_tickets (char_identifier, author, plate, location, charges, photo_url, amount) VALUES (?, ?, ?, ?, ?, ?, ?)', 
        {data.target_identifier, author, data.plate, data.location, json.encode(data.charges), data.photo_url, data.amount}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getTickets', function(source, cb, identifier)
        MySQL.query('SELECT * FROM mdt_tickets WHERE char_identifier = ? ORDER BY created_at DESC', {identifier}, function(result)
            cb(result or {})
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getConvictions', function(source, cb, identifier)
        MySQL.query('SELECT * FROM mdt_convictions WHERE char_identifier = ? ORDER BY created_at DESC', {identifier}, function(result)
            cb(result or {})
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:addConviction', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    local author = xPlayer.getName()
    MySQL.insert('INSERT INTO mdt_convictions (char_identifier, author, offense, sentence) VALUES (?, ?, ?, ?)', 
    {data.identifier, author, data.offense, data.sentence}, function(id)
        cb(true)
    end)
end)

    ESX.RegisterServerCallback('police_mdt:deleteConviction', function(source, cb, id, username)
        -- Verify permission?
        MySQL.update('DELETE FROM mdt_convictions WHERE id = ?', {id}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)



    -- Create default user/tables if needed (simplified)
    Citizen.CreateThread(function()
        -- Check if tables exist, if not, print warning or run SQL
        -- For now we assume SQL is imported
    end)

    -- Admin command to create account
    RegisterCommand('mdt_create_user', function(source, args, raw)
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
            local username = args[1]
            local password = args[2]
            local rank = args[3] or 'officer'
            
            if not username or not password then
                xPlayer.showNotification("Usage: /mdt_create_user [username] [password] [rank]")
                return
            end

            MySQL.insert('INSERT INTO mdt_users (identifier, username, password, rank) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE password = ?, rank = ?', 
            {xPlayer.identifier, username, password, rank, password, rank}, function(id)
                xPlayer.showNotification("Compte MDT créé/mis à jour pour " .. username .. " avec rang " .. rank)
            end)
        else
            xPlayer.showNotification("Vous n'avez pas la permission.")
        end
    end)

    -- Register Usable Item for non-ox inventory or fallback
    ESX.RegisterUsableItem('mdt_paper', function(source, item, info)
        local xPlayer = ESX.GetPlayerFromId(source)
        -- 'info' is used by some inventory systems for metadata, 'item.metadata' by others
        -- Quasar passes 'item.info' as metadata often
        local metadata = (item and item.metadata) or (item and item.info) or info
        
        -- Trigger for the user with isSource = true
        TriggerClientEvent('police_mdt:usePaperItem', source, metadata, true)
    end)

    RegisterNetEvent('police_mdt:broadcastPaperItem', function(targetIds, metadata)
        local source = source
        -- print("[Police MDT] Server: broadcastPaperItem received from " .. source)
        if targetIds and type(targetIds) == 'table' then
            for _, targetId in ipairs(targetIds) do
                -- print("[Police MDT] Server: Sending to target " .. targetId)
                TriggerClientEvent('police_mdt:usePaperItem', targetId, metadata, false)
            end
        else
            -- print("[Police MDT] Server: Invalid targetIds received")
        end
    end)

    ESX.RegisterServerCallback('police_mdt:getWeaponsRegistry', function(source, cb)
        MySQL.query('SELECT * FROM mdt_weapon_registry ORDER BY created_at DESC', {}, function(result)
            cb(result or {})
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:addWeaponToRegistry', function(source, cb, data)
        local xPlayer = ESX.GetPlayerFromId(source)
        local registered_by = xPlayer.getName()
        local is_stolen = (data.is_stolen == true) and 1 or 0
        
        MySQL.insert('INSERT INTO mdt_weapon_registry (serial, model, owner, is_stolen, registered_by) VALUES (?, ?, ?, ?, ?)', 
        {data.serial, data.model, data.owner, is_stolen, registered_by}, function(id)
            cb(true)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:deleteWeaponFromRegistry', function(source, cb, id)
        MySQL.update('DELETE FROM mdt_weapon_registry WHERE id = ?', {id}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getRegisteredCitizens', function(source, cb)
        MySQL.query('SELECT u.firstname, u.lastname FROM users u INNER JOIN mdt_citizen_data c ON u.identifier = c.identifier ORDER BY u.lastname ASC, u.firstname ASC', {}, function(result)
            local citizens = {}
            if result then
                for _, row in ipairs(result) do
                    table.insert(citizens, row.firstname .. " " .. row.lastname)
                end
            end
            cb(citizens)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:updateWeaponStatus', function(source, cb, id, is_stolen)
        MySQL.update('UPDATE mdt_weapon_registry SET is_stolen = ? WHERE id = ?', {is_stolen and 1 or 0, id}, function(affectedRows)
            cb(affectedRows > 0)
        end)
    end)

    ESX.RegisterServerCallback('police_mdt:getDispatchBolos', function(source, cb)
        local bolos = {
            citizens = {},
            vehicles = {}
        }
        local finished = 0
        local targetJob = 'police' -- Or dynamic if needed

        MySQL.query('SELECT * FROM dispatch_citizens WHERE job = ?', {targetJob}, function(citizens)
            if citizens then
                bolos.citizens = citizens
            end
            finished = finished + 1
            if finished == 2 then
                cb(bolos)
            end
        end)

        MySQL.query('SELECT * FROM dispatch_vehicles WHERE job = ?', {targetJob}, function(vehicles)
            if vehicles then
                bolos.vehicles = vehicles
            end
            finished = finished + 1
            if finished == 2 then
                cb(bolos)
            end
        end)
    end)
