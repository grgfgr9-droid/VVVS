ESX = exports['es_extended']:getSharedObject()

MySQL.ready(function()
    MySQL.Async.execute([[
        CREATE TABLE IF NOT EXISTS `qt_sabots` (
            `id` int(11) NOT NULL AUTO_INCREMENT,
            `plate` varchar(8) NOT NULL,
            `model` varchar(255) NOT NULL,
            `posX` float NOT NULL,
            `posY` float NOT NULL,
            `posZ` float NOT NULL,
            `heading` float NOT NULL,
            `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            UNIQUE KEY `plate` (`plate`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]], {})
end)

RegisterNetEvent('qt_sabot:storeClamp')
AddEventHandler('qt_sabot:storeClamp', function(plate, model, pos, heading)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    MySQL.update('INSERT INTO qt_sabots (plate, model, posX, posY, posZ, heading) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE posX = ?, posY = ?, posZ = ?, heading = ?', {
        plate, model, pos.x, pos.y, pos.z, heading,
        pos.x, pos.y, pos.z, heading
    })
    
    TriggerClientEvent('qt_sabot:applyClampOnSpawn', -1, {
        plate = plate, 
        model = model, 
        posX = pos.x, 
        posY = pos.y, 
        posZ = pos.z, 
        heading = heading
    })
end)

RegisterNetEvent('qt_sabot:removeClamp')
AddEventHandler('qt_sabot:removeClamp', function(plate)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    MySQL.Async.execute('DELETE FROM qt_sabots WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(rowsChanged)
        if rowsChanged > 0 then
            xPlayer.addInventoryItem('sabot_vehicule', 1)
            TriggerClientEvent('qt_sabot:forceRemoveProp', -1, plate)
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Sabot introuvable.')
        end
    end)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        MySQL.query('SELECT * FROM qt_sabots', {}, function(results)
            if results and #results > 0 then
                for _, v in pairs(results) do
                    TriggerClientEvent('qt_sabot:applyClampOnSpawn', -1, v)
                end
            end
        end)
    end
end)

RegisterNetEvent('qt_sabot:requestAllClamps')
AddEventHandler('qt_sabot:requestAllClamps', function()
    local src = source
    MySQL.query('SELECT * FROM qt_sabots', {}, function(results)
        if results and #results > 0 then
            for _, v in pairs(results) do
                TriggerClientEvent('qt_sabot:applyClampOnSpawn', src, v)
            end
        end
    end)
end)

RegisterServerEvent('ox_inventory:usedItem')
AddEventHandler('ox_inventory:usedItem', function(source, item, data)
    if item == 'sabot_vehicule' then
        TriggerClientEvent('qt_sabot:useSabot', source)
    elseif item == 'cle_sabot' then
        TriggerClientEvent('qt_sabot:useCleSabot', source)
        return false
    end
end)