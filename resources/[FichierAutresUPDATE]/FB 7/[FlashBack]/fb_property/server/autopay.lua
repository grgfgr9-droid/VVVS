ESX = exports['es_extended']:getSharedObject()

function ProcessPayments()
    local owners = {}
    print("Début du processus de paiement")

    MySQL.Async.fetchAll('SELECT id, owner, price FROM ex_Properties WHERE owned = 0', {}, function(results)
        for _, result in ipairs(results) do
            table.insert(owners, {id = result.id, owner = result.owner, price = result.price})
        end

        for _, ownerData in ipairs(owners) do
            local propertyId = ownerData.id
            local owner = ownerData.owner
            local price = ownerData.price

            if owner then
                MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE owner = @owner ORDER BY balance DESC', {
                    ['@owner'] = owner
                }, function(accounts)
                    if #accounts > 0 then
                        local account = accounts[1]
                        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @price WHERE id = @id', {
                            ['@price'] = price,
                            ['@id'] = account.id
                        }, function(rowsChanged)
                            if rowsChanged > 0 then
                                local xPlayer = ESX.GetPlayerFromIdentifier(owner)
                                if xPlayer then
                                    TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous avez été ~r~facturé~w~ de ~r~" .. price .. "$~w~ pour votre propriété.")
                                    oldBalance = account.balance
                                end
                                SendDiscordLog("Paiement Propriété", "Compte bancaire mis à jour. \n**License : **" .. owner .. "\n**Infos RP : **" .. (ESX.GetPlayerFromIdentifier(owner).getName()) .. "\n**Ancienne Balance : **" .. oldBalance .. "$\n**Nouvelle Balance : **" .. account.balance - price .. "$", 3066993) -- Color: Green
                            else
                                SendDiscordLog("Erreur Propriété", "Erreur lors de la mise à jour du compte bancaire pour le propriétaire : " .. owner, 15158332) -- Color: Red
                            end
                        end)
                    else
                        MySQL.Async.execute('UPDATE ex_Properties SET `lock` = 1 WHERE id = @id', {
                            ['@id'] = propertyId
                        }, function(rowsChanged)
                            if rowsChanged > 0 then
                                SendDiscordLog("Verouillage Propriété", "Propriété verrouillée pour le propriétaire : " .. owner, 15158332) -- Color: Red
                            else
                                SendDiscordLog("Erreur Propriété", "Erreur lors de la mise à jour de la propriété pour le propriétaire : " .. owner, 15158332) -- Color: Red
                            end
                        end)
                    end
                end)
            else
                SendDiscordLog("Erreur Propriété", "Propriétaire non défini pour la propriété ID : " .. propertyId .. '. Paiement non effectué.', 15158332) -- Color: Red
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        local heure = os.date("*t").hour
        local minute = os.date("*t").min

        if heure == Config.PayHour and minute == Config.PayMinute then
            ProcessPayments()
        else
            Citizen.Wait(60000)
        end
    end
end)

RegisterNetEvent('sn_Property:forcePay')
AddEventHandler('sn_Property:forcePay', function()
    ProcessPayments()
end)

RegisterCommand(Config.AutopayCommandName, function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() ~= Config.AdminGroup then
        return
    end
    TriggerEvent('sn_Property:forcePay')
end, false)