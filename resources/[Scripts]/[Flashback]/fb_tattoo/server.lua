ESX = exports[Config.Framework]:getSharedObject()

ESX.RegisterServerCallback('xl_tattoo:getPlayerTattoos', function(source, cb, targetId)
    local xPlayer = nil
    if targetId then
        xPlayer = ESX.GetPlayerFromId(targetId)
    else
        xPlayer = ESX.GetPlayerFromId(source)
    end

    if not xPlayer then
        cb({})
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    
    exports.oxmysql:execute('SELECT * FROM xl_tattoos WHERE identifier = ?', {identifier}, function(result)
        if result then
            local tattoos = {}
            for _, tattoo in ipairs(result) do
                table.insert(tattoos, {
                    name = tattoo.overlay,
                    collection = tattoo.collection,
                    overlay = tattoo.overlay,
                    zone = tattoo.zone
                })
            end
            cb(tattoos)
        else
            cb({})
        end
    end)
end)

RegisterNetEvent('xl_tattoo:addTattoo')
AddEventHandler('xl_tattoo:addTattoo', function(tattooData)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not tattooData then
        return
    end

    if not tattooData.collection or not tattooData.overlay then
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    exports.oxmysql:scalar('SELECT COUNT(*) FROM xl_tattoos WHERE identifier = ?', {identifier}, function(count)
        if count and count >= Config.MaxTattoos then
            if source and source > 0 then
                TriggerClientEvent('esx:showNotification', source, 'Vous avez atteint le nombre maximum de tatouages (' .. Config.MaxTattoos .. ')')
            end
            return
        end

        exports.oxmysql:insert('INSERT IGNORE INTO xl_tattoos (identifier, collection, overlay, zone) VALUES (?, ?, ?, ?)', {
            identifier,
            tattooData.collection,
            tattooData.overlay,
            tattooData.zone or 'unknown'
        }, function(result)
            local rowsChanged = type(result) == "table" and result.affectedRows or result
            if rowsChanged and rowsChanged > 0 then
                if source and source > 0 then
                    TriggerClientEvent('esx:showNotification', source, 'Tatouage ajouté avec succès!')
                    TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                end
            else
                if source and source > 0 then
                    TriggerClientEvent('esx:showNotification', source, 'Ce tatouage est déjà présent!')
                    TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                end
            end
        end)
    end)
end)

RegisterNetEvent('xl_tattoo:removeTattoo')
AddEventHandler('xl_tattoo:removeTattoo', function(tattooData)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    if not tattooData then
        return
    end

    if not tattooData.collection or not tattooData.overlay then
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    exports.oxmysql:execute('DELETE FROM xl_tattoos WHERE identifier = ? AND collection = ? AND overlay = ?', {
        identifier,
        tattooData.collection,
        tattooData.overlay
    }, function(result)
        local rowsChanged = type(result) == "table" and result.affectedRows or result
        if rowsChanged and rowsChanged > 0 then
            if source and source > 0 then
                TriggerClientEvent('esx:showNotification', source, 'Tatouage retiré avec succès!')
                TriggerClientEvent('xl_tattoo:updateTattooCount', source)
            end
        else
        end
    end)
end)

RegisterNetEvent('xl_tattoo:getTattoosForZone')
AddEventHandler('xl_tattoo:getTattoosForZone', function(zone, gender)
    local source = source
    local tattoos = TattooData[zone] or {}
    
    if gender then
        local filteredTattoos = {}
        for _, tattoo in ipairs(tattoos) do
            table.insert(filteredTattoos, tattoo)
        end
        tattoos = filteredTattoos
    end
    
    if source and source > 0 then
        TriggerClientEvent('xl_tattoo:receiveTattoos', source, tattoos)
    end
end)

RegisterNetEvent('xl_tattoo:updateTattooCount')
AddEventHandler('xl_tattoo:updateTattooCount', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    exports.oxmysql:execute('SELECT * FROM xl_tattoos WHERE identifier = ?', {identifier}, function(result)
        if result then
            local tattoos = {}
            for _, tattoo in ipairs(result) do
                table.insert(tattoos, {
                    name = tattoo.overlay,
                    collection = tattoo.collection,
                    overlay = tattoo.overlay,
                    zone = tattoo.zone
                })
            end
            if source and source > 0 then
                TriggerClientEvent('xl_tattoo:updateTattooCount', source, tattoos)
            end
        else
            if source and source > 0 then
                TriggerClientEvent('xl_tattoo:updateTattooCount', source, {})
            end
        end
    end)
end)

RegisterNetEvent('xl_tattoo:saveAllTattoos')
AddEventHandler('xl_tattoo:saveAllTattoos', function(allTattoos)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not allTattoos then
        return
    end

    local identifier = xPlayer.getIdentifier()

    local insertCount = 0
    local totalTattoos = #allTattoos
    
    for _, tattoo in ipairs(allTattoos) do
        if tattoo.collection and tattoo.overlay then
            exports.oxmysql:insert('INSERT IGNORE INTO xl_tattoos (identifier, collection, overlay, zone) VALUES (?, ?, ?, ?)', {
                identifier,
                tattoo.collection,
                tattoo.overlay,
                tattoo.zone or 'unknown'
            }, function(result)
                insertCount = insertCount + 1
                
                if insertCount == totalTattoos then
                    if source and source > 0 then
                        TriggerClientEvent('esx:showNotification', source, 'Tatouages sauvegardés avec succès!')
                    end
                end
            end)
        else
            insertCount = insertCount + 1
            if insertCount == totalTattoos then
                if source and source > 0 then
                    TriggerClientEvent('esx:showNotification', source, 'Tatouages sauvegardés avec succès!')
                end
            end
        end
    end
end)

RegisterNetEvent('xl_tattoo:payAndApplyTattoos')
AddEventHandler('xl_tattoo:payAndApplyTattoos', function(selectedTattoos, totalPrice)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    if not selectedTattoos then
        return
    end
    
    local identifier = xPlayer.getIdentifier()
    
    local newTattoos = {}
    local existingTattoos = {}
    local checkCount = 0
    local totalToCheck = #selectedTattoos
    
    for _, tattoo in ipairs(selectedTattoos) do
        if not tattoo.collection or not tattoo.overlay then
            checkCount = checkCount + 1
            goto continue
        end
        exports.oxmysql:execute('SELECT id FROM xl_tattoos WHERE identifier = ? AND collection = ? AND overlay = ? AND zone = ?', {
            identifier,
            tattoo.collection,
            tattoo.overlay,
            tattoo.zone or 'unknown'
        }, function(result)
            checkCount = checkCount + 1
            
            if result and #result > 0 then
                table.insert(existingTattoos, tattoo)
            else
                table.insert(newTattoos, tattoo)
            end

            if checkCount == totalToCheck then
                local actualPrice = 0
                for _, tattoo in ipairs(newTattoos) do
                    actualPrice = actualPrice + (tattoo.price or 500)
                end
                if xPlayer.getMoney() < actualPrice then
                    if source and source > 0 then
                        TriggerClientEvent('xl_tattoo:paymentFailed', source, 'Fonds insuffisants')
                    end
                    return
                end
                xPlayer.removeMoney(actualPrice)
                if #newTattoos > 0 then
                    local successCount = 0
                    local totalNewTattoos = #newTattoos
                    
                    for _, tattoo in ipairs(newTattoos) do
                        exports.oxmysql:insert('INSERT INTO xl_tattoos (identifier, collection, overlay, zone) VALUES (?, ?, ?, ?)', {
                            identifier,
                            tattoo.collection,
                            tattoo.overlay,
                            tattoo.zone or 'unknown'
                        }, function(result)
                            local rowsChanged = type(result) == "table" and result.affectedRows or result
                            if rowsChanged and rowsChanged > 0 then
                                successCount = successCount + 1
                            end

                            if successCount == totalNewTattoos then
                                if source and source > 0 then
                                    TriggerClientEvent('xl_tattoo:applyTattoos', source, selectedTattoos)
                                    TriggerClientEvent('xl_tattoo:paymentSuccess', source)
                                    TriggerClientEvent('xl_tattoo:updateTattooCount', source, #newTattoos)
                                end
                            end
                        end)
                    end
                else
                    if source and source > 0 then
                        TriggerClientEvent('xl_tattoo:paymentSuccess', source)
                        TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                        TriggerClientEvent('esx:showNotification', source, '~r~Aucun tatouage acheter')
                    end
                end
            end
        end)
        
        ::continue::
    end
end)

CreateThread(function()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS `xl_tattoos` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `identifier` varchar(60) NOT NULL,
            `collection` varchar(50) NOT NULL,
            `overlay` varchar(50) NOT NULL,
            `zone` varchar(20) NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `unique_tattoo` (`identifier`, `collection`, `overlay`, `zone`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
    
    exports.oxmysql:execute([[
        DELETE t1 FROM xl_tattoos t1
        INNER JOIN xl_tattoos t2 
        WHERE t1.id > t2.id 
        AND t1.identifier = t2.identifier 
        AND t1.collection = t2.collection 
        AND t1.overlay = t2.overlay 
        AND t1.zone = t2.zone
    ]], {}, function(result)
        local affectedRows = type(result) == "table" and result.affectedRows or result
        if affectedRows and affectedRows > 0 then
        end
    end)
end)

local shops = {}

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        LoadTattooShops()
    end
end)

function LoadTattooShops()
    MySQL.Async.fetchAll('SELECT * FROM xl_postattoo', {}, function(result)
        shops = result or {}
        if not shops then shops = {} end
        if shops then
            TriggerClientEvent('xl_tattoo:receiveShops', -1, shops)
        end
    end)
end

RegisterNetEvent('xl_tattoo:getShops')
AddEventHandler('xl_tattoo:getShops', function()
    local src = source
    if not src then return end
    if not shops then shops = {} end
    if src and src > 0 then
        TriggerClientEvent('xl_tattoo:receiveShops', src, shops)
    end
end)

RegisterNetEvent('xl_tattoo:addShop')
AddEventHandler('xl_tattoo:addShop', function(data)
    MySQL.Async.execute('INSERT INTO xl_postattoo (x, y, z, marker_type, marker_color_r, marker_color_g, marker_color_b, blip_name, blip_color, blip_scale) VALUES (@x, @y, @z, @marker_type, @marker_color_r, @marker_color_g, @marker_color_b, @blip_name, @blip_color, @blip_scale)', {
        ['@x'] = data.x,
        ['@y'] = data.y,
        ['@z'] = data.z,
        ['@marker_type'] = data.marker_type,
        ['@marker_color_r'] = data.marker_color_r or 255,
        ['@marker_color_g'] = data.marker_color_g or 255,
        ['@marker_color_b'] = data.marker_color_b or 255,
        ['@blip_name'] = data.blip_name,
        ['@blip_color'] = data.blip_color,
        ['@blip_scale'] = data.blip_scale or 0.8
    }, function(rowsChanged)
        LoadTattooShops()
    end)
end)

RegisterNetEvent('xl_tattoo:removeShop')
AddEventHandler('xl_tattoo:removeShop', function(id)
    MySQL.Async.execute('DELETE FROM xl_postattoo WHERE id = @id', {
        ['@id'] = id
    }, function(rowsChanged)
        LoadTattooShops()
    end)
end)

RegisterNetEvent('xl_tattoo:updateShop')
AddEventHandler('xl_tattoo:updateShop', function(data)
    MySQL.Async.execute('UPDATE xl_postattoo SET x=@x, y=@y, z=@z, marker_type=@marker_type, marker_color_r=@marker_color_r, marker_color_g=@marker_color_g, marker_color_b=@marker_color_b, blip_name=@blip_name, blip_color=@blip_color, blip_scale=@blip_scale WHERE id=@id', {
        ['@id'] = data.id,
        ['@x'] = data.x,
        ['@y'] = data.y,
        ['@z'] = data.z,
        ['@marker_type'] = data.marker_type,
        ['@marker_color_r'] = data.marker_color_r or 255,
        ['@marker_color_g'] = data.marker_color_g or 255,
        ['@marker_color_b'] = data.marker_color_b or 255,
        ['@blip_name'] = data.blip_name,
        ['@blip_color'] = data.blip_color,
        ['@blip_scale'] = data.blip_scale or 0.8
    }, function(rowsChanged)
        LoadTattooShops()
    end)
end)

RegisterNetEvent('xl_tattoo:requestPayment')
AddEventHandler('xl_tattoo:requestPayment', function(selectedTattoos, targetId)
    local xPlayer = nil
    if targetId then
        xPlayer = ESX.GetPlayerFromId(targetId)
    else
        xPlayer = ESX.GetPlayerFromId(source)
    end
    
    if not xPlayer then return end

    if not selectedTattoos then
        if source and source > 0 then
            TriggerClientEvent('xl_tattoo:paymentFailed', source, 'Données invalides')
        end
        return
    end
    
    local identifier = xPlayer.getIdentifier()

    local newTattoos = {}
    local checkCount = 0
    local totalToCheck = #selectedTattoos
    
    for _, tattoo in ipairs(selectedTattoos) do
        if not tattoo.collection or not tattoo.overlay then
            checkCount = checkCount + 1
            goto continue
        end

        exports.oxmysql:execute('SELECT id FROM xl_tattoos WHERE identifier = ? AND collection = ? AND overlay = ? AND zone = ?', {
            identifier,
            tattoo.collection,
            tattoo.overlay,
            tattoo.zone or 'unknown'
        }, function(result)
            checkCount = checkCount + 1
            
            if result and #result > 0 then
            else
                table.insert(newTattoos, tattoo)
            end

            if checkCount == totalToCheck then
                local actualPrice = 0
                for _, tattoo in ipairs(newTattoos) do
                    actualPrice = actualPrice + (tattoo.price or 500)
                end

                if xPlayer.getMoney() < actualPrice then
                    if source and source > 0 then
                        TriggerClientEvent('xl_tattoo:paymentFailed', source, 'Fonds insuffisants')
                        TriggerClientEvent('xl_tattoo:restoreTattoos', source)
                    end
                    return
                end
                
                if actualPrice > 0 then
                    local oldMoney = xPlayer.getMoney()
                    xPlayer.removeMoney(actualPrice)
                    local newMoney = xPlayer.getMoney()
                    if newMoney >= oldMoney then
                        xPlayer.removeAccountMoney('money', actualPrice)
                    end
                end
                
                if #newTattoos > 0 then
                    local successCount = 0
                    local totalNewTattoos = #newTattoos
                    local processedCount = 0
                    
                    for _, tattoo in ipairs(newTattoos) do
                        exports.oxmysql:insert('INSERT IGNORE INTO xl_tattoos (identifier, collection, overlay, zone) VALUES (?, ?, ?, ?)', {
                            identifier,
                            tattoo.collection,
                            tattoo.overlay,
                            tattoo.zone or 'unknown'
                        }, function(result)
                            processedCount = processedCount + 1
                            
                            local rowsChanged = type(result) == "table" and result.affectedRows or result
                            if rowsChanged and rowsChanged > 0 then
                                successCount = successCount + 1
                            end
                            
                            if processedCount == totalNewTattoos then
                                
                                if successCount > 0 then
                                    if targetId then
                                        TriggerClientEvent('xl_tattoo:applyTattoos', targetId, newTattoos)
                                        TriggerClientEvent('esx:showNotification', targetId, 'Vous avez payé ' .. actualPrice .. ' $ pour vos tatouages')
                                        if source and source > 0 then
                                            TriggerClientEvent('xl_tattoo:paymentSuccess', source)
                                            TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                                        end
                                    else
                                        if source and source > 0 then
                                            TriggerClientEvent('xl_tattoo:applyTattoos', source, newTattoos)
                                            TriggerClientEvent('xl_tattoo:paymentSuccess', source)
                                            TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                                        end
                                    end
                                else
                                    xPlayer.addMoney(actualPrice)
                                    if source and source > 0 then
                                        TriggerClientEvent('xl_tattoo:paymentFailed', source, 'Erreur lors de l\'ajout des tatouages')
                                    end
                                end
                            end
                        end)
                    end
                else
                    if source and source > 0 then
                        TriggerClientEvent('xl_tattoo:paymentSuccess', source)
                        TriggerClientEvent('xl_tattoo:updateTattooCount', source)
                        TriggerClientEvent('esx:showNotification', source, '~r~Aucun tatouage acheter')
                    end
                end
            end
        end)
        
        ::continue::
    end
end)

ESX.RegisterServerCallback('xl_tattoo:canUseBuilder', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not xPlayer.getGroup then
        cb(false)
        return
    end

    local group = xPlayer.getGroup and xPlayer:getGroup() or (xPlayer.getGroup and xPlayer.getGroup() or nil)
    if not group then
        cb(false)
        return
    end

    if Config.BuilderRoles[group] then
        cb(true)
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('xl_tattoo:isAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end
    
    local group = xPlayer.getGroup()
    if Config.BuilderRoles[group] then
        cb(true)
    else
        cb(false)
    end
end)

RegisterNetEvent('xl_tattoo:previewTattoos')
AddEventHandler('xl_tattoo:previewTattoos', function(targetId, newTattoos)
    if not targetId or not newTattoos then
        return
    end

    local xTarget = ESX.GetPlayerFromId(targetId)
    if not xTarget then
        return
    end

    TriggerClientEvent('xl_tattoo:previewTattoos', targetId, newTattoos)
end)

RegisterNetEvent('xl_tattoo:requestTattoos')
AddEventHandler('xl_tattoo:requestTattoos', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    exports.oxmysql:execute('SELECT * FROM xl_tattoos WHERE identifier = ?', {identifier}, function(result)
        if result then
            local tattoos = {}
            for _, tattoo in ipairs(result) do
                table.insert(tattoos, {
                    name = tattoo.overlay,
                    collection = tattoo.collection,
                    overlay = tattoo.overlay,
                    zone = tattoo.zone
                })
            end
            TriggerClientEvent('xl_tattoo:receiveTattoos', source, tattoos)
        else
            TriggerClientEvent('xl_tattoo:receiveTattoos', source, {})
        end
    end)
end)

RegisterNetEvent('xl_tattoo:forceReload')
AddEventHandler('xl_tattoo:forceReload', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    
    exports.oxmysql:execute('SELECT * FROM xl_tattoos WHERE identifier = ?', {identifier}, function(result)
        if result then
            local tattoos = {}
            for _, tattoo in ipairs(result) do
                table.insert(tattoos, {
                    name = tattoo.overlay,
                    collection = tattoo.collection,
                    overlay = tattoo.overlay,
                    zone = tattoo.zone
                })
            end
            TriggerClientEvent('xl_tattoo:forceReloadTattoos', source, tattoos)
        else
            TriggerClientEvent('xl_tattoo:forceReloadTattoos', source, {})
        end
    end)
end)
