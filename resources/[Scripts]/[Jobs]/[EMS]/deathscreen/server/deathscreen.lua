ESX = exports["es_extended"]:getSharedObject()

local DeadPlayers = {}


local function SendToDiscord(webhook, title, message, color)
    if not Config.Logs.enabled or not webhook then return end
    
    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color,
            ["footer"] = {
                ["text"] = "Logs - " .. os.date("%d/%m/%Y %H:%M:%S")
            }
        }
    }

    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({
        username = "Système de mort",
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

ESX.RegisterServerCallback('death:getDeathStatus', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end
    
    MySQL.Async.fetchScalar('SELECT is_dead FROM users WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(isDead)
        cb(isDead == 1)
    end)
end)

RegisterServerEvent('death:playerDied')
AddEventHandler('death:playerDied', function(reason, coords)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    DeadPlayers[src] = coords
    MySQL.Async.execute('UPDATE users SET is_dead = 1 WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    })
    
    if Config.Logs.enabled then
        local logMessage = string.format("Joueur: %s [%s]\nRaison: %s\nPosition: vector3(%.2f, %.2f, %.2f)",
            xPlayer.getName(), xPlayer.identifier,
            Config.DeathReasons[reason] or "Inconnue",
            coords.x, coords.y, coords.z
        )
        
        SendToDiscord(
            Config.Logs.webhooks.death,
            "☠️ Joueur mort",
            logMessage,
            Config.Logs.colors.death
        )
    end
end)

RegisterServerEvent('death:playerRevived')
AddEventHandler('death:playerRevived', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    DeadPlayers[src] = nil
    MySQL.Async.execute('UPDATE users SET is_dead = 0 WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    })
end)

function GetPlayerByUID(uid)
    local players = ESX.GetPlayers()
    for _, playerId in ipairs(players) do
        local player = ESX.GetPlayerFromId(playerId)
        if player then
            MySQL.Async.fetchScalar('SELECT uid FROM users WHERE identifier = @identifier', {
                ['@identifier'] = player.identifier
            }, function(playerUID)
                if playerUID == uid then
                    return player
                end
            end)
        end
    end
    return nil
end

ESX.RegisterCommand('revive', 'admin', function(xPlayer, args, showError)

    if not xPlayer then
        return print('[^1ERROR^7] The xPlayer value is nil')
    end

    local targetPlayer

    if args.id then
        -- Revive par ID du joueur
        targetPlayer = ESX.GetPlayerFromId(tonumber(args.id))

        if not targetPlayer then
            showError('Joueur non connecté')
            return
        end

        TriggerClientEvent('death:revivePlayer', targetPlayer.source, false)
        xPlayer.showNotification(('Vous avez réanimé %s'):format(targetPlayer.getName()))

        if Config.Logs.enabled then
            local logMessage = string.format("Admin: %s [%s]\nJoueur réanimé: %s [ID: %s]",
                xPlayer.getName(), xPlayer.identifier,
                targetPlayer.getName(), args.id
            )
            SendToDiscord(
                Config.Logs.webhooks.revive,
                "🔄 Revive effectué",
                logMessage,
                Config.Logs.colors.revive
            )
        end

    else
        -- Si pas d'ID => revive soi-même
        TriggerClientEvent('death:revivePlayer', xPlayer.source, false)
        xPlayer.showNotification(('Vous vous êtes réanimé'))
    end

end, false, {
    help = 'Réanimer un joueur avec son ID en jeu',
    validate = false,
    arguments = {
        {name = 'id', help = 'ID du joueur (optionnel)', type = 'number', validate = false}
    }
})

RegisterServerEvent('death:requestEMS')
AddEventHandler('death:requestEMS', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local emsOnline = false
    local xPlayers = ESX.GetPlayers()
    
    for i=1, #xPlayers do
        local xTarget = ESX.GetPlayerFromId(xPlayers[i])
        if xTarget.job.name == Config.Settings.EMSJob then
            emsOnline = true
            
            TriggerClientEvent('esx:showAdvancedNotification', xTarget.source,
                'Centrale EMS',
                'Appel d\'urgence',
                string.format('Raison: %s\nPatient: %s', Config.DeathReasons[data.reason] or "Inconnue", xPlayer.getName()),
                'CHAR_CALL911',
                1
            )
            
            TriggerClientEvent('death:setWaypoint', xTarget.source, data.coords)
        end
    end
    
    TriggerClientEvent('esx:showNotification', src, emsOnline and 'Les EMS ont été notifiés de votre situation.' or 'Aucun EMS en service actuellement.')
    
    if Config.Logs.enabled then
        local logMessage = string.format("Patient: %s [%s]\nRaison: %s\nEMS en service: %s\nPosition: vector3(%.2f, %.2f, %.2f)",
            xPlayer.getName(), xPlayer.identifier,
            Config.DeathReasons[data.reason] or "Inconnue",
            emsOnline and "Oui" or "Non",
            data.coords.x, data.coords.y, data.coords.z
        )
        
        SendToDiscord(
            Config.Logs.webhooks.emsCall,
            "🚑 Appel EMS",
            logMessage,
            Config.Logs.colors.emsCall
        )
    end
end)

RegisterServerEvent('death:acceptCall')
AddEventHandler('death:acceptCall', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local tPlayer = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not tPlayer then return end
    if xPlayer.job.name ~= Config.Settings.EMSJob then return end
    
    TriggerClientEvent('death:doctorNotification', tPlayer.source, 'Un médecin est en route')
end)

RegisterServerEvent('death:timerEnded')
AddEventHandler('death:timerEnded', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    TriggerClientEvent('death:revivePlayer', src, true)
end)

RegisterServerEvent('death:sendDetails')
AddEventHandler('death:sendDetails', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if data and data.coords then
        DeadPlayers[src] = data.coords
    end
    -- Notifier tous les EMS en service avec les détails
    local xPlayers = ESX.GetPlayers()
    for i = 1, #xPlayers do
        local xTarget = ESX.GetPlayerFromId(xPlayers[i])
        if xTarget and xTarget.job and xTarget.job.name == Config.Settings.EMSJob then
            TriggerClientEvent('esx:showAdvancedNotification', xTarget.source,
                'Centrale EMS',
                'Informations patient',
                string.format('Patient: %s\nDétails: %s', xPlayer.getName(), tostring(data.details or 'Aucun détail')),
                'CHAR_CALL911',
                1
            )
            if data.coords then
                TriggerClientEvent('death:setWaypoint', xTarget.source, data.coords)
            end
        end
    end

    -- Accusé de réception pour le joueur
    TriggerClientEvent('esx:showNotification', src, 'Vos détails ont été envoyés aux EMS.')

    -- Logs Discord
    if Config.Logs.enabled then
        local message = string.format('Patient: %s [%s]\nDétails: %s\nPosition: vector3(%.2f, %.2f, %.2f)',
            xPlayer.getName(), xPlayer.identifier,
            tostring(data.details or 'Aucun détail'),
            data.coords and data.coords.x or 0.0,
            data.coords and data.coords.y or 0.0,
            data.coords and data.coords.z or 0.0
        )
        SendToDiscord(
            Config.Logs.webhooks.emsCall,
            '📝 Détails patient (EMS)',
            message,
            Config.Logs.colors.emsCall
        )
    end
end)

ESX.RegisterCommand('acceptems', 'user', function(xPlayer, args, showError)
    if not xPlayer then return end
    if not xPlayer.job or xPlayer.job.name ~= Config.Settings.EMSJob then
        return showError(Config.Messages.NoPermission)
    end

    local targetId = args.id
    if not targetId then
        return showError('Usage: /acceptems [playerId]')
    end

    local tPlayer = ESX.GetPlayerFromId(targetId)
    if not tPlayer then
        return showError(Config.Messages.InvalidTarget)
    end

    -- Confirmer au patient
    TriggerClientEvent('death:doctorNotification', tPlayer.source, 'Un médecin est en route')

    -- Placer un waypoint si on a la position stockée
    local coords = DeadPlayers[targetId]
    if coords then
        TriggerClientEvent('death:setWaypoint', xPlayer.source, coords)
        xPlayer.showNotification('Vous avez accepté l\'appel. Un waypoint a été placé vers le patient.')
    else
        xPlayer.showNotification('Vous avez accepté l\'appel, mais aucune position n\'est disponible. Demandez des détails au patient.')
    end

    -- Logs Discord
    if Config.Logs.enabled then
        local message = string.format('EMS: %s [%s]\nPatient: %s [%s]',
            xPlayer.getName(), xPlayer.identifier,
            tPlayer.getName(), tPlayer.identifier
        )
        SendToDiscord(
            Config.Logs.webhooks.emsCall,
            '✅ Appel EMS accepté',
            message,
            Config.Logs.colors.emsCall
        )
    end
end, false, { help = 'Accepter un appel EMS vers un joueur', validate = false, arguments = {
    { name = 'id', help = 'ID du joueur', type = 'number', validate = false }
}})