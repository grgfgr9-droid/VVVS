ESX = exports["es_extended"]:getSharedObject()

-- Mission 

RegisterNetEvent("taxi:FinishMission")
AddEventHandler("taxi:FinishMission", function(bonus)
    local xPlayer = ESX.GetPlayerFromId(source)

    local gain = math.random(70,150)
    xPlayer.addMoney(gain)

    TriggerEvent('esx_addonaccount:getSharedAccount', 'society_taxi', function(account)
        if account ~= nil then
            societyAccount = account
            societyAccount.addMoney(gain * 2)
        end
    end)

    TriggerClientEvent("esx:showNotification", source, "Vous avez terminé votre mission.\nGain: ~g~"..gain.."~s~$\nGain entreprise: ~g~".. tostring(gain * 2) .."~s~$", "CHAR_FLOYD", 5000, "danger")
end)
