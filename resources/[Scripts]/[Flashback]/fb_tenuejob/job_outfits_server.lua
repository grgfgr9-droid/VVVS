local ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('ItemTenue:server:GiveJobOutfit')
AddEventHandler('ItemTenue:server:GiveJobOutfit', function(targetId, jobName, outfitId)
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not xTarget then
        return
    end
    if not xPlayer.getGroup() == 'admin' and xPlayer.job.name ~= jobName then
        xPlayer.showNotification("~r~Vous n'avez pas les permissions pour donner cette tenue")
        return
    end
    
    local jobConfig = ConfigTenue.JobOutfits[jobName]
    if not jobConfig then
        xPlayer.showNotification("~r~Job non trouvé")
        return
    end
    
    local outfitFound = false
    for _, outfit in pairs(jobConfig.outfits) do
        if outfit.id == outfitId then
            outfitFound = true
            break
        end
    end
    
    if not outfitFound then
        xPlayer.showNotification("~r~Tenue non trouvée")
        return
    end
    
    TriggerClientEvent('ItemTenue:client:ApplyJobOutfit', targetId, jobName, outfitId)
    
    xPlayer.showNotification("~g~Tenue donnée à " .. xTarget.getName())
    xTarget.showNotification("~g~Vous avez reçu une tenue de " .. jobConfig.label)
end)

RegisterNetEvent('ItemTenue:server:PurchaseJobOutfit')
AddEventHandler('ItemTenue:server:PurchaseJobOutfit', function(jobName, outfitId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local jobConfig = ConfigTenue.JobOutfits[jobName]
    if not jobConfig then
        xPlayer.showNotification("~r~Job non trouvé")
        return
    end

    local selectedOutfit = nil
    for _, outfit in pairs(jobConfig.outfits) do
        if outfit.id == outfitId then
            selectedOutfit = outfit
            break
        end
    end
    if not selectedOutfit then
        xPlayer.showNotification("~r~Tenue non trouvée")
        return
    end

    local price = (ConfigTenue.MenuSettings and ConfigTenue.MenuSettings.outfitPrice) or 0
    local currency = (ConfigTenue.MenuSettings and ConfigTenue.MenuSettings.currency) or 'money'

    local removed = true
    if price > 0 then
        removed = exports.ox_inventory and exports.ox_inventory:RemoveItem(src, currency, price) or false
    end
    if not removed then
        xPlayer.showNotification("~r~Fonds insuffisants")
        return
    end

    local outfitData = {
        job = jobName,
        outfitId = outfitId,
        label = selectedOutfit.label,
        description = selectedOutfit.description,
        male = selectedOutfit.male,
        female = selectedOutfit.female
    }

    if exports.ox_inventory then
        local success = exports.ox_inventory:AddItem(src, 'job_outfit', 1, outfitData)
        if success then
            xPlayer.showNotification("~g~Tenue achetée et ajoutée à votre inventaire")
        else
            xPlayer.showNotification("~r~Erreur lors de la création de la tenue")
        end
    else
        xPlayer.showNotification("~r~Système d'inventaire non compatible")
    end
end)

RegisterNetEvent('ItemTenue:server:CreateJobOutfitItem')
AddEventHandler('ItemTenue:server:CreateJobOutfitItem', function(jobName, outfitId)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local jobConfig = ConfigTenue.JobOutfits[jobName]
    if not jobConfig then
        xPlayer.showNotification("~r~Job non trouvé")
        return
    end
    
    local selectedOutfit = nil
    for _, outfit in pairs(jobConfig.outfits) do
        if outfit.id == outfitId then
            selectedOutfit = outfit
            break
        end
    end
    
    if not selectedOutfit then
        xPlayer.showNotification("~r~Tenue non trouvée")
        return
    end
    
    local outfitData = {
        job = jobName,
        outfitId = outfitId,
        label = selectedOutfit.label,
        description = selectedOutfit.description,
        male = selectedOutfit.male,
        female = selectedOutfit.female
    }
    
    if exports.ox_inventory then
        local success = exports.ox_inventory:AddItem(source, 'job_outfit', 1, outfitData)
        if success then
            xPlayer.showNotification("~g~Tenue ajoutée à votre inventaire")
        else
            xPlayer.showNotification("~r~Erreur lors de l'ajout de la tenue")
        end
    else
        xPlayer.showNotification("~r~Système d'inventaire non compatible")
    end
end)

RegisterNetEvent('ItemTenue:server:CheckJobAccess')
AddEventHandler('ItemTenue:server:CheckJobAccess', function(jobName)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    local hasAccess = false
    
    if xPlayer.job.name == jobName then
        hasAccess = true
    end
    
    if xPlayer.getGroup() == 'admin' or xPlayer.getGroup() == 'superadmin' then
        hasAccess = true
    end
    
    TriggerClientEvent('ItemTenue:client:JobAccessResponse', source, jobName, hasAccess)
end)

RegisterNetEvent('ItemTenue:server:SaveCustomOutfit')
AddEventHandler('ItemTenue:server:SaveCustomOutfit', function(outfitName, outfitData)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then return end
    
    -- Ici vous pouvez ajouter la logique pour sauvegarder dans la base de données
    -- Par exemple avec MySQL
    --[[
    MySQL.Async.execute('INSERT INTO player_outfits (identifier, name, data) VALUES (@identifier, @name, @data) ON DUPLICATE KEY UPDATE data = @data', {
        ['@identifier'] = xPlayer.identifier,
        ['@name'] = outfitName,
        ['@data'] = json.encode(outfitData)
    }, function(rowsChanged)
        if rowsChanged > 0 then
            xPlayer.showNotification("~g~Tenue sauvegardée: " .. outfitName)
        else
            xPlayer.showNotification("~r~Erreur lors de la sauvegarde")
        end
    end)
    --]]
    
xPlayer.showNotification("~g~Tenue sauvegardée: " .. outfitName)
end)
