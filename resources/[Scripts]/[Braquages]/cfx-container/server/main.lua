--[[

  This file is part of gunware.

  Copyright (c) gunware - All Rights Reserved

  Unauthorized using, copying, modifying and/or distributing of this file,
  via any medium is strictly prohibited. This code is confidential.

]]

ESX.RegisterServerCallback("gunware:getPoliceCount", function(source, cb)
    local xPlayers = ESX.GetExtendedPlayers("job", "police", "sheriff")
    cb(#xPlayers)
end)

RegisterNetEvent('cfx-container:server:containerSync')
AddEventHandler('cfx-container:server:containerSync', function(coords, rotation)
    TriggerClientEvent('cfx-container:client:containerSync', -1, coords, rotation)
end)

RegisterNetEvent('cfx-container:server:objectSync')
AddEventHandler('cfx-container:server:objectSync', function(e)
    TriggerClientEvent('cfx-container:client:objectSync', -1, e)
end)

RegisterNetEvent('cfx-container:server:lockSync')
AddEventHandler('cfx-container:server:lockSync', function(index)
    TriggerClientEvent('cfx-container:client:lockSync', -1, index)
end)


RegisterNetEvent('gunware:conteneur:server:take')
AddEventHandler('gunware:conteneur:server:take', function(ID)
    time = os.time()
   TriggerClientEvent("gunware:conteneur:client:take", -1, ID, time)
end)


RegisterNetEvent('gunware:conteneur:client:OpenC')
AddEventHandler('gunware:conteneur:client:OpenC', function(ID)
    source = source
    time = os.time()
    TriggerClientEvent("gunware:conteneur:client:OpenC", source, ID, time)
end)

ESX.RegisterUsableItem("drill", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    chance = math.random(Config.Chance[1], Config.Chance[2])
    if chance == 1 then
        xPlayer.removeInventoryItem("drill", 1)
        --TriggerClientEvent("gunware:conteneur:client:break", source) @TODO : add break animation
    else
        TriggerClientEvent("gunware:conteneur:client:dril", source)
    end
end)

RegisterNetEvent('gunware:giveItem')
AddEventHandler('gunware:giveItem', function(type_item, type_loot, cb_togive, data)
    src = source
    xPlayer = ESX.GetPlayerFromId(src)
    if type_item == "item" then
        if type_loot == "item" then
            local xPlayer = ESX.GetPlayerFromId(src)
            cb_togive = math.random(data.min, data.max)

            xPlayer.addInventoryItem(data.item, cb_togive)
            TriggerClientEvent('esx:showNotification', src, "Vous avez reçu "..cb_togive.." "..data.label)
        end
    else
        xPlayer.addAccountMoney(type_loot, cb_togive)
        if type_loot == "black_money" then
            TriggerClientEvent('esx:showNotification', src, "Vous avez reçu "..cb_togive.." $ d'argent sale")
        else
            TriggerClientEvent('esx:showNotification', src, "Vous avez reçu "..cb_togive.." $ d'argent sale")
        end
    end
end)

