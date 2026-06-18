RegisterServerEvent("qb-casino:server:GoldSell")
AddEventHandler("qb-casino:server:GoldSell", function()
    local src = source
    local price = Config.casinoChipPrice
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end

    local xItem = xPlayer.getInventoryItem("casino_goldchip")
    
    if xItem and xItem.count > 0 then
        local quantity = xItem.count
        local totalPrice = price * quantity
        
        xPlayer.removeInventoryItem("casino_goldchip", quantity)
        
        if Config.payment == "bank" then
            xPlayer.addAccountMoney('bank', totalPrice)
        else
            xPlayer.addMoney(totalPrice)
        end
        
        TriggerClientEvent('esx:showNotification', src, "Vous avez vendu "..quantity.." jetons dorés pour $"..totalPrice)
            -- Log can be added here if needed
            TriggerClientEvent("doj:casinoChipMenu", src)
        else
            TriggerClientEvent('esx:showNotification', src, "Vous n'avez pas de jetons dorés...") 
            TriggerClientEvent("doj:casinoChipMenu", src)
        end
end)

RegisterServerEvent("casino:server:SellZetony")
AddEventHandler("casino:server:SellZetony", function()
    local src = source
    local price = 20
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end

    local xItem = xPlayer.getInventoryItem("zetony")
    
    if xItem and xItem.count > 0 then
        local quantity = xItem.count
        local totalPrice = price * quantity
        
        xPlayer.removeInventoryItem("zetony", quantity)
        
        if Config.payment == "bank" then
            xPlayer.addAccountMoney('bank', totalPrice)
        else
            if GetResourceState('ox_inventory') == 'started' then
                if exports.ox_inventory:AddItem(src, 'money', totalPrice) then
                     -- Success
                else
                     xPlayer.addMoney(totalPrice) -- Fallback
                end
            else
                xPlayer.addMoney(totalPrice)
            end
        end
        
        TriggerClientEvent('esx:showNotification', src, "Vous avez vendu "..quantity.." zetony pour $"..totalPrice)
        TriggerClientEvent("doj:casinoChipMenu", src)
    else
        TriggerClientEvent('esx:showNotification', src, "Vous n'avez pas de zetony...") 
        TriggerClientEvent("doj:casinoChipMenu", src)
    end
end)


RegisterNetEvent("doj:server:purchaseMembership", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local hasItem = xPlayer.getInventoryItem('casino_member').count > 0
    
    if hasItem then
        TriggerClientEvent('doj:casinoMembershipMenu', src)
        TriggerClientEvent('esx:showNotification', src, 'You already have a Membership')
    else
        local price = Config.casinoMemberPrice
        local canPay = false
        
        if xPlayer.getMoney() >= price then
            xPlayer.removeMoney(price)
            canPay = true
        end

        if canPay then
            xPlayer.addInventoryItem('casino_member', 1)
            TriggerClientEvent('doj:casinoMembershipMenu', src)
            TriggerClientEvent('esx:showNotification', src, 'Vous avez acheté une Adhésion pour $'..price)
            
            exports['fb_bankv2']:AddSocietyMoney('casino', price, "Achat Adhésion", function(success) end)
        else
             TriggerClientEvent('esx:showNotification', src, 'Pas assez d\'argent')
        end
    end
end)

RegisterNetEvent("doj:server:purchaseVIPMembership", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local hasItem = xPlayer.getInventoryItem('casino_vip').count > 0
    
    if hasItem then
        TriggerClientEvent('doj:casinoMembershipMenu', src)
        TriggerClientEvent('esx:showNotification', src, 'Vous avez déjà une adhésion VIP')
    else
        local price = Config.casinoVIPPrice
        local canPay = false
        
        if xPlayer.getMoney() >= price then
            xPlayer.removeMoney(price)
            canPay = true
        elseif xPlayer.getAccount('bank').money >= price then
            xPlayer.removeAccountMoney('bank', price)
            canPay = true
        end

        if canPay then
            xPlayer.addInventoryItem('casino_vip', 1)
            TriggerClientEvent('doj:casinoMembershipMenu', src)
            TriggerClientEvent('esx:showNotification', src, 'Vous avez acheté une adhésion VIP pour $'..price)
            
            exports['fb_bankv2']:AddSocietyMoney('casino', price, "Achat VIP", function(success) end)
        else
             TriggerClientEvent('esx:showNotification', src, 'Pas assez d\'argent')
        end
    end 
end)


ESX.RegisterServerCallback('doj:server:HasCasinoMembership', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end

    local item = xPlayer.getInventoryItem("casino_member")

    if item and item.count > 0 then 
        cb(true)
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('doj:server:HasVIPMembership', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end

    local item = xPlayer.getInventoryItem("casino_vip")

    if item and item.count > 0 then 
        cb(true)
    else
        cb(false)
    end
end)

RegisterServerEvent('casino:server:buyItem')
AddEventHandler('casino:server:buyItem', function(itemName, amount, price)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if amount <= 0 then
        TriggerClientEvent('esx:showNotification', _source, 'Montant invalide')
        return
    end

    local totalPrice = price * amount
    
    if xPlayer.getMoney() >= totalPrice then
        if GetResourceState('ox_inventory') == 'started' then
             if exports.ox_inventory:RemoveItem(_source, 'money', totalPrice) then
                 xPlayer.addInventoryItem(itemName, amount)
                 TriggerClientEvent('esx:showNotification', _source, 'Vous avez acheté ' .. amount .. ' ' .. itemName .. ' pour $' .. totalPrice)
                 exports['fb_bankv2']:AddSocietyMoney('casino', totalPrice, "Achat Item Casino", function(success) end)
             else
                 TriggerClientEvent('esx:showNotification', _source, 'Pas assez d\'argent (OX)')
             end
        else
            xPlayer.removeMoney(totalPrice)
            xPlayer.addInventoryItem(itemName, amount)
            TriggerClientEvent('esx:showNotification', _source, 'Vous avez acheté ' .. amount .. ' ' .. itemName .. ' pour $' .. totalPrice)
             exports['fb_bankv2']:AddSocietyMoney('casino', totalPrice, "Achat Item Casino", function(success) end)
         end
     else
        TriggerClientEvent('esx:showNotification', _source, 'Pas assez d\'argent en liquide')
    end
end)
