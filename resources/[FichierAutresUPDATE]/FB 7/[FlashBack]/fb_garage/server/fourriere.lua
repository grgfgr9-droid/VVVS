local ESX = exports[Config.Framework]:getSharedObject()
local fourrierePinAttempts = {}

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS fourrieres_pos (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            position LONGTEXT NOT NULL,
            spawn_point LONGTEXT NOT NULL,
            price INT NOT NULL
        )
    ]])

    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS fourriere_vehicles (
            id INT AUTO_INCREMENT PRIMARY KEY,
            vehicle_id INT NOT NULL,
            plate VARCHAR(12) NOT NULL,
            fourriere_id INT NOT NULL,
            date_added TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (fourriere_id) REFERENCES fourrieres_pos(id) ON DELETE CASCADE
        )
    ]])
    
    MySQL.Async.fetchAll("SHOW COLUMNS FROM owned_vehicles LIKE 'last_out_time'", {}, function(columnInfo)
        if #columnInfo == 0 then
            MySQL.Async.execute("ALTER TABLE owned_vehicles ADD COLUMN last_out_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP", {})
        end
    end)
    
    Wait(5000)
    
    
    MySQL.Async.fetchAll([[
        SELECT DISTINCT ov.* 
        FROM owned_vehicles ov
        LEFT JOIN fourriere_vehicles fv ON ov.id = fv.vehicle_id
        WHERE (ov.stored = 0 OR ov.stored = false OR ov.stored IS NULL) AND fv.id IS NULL
        GROUP BY ov.id
    ]], {}, function(results)
        
        MySQL.Async.fetchAll("SHOW COLUMNS FROM owned_vehicles LIKE 'stored'", {}, function(columnInfo)
            if #columnInfo > 0 then
            end
        end)
        
        MySQL.Async.fetchAll("SELECT id, plate, stored FROM owned_vehicles WHERE stored = 0 OR stored = false OR stored IS NULL", {}, function(allOutsideVehicles)
            for i, v in ipairs(allOutsideVehicles) do
            end
        end)
        
        if #results > 0 then
            MySQL.Async.fetchAll('SELECT id FROM fourrieres_pos ORDER BY RAND() LIMIT 1', {}, function(impounds)
                if #impounds > 0 then
                    local fourriereId = impounds[1].id
                    
                    for _, vehicle in ipairs(results) do
                        MySQL.Async.fetchAll('SELECT id FROM fourriere_vehicles WHERE vehicle_id = ?', {vehicle.id}, function(existingVehicles)
                            if #existingVehicles == 0 then
                                MySQL.Async.execute('INSERT INTO fourriere_vehicles (vehicle_id, plate, fourriere_id) VALUES (?, ?, ?)', {
                                    vehicle.id,
                                    vehicle.plate,
                                    fourriereId
                                }, function(rowsChanged)
                                    if rowsChanged > 0 then
                                    end
                                end)
                            end
                        end)
                        Wait(50) 
                    end
                else
                    print("r ici")
                end
            end)
        end
    end)

    CreateThread(function()
        while true do
            Wait(Config.Fourriere.RefreshInterval * 60000)
            
            MySQL.Async.fetchAll([[
                SELECT DISTINCT ov.* 
                FROM owned_vehicles ov
                LEFT JOIN fourriere_vehicles fv ON ov.id = fv.vehicle_id
                WHERE (ov.stored = 0 OR ov.stored = false OR ov.stored IS NULL) 
                AND fv.id IS NULL
                AND ov.last_out_time < DATE_SUB(NOW(), INTERVAL ? MINUTE)
                GROUP BY ov.id
            ]], {Config.Fourriere.GroundAndPoundRKO}, function(results)
                if #results > 0 then
                    MySQL.Async.fetchAll('SELECT id FROM fourrieres_pos ORDER BY RAND() LIMIT 1', {}, function(impounds)
                        if #impounds > 0 then
                            local fourriereId = impounds[1].id
                            
                            for _, vehicle in ipairs(results) do
                                MySQL.Async.execute('INSERT INTO fourriere_vehicles (vehicle_id, plate, fourriere_id) VALUES (?, ?, ?)', {
                                    vehicle.id,
                                    vehicle.plate,
                                    fourriereId
                                }, function(rowsChanged)
                                    if rowsChanged > 0 then
                                    end
                                end)
                                Wait(50)
                            end
                        end
                    end)
                end
            end)
        end
    end)
end)

ESX.RegisterServerCallback('fourriere:payAndRetrieveVehicle', function(source, cb, vehicleId, fourriereId, spawnPoint, preferredPayment, pin)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(false) return end

    MySQL.Async.fetchAll([[ 
        SELECT fp.price, ov.*, fv.id AS fourriere_vehicle_id, fv.date_added 
        FROM fourriere_vehicles fv 
        INNER JOIN fourrieres_pos fp ON fv.fourriere_id = fp.id 
        INNER JOIN owned_vehicles ov ON fv.vehicle_id = ov.id 
        WHERE ov.id = ? AND fv.fourriere_id = ?
    ]], {
        vehicleId,
        fourriereId
    }, function(results)
        if #results == 0 then
            cb(false)
            TriggerClientEvent('esx:showNotification', source, 'Véhicule non trouvé en fourrière')
            return
        end

        local vehicle = results[1]
        local basePrice = tonumber(vehicle.price) or 0
        local finalPrice = basePrice

        if Config.Fourriere.PriceRules and Config.Fourriere.PriceRules.EnableDynamic then
            if vehicle.stolen == 1 or vehicle.stolen == true then
                finalPrice = math.floor(finalPrice * (Config.Fourriere.PriceRules.StolenMultiplier or 1.0))
            end

            local orgDiscount = Config.Fourriere.PriceRules.OrgDiscount
            if orgDiscount and orgDiscount > 0 and orgDiscount < 1 then
                local job = xPlayer.job and xPlayer.job.name or nil
                local job2 = xPlayer.job2 and xPlayer.job2.name or nil
                if (vehicle.job and job and vehicle.job == job) or (vehicle.job2 and job2 and vehicle.job2 == job2) then
                    finalPrice = math.floor(finalPrice * orgDiscount)
                end
            end
        end

        local hourlyInc = Config.Fourriere.PriceRules and Config.Fourriere.PriceRules.HourlyIncrease or 0
        local maxInc = Config.Fourriere.PriceRules and Config.Fourriere.PriceRules.MaxIncrease or nil

        if hourlyInc and hourlyInc > 0 then
            MySQL.Async.fetchScalar("SELECT TIMESTAMPDIFF(HOUR, ?, NOW())", {vehicle.date_added}, function(hours)
                hours = tonumber(hours) or 0
                if hours > 0 then
                    local extra = math.floor(hours * hourlyInc)
                    if maxInc and extra > maxInc then extra = maxInc end
                    finalPrice = finalPrice + extra
                end

                local method = preferredPayment or ((Config.Fourriere.Payment and Config.Fourriere.Payment.Method) or 'cash')
                local cash = xPlayer.getMoney()
                local bankAccount = xPlayer.getAccount and xPlayer.getAccount('bank') or nil
                local bank = bankAccount and bankAccount.money or 0

                local function payWithCard()
                    local src = source
                    if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
                        fourrierePinAttempts[src] = (fourrierePinAttempts[src] or 0) + 1
                        local remaining = 3 - fourrierePinAttempts[src]
                        TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
                        TriggerClientEvent('fb_garage:fourriere:pinbad', src, remaining, { vehicleId = vehicleId, fourriereId = fourriereId, spawn_point = spawnPoint })
                        if fourrierePinAttempts[src] >= 3 then
                            fourrierePinAttempts[src] = nil
                            TriggerClientEvent('esx:showNotification', src, '~r~Paiement annulé.')
                        end
                        cb(false)
                        return
                    end

                    local cards = exports.ox_inventory:Search(src, 'slots', 'cb')
                    if not cards or #cards == 0 then
                        TriggerClientEvent('esx:showNotification', src, '~r~Vous n\'avez pas de CB.')
                        cb(false)
                        return
                    end

                    local idx = 1
                    local foundAccount = false
                    local foundSufficient = false

                    local function debitAndFinish(accountId)
                        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - ? WHERE id = ? AND balance >= ?', {finalPrice, accountId, finalPrice}, function(rowsChanged)
                            if not rowsChanged or rowsChanged == 0 then
                                cb(false)
                                TriggerClientEvent('esx:showNotification', src, '~r~Solde insuffisant.')
                                return
                            end

                            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {accountId, 'Fourrière', finalPrice, 'withdraw'})

                            MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = ? AND date = CURDATE()', {tostring(accountId)}, function(ds)
                                if ds and ds[1] then
                                    MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + ? WHERE accountId = ? AND date = CURDATE()', {finalPrice, tostring(accountId)})
                                else
                                    MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {0, finalPrice, tostring(accountId)})
                                end

                                MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rc)
                                    if rc and rc > 0 then
                                        TriggerClientEvent('garage:spawnVehicle', src, vehicle, spawnPoint)
                                        TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                        TriggerClientEvent('fb_bankv2:refresh', src)
                                        TriggerClientEvent('esx:showNotification', src, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                        fourrierePinAttempts[src] = nil
                                        cb(true)
                                    else
                                        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + ? WHERE id = ?', {finalPrice, accountId})
                                        TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la récupération')
                                        cb(false)
                                    end
                                end)
                            end)
                        end)
                    end

                    local function tryNext()
                        if idx > #cards then
                            if foundAccount and not foundSufficient then
                                TriggerClientEvent('esx:showNotification', src, '~r~Solde insuffisant sur le compte.')
                                cb(false)
                                return
                            end

                            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE owner = ? AND pin = ?', {xPlayer.identifier, tostring(pin)}, function(rows)
                                if rows and rows[1] then
                                    local chosen
                                    for _, r in ipairs(rows) do
                                        local bal = tonumber(r.balance) or 0
                                        if bal >= finalPrice then
                                            chosen = r
                                            break
                                        end
                                    end
                                    if not chosen then
                                        TriggerClientEvent('esx:showNotification', src, '~r~Aucun compte avec solde suffisant.')
                                        cb(false)
                                        return
                                    end
                                    debitAndFinish(chosen.id)
                                    fourrierePinAttempts[src] = nil
                                else
                                    fourrierePinAttempts[src] = (fourrierePinAttempts[src] or 0) + 1
                                    local remaining = 3 - fourrierePinAttempts[src]
                                    TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                                    TriggerClientEvent('fb_garage:fourriere:pinbad', src, remaining, { vehicleId = vehicleId, fourriereId = fourriereId, spawn_point = spawnPoint })
                                    if fourrierePinAttempts[src] >= 3 then
                                        fourrierePinAttempts[src] = nil
                                        TriggerClientEvent('esx:showNotification', src, '~r~Paiement annulé.')
                                    end
                                    cb(false)
                                end
                            end)
                            return
                        end

                        local c = cards[idx]
                        idx = idx + 1
                        local md = c.metadata or {}
                        local iban = md.iban
                        local cp = md.pin

                        if not iban or iban == '' then
                            tryNext()
                            return
                        end

                        if tostring(cp) ~= tostring(pin) then
                            tryNext()
                            return
                        end

                        local function proceed(row)
                            if not row then
                                tryNext()
                                return
                            end
                            foundAccount = true
                            local accountId = row.id
                            local balanceNum = tonumber(row.balance) or 0
                            if tostring(row.pin) ~= tostring(pin) then
                                tryNext()
                                return
                            end
                            if balanceNum < finalPrice then
                                tryNext()
                                return
                            end
                            foundSufficient = true
                            debitAndFinish(accountId)
                            fourrierePinAttempts[src] = nil
                        end

                        MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = ? AND owner = ?', {iban, xPlayer.identifier}, function(r1)
                            if r1 and r1[1] then
                                proceed(r1[1])
                            else
                                MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = ?', {iban}, function(r2)
                                    if r2 and r2[1] then
                                        proceed(r2[1])
                                    else
                                        tryNext()
                                    end
                                end)
                            end
                        end)
                    end

                    tryNext()
                end

                if method == 'cash' then
                    if cash >= finalPrice then
                        xPlayer.removeMoney(finalPrice)
                        MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                            if rowsChanged and rowsChanged > 0 then
                                TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                                TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                cb(true)
                            else
                                xPlayer.addMoney(finalPrice)
                                TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                                cb(false)
                            end
                        end)
                    else
                        cb(false)
                        TriggerClientEvent('esx:showNotification', source, 'Fonds insuffisants (' .. finalPrice .. '$)')
                    end
                elseif method == 'bank' then
                    payWithCard()
                elseif method == 'cash_first' then
                    if cash >= finalPrice then
                        xPlayer.removeMoney(finalPrice)
                        MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                            if rowsChanged and rowsChanged > 0 then
                                TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                                TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                cb(true)
                            else
                                xPlayer.addMoney(finalPrice)
                                TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                                cb(false)
                            end
                        end)
                    else
                        payWithCard()
                    end
                else
                    if bank >= finalPrice then
                        xPlayer.removeAccountMoney('bank', finalPrice)
                        MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                            if rowsChanged and rowsChanged > 0 then
                                TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                                TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                cb(true)
                            else
                                xPlayer.addAccountMoney('bank', finalPrice)
                                TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                                cb(false)
                            end
                        end)
                    else
                        if cash >= finalPrice then
                            xPlayer.removeMoney(finalPrice)
                            MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                                if rowsChanged and rowsChanged > 0 then
                                    TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                                    TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                    TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                    cb(true)
                                else
                                    xPlayer.addMoney(finalPrice)
                                    TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                                    cb(false)
                                end
                            end)
                        else
                            TriggerClientEvent('esx:showNotification', source, 'Fonds insuffisants (' .. finalPrice .. '$)')
                            cb(false)
                        end
                    end
                end
            end)
        else
            local method = preferredPayment or ((Config.Fourriere.Payment and Config.Fourriere.Payment.Method) or 'cash')
            local cash = xPlayer.getMoney()
            local bankAccount = xPlayer.getAccount and xPlayer.getAccount('bank') or nil
            local bank = bankAccount and bankAccount.money or 0

            local function payWithCard()
                local src = source
                if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
                    fourrierePinAttempts[src] = (fourrierePinAttempts[src] or 0) + 1
                    local remaining = 3 - fourrierePinAttempts[src]
                    TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
                    TriggerClientEvent('fb_garage:fourriere:pinbad', src, remaining, { vehicleId = vehicleId, fourriereId = fourriereId, spawn_point = spawnPoint })
                    if fourrierePinAttempts[src] >= 3 then
                        fourrierePinAttempts[src] = nil
                        TriggerClientEvent('esx:showNotification', src, '~r~Paiement annulé.')
                    end
                    cb(false)
                    return
                end

                local cards = exports.ox_inventory:Search(src, 'slots', 'cb')
                if not cards or #cards == 0 then
                    TriggerClientEvent('esx:showNotification', src, '~r~Vous n\'avez pas de CB.')
                    cb(false)
                    return
                end

                local idx = 1
                local foundAccount = false
                local foundSufficient = false

                local function debitAndFinish(accountId)
                    MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - ? WHERE id = ? AND balance >= ?', {finalPrice, accountId, finalPrice}, function(rowsChanged)
                        if not rowsChanged or rowsChanged == 0 then
                            cb(false)
                            TriggerClientEvent('esx:showNotification', src, '~r~Solde insuffisant.')
                            return
                        end

                        MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {accountId, 'Fourrière', finalPrice, 'withdraw'})

                        MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = ? AND date = CURDATE()', {tostring(accountId)}, function(ds)
                            if ds and ds[1] then
                                MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + ? WHERE accountId = ? AND date = CURDATE()', {finalPrice, tostring(accountId)})
                            else
                                MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {0, finalPrice, tostring(accountId)})
                            end

                            MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rc)
                                if rc and rc > 0 then
                                    TriggerClientEvent('garage:spawnVehicle', src, vehicle, spawnPoint)
                                    TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                    TriggerClientEvent('fb_bankv2:refresh', src)
                                    TriggerClientEvent('esx:showNotification', src, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                    fourrierePinAttempts[src] = nil
                                    cb(true)
                                else
                                    MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + ? WHERE id = ?', {finalPrice, accountId})
                                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la récupération')
                                    cb(false)
                                end
                            end)
                        end)
                    end)
                end

                local function tryNext()
                    if idx > #cards then
                        if foundAccount and not foundSufficient then
                            TriggerClientEvent('esx:showNotification', src, '~r~Solde insuffisant sur le compte.')
                            cb(false)
                            return
                        end

                        MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE owner = ? AND pin = ?', {xPlayer.identifier, tostring(pin)}, function(rows)
                            if rows and rows[1] then
                                local chosen
                                for _, r in ipairs(rows) do
                                    local bal = tonumber(r.balance) or 0
                                    if bal >= finalPrice then
                                        chosen = r
                                        break
                                    end
                                end
                                if not chosen then
                                    TriggerClientEvent('esx:showNotification', src, '~r~Aucun compte avec solde suffisant.')
                                    cb(false)
                                    return
                                end
                                debitAndFinish(chosen.id)
                                fourrierePinAttempts[src] = nil
                            else
                                fourrierePinAttempts[src] = (fourrierePinAttempts[src] or 0) + 1
                                local remaining = 3 - fourrierePinAttempts[src]
                                TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                                TriggerClientEvent('fb_garage:fourriere:pinbad', src, remaining, { vehicleId = vehicleId, fourriereId = fourriereId, spawn_point = spawnPoint })
                                if fourrierePinAttempts[src] >= 3 then
                                    fourrierePinAttempts[src] = nil
                                    TriggerClientEvent('esx:showNotification', src, '~r~Paiement annulé.')
                                end
                                cb(false)
                            end
                        end)
                        return
                    end

                    local c = cards[idx]
                    idx = idx + 1
                    local md = c.metadata or {}
                    local iban = md.iban
                    local cp = md.pin

                    if not iban or iban == '' then
                        tryNext()
                        return
                    end

                    if tostring(cp) ~= tostring(pin) then
                        tryNext()
                        return
                    end

                    local function proceed(row)
                        if not row then
                            tryNext()
                            return
                        end
                        foundAccount = true
                        local accountId = row.id
                        local balanceNum = tonumber(row.balance) or 0
                        if tostring(row.pin) ~= tostring(pin) then
                            tryNext()
                            return
                        end
                        if balanceNum < finalPrice then
                            tryNext()
                            return
                        end
                        foundSufficient = true
                        debitAndFinish(accountId)
                        fourrierePinAttempts[src] = nil
                    end

                    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = ? AND owner = ?', {iban, xPlayer.identifier}, function(r1)
                        if r1 and r1[1] then
                            proceed(r1[1])
                        else
                            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = ?', {iban}, function(r2)
                                if r2 and r2[1] then
                                    proceed(r2[1])
                                else
                                    tryNext()
                                end
                            end)
                        end
                    end)
                end

                tryNext()
            end

            if method == 'cash' then
                if cash >= finalPrice then
                    xPlayer.removeMoney(finalPrice)
                    MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                        if rowsChanged and rowsChanged > 0 then
                            TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                            TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                            TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                            cb(true)
                        else
                            xPlayer.addMoney(finalPrice)
                            TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                            cb(false)
                        end
                    end)
                else
                    TriggerClientEvent('esx:showNotification', source, 'Fonds insuffisants (' .. finalPrice .. '$)')
                    cb(false)
                end
            elseif method == 'bank' then
                payWithCard()
            elseif method == 'cash_first' then
                if cash >= finalPrice then
                    xPlayer.removeMoney(finalPrice)
                    MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                        if rowsChanged and rowsChanged > 0 then
                            TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                            TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                            TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                            cb(true)
                        else
                            xPlayer.addMoney(finalPrice)
                            TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                            cb(false)
                        end
                    end)
                else
                    payWithCard()
                end
            else
                if bank >= finalPrice then
                    xPlayer.removeAccountMoney('bank', finalPrice)
                    MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                        if rowsChanged and rowsChanged > 0 then
                            TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                            TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                            TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                            cb(true)
                        else
                            xPlayer.addAccountMoney('bank', finalPrice)
                            TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                            cb(false)
                        end
                    end)
                else
                    if cash >= finalPrice then
                        xPlayer.removeMoney(finalPrice)
                        MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                            if rowsChanged and rowsChanged > 0 then
                                TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                                TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                                TriggerClientEvent('esx:showNotification', source, ('Véhicule récupéré, %s$ payé'):format(finalPrice))
                                cb(true)
                            else
                                xPlayer.addMoney(finalPrice)
                                TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                                cb(false)
                            end
                        end)
                    else
                        TriggerClientEvent('esx:showNotification', source, 'Fonds insuffisants (' .. finalPrice .. '$)')
                        cb(false)
                    end
                end
            end
        end
    end)
end)

ESX.RegisterServerCallback('fourriere:getFourrieres', function(source, cb)
    local result = MySQL.Sync.fetchAll('SELECT * FROM fourrieres_pos')
    if result then
        for i, fourriere in ipairs(result) do
            fourriere.position = json.decode(fourriere.position)
            fourriere.spawn_point = json.decode(fourriere.spawn_point)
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

ESX.RegisterServerCallback('fourriere:createFourriere', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then 
        cb(false) 
        return 
    end

    MySQL.Async.execute([[
        INSERT INTO fourrieres_pos (name, position, spawn_point, price)
        VALUES (?, ?, ?, ?)
    ]], {
        data.name,
        json.encode(data.position),
        json.encode(data.spawn_point),
        data.price
    }, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)

ESX.RegisterServerCallback('fourriere:updateFourriere', function(source, cb, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then 
        cb(false) 
        return 
    end

    MySQL.Async.execute([[
        UPDATE fourrieres_pos 
        SET name = ?, position = ?, spawn_point = ?, price = ?
        WHERE id = ?
    ]], {
        data.name,
        json.encode(data.position),
        json.encode(data.spawn_point),
        data.price,
        data.id
    }, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)

ESX.RegisterServerCallback('fourriere:deleteFourriere', function(source, cb, id)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then 
        cb(false) 
        return 
    end

    MySQL.Async.execute('DELETE FROM fourrieres_pos WHERE id = ?', {id}, function(rowsChanged)
        cb(rowsChanged > 0)
    end)
end)

ESX.RegisterServerCallback('fourriere:getImpoundedVehicles', function(source, cb, fourriereId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb({}) 
        return 
    end
    
    local identifier = (xPlayer.getIdentifier and xPlayer.getIdentifier()) or xPlayer.identifier or ""
    local idNoPrefix = tostring(identifier):gsub("^[%w_]+:", "")
    local job = xPlayer.job.name
    local job2 = xPlayer.job2 and xPlayer.job2.name or nil
    
    MySQL.Async.fetchAll([[
        SELECT DISTINCT
            ov.*, 
            fv.id AS fourriere_vehicle_id, 
            fp.name AS fourriere_name,
            fp.price AS fourriere_price,
            fv.date_added AS impounded_at,
            TIMESTAMPDIFF(HOUR, fv.date_added, NOW()) AS hours_impounded,
            CASE 
                WHEN ov.stolen = 1 OR ov.stolen = true THEN 'Véhicule Volé'
                WHEN ov.job IS NOT NULL AND ov.job != '' THEN CONCAT('Entreprise:', ov.job)
                WHEN ov.job2 IS NOT NULL AND ov.job2 != '' THEN CONCAT('Organisation:', ov.job2)
                ELSE 'Personnel'
            END as owner_display
        FROM owned_vehicles ov
        INNER JOIN fourriere_vehicles fv ON ov.id = fv.vehicle_id
        INNER JOIN fourrieres_pos fp ON fv.fourriere_id = fp.id
        WHERE fv.fourriere_id = ?
          AND (
            ov.owner = ? OR 
            ov.owner LIKE ? OR 
            ov.job = ? OR 
            ov.job2 = ? OR 
            ov.stolen = 1
          )
        GROUP BY ov.id
    ]], {
        fourriereId,
        identifier,
        '%' .. idNoPrefix .. '%',
        job,
        job2
    }, function(results)
        for i, vehicle in ipairs(results) do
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

            local basePrice = tonumber(vehicle.fourriere_price) or 0
            local finalPrice = basePrice

            if Config.Fourriere.PriceRules and Config.Fourriere.PriceRules.EnableDynamic then
                if vehicle.stolen == 1 or vehicle.stolen == true then
                    finalPrice = math.floor(finalPrice * (Config.Fourriere.PriceRules.StolenMultiplier or 1.0))
                end

                local orgDiscount = Config.Fourriere.PriceRules.OrgDiscount
                if orgDiscount and orgDiscount > 0 and orgDiscount < 1 then
                    if (vehicle.job and job and vehicle.job == job) or (vehicle.job2 and job2 and vehicle.job2 == job2) then
                        finalPrice = math.floor(finalPrice * orgDiscount)
                    end
                end

                local hourlyInc = Config.Fourriere.PriceRules.HourlyIncrease or 0
                local maxInc = Config.Fourriere.PriceRules.MaxIncrease or nil
                local hours = tonumber(vehicle.hours_impounded) or 0
                if hourlyInc > 0 and hours > 0 then
                    local extra = math.floor(hours * hourlyInc)
                    if maxInc and extra > maxInc then extra = maxInc end
                    finalPrice = finalPrice + extra
                end
            end

            vehicle.final_price = finalPrice
        end
        
        cb(results)
    end)
end)

RegisterNetEvent('fourriere:impoundVehicle')
AddEventHandler('fourriere:impoundVehicle', function(vehicleData, fourriereId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local normalizedPlate = string.upper(string.gsub(vehicleData.plate or '', "^%s*(.-)%s*$", "%1"))

    MySQL.Async.fetchAll('SELECT id, plate, stored FROM owned_vehicles WHERE UPPER(TRIM(plate)) = ?', {normalizedPlate}, function(results)
        if #results > 0 then
            local vehicle = results[1]
            MySQL.Async.execute('INSERT INTO fourriere_vehicles (vehicle_id, plate, fourriere_id) VALUES (?, ?, ?)', {
                vehicle.id,
                normalizedPlate,
                fourriereId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    MySQL.Async.execute('UPDATE owned_vehicles SET stored = 0 WHERE id = ?', {vehicle.id})
                    TriggerClientEvent('esx:showNotification', source, 'Véhicule mis en fourrière')
                else
                    TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la mise en fourrière')
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', source, 'Ce véhicule n\'est pas enregistré')
        end
    end)
end)

RegisterNetEvent('fourriere:retrieveVehicle')
AddEventHandler('fourriere:retrieveVehicle', function(vehicleId, fourriereId, spawnPoint)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    MySQL.Async.fetchAll([[
        SELECT fp.price, ov.*, fv.id AS fourriere_vehicle_id 
        FROM fourriere_vehicles fv
        INNER JOIN fourrieres_pos fp ON fv.fourriere_id = fp.id
        INNER JOIN owned_vehicles ov ON fv.vehicle_id = ov.id
        WHERE ov.id = ? AND fv.fourriere_id = ?
    ]], {
        vehicleId,
        fourriereId
    }, function(results)
        if #results == 0 then
            TriggerClientEvent('esx:showNotification', source, 'Véhicule non trouvé en fourrière')
            return
        end
        
        local vehicle = results[1]
        local price = tonumber(vehicle.price)
        
        if xPlayer.getMoney() >= price then
            xPlayer.removeMoney(price)
            
            MySQL.Async.execute('DELETE FROM fourriere_vehicles WHERE id = ?', {vehicle.fourriere_vehicle_id}, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('garage:spawnVehicle', source, vehicle, spawnPoint)
                    TriggerClientEvent('esx:showNotification', source, 'Véhicule récupéré, ' .. price .. '$ payé')
                    
                    TriggerClientEvent('fourriere:deleteWorldVehicle', -1, vehicle.plate)
                else
                    TriggerClientEvent('esx:showNotification', source, 'Erreur lors de la récupération')
                    xPlayer.addMoney(price)
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas assez d\'argent (Coût: ' .. price .. '$)')
        end
    end)
end)

ESX.RegisterServerCallback('fourriere:isVehicleOccupied', function(source, cb, plate)
    local occupied = false
    local players = ESX.GetPlayers()
    local targetPlate = string.upper((plate or ''):gsub("^%s*(.-)%s*$", "%1"))

    for i=1, #players do
        local xPlayer = ESX.GetPlayerFromId(players[i])
        local playerPed = GetPlayerPed(players[i])

        if DoesEntityExist(playerPed) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)

            if DoesEntityExist(vehicle) then
                local vehiclePlate = GetVehicleNumberPlateText(vehicle)
                local currentPlate = string.upper((vehiclePlate or ''):gsub("^%s*(.-)%s*$", "%1"))
                if currentPlate == targetPlate then
                    occupied = true
                    break
                end
            end
        end
    end

    cb(occupied)
end)

function DoesVehicleExistInWorld(plate)
    plate = plate:upper():gsub("%s+", "")
    local vehicles = GetAllVehicles()
    for i = 1, #vehicles do
        local vehPlate = GetVehicleNumberPlateText(vehicles[i]):upper():gsub("%s+", "")
        if vehPlate == plate then
            return true
        end
    end
    return false
end


RegisterCommand('forceimpound', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not HasAdminAccess(xPlayer) then 
        TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas les permissions nécessaires', 'error')
        return 
    end

    if not args[1] then
        TriggerClientEvent('esx:showNotification', source, 'Usage: /forceimpound [plaque]', 'error')
        return
    end

    local plate = args[1]:upper():gsub("^%s*(.-)%s*$", "%1")
    
    MySQL.Async.fetchAll('SELECT id FROM owned_vehicles WHERE plate = ?', {plate}, function(results)
        if #results > 0 then
            MySQL.Async.fetchAll('SELECT id FROM fourrieres_pos ORDER BY RAND() LIMIT 1', {}, function(impounds)
                if #impounds > 0 then
                    local fourriereId = impounds[1].id
                    
                    MySQL.Async.fetchAll('SELECT id FROM fourriere_vehicles WHERE vehicle_id = ?', {results[1].id}, function(existingVehicles)
                        if #existingVehicles == 0 then
                            MySQL.Async.execute('INSERT INTO fourriere_vehicles (vehicle_id, plate, fourriere_id) VALUES (?, ?, ?)', {
                                results[1].id,
                                plate,
                                fourriereId
                            }, function(rowsChanged)
                                if rowsChanged > 0 then
                                    TriggerClientEvent('esx:showNotification', source, 'Véhicule ' .. plate .. ' mis en fourrière manuellement', 'success')
                                    TriggerClientEvent('fourriere:deleteWorldVehicle', -1, plate)
                                else
                                    TriggerClientEvent('esx:showNotification', source, 'Échec de la mise en fourrière', 'error')
                                end
                            end)
                        else
                            TriggerClientEvent('esx:showNotification', source, 'Ce véhicule est déjà en fourrière', 'error')
                        end
                    end)
                else
                    TriggerClientEvent('esx:showNotification', source, 'Aucune fourrière disponible', 'error')
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', source, 'Aucun véhicule trouvé avec cette plaque', 'error')
        end
    end)
end, false)

CreateThread(function()
    Wait(10000)
    
    
    while true do
        
        MySQL.Async.fetchAll([[
            SELECT DISTINCT ov.* 
            FROM owned_vehicles ov
            LEFT JOIN fourriere_vehicles fv ON ov.id = fv.vehicle_id
            WHERE (ov.stored = 0 OR ov.stored = false OR ov.stored IS NULL) AND fv.id IS NULL
            GROUP BY ov.id
        ]], {}, function(results)
            
            MySQL.Async.fetchAll("SHOW COLUMNS FROM owned_vehicles LIKE 'stored'", {}, function(columnInfo)
                if #columnInfo > 0 then
                end
            end)
            
            MySQL.Async.fetchAll("SELECT id, plate, stored FROM owned_vehicles WHERE stored = 0 OR stored = false OR stored IS NULL", {}, function(allOutsideVehicles)
                for i, v in ipairs(allOutsideVehicles) do
                end
            end)
            
            for i, vehicle in ipairs(results) do
            end
            
            if #results > 0 then
                MySQL.Async.fetchAll('SELECT id FROM fourrieres_pos ORDER BY RAND() LIMIT 1', {}, function(impounds)
                    if #impounds > 0 then
                        local fourriereId = impounds[1].id
                        
                        local processedCount = 0
                        
                        for _, vehicle in ipairs(results) do
                            local isOccupied = false
                            local players = ESX.GetPlayers()
                            
                            for i=1, #players do
                                local playerPed = GetPlayerPed(players[i])
                                if DoesEntityExist(playerPed) then
                                    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
                                    if DoesEntityExist(playerVehicle) then
                                        local vehiclePlate = GetVehicleNumberPlateText(playerVehicle)
                                        if vehiclePlate == vehicle.plate then
                                            isOccupied = true
                                            break
                                        end
                                    end
                                end
                            end
                            
                            if not isOccupied then
                                MySQL.Async.fetchAll('SELECT id FROM fourriere_vehicles WHERE vehicle_id = ?', {vehicle.id}, function(existingVehicles)
                                    if #existingVehicles == 0 then
                                        MySQL.Async.execute('INSERT INTO fourriere_vehicles (vehicle_id, plate, fourriere_id) VALUES (?, ?, ?)', {
                                            vehicle.id,
                                            vehicle.plate,
                                            fourriereId
                                        }, function(rowsChanged)
                                            if rowsChanged > 0 then
                                                processedCount = processedCount + 1
                                            else
                                                print("..... " .. vehicle.plate)
                                            end
                                        end)
                                    else
                                    end
                                end)
                            end
                            Wait(100) 
                        end
                        
                        Wait(1000)
                    else
                        print("pas de car")
                    end
                end)
            end
        end)
        
        local waitTime = 60000 * Config.Fourriere.RefreshInterval
        Wait(waitTime)
    end
end)
