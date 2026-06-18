local Robberies = {}
local RobberyFile = "robberies.json"

-- Load Robberies
Citizen.CreateThread(function()
    local fileContent = LoadResourceFile(GetCurrentResourceName(), RobberyFile)
    if fileContent then
        Robberies = json.decode(fileContent) or {}
    else
        Robberies = {}
        SaveResourceFile(GetCurrentResourceName(), RobberyFile, json.encode(Robberies), -1)
    end
end)

local function SaveRobberies()
    SaveResourceFile(GetCurrentResourceName(), RobberyFile, json.encode(Robberies), -1)
    TriggerClientEvent('fb_f5:syncRobberies', -1, Robberies)
end

RegisterNetEvent('fb_f5:createRobbery')
AddEventHandler('fb_f5:createRobbery', function(data)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Permission check (simple check for now, can be improved)
    if xPlayer.getGroup() == 'user' then 
        print("Unauthorized robbery creation attempt by " .. xPlayer.identifier)
        return 
    end

    local id = #Robberies + 1
    data.id = id
    table.insert(Robberies, data)
    SaveRobberies()
    TriggerClientEvent('esx:showNotification', source, "~g~Braquage créé avec succès (ID: " .. id .. ")")
end)

RegisterNetEvent('fb_f5:deleteRobbery')
AddEventHandler('fb_f5:deleteRobbery', function(id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or xPlayer.getGroup() == 'user' then return end

    for i, robbery in ipairs(Robberies) do
        if robbery.id == id then
            table.remove(Robberies, i)
            break
        end
    end
    SaveRobberies()
    TriggerClientEvent('esx:showNotification', source, "~r~Braquage supprimé")
end)

RegisterNetEvent('fb_f5:requestRobberies')
AddEventHandler('fb_f5:requestRobberies', function()
    TriggerClientEvent('fb_f5:syncRobberies', source, Robberies)
end)

local ActiveRobberies = {}

RegisterNetEvent('fb_f5:startRobbery')
AddEventHandler('fb_f5:startRobbery', function(id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local robbery = nil

    for _, r in ipairs(Robberies) do
        if r.id == id then
            robbery = r
            break
        end
    end

    if not robbery then return end

    if ActiveRobberies[id] and (os.time() - ActiveRobberies[id]) < 300 then -- 5 mins cooldown
        TriggerClientEvent('esx:showNotification', source, "~r~Ce braquage a déjà été effectué récemment.")
        return
    end

    local cops = 0
    local xPlayers = ESX.GetPlayers()
    for _, xP in pairs(xPlayers) do
        local xPlayer = ESX.GetPlayerFromId(xP)
        if xPlayer.job.name == 'police' then
            cops = cops + 1
        end
    end

    if cops < tonumber(robbery.copsRequired) then
        TriggerClientEvent('esx:showNotification', source, "~r~Pas assez de policiers ("..cops.."/"..robbery.copsRequired..")")
        return
    end

    ActiveRobberies[id] = os.time()
    
    TriggerClientEvent('fb_f5:startRobberyClient', source, id, robbery.duration or 60)

    -- Notify Cops via u_dispatch with 30s delay
    Citizen.CreateThread(function()
        Citizen.Wait(30000) -- 30 seconds delay
        local coords = vector3(robbery.coords.x, robbery.coords.y, robbery.coords.z)
        exports['u_dispatch']:SendDispatchAlert('police', {
            title = "🚨 BRAQUAGE EN COURS",
            description = "Un braquage a été signalé dans le secteur !",
            icon = "fas fa-mask",
            color = "#e74c3c",
            coords = coords,
            author = "Centrale"
        })
    end)
end)

RegisterNetEvent('fb_f5:robberySuccess')
AddEventHandler('fb_f5:robberySuccess', function(id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local robbery = nil

    for _, r in ipairs(Robberies) do
        if r.id == id then
            robbery = r
            break
        end
    end

    if not robbery then return end

    if robbery.rewardMoney and tonumber(robbery.rewardMoney) > 0 then
        xPlayer.addAccountMoney('black_money', tonumber(robbery.rewardMoney))
        TriggerClientEvent('esx:showNotification', source, "~g~Vous avez reçu "..robbery.rewardMoney.."$")
    end

    if robbery.rewardItem and robbery.rewardItem ~= "" and tonumber(robbery.rewardCount) > 0 then
        xPlayer.addInventoryItem(robbery.rewardItem, tonumber(robbery.rewardCount))
        TriggerClientEvent('esx:showNotification', source, "~g~Vous avez reçu "..robbery.rewardCount.."x "..robbery.rewardItem)
    end
end)
