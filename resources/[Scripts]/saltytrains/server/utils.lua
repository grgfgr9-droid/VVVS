function GetPlayerFromSource(source)
    if Config.Framework == "ESX" then
        return ESX.GetPlayerFromId(source)
    elseif Config.Framework == "QBCore" then
        return QBCore.Functions.GetPlayer(source)
    end
    return nil
end

function AddMoney(player, amount, moneyType)
    if Config.Framework == "ESX" then
        if moneyType == "cash" then
            player.addMoney(amount)
        elseif moneyType == "bank" then
            player.addAccountMoney('bank', amount)
        end
    elseif Config.Framework == "QBCore" then
        if moneyType == "cash" then
            player.Functions.AddMoney("cash", amount)
        elseif moneyType == "bank" then
            player.Functions.AddMoney("bank", amount)
        end
    end
end

function NotifyPlayer(source, message, type)
    if Config.Framework == "ESX" then
        TriggerClientEvent('esx:showNotification', source, message)
    elseif Config.Framework == "QBCore" then
        TriggerClientEvent('QBCore:Notify', source, message, type or "primary")
    end
end

function Log(message, level)
    level = level or "info"
    print(string.format("[SaltyTrains] [%s] %s", level:upper(), message))
end