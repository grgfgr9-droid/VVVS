ESX = exports['es_extended']:getSharedObject()

-- Migration automatique pour ajouter la colonne 'mode' et 'slots' si elles n'existent pas
MySQL.ready(function()
    MySQL.Async.fetchAll("SHOW COLUMNS FROM `fb_MultiChestMarkers` LIKE 'mode'", {}, function(result)
        if #result == 0 then
            MySQL.Async.execute("ALTER TABLE `fb_MultiChestMarkers` ADD COLUMN `mode` VARCHAR(50) DEFAULT 'auto'", {}, function()
                print("[fb_multichest] Colonne 'mode' ajoutée à fb_MultiChestMarkers")
            end)
        end
    end)
    MySQL.Async.fetchAll("SHOW COLUMNS FROM `fb_MultiChestMarkers` LIKE 'slots'", {}, function(result)
        if #result == 0 then
            MySQL.Async.execute("ALTER TABLE `fb_MultiChestMarkers` ADD COLUMN `slots` INT DEFAULT 32", {}, function()
                print("[fb_multichest] Colonne 'slots' ajoutée à fb_MultiChestMarkers")
            end)
        end
    end)
end)

RegisterServerEvent('fb_MultiChestMarkers:addMarker')
AddEventHandler('fb_MultiChestMarkers:addMarker', function(useType, x, y, z, mode, slots)
    local _source = source
    local chestMode = mode or 'auto'
    local chestSlots = slots or 32
    MySQL.Async.execute('INSERT INTO fb_MultiChestMarkers (useType, x, y, z, mode, slots) VALUES (@useType, @x, @y, @z, @mode, @slots)', {
        ['@useType'] = useType,
        ['@x'] = x,
        ['@y'] = y,
        ['@z'] = z,
        ['@mode'] = chestMode,
        ['@slots'] = chestSlots
    }, function(rowsChanged)
        TriggerClientEvent('esx:showNotification', _source, 'Marker ajouté avec succès (Mode: ' .. chestMode .. ', Slots: ' .. chestSlots .. ').')
    end)
end)

ESX.RegisterServerCallback('fb_MultiChestMarkers:getMarkers', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChestMarkers', {}, function(result)
        cb(result)
    end)
end)


RegisterServerEvent('multichest:delete')
AddEventHandler('multichest:delete', function(markerId)
    local src = source
    MySQL.Async.execute('DELETE FROM fb_MultiChestMarkers WHERE id = @id', {
        ['@id'] = markerId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Multi-Chest supprimé avec succès.')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la suppression du Multi-Chest.')
        end
    end)
end)