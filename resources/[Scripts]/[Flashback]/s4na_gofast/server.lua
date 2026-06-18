ESX = exports[Config.Framework]:getSharedObject()

RegisterNetEvent("s4na_gofast:coffreitem")
AddEventHandler("s4na_gofast:coffreitem", function(plate, level)
    if level == "facile" then
        exports.ox_inventory:AddItem("trunk"..plate, Config.Item.facile.name, Config.Item.facile.count)
    elseif level == "moyen" then
        exports.ox_inventory:AddItem("trunk"..plate, Config.Item.moyen.name, Config.Item.moyen.count)
    elseif level == "difficile" then
        exports.ox_inventory:AddItem("trunk"..plate, Config.Item.difficile.name, Config.Item.difficile.count)
    end
end)

RegisterNetEvent('s4na_gofast:deliver')
AddEventHandler('s4na_gofast:deliver', function(plate, level, itemName, reward, timer, malus)
    local src = source 
    local trunkInventory = "trunk"..plate
    local countNeeded, rewardAmount

    if level == "facile" then
        countNeeded = Config.Item.facile.count
        rewardAmount = Config.Livraison.facile.reward
    elseif level == "moyen" then
        countNeeded = Config.Item.moyen.count
        rewardAmount = Config.Livraison.moyen.reward
    elseif level == "difficile" then
        countNeeded = Config.Item.difficile.count
        rewardAmount = Config.Livraison.difficile.reward
    else
        return
    end

    local currentCount = exports.ox_inventory:GetItemCount(trunkInventory, itemName)
    malus = malus or 0
    local ArgentAjout = math.ceil(rewardAmount * (1 - (malus / 100)))

    if currentCount >= countNeeded then
        local retrait = exports.ox_inventory:RemoveItem(trunkInventory, itemName, countNeeded)
        if retrait then
            exports.ox_inventory:AddItem(trunkInventory, Config.ArgentItem, ArgentAjout)
            TriggerClientEvent('s4na_gofast:rprogress', src, level)
            Citizen.Wait(timer)
            TriggerClientEvent('esx:showNotification', src, "~g~Livraison réussie, argent ajouté dans le coffre.", 7000)
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Erreur lors du retrait des items.")
        end
    else
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas les objets nécessaires dans le coffre.")
    end
end)