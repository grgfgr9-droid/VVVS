ESX = exports["es_extended"]:getSharedObject()


RegisterServerEvent("tabac:recolte")
AddEventHandler("tabac:recolte", function(item)
    local xPlayer = ESX.GetPlayerFromId(source)
    local result = xPlayer.getInventoryItem(item).count
    if result >= 50 then
        TriggerClientEvent("esx:showNotification", source, "Vous ne pouvez pas en porter d'avantage")
    else
        xPlayer.addInventoryItem(item, 1)
        TriggerClientEvent("esx:showNotification", source, "Récolte en cours...")
    end
end)

RegisterServerEvent("tabac:traitement")
AddEventHandler("tabac:traitement", function(item, xitem)
    local xPlayer = ESX.GetPlayerFromId(source)
    local result = xPlayer.getInventoryItem(item).count
    local xresult = xPlayer.getInventoryItem(xitem).count
    if xresult > 50 then
        TriggerClientEvent("esx:showNotification", source, "Vous ne pouvez pas en porter d'avantage")
    elseif result < 5 then
        TriggerClientEvent("esx:showNotification", source, "Vous n'avez plus assez de ~b~"..item.."~s~ pour traiter")
    else
        xPlayer.removeInventoryItem(item, 5)
        xPlayer.addInventoryItem(xitem, 1)
    end
end)

RegisterServerEvent("tabac:vente")
AddEventHandler("tabac:vente", function(item)
    local xPlayer = ESX.GetPlayerFromId(source)
    local money = math.random(120, 200)
    local result = xPlayer.getInventoryItem(item).count
    if result > 0 then
        xPlayer.removeInventoryItem(item, 1)
        local societyAccount = nil
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_tabac', function(account)
            societyAccount = account
            end)
        if societyAccount ~= nil then
            societyAccount.addMoney(money)
            TriggerClientEvent('esx:showNotification', source, ('votre société a gagné ~g~$') .. money)
        end
    end
end)