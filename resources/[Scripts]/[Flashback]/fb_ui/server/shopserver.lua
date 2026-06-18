

ESX = exports['es_extended']:getSharedObject()

local shopPinAttempts = shopPinAttempts or {}


RegisterServerEvent('fb:shop:buy')
AddEventHandler('fb:shop:buy', function(tradeId, count, payWithCard)
    local xPlayer = ESX.GetPlayerFromId(source)
    local shopItems = nil

    local Shops = exports[GetCurrentResourceName()]:GetShopsData() or shop.Shops
    for shopId, shopData in pairs(Shops) do
        for _, item in ipairs(shopData.items) do
            if item.item == tradeId then
                shopItems = item
                break
            end
        end
    end

    if shopItems then
        if shopItems.requiredItem then
            local requiredCount = exports.ox_inventory:GetItem(source, shopItems.requiredItem, nil, true) or 0
            if requiredCount <= 0 then
                TriggerClientEvent('esx:showNotification', source, "~r~Vous devez posséder le PPA pour cette article.")
                return
            end
        end
        local totalPrice = shopItems.itemPrice * count
        local playerItem = exports.ox_inventory:GetItem(source, tradeId)
        if payWithCard then
            local cards = exports.ox_inventory:Search(source, 'slots', 'cb')
            if not cards or #cards == 0 then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notcb', source)
                return
            end
            local priceNum = tonumber(totalPrice)
            if not priceNum then
                TriggerClientEvent('fb_ui:vehicleshop:notif:noterreur', source)
                return
            end
            local idx = 1
            local foundAccount = false
            local foundSufficient = false
            local function tryNext()
                if idx > #cards then
                    if foundAccount and not foundSufficient then
                        TriggerClientEvent('fb_ui:vehicleshop:notif:notfound', source)
                    else
                        TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', source)
                    end
                    return
                end
                local c = cards[idx]
                idx = idx + 1
                local md = c.metadata or {}
                local iban = md.iban
                if not iban or iban == '' then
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
                    if balanceNum < priceNum then
                        tryNext()
                        return
                    end
                    foundSufficient = true
                MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - ? WHERE id = ? AND balance >= ?', {
                    priceNum,
                    accountId,
                    priceNum
                }, function(rowsChanged)
                        if not rowsChanged or rowsChanged == 0 then
                            TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', source)
                            return
                        end
                        MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {
                            tostring(accountId),
                            'Achat boutique',
                            priceNum,
                            'withdraw'
                        })
                        MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                            iban,
                            tostring(accountId)
                        }, function(ds)
                            if ds and ds[1] then
                                MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                                    priceNum,
                                    iban,
                                    tostring(accountId)
                                })
                            else
                                MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {
                                    0,
                                    priceNum,
                                    iban
                                })
                            end
                            exports.ox_inventory:AddItem(source, shopItems.item, count)
                            TriggerClientEvent('fb_bankv2:refresh', source)
                            TriggerClientEvent('esx:showNotification', source, "Vous achetez " .. shopItems.itemName .. " x" .. count .. " pour " .. totalPrice .. "$")
                        end)
                    end)
                end
                local ownerId = xPlayer and (xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier()))
                if ownerId then
                    MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ? AND owner = ?', {
                        iban,
                        ownerId
                    }, function(r1)
                        if r1 and r1[1] then
                            proceed(r1[1])
                        else
                            MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                                iban
                            }, function(r2)
                                if r2 and r2[1] then
                                    proceed(r2[1])
                                else
                                    tryNext()
                                end
                            end)
                        end
                    end)
                else
                    MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                        iban
                    }, function(r2)
                        if r2 and r2[1] then
                            proceed(r2[1])
                        else
                            tryNext()
                        end
                    end)
                end
            end
            tryNext()
        else
            local cashMoney = exports.ox_inventory:GetItem(source, 'money', nil, true)
            if cashMoney >= totalPrice then
                exports.ox_inventory:RemoveItem(source, 'money', totalPrice)
                exports.ox_inventory:AddItem(source, shopItems.item, count)
                TriggerClientEvent('esx:showNotification', source, "~g~Vous achetez " .. shopItems.itemName .. " x" .. count .. " pour " .. totalPrice .. " $") 
            else
                TriggerClientEvent('esx:showNotification', source, "~r~Fonds insuffisants")
            end
        end
    else
        TriggerClientEvent('esx:showNotification', source, "Cet item n'existe pas")
    end
end)


RegisterServerEvent('fb:shop:sell')
AddEventHandler('fb:shop:sell', function(tradeId, count, payWithCard)
    local xPlayer = ESX.GetPlayerFromId(source)
    local playerItem = exports.ox_inventory:GetItem(source, tradeId)
    
    if playerItem and playerItem.count >= count then
        local Shops = exports[GetCurrentResourceName()]:GetShopsData() or shop.Shops
        local itemDef = nil
        if Shops then
            for _, shopData in pairs(Shops) do
                for _, it in ipairs(shopData.items or {}) do
                    if it.item == tradeId then
                        itemDef = it
                        break
                    end
                end
                if itemDef then break end
            end
        end
        local basePrice = 0
        if itemDef then
            if itemDef.tradeType == 'sell' then
                basePrice = tonumber(itemDef.itemPrice) or 0
            else
                basePrice = math.floor((tonumber(itemDef.itemPrice) or 0) * 0.5)
            end
        end
        local sellPrice = math.floor((basePrice or 0) * (tonumber(count) or 1))

        if sellPrice <= 0 then
            TriggerClientEvent('esx:showNotification', source, "~r~Cet item ne peut pas être vendu ici.")
            return
        end

        if payWithCard then
            local cards = exports.ox_inventory:Search(source, 'slots', 'cb')
            if not cards or #cards == 0 then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notcb', source)
                return
            end
            local priceNum = tonumber(sellPrice)
            if not priceNum then
                TriggerClientEvent('fb_ui:vehicleshop:notif:noterreur', source)
                return
            end
            local idx = 1
            local function tryNext()
                if idx > #cards then
                    TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', source)
                    return
                end
                local c = cards[idx]
                idx = idx + 1
                local md = c.metadata or {}
                local iban = md.iban
                if not iban or iban == '' then
                    tryNext()
                    return
                end
                local function proceed(row)
                    if not row then
                        tryNext()
                        return
                    end
                    local accountId = row.id
                    MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + ? WHERE id = ?', {
                        priceNum,
                        accountId
                    }, function(rowsChanged)
                        if not rowsChanged or rowsChanged == 0 then
                            TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', source)
                            return
                        end
                        MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {
                            tostring(accountId),
                            'Vente boutique',
                            priceNum,
                            'deposit'
                        })
                        MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                            iban,
                            tostring(accountId)
                        }, function(ds)
                            if ds and ds[1] then
                                MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                                    priceNum,
                                    iban,
                                    tostring(accountId)
                                })
                            else
                                MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {
                                    priceNum,
                                    0,
                                    iban
                                })
                            end
                            exports.ox_inventory:RemoveItem(source, tradeId, count)
                            local label = (itemDef and (itemDef.itemName or itemDef.item)) or tradeId
                            TriggerClientEvent('fb_bankv2:refresh', source)
                            TriggerClientEvent('esx:showNotification', source, ("~g~Vous vendez %s x%s pour %s $"):format(label, count, sellPrice)) 
                        end)
                    end)
                end
                local ownerId2 = xPlayer and (xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier()))
                if ownerId2 then
                    MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ? AND owner = ?', {
                        iban,
                        ownerId2
                    }, function(r1)
                        if r1 and r1[1] then
                            proceed(r1[1])
                        else
                            MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                                iban
                            }, function(r2)
                                if r2 and r2[1] then
                                    proceed(r2[1])
                                else
                                    tryNext()
                                end
                            end)
                        end
                    end)
                else
                    MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                        iban
                    }, function(r2)
                        if r2 and r2[1] then
                            proceed(r2[1])
                        else
                            tryNext()
                        end
                    end)
                end
            end
            tryNext()
        else
            exports.ox_inventory:RemoveItem(source, tradeId, count)
            exports.ox_inventory:AddItem(source, 'money', sellPrice)
            local label = (itemDef and (itemDef.itemName or itemDef.item)) or tradeId
            TriggerClientEvent('esx:showNotification', source, ("~g~Vous vendez %s x%s pour %s $"):format(label, count, sellPrice)) 
        end
    else
        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas assez de cet item à vendre.")
    end
end)


RegisterServerEvent('fb:shop:getItems')
AddEventHandler('fb:shop:getItems', function(shopId)
    local src = source
    local Shops = exports[GetCurrentResourceName()]:GetShopsData() or (shop and shop.Shops)
    local shopData = Shops and Shops[shopId]
    if not shopData then
        TriggerClientEvent('esx:showNotification', src, "~r~Boutique introuvable")
        return
    end

    -- Vérifier restriction de job si configurée
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and shopData.allowedJob and shopData.allowedJob ~= '' then
        local jobName = xPlayer.getJob and xPlayer.getJob().name or (xPlayer.job and xPlayer.job.name)
        if jobName ~= shopData.allowedJob then
            TriggerClientEvent('esx:showNotification', src, "~r~Accès réservé au job: " .. tostring(shopData.allowedJob))
            return
        end
    end

    local items = {}
    for _, it in ipairs(shopData.items or {}) do
        local locked = false
        if it.requiredItem then
            local requiredCount = exports.ox_inventory:GetItem(src, it.requiredItem, nil, true) or 0
            locked = (tonumber(requiredCount) or 0) <= 0
        end
        local clone = {}
        for k, v in pairs(it) do clone[k] = v end
        clone.locked = locked
        table.insert(items, clone)
    end

    TriggerClientEvent('fb:shop:openData', src, shopData.name, items)
end)

RegisterServerEvent('fb:shop:requestCardsForShop')
AddEventHandler('fb:shop:requestCardsForShop', function(basket, pin)
    local src = source
    local cards = exports.ox_inventory:Search(src, 'slots', 'cb')
    if not cards or #cards == 0 then return end
    local chosen = nil
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        if md.pin == pin then chosen = md break end
    end

    if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
        shopPinAttempts[src] = (shopPinAttempts[src] or 0) + 1
        local remaining = 3 - shopPinAttempts[src]
        TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:shop:pinbad', src, remaining, { basketItems = basket })
        if shopPinAttempts[src] >= 3 then
            shopPinAttempts[src] = nil
            TriggerClientEvent('esx:showNotification', src, '~r~Achat annulé.')
        end
        return
    end

    local list = {}
    print(('[fb:shop] requestCardsForShop src=%s basket_items=%s cards_found=%s'):format(tostring(src), tostring(type(basket) == 'table' and #basket or 0), tostring(#cards)))
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        if md.iban and md.iban ~= '' then
            table.insert(list, { iban = md.iban, label = md.label })
        end
    end
    if not chosen or not chosen.iban or chosen.iban == '' then
        shopPinAttempts[src] = (shopPinAttempts[src] or 0) + 1
        local remaining = 3 - shopPinAttempts[src]
        TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:shop:pinbad', src, remaining, { basketItems = basket })
        if shopPinAttempts[src] >= 3 then
            shopPinAttempts[src] = nil
            TriggerClientEvent('esx:showNotification', src, '~r~Achat annulé.')
        end
        return
    end
    TriggerClientEvent('fb_ui:keypad:close', src)
    TriggerClientEvent('fb:shop:promptCardsBuy', src, list, basket)
    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban AND owner = @owner', {
        ['@iban'] = chosen.iban, ['@owner'] = ESX.GetPlayerFromId(src).identifier
    }, function(r)
        local row = r and r[1]
        if not row or tostring(row.pin) ~= tostring(pin) then
            shopPinAttempts[src] = (shopPinAttempts[src] or 0) + 1
            local remaining = 3 - shopPinAttempts[src]
            TriggerClientEvent('esx:showNotification', src, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
            TriggerClientEvent('fb_ui:shop:pinbad', src, remaining, { basketItems = basket })
            if shopPinAttempts[src] >= 3 then
                shopPinAttempts[src] = nil
                TriggerClientEvent('esx:showNotification', src, '~r~Achat annulé.')
            end
            return
        end
        -- vérifier solde, débiter, tracer transaction
    end)
end)


RegisterServerEvent('fb:shop:requestCardsForSell')
AddEventHandler('fb:shop:requestCardsForSell', function(basket)
    local src = source
    local cards = exports.ox_inventory:Search(src, 'slots', 'cb') or {}
    local list = {}
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        if md.iban and md.iban ~= '' then
            table.insert(list, { iban = md.iban, label = md.label })
        end
    end
    TriggerClientEvent('fb:shop:promptCardsSell', src, list, basket)
end)

RegisterServerEvent('fb:shop:buyBasketWithCb')
AddEventHandler('fb:shop:buyBasketWithCb', function(basket, iban)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not basket or type(basket) ~= 'table' then return end
    if not iban or type(iban) ~= 'string' or iban == '' then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', src)
        return
    end
    local Shops = exports[GetCurrentResourceName()]:GetShopsData() or shop.Shops
    local total = 0
    for _, it in ipairs(basket) do
        for _, shopData in pairs(Shops) do
            for _, item in ipairs(shopData.items or {}) do
                if item.item == it.item then
                    if item.requiredItem then
                        local req = exports.ox_inventory:GetItem(src, item.requiredItem, nil, true) or 0
                        if (tonumber(req) or 0) <= 0 then
                            TriggerClientEvent('esx:showNotification', src, '~r~Vous devez posséder ' .. tostring(item.requiredItem))
                            return
                        end
                    end
                end
            end
        end
    end
    for _, it in ipairs(basket) do
        for _, shopData in pairs(Shops) do
            for _, item in ipairs(shopData.items or {}) do
                if item.item == it.item then
                    total = total + (tonumber(item.itemPrice) or 0) * (tonumber(it.count) or 0)
                end
            end
        end
    end
    if total <= 0 then return end
    local ownerId = xPlayer and (xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier()))
    local function proceed(row)
        if not row then return end
        local accountId = row.id
        local balanceNum = tonumber(row.balance) or 0
        if balanceNum < total then
            TriggerClientEvent('fb_ui:vehicleshop:notif:notfound', src)
            return
        end
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - ? WHERE id = ? AND balance >= ?', {
            total,
            accountId,
            total
        }, function(rowsChanged)
            if not rowsChanged or rowsChanged == 0 then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', src)
                return
            end
            print(('[fb:shop] buyBasketWithCb withdraw accountId=%s iban=%s total=%s'):format(tostring(accountId), tostring(iban), tostring(total)))
            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {
                tostring(accountId),
                'Achat boutique',
                total,
                'withdraw'
            })
            MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                iban,
                tostring(accountId)
            }, function(ds)
                if ds and ds[1] then
                    MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                        total,
                        iban,
                        tostring(accountId)
                    })
                else
                    MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {
                        0,
                        total,
                        iban
                    })
                end
                for _, it in ipairs(basket) do
                    exports.ox_inventory:AddItem(src, it.item, it.count)
                end
                TriggerClientEvent('fb_bankv2:refresh', src)
                TriggerClientEvent('esx:showNotification', src, ('~g~Achat total: ~b~%s$'):format(total))
            end)
        end)
    end
    if ownerId then
        MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ? AND owner = ?', {
            iban,
            ownerId
        }, function(r1)
            if r1 and r1[1] then proceed(r1[1]) else
                MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                    iban
                }, function(r2)
                    if r2 and r2[1] then proceed(r2[1]) end
                end)
            end
        end)
    else
        MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
            iban
        }, function(r2)
            if r2 and r2[1] then proceed(r2[1]) end
        end)
    end
end)

RegisterServerEvent('fb:shop:sellBasketWithCb')
AddEventHandler('fb:shop:sellBasketWithCb', function(basket, iban)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not basket or type(basket) ~= 'table' then return end
    if not iban or type(iban) ~= 'string' or iban == '' then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', src)
        return
    end
    local Shops = exports[GetCurrentResourceName()]:GetShopsData() or shop.Shops
    local total = 0
    for _, it in ipairs(basket) do
        local inv = exports.ox_inventory:GetItem(src, it.item)
        if not inv or (inv.count or 0) < (tonumber(it.count) or 0) then
            TriggerClientEvent('esx:showNotification', src, '~r~Quantité insuffisante pour ' .. tostring(it.item))
            return
        end
    end
    for _, it in ipairs(basket) do
        for _, shopData in pairs(Shops) do
            for _, item in ipairs(shopData.items or {}) do
                if item.item == it.item then
                    local base = 0
                    if item.tradeType == 'sell' then base = tonumber(item.itemPrice) or 0 else base = math.floor((tonumber(item.itemPrice) or 0) * 0.5) end
                    total = total + base * (tonumber(it.count) or 0)
                end
            end
        end
    end
    if total <= 0 then return end
    local ownerId = xPlayer and (xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier()))
    local function proceed(row)
        if not row then return end
        local accountId = row.id
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + ? WHERE id = ?', {
            total,
            accountId
        }, function(rowsChanged)
            if not rowsChanged or rowsChanged == 0 then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notcompte', src)
                return
            end
            print(('[fb:shop] sellBasketWithCb deposit accountId=%s iban=%s total=%s'):format(tostring(accountId), tostring(iban), tostring(total)))
            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {
                tostring(accountId),
                'Vente boutique',
                total,
                'deposit'
            })
            MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                iban,
                tostring(accountId)
            }, function(ds)
                if ds and ds[1] then
                    MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()', {
                        total,
                        iban,
                        tostring(accountId)
                    })
                else
                    MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)', {
                        total,
                        0,
                        iban
                    })
                end
                for _, it in ipairs(basket) do
                    exports.ox_inventory:RemoveItem(src, it.item, it.count)
                end
                TriggerClientEvent('fb_bankv2:refresh', src)
                TriggerClientEvent('esx:showNotification', src, ('~g~Vente totale: ~b~%s$'):format(total))
            end)
        end)
    end
    if ownerId then
        MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ? AND owner = ?', {
            iban,
            ownerId
        }, function(r1)
            if r1 and r1[1] then proceed(r1[1]) else
                MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
                    iban
                }, function(r2)
                    if r2 and r2[1] then proceed(r2[1]) end
                end)
            end
        end)
    else
        MySQL.Async.fetchAll('SELECT id, balance FROM bank_accounts WHERE iban = ?', {
            iban
        }, function(r2)
            if r2 and r2[1] then proceed(r2[1]) end
        end)
    end
end)
