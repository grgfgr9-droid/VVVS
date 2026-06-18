ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('Exost:server:SaveCapturedZone')
AddEventHandler('Exost:server:SaveCapturedZone', function(zoneName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local playerIdentifier = xPlayer.identifier

    MySQL.Async.fetchAll([[SELECT g.name AS groupName, g.group_type AS groupType FROM ex_GroupsPlayer gp 
                            JOIN ex_Groups g ON gp.group_id = g.id 
                            WHERE gp.identifier = @identifier]], {
        ['@identifier'] = playerIdentifier
    }, function(result)
        if result and result[1] then
            local groupName = result[1].groupName
            local groupType = result[1].groupType
            if groupType == 'Illégal' then
                MySQL.Async.execute([[UPDATE ex_Zones SET owned = @owner WHERE name = @zoneName]], {
                    ['@owner'] = groupName,
                    ['@zoneName'] = zoneName
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, 'Votre groupe a capturé la zone: ' .. zoneName)
                    else
                        TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la capture de la zone')
                    end
                end)
            else
                TriggerClientEvent('esx:showNotification', src, 'Seuls les groupes illégaux peuvent capturer des zones')
            end
        else
            TriggerClientEvent('esx:showNotification', src, 'Vous devez appartenir à un groupe pour capturer une zone')
        end
    end)
end)