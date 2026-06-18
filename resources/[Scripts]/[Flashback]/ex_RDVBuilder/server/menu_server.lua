ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('exost:rdvbuilder:createMarker')
AddEventHandler('exost:rdvbuilder:createMarker', function(jobLabel, coordsLabel, webhookLabel)
    local src = source
    MySQL.Async.execute('INSERT INTO ex_RDV (jobLabel, coordsLabel, webhookLabel) VALUES (@jobLabel, @coordsLabel, @webhookLabel)', {
        ['@jobLabel'] = jobLabel,
        ['@coordsLabel'] = coordsLabel,
        ['@webhookLabel'] = webhookLabel
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Marker créé avec succès')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la création du marker')
        end
    end)
end)

RegisterNetEvent('exost:rdvbuilder:deleteMarker')
AddEventHandler('exost:rdvbuilder:deleteMarker', function(markerID)
    local src = source
    MySQL.Async.execute('DELETE FROM ex_RDV WHERE id = @id', {
        ['@id'] = markerID
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Marker supprimé avec succès')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la suppression du marker')
        end
    end)
end)

-- ############################################################################################################
-- ############################################################################################################
-- ############################################################################################################ 

ESX.RegisterServerCallback('exost:rdvbuilder:getMarkers', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM ex_RDV', {}, function(result)
        if result then
            cb(result)
        else
            cb({})
        end
    end)
end)

-- ############################################################################################################
-- ############################################################################################################
-- ############################################################################################################

RegisterNetEvent('exost:rdvbuilder:takeAppointment')
AddEventHandler('exost:rdvbuilder:takeAppointment', function(jobLabel, nom, prenom, numero, raison, description)
    local src = source
    MySQL.Async.fetchAll('SELECT webhookLabel FROM ex_RDV WHERE jobLabel = @jobLabel', {
        ['@jobLabel'] = jobLabel
    }, function(result)
        if result[1] then
            local webhookLabel = result[1].webhookLabel
            local embed = {
                {
                    ["color"] = 3447003,
                    ["title"] = "Nouveau Rendez-vous",
                    ["description"] = "Un nouveau rendez-vous a été pris.",
                    ["fields"] = {
                        {["name"] = "Nom", ["value"] = nom, ["inline"] = true},
                        {["name"] = "Prénom", ["value"] = prenom, ["inline"] = true},
                        {["name"] = "Numéro", ["value"] = numero, ["inline"] = true},
                        {["name"] = "Raison", ["value"] = raison, ["inline"] = true},
                        {["name"] = "Description", ["value"] = description, ["inline"] = true}
                    },
                    ["footer"] = {
                        ["text"] = "Nouveau Rendez-Vous | Exost :p"
                    },
                    ["timestamp"] = os.date("!%Y-%m-%dT%TZ")
                }
            }

            local message = {username = "Nouveau Rendez-Vous", embeds = embed}
            if Config.EmbedPing then
                message.content = "@everyone"
            end

            PerformHttpRequest(webhookLabel, function(err, text, headers) end, 'POST', json.encode(message), { ['Content-Type'] = 'application/json' })
            TriggerClientEvent('esx:showNotification', src, 'Rendez-vous pris avec succès')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la prise de rendez-vous')
        end
    end)
end)

-- ############################################################################################################
-- ############################################################################################################
-- ############################################################################################################

RegisterNetEvent('exost:rdvbuilder:callEmployee')
AddEventHandler('exost:rdvbuilder:callEmployee', function(jobLabel)
    local src = source
    local xPlayers = ESX.GetPlayers()

    for i=1, #xPlayers, 1 do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        if xPlayer.job.name == jobLabel then
            TriggerClientEvent('esx:showNotification', xPlayers[i], 'Un citoyen sonne à l\'accueil')
        end
    end

    if GetResourceState('u_dispatch') == 'started' then
        MySQL.Async.fetchAll('SELECT coordsLabel FROM ex_RDV WHERE jobLabel = @jobLabel', {
            ['@jobLabel'] = jobLabel
        }, function(result)
            local coords = nil

            if result and result[1] and result[1].coordsLabel then
                local x, y, z = tostring(result[1].coordsLabel):match("X: ([%d%.%-]+), Y: ([%d%.%-]+), Z: ([%d%.%-]+)")
                x, y, z = tonumber(x), tonumber(y), tonumber(z)
                if x and y and z then
                    coords = vector3(x, y, z)
                end
            end

            if not coords then
                coords = GetEntityCoords(GetPlayerPed(src))
            end

            exports['u_dispatch']:SendDispatchAlert(jobLabel, {
                title = '📞 Accueil - ' .. jobLabel,
                description = 'Un citoyen sonne à l\'accueil (' .. GetPlayerName(src) .. ').',
                icon = 'fas fa-phone',
                color = 'FF020100',
                coords = coords,
                author = 'Accueil'
            })
        end)
    end
end)
