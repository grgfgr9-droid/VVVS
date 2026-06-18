ESX = exports['es_extended']:getSharedObject()
local lastRobbery = 0
local vaultOpen = false
local gateOpen = false

ESX.RegisterServerCallback('fb_pacificheist:getBankState', function(source, cb)
    local cops = ESX.GetExtendedPlayers('job', 'police')
    local timeSince = (os.time() - lastRobbery) / 60
    
    cb({
        cops = #cops,
        cooldown = timeSince < Config.Cooldown,
        remainingCooldown = math.ceil(Config.Cooldown - timeSince),
        vaultOpen = vaultOpen,
        gateOpen = gateOpen
    })
end)

RegisterNetEvent('fb_pacificheist:setDoorState', function(door, state)
    local source = source
    if door == 'gate' then
        gateOpen = state
    elseif door == 'vault' then
        vaultOpen = state
    end
    
    if state == true then
        lastRobbery = os.time()
    end
    
    TriggerClientEvent('fb_pacificheist:updateDoorState', -1, door, state)
end)

RegisterNetEvent('fb_pacificheist:notifyPolice', function()
    local xPlayers = ESX.GetExtendedPlayers('job', 'police')
    for _, xPlayer in pairs(xPlayers) do
        TriggerClientEvent('esx:showAdvancedNotification', xPlayer.source, 
            Config.Police.Notification.title, 
            Config.Police.Notification.subject, 
            Config.Police.Notification.msg, 
            'CHAR_CALL911', 1)
        
        local bankPos = Config.Bank.Entrance
        TriggerClientEvent('fb_pacificheist:setPoliceBlip', xPlayer.source, bankPos)
    end
end)

RegisterNetEvent('fb_pacificheist:reward', function(type)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local reward = Config.Rewards[type]
    if reward then
        local amount = math.random(reward.min, reward.max)
        if type == 'money' then
            xPlayer.addAccountMoney(reward.account or 'black_money', amount)
            xPlayer.showNotification('Vous avez rcupr ~g~' .. amount .. '$')
        elseif reward.item then
            if xPlayer.canCarryItem(reward.item, amount) then
                xPlayer.addInventoryItem(reward.item, amount)
                xPlayer.showNotification('Vous avez rcupr ' .. amount .. 'x ' .. ESX.GetItemLabel(reward.item))
            else
                xPlayer.showNotification('~r~Vous n\'avez pas assez de place !')
            end
        end
    end
end)

RegisterNetEvent('fb_pacificheist:giveLaptop', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local item = Config.Items.Laptop
    if xPlayer.canCarryItem(item, 1) then
        xPlayer.addInventoryItem(item, 1)
        xPlayer.showNotification('Vous avez récupéré un ~b~ordinateur de piratage~s~')
    else
        xPlayer.showNotification('~r~Vous n\'avez pas assez de place !')
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000)
        if (os.time() - lastRobbery) > (Config.Cooldown * 60) and (vaultOpen or gateOpen) then
            vaultOpen = false
            gateOpen = false
            TriggerClientEvent('fb_pacificheist:resetBank', -1)
            print('[FB_PACIFICHEIST] Bank reset automatically')
        end
    end
end)
