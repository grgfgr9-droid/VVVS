ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('ex_digitalID:getRPInfo')
AddEventHandler('ex_digitalID:getRPInfo', function(target)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(target)

    if xPlayer then
        local firstname = xPlayer.get('firstName') or "Inconnu"
        local lastname = xPlayer.get('lastName') or "Inconnu"
        if math.random() < Config.MarkerFalsePositiveChance then
            firstname = Config.FalseFirstNames[math.random(#Config.FalseFirstNames)]
            lastname = Config.FalseLastNames[math.random(#Config.FalseLastNames)]
        end
        TriggerClientEvent('esx:showNotification', src, '~y~<b>Identité</b>\n~y~Nom : ~w~' .. firstname .. '\n~y~Prénom : ~w~' .. lastname)
    else
        TriggerClientEvent('esx:showNotification', src, '~y~<b>Identité</b>\n~y~Nom : ~w~Inconnu\n~y~Prénom : ~w~Inconnu')
    end
end)