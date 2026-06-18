ESX = exports['es_extended']:getSharedObject()

RegisterServerEvent('nz:lockpick:removeItem', function() 
    exports.ox_inventory:RemoveItem(source, 'lockpick', 1) 
end)

RegisterNetEvent('tyno:alertCarjackingAttempt')
AddEventHandler('tyno:alertCarjackingAttempt', function(coords)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Notifier tous les joueurs policiers
    for _, playerId in ipairs(ESX.GetPlayers()) do
        local xTarget = ESX.GetPlayerFromId(playerId)
        if xTarget and xTarget.job and xTarget.job.name == 'police' then
            TriggerClientEvent('tyno:carjackingAlert', playerId, coords)
        end
    end
end)