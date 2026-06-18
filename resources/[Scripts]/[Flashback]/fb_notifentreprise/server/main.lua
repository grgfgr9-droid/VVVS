ESX = exports["es_extended"]:getSharedObject()

ESX.RegisterServerCallback('annonces_entreprises:getJobMessages', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local job = xPlayer.job.name

    MySQL.Async.fetchAll('SELECT * FROM annonces_entreprise WHERE job = @job', {
        ['@job'] = job
    }, function(messages)
        cb(messages)  
    end)
end)

RegisterServerEvent('annonces_entreprises:addJobMessage')
AddEventHandler('annonces_entreprises:addJobMessage', function(title, description)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local job = xPlayer.job.name
    local identifier = xPlayer.identifier

    MySQL.Async.execute('INSERT INTO annonces_entreprise (title, description, job, identifier) VALUES (@title, @description, @job, @identifier)', {
        ['@title'] = title,
        ['@description'] = description,
        ['@job'] = job,
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Message ajouté avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors de l'ajout du message.")
        end
    end)
end)

RegisterServerEvent('annonces_entreprises:modifyJobMessageInDatabase')
AddEventHandler('annonces_entreprises:modifyJobMessageInDatabase', function(id, newTitle, newDescription)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.execute('UPDATE `annonces_entreprise` SET `title` = @title, `description` = @description WHERE `id` = @id', {
        ['@title'] = newTitle,
        ['@description'] = newDescription,
        ['@id'] = id
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Message modifié avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Une erreur est survenue lors de la modification.")
        end
    end)
end)



RegisterServerEvent('annonces_entreprises:deleteJobMessage')
AddEventHandler('annonces_entreprises:deleteJobMessage', function(messageId)
    local source = source
    MySQL.Async.execute('DELETE FROM annonces_entreprise WHERE id = @id', {
        ['@id'] = messageId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Message supprimé avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors de la suppression du message.")
        end
    end)
end)

ESX.RegisterServerCallback('annonces_entreprises:getJobIcons', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local job = xPlayer.job.name

    MySQL.Async.fetchAll('SELECT * FROM annonces_icons  WHERE job = @job', {
        ['@job'] = job
    }, function(annonces_icons )
        cb(annonces_icons )  
    end)
end)

RegisterServerEvent('annonces_entreprises:addJobIcon')
AddEventHandler('annonces_entreprises:addJobIcon', function(iconName, iconURL)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local job = xPlayer.job.name
    local identifier = xPlayer.identifier

    MySQL.Async.execute('INSERT INTO annonces_icons  (name, url, job, identifier) VALUES (@name, @url, @job, @identifier)', {
        ['@name'] = iconName,
        ['@url'] = iconURL,
        ['@job'] = job,
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Icône ajoutée avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors de l'ajout de l'icône.")
        end
    end)
end)

RegisterServerEvent('annonces_entreprises:modifyJobIcon')
AddEventHandler('annonces_entreprises:modifyJobIcon', function(iconId, newIconName, newIconURL)
    local source = source
    print(iconId)
    print(newIconName)
    print(newIconURL)
    MySQL.Async.execute('UPDATE annonces_icons  SET name = @newName, url = @newURL WHERE id = @id', {
        ['@newName'] = newIconName,
        ['@newURL'] = newIconURL,
        ['@id'] = iconId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Icône modifiée avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors de la modification de l'icône.")
        end
    end)
end)

RegisterServerEvent('annonces_entreprises:deleteJobIcon')
AddEventHandler('annonces_entreprises:deleteJobIcon', function(iconId)
    local source = source
    MySQL.Async.execute('DELETE FROM annonces_icons  WHERE id = @id', {
        ['@id'] = iconId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', source, "~g~Icône supprimée avec succès.")
        else
            TriggerClientEvent('esx:showNotification', source, "~r~Erreur lors de la suppression de l'icône.")
        end
    end)
end)

RegisterServerEvent('annonces_entreprises:sendNotification')
AddEventHandler('annonces_entreprises:sendNotification', function(title, description)
    TriggerClientEvent('esx:showNotification', -1, "Titre : " .. title .. "<br>Description : " .. description)
end)

RegisterServerEvent('annonces_entreprises:sendAdvancedNotification')
AddEventHandler('annonces_entreprises:sendAdvancedNotification', function(title, subject, msg, banner)
    TriggerClientEvent('Kyz:ShowAdvancedNotification', -1, banner, title, subject, msg, 6000, "CHAR_DEFAULT")
end)
