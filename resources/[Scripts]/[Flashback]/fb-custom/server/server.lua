ESX = exports["es_extended"]:getSharedObject()


-- Débit sur le compte société du job du joueur
RegisterNetEvent('fb-custom:payWithSociety', function(price)
    local xPlayer = ESX.GetPlayerFromId(source)
    local amount = tonumber(price) or 0
    if not xPlayer or amount <= 0 then
        TriggerClientEvent('fb-custom:paymentResult', source, false, 'Montant invalide')
        return
    end

    local jobName = xPlayer.job and xPlayer.job.name or nil
    if not jobName then
        TriggerClientEvent('fb-custom:paymentResult', source, false, 'Job introuvable')
        return
    end

    -- Verrou: uniquement le job 'mechanic' est autorisé
    if jobName ~= 'mechanic' then
        TriggerClientEvent('fb-custom:notify', source, 'Accès refusé: réservé au job mechanic')
        TriggerClientEvent('fb-custom:paymentResult', source, false, 'Job non autorisé')
        return
    end

    -- Compte société forcé: society_mechanic
    local societyAccountName = 'society_mechanic'

    TriggerEvent('esx_addonaccount:getSharedAccount', societyAccountName, function(account)
        if account then
            if account.money >= amount then
                account.removeMoney(amount)
                TriggerClientEvent('fb-custom:notify', source, ('Entreprise (mechanic) débitée de $%s'):format(amount))
                TriggerClientEvent('fb-custom:paymentResult', source, true)
            else
                TriggerClientEvent('fb-custom:notify', source, 'Fonds entreprise insuffisants (mechanic)')
                TriggerClientEvent('fb-custom:paymentResult', source, false, 'Fonds insuffisants')
            end
        else
            TriggerClientEvent('fb-custom:notify', source, ("Compte société introuvable: %s"):format(societyAccountName))
            TriggerClientEvent('fb-custom:paymentResult', source, false, 'Compte introuvable')
        end
    end)
end)