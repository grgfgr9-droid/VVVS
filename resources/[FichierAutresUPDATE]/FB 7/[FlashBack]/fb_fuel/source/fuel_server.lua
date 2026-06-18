ESX = exports['es_extended']:getSharedObject()
local fuelPinAttempts = fuelPinAttempts or {}
local customStations = {}

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS fuel_stations (
            id INT AUTO_INCREMENT PRIMARY KEY,
            coords TEXT NOT NULL,
            price DOUBLE DEFAULT 1.5,
            label VARCHAR(50) DEFAULT 'Station Service'
        )
    ]], {}, function()
        -- Fonction utilitaire pour vérifier et ajouter une colonne si nécessaire
        local function checkAndAddColumn(tableName, columnName, columnDef, callback)
            MySQL.Async.fetchAll("SHOW COLUMNS FROM " .. tableName .. " LIKE '" .. columnName .. "'", {}, function(result)
                if not result or #result == 0 then
                    print('^3[fb_fuel] La colonne "' .. columnName .. '" est manquante dans la table "' .. tableName .. '". Tentative de correction...^7')
                    MySQL.Async.execute("ALTER TABLE " .. tableName .. " ADD COLUMN " .. columnName .. " " .. columnDef, {}, function()
                        print('^2[fb_fuel] Colonne "' .. columnName .. '" ajoutée avec succès.^7')
                        if callback then callback() end
                    end)
                else
                    if callback then callback() end
                end
            end)
        end

        -- Fonction utilitaire pour vérifier et corriger les colonnes héritées
        local function checkAndFixLegacyColumn(tableName, columnName, modifyDef, callback)
            -- Utilisation de information_schema pour une vérification plus fiable
            MySQL.Async.fetchAll("SELECT COLUMN_NAME, DATA_TYPE FROM information_schema.columns WHERE table_schema = DATABASE() AND table_name = @tableName AND column_name = @columnName", {
                ['@tableName'] = tableName,
                ['@columnName'] = columnName
            }, function(result)
                if result and #result > 0 then
                    print('^3[fb_fuel] Colonne héritée "' .. columnName .. '" détectée. Tentative de correction...^7')
                    
                    -- Si c'est station_fuel et qu'il y a des erreurs de conversion, on nettoie d'abord de manière plus permissive
                    if columnName == 'station_fuel' then
                         -- On met à jour toutes les entrées pour être sûr, car le mix '0.0' (string) et 0 (int) pose problème
                         -- On force simplement tout à 0 pour cette colonne avant la conversion, c'est plus sûr
                         MySQL.Async.execute("UPDATE " .. tableName .. " SET " .. columnName .. " = '0'", {}, function()
                             MySQL.Async.execute("ALTER TABLE " .. tableName .. " MODIFY " .. columnName .. " " .. modifyDef, {}, function()
                                 print('^2[fb_fuel] Colonne "' .. columnName .. '" corrigée avec succès.^7')
                                 if callback then callback() end
                             end)
                         end)
                    else
                        MySQL.Async.execute("ALTER TABLE " .. tableName .. " MODIFY " .. columnName .. " " .. modifyDef, {}, function()
                            print('^2[fb_fuel] Colonne "' .. columnName .. '" corrigée.^7')
                            if callback then callback() end
                        end)
                    end
                else
                    if callback then callback() end
                end
            end)
        end

        -- Chaîne de vérifications complète
        checkAndAddColumn('fuel_stations', 'coords', 'TEXT NOT NULL', function()
            checkAndAddColumn('fuel_stations', 'price', 'DOUBLE DEFAULT 1.5', function()
                checkAndAddColumn('fuel_stations', 'label', "VARCHAR(50) DEFAULT 'Station Service'", function()
                    -- Vérification des colonnes héritées potentielles (station_id, station_fuel, etc.)
                    checkAndFixLegacyColumn('fuel_stations', 'station_id', 'INT DEFAULT NULL', function()
                        checkAndFixLegacyColumn('fuel_stations', 'station_fuel', 'INT DEFAULT 10000', function()
                             -- Nettoyage des stations invalides (sans coordonnées)
                             MySQL.Async.execute("DELETE FROM fuel_stations WHERE coords IS NULL OR coords = '' OR coords = 'null'", {}, function()
                                 LoadStations()
                             end)
                        end)
                    end)
                end)
            end)
        end)
    end)
end)

function LoadStations()
    MySQL.Async.fetchAll('SELECT * FROM fuel_stations', {}, function(result)
        if result then
            customStations = {} -- Reset de la table
            for _, v in ipairs(result) do
                if v.coords and v.coords ~= "" then
                    local success, decoded = pcall(json.decode, v.coords)
                    if success and decoded then
                        v.coords = decoded
                        table.insert(customStations, v)
                    else
                        print('^3[fb_fuel] Attention: Station ID ' .. (v.id or '?') .. ' a des coordonnées invalides et a été ignorée.^7')
                    end
                end
            end
            print('^2[fb_fuel] ' .. #customStations .. ' stations chargées.^7')
            TriggerClientEvent('fuel:syncStations', -1, customStations) -- Sync avec les joueurs connectés
        end
    end)
end

RegisterServerEvent('fuel:createStation')
AddEventHandler('fuel:createStation', function(coords, price)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        local encodedCoords = json.encode(coords)
        MySQL.Async.insert('INSERT INTO fuel_stations (coords, price) VALUES (@coords, @price)', {
            ['@coords'] = encodedCoords,
            ['@price'] = price
        }, function(id)
            local station = {
                id = id,
                coords = coords,
                price = price,
                label = 'Station Service'
            }
            table.insert(customStations, station)
            TriggerClientEvent('fuel:syncStations', -1, customStations)
        end)
    end
end)

RegisterServerEvent('fuel:deleteStation')
AddEventHandler('fuel:deleteStation', function(id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        MySQL.Async.execute('DELETE FROM fuel_stations WHERE id = @id', {
            ['@id'] = id
        }, function()
            for i, v in ipairs(customStations) do
                if v.id == id then
                    table.remove(customStations, i)
                    break
                end
            end
            TriggerClientEvent('fuel:syncStations', -1, customStations)
        end)
    end
end)

RegisterServerEvent('fuel:updatePrice')
AddEventHandler('fuel:updatePrice', function(id, newPrice)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        MySQL.Async.execute('UPDATE fuel_stations SET price = @price WHERE id = @id', {
            ['@price'] = newPrice,
            ['@id'] = id
        }, function()
            for i, v in ipairs(customStations) do
                if v.id == id then
                    customStations[i].price = newPrice
                    break
                end
            end
            TriggerClientEvent('fuel:syncStations', -1, customStations)
        end)
    end
end)

ESX.RegisterServerCallback('fuel:getStations', function(source, cb)
    cb(customStations)
end)

-- Fournit au client la liste des cartes bancaires disponibles (avec IBAN)
RegisterServerEvent('fuel:getCards')
AddEventHandler('fuel:getCards', function(amount)
    local src = source
    local cards = exports.ox_inventory:Search(src, 'slots', 'cb') or {}

    local list = {}
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        local iban = md.iban
        if iban and iban ~= '' then
            local ibanStr = tostring(iban)
            local suffix = string.sub(ibanStr, -4)
            local base = md.label or md.bank or md.bankName or 'Carte'
            local label = string.format('%s ****%s', base, suffix)
            table.insert(list, { iban = ibanStr, label = label })
        else
            -- Pas d'IBAN: inclure quand même pour l'affichage; le serveur fera un fallback par comptes du joueur
            local base = md.label or md.bank or md.bankName or 'Carte'
            table.insert(list, { iban = "", label = base })
        end
    end

    print(string.format('[fb_fuel] Cartes trouvées pour %d: %d', src, #list))
    TriggerClientEvent('fuel:receiveCards', src, list, amount)
end)

RegisterServerEvent('fuel:pay')
AddEventHandler('fuel:pay', function(price, model, selectedIban, pin)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then 
        print("[PAYWITHCB] Erreur: joueur non trouvé")
        return 
    end

    -- Validation et gestion paiement espèces
    local priceNum = tonumber(price)
    if not priceNum or priceNum <= 0 then
        TriggerClientEvent('fb_fuel:notif:noterreur', src, "Erreur de données.")
        return
    end

    if model == 'money' then
        local removed = exports.ox_inventory:RemoveItem(src, 'money', priceNum)
        if removed then
            -- Paiement espèces réussi
            TriggerClientEvent('fb_fuel:notif:youbought', src, model, priceNum)
        else
            -- Pas assez de cash
            TriggerClientEvent('fb_fuel:notif:notenough', src, "Vous n'avez pas assez d'argent.")
        end
        return
    end

    local cards = exports.ox_inventory:Search(src, 'slots', 'cb')
    if not cards or #cards == 0 then
        TriggerClientEvent('fb_fuel:notif:notcb', src, "Vous n'avez pas de carte bancaire.")
        return
    end

    if model == 'bank' then
        if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
            fuelPinAttempts[src] = (fuelPinAttempts[src] or 0) + 1
            local remaining = 3 - fuelPinAttempts[src]
            TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
            TriggerClientEvent('fb_ui:fuel:pinbad', src, remaining, { amount = priceNum, iban = selectedIban })
            if fuelPinAttempts[src] >= 3 then
                fuelPinAttempts[src] = nil
                TriggerClientEvent('esx:showNotification', src, '~r~Achat annulé.')
            end
            return
        end
    end

    -- Si une IBAN spécifique est fournie, ne garder que cette carte et vérifier que le joueur la possède
    local forceSelected = false
    if selectedIban and selectedIban ~= '' then
        local found = false
        for i = #cards, 1, -1 do
            local md = cards[i].metadata or {}
            if tostring(md.iban) == tostring(selectedIban) then
                found = true
            else
                table.remove(cards, i)
            end
        end
        if not found then
            TriggerClientEvent('fb_fuel:notif:notcompte', src, "Carte bancaire introuvable.")
            return
        end
        forceSelected = true
    end

    -- (Re)valider le montant pour la logique CB
    if not priceNum then
        TriggerClientEvent('fb_fuel:notif:noterreur', src, "Erreur de données.")
        return
    end

    local idx = 1
    local foundAccount = false
    local foundSufficient = false

    local function debitAndNotify(accountId)
        exports.oxmysql:execute(
            'UPDATE bank_accounts SET balance = balance - ? WHERE id = ? AND balance >= ?',
            {priceNum, accountId, priceNum},
            function(rowsChanged)
                if not rowsChanged or rowsChanged == 0 then
                    TriggerClientEvent('fb_fuel:notif:notenough', src, "Erreur lors du débit.")
                    return
                end

                -- Historique des transactions (date = NOW)
                exports.oxmysql:execute(
                    'INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())',
                    {accountId, "Achat carburant", priceNum, "withdraw"}
                )
                -- Stats journalières (dépenses) avec CURDATE()
                exports.oxmysql:fetch(
                    'SELECT id FROM bank_datas WHERE accountId = ? AND date = CURDATE()',
                    {tostring(accountId)},
                    function(ds)
                        if ds and ds[1] then
                            exports.oxmysql:execute(
                                'UPDATE bank_datas SET depenses = depenses + ? WHERE accountId = ? AND date = CURDATE()',
                                {priceNum, tostring(accountId)}
                            )
                        else
                            exports.oxmysql:execute(
                                'INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)',
                                {0, priceNum, tostring(accountId)}
                            )
                        end

                        -- Succès d'achat
                        TriggerClientEvent('fb_fuel:notif:youbought', src, model, priceNum)
                        TriggerClientEvent('fb_bankv2:refresh', src)
                    end
                )
            end
        )
    end

    local function tryNext()
        if idx > #cards then
            if foundAccount and not foundSufficient then
                TriggerClientEvent('fb_fuel:notif:notfound', src)
                return
            end
            if forceSelected then
                fuelPinAttempts[src] = (fuelPinAttempts[src] or 0) + 1
                local remaining = 3 - fuelPinAttempts[src]
                TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                TriggerClientEvent('fb_ui:fuel:pinbad', src, remaining, { amount = priceNum, iban = selectedIban })
                if fuelPinAttempts[src] >= 3 then
                    fuelPinAttempts[src] = nil
                    TriggerClientEvent('esx:showNotification', src, '~r~Achat annulé.')
                end
                return
            end

            -- Fallback: aucune carte avec IBAN utilisable -> tenter les comptes du joueur directement
            exports.oxmysql:fetch(
                'SELECT id, balance, pin FROM bank_accounts WHERE owner = ? AND pin = ?',
                {xPlayer.identifier, tostring(pin)},
                function(rows)
                    if rows and rows[1] then
                        local chosen
                        for _, r in ipairs(rows) do
                            local bal = tonumber(r.balance) or 0
                            if bal >= priceNum then
                                chosen = r
                                break
                            end
                        end
                        if not chosen then
                            TriggerClientEvent('fb_fuel:notif:notfound', src)
                            return
                        end
                        TriggerClientEvent('fb_ui:keypad:close', src)
                        debitAndNotify(chosen.id)
                        fuelPinAttempts[src] = nil
                    else
                        TriggerClientEvent('fb_fuel:notif:notcompte', src, "Compte bancaire introuvable.")
                    end
                end
            )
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

        print(string.format("[PAYWITHCB] Tentative avec IBAN %s (carte %d/%d) - Prix: %s", tostring(iban), idx-1, #cards, tostring(priceNum)))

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

            if balanceNum < priceNum then
                tryNext()
                return
            end

            foundSufficient = true
            TriggerClientEvent('fb_ui:keypad:close', src)
            debitAndNotify(accountId)
            fuelPinAttempts[src] = nil
        end

        -- Recherche du compte : d'abord avec owner, sinon sans
        exports.oxmysql:fetch(
            'SELECT id, balance, pin FROM bank_accounts WHERE iban = ? AND owner = ?',
            {iban, xPlayer.identifier},
            function(r1)
                if r1 and r1[1] then
                    proceed(r1[1])
                else
                    exports.oxmysql:fetch(
                        'SELECT id, balance, pin FROM bank_accounts WHERE iban = ?',
                        {iban},
                        function(r2)
                            if r2 and r2[1] then
                                proceed(r2[1])
                            else
                                tryNext()
                            end
                        end
                    )
                end
            end
        )
    end

    tryNext()
end)
