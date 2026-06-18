local ESX = exports['es_extended']:getSharedObject()
local OxInventory = exports.ox_inventory

-- Register Stash
Citizen.CreateThread(function()
    if Config.MeatChest.enabled then
        local stash = {
            id = Config.MeatChest.stashId,
            label = Config.MeatChest.stashLabel,
            slots = Config.MeatChest.stashSlots,
            weight = Config.MeatChest.stashMaxWeight,
            owner = false -- Shared stash
        }
        -- Register stash via ox_inventory
        OxInventory:RegisterStash(stash.id, stash.label, stash.slots, stash.weight, stash.owner)
        print('[fb_burgershot] Stash ' .. stash.id .. ' registered.')
    end
end)

RegisterNetEvent('fb_burgershot:openStash')
AddEventHandler('fb_burgershot:openStash', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if Config.MeatChest.jobWhitelist and #Config.MeatChest.jobWhitelist > 0 then
        local hasJob = false
        for _, job in ipairs(Config.MeatChest.jobWhitelist) do
            if xPlayer.job.name == job then
                hasJob = true
                break
            end
        end
        if not hasJob then
            TriggerClientEvent('esx:showNotification', source, "Vous n'avez pas accès à ce coffre.")
            return
        end
    end
    
    -- Open the stash
    OxInventory:forceOpenInventory(source, 'stash', Config.MeatChest.stashId)
end)

-- Process Cooking (Fries/Meat)
RegisterNetEvent('fb_burgershot:processItem')
AddEventHandler('fb_burgershot:processItem', function(type)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if type == 'fries' then
        if xPlayer.getInventoryItem(Config.Items.raw_fries).count > 0 then
            xPlayer.removeInventoryItem(Config.Items.raw_fries, 1)
            xPlayer.addInventoryItem(Config.Items.cooked_fries, 1)
            TriggerClientEvent('esx:showNotification', source, "Frites cuites !")
        else
            TriggerClientEvent('esx:showNotification', source, "Pas assez de patates !")
        end
    elseif type == 'patty' then
        if xPlayer.getInventoryItem(Config.Items.raw_patty).count > 0 then
            xPlayer.removeInventoryItem(Config.Items.raw_patty, 1)
            xPlayer.addInventoryItem(Config.Items.cooked_patty, 1)
            TriggerClientEvent('esx:showNotification', source, "Steak cuit !")
            TriggerClientEvent('InteractSound_CL:PlayOnOne', src, 'steak', 0.2)
        else
            TriggerClientEvent('esx:showNotification', source, "Pas de viande crue !")
        end
    elseif type == 'burger' then
        -- Check ingredients
        local hasBun = xPlayer.getInventoryItem(Config.Items.bun).count >= 1
        local hasPatty = xPlayer.getInventoryItem(Config.Items.cooked_patty).count >= 1
        local hasCheese = xPlayer.getInventoryItem(Config.Items.cheese).count >= 1
        local hasLettuce = xPlayer.getInventoryItem(Config.Items.lettuce).count >= 1
        local hasTomato = xPlayer.getInventoryItem(Config.Items.tomato).count >= 1
        
        if hasBun and hasPatty and hasCheese and hasLettuce and hasTomato then
            xPlayer.removeInventoryItem(Config.Items.bun, 1)
            xPlayer.removeInventoryItem(Config.Items.cooked_patty, 1)
            xPlayer.removeInventoryItem(Config.Items.cheese, 1)
            xPlayer.removeInventoryItem(Config.Items.lettuce, 1)
            xPlayer.removeInventoryItem(Config.Items.tomato, 1)
            
            xPlayer.addInventoryItem(Config.Items.burger, 1)
            TriggerClientEvent('esx:showNotification', source, "Burger assemblé !")
        else
            TriggerClientEvent('esx:showNotification', source, "Il manque des ingrédients !")
        end
    end
end)

-- Give Ingredients (Fridge)
RegisterNetEvent('fb_burgershot:getIngredient')
AddEventHandler('fb_burgershot:getIngredient', function(item, count)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    -- Add security check for job if needed
    xPlayer.addInventoryItem(item, count or 1)
end)
