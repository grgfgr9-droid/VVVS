ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('Exost:server:CallPolice')
AddEventHandler('Exost:server:CallPolice', function(coords)
    local xPlayers = ESX.GetExtendedPlayers('job', 'police')
    for _, xPlayer in ipairs(xPlayers) do
        TriggerClientEvent('esx:showNotification', xPlayer.source, 'Une vente de drogue à eu lieu ! Un point est sur votre GPS.')
        TriggerClientEvent("Exost:client:CreatePoliceBlip", xPlayer.source, coords)        
    end
end)

RegisterNetEvent('Exost:server:RemoveDrugItem')
AddEventHandler('Exost:server:RemoveDrugItem', function(selectedItem)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType == 'Illégal' then
            exports.ox_inventory:RemoveItem(src, selectedItem, 1)
        else
            TriggerClientEvent('esx:showNotification', src, 'Votre groupe ne peut pas vendre de drogue.')
        end
    end)
end)

RegisterNetEvent('Exost:server:AddDrugMoney')
AddEventHandler('Exost:server:AddDrugMoney', function(amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType == 'Illégal' then
            exports.ox_inventory:AddItem(src, 'money', amount)
        else
            TriggerClientEvent('esx:showNotification', src, 'Votre groupe ne peut pas vendre de drogue.')
        end
    end)
end)

RegisterServerEvent("Exost:server:AddZoneProfit")
AddEventHandler("Exost:server:AddZoneProfit", function(zoneId, amount)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    if zoneId and amount > 0 then
        MySQL.Async.fetchAll('SELECT g.id, g.group_type FROM ex_Groups g JOIN ex_GroupsPlayer gp ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            if result[1] then
                local groupId = result[1].id
                local groupType = result[1].group_type
                if groupType ~= 'Illégal' then
                    TriggerClientEvent('esx:showNotification', src, 'Seuls les groupes illégaux profitent des zones.')
                    return
                end
                MySQL.Async.fetchAll('SELECT Benefice FROM ex_Groups WHERE id = @groupId', {
                    ['@groupId'] = groupId
                }, function(groupResult)
                    if groupResult[1] then
                        local beneficeData = json.decode(groupResult[1].Benefice or "{}")

                        beneficeData[tostring(zoneId)] = (beneficeData[tostring(zoneId)] or 0) + amount

                        MySQL.Async.execute('UPDATE ex_Groups SET Benefice = @benefice WHERE id = @groupId', {
                            ['@benefice'] = json.encode(beneficeData),
                            ['@groupId'] = groupId
                        })

                    end
                end)
            end
        end)
    end
end)
