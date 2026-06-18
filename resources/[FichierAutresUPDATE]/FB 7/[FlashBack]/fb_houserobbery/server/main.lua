local ESX = exports['es_extended']:getSharedObject()

-- Chargement des maisons depuis le JSON
local function LoadHouses()
    local file = LoadResourceFile(GetCurrentResourceName(), "data/houses.json")
    if file then
        local houses = json.decode(file)
        if houses then
            local maxId = 0
            for k, v in pairs(Config.Houses) do
                if type(k) == 'number' and k > maxId then maxId = k end
            end
            
            for _, house in pairs(houses) do
                maxId = maxId + 1
                -- Convertir les tables en vector3 si nécessaire
                if house.coords and type(house.coords) == 'table' then
                    house.coords = vector3(house.coords.x, house.coords.y, house.coords.z)
                end
                Config.Houses[maxId] = house
            end
            print('^2[Exost_HouseRobbery] ^7' .. #houses .. ' maisons chargées depuis la base de données.')
        end
    else
        SaveResourceFile(GetCurrentResourceName(), "data/houses.json", "[]", -1)
    end
end

-- Appeler au démarrage
CreateThread(function()
    LoadHouses()
end)

-- Sauvegarde d'une nouvelle maison
RegisterNetEvent('Exost_HouseRobbery:addHouse')
AddEventHandler('Exost_HouseRobbery:addHouse', function(houseData)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer.getGroup() ~= 'user' then -- Autoriser seulement les admins (ajustez selon vos besoins)
        local file = LoadResourceFile(GetCurrentResourceName(), "data/houses.json")
        local houses = {}
        if file then
            houses = json.decode(file) or {}
        end
        
        table.insert(houses, houseData)
        
        SaveResourceFile(GetCurrentResourceName(), "data/houses.json", json.encode(houses, {indent = true}), -1)
        
        -- Recharger en mémoire et synchroniser
        -- On ajoute juste la nouvelle pour éviter de tout recharger
        local newId = 0
        for k, _ in pairs(Config.Houses) do
            if type(k) == 'number' and k > newId then newId = k end
        end
        newId = newId + 1
        
        -- Conversion vector3 pour le runtime
        local runtimeHouse = {
            coords = vector3(houseData.coords.x, houseData.coords.y, houseData.coords.z),
            interior = houseData.interior,
            difficulty = houseData.difficulty,
            locked = houseData.locked
        }
        Config.Houses[newId] = runtimeHouse
        
        TriggerClientEvent('Exost_HouseRobbery:syncOneHouse', -1, newId, runtimeHouse)
        TriggerClientEvent('esx:showNotification', source, 'Maison créée avec succès !')
    else
        TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas la permission.')
    end
end)

-- Sync request for new players
RegisterNetEvent('Exost_HouseRobbery:requestSync')
AddEventHandler('Exost_HouseRobbery:requestSync', function()
    TriggerClientEvent('Exost_HouseRobbery:syncAllHouses', source, Config.Houses)
end)

ESX.RegisterServerCallback('Exost_HouseRobbery:canRob', function(source, cb, houseId)
    local xPlayer = ESX.GetPlayerFromId(source)
    local cops = 0
    local xPlayers = ESX.GetPlayers()
    for i=1, #xPlayers, 1 do
        local xP = ESX.GetPlayerFromId(xPlayers[i])
        if xP and xP.job.name == 'police' then
            cops = cops + 1
        end
    end

    if cops >= Config.RequiredCops then
        local item = xPlayer.getInventoryItem(Config.LockpickItem)
        if item and item.count > 0 then
            cb(true)
        else
            TriggerClientEvent('esx:showNotification', source, 'Il vous faut un crochet !')
            cb(false)
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'Pas assez de policiers en ville.')
        cb(false)
    end
end)

RegisterNetEvent('Exost_HouseRobbery:enterHouse')
AddEventHandler('Exost_HouseRobbery:enterHouse', function(houseId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local house = Config.Houses[houseId]

    -- Set Bucket pour isoler le joueur
    SetPlayerRoutingBucket(src, src + 1000)
    
    TriggerClientEvent('Exost_HouseRobbery:enterInstance', src, houseId, house.interior)
end)

RegisterNetEvent('Exost_HouseRobbery:exitHouse')
AddEventHandler('Exost_HouseRobbery:exitHouse', function()
    local src = source
    SetPlayerRoutingBucket(src, 0)
end)

RegisterNetEvent('Exost_HouseRobbery:failedLockpick')
AddEventHandler('Exost_HouseRobbery:failedLockpick', function(houseId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    xPlayer.removeInventoryItem(Config.LockpickItem, 1)
    
    if math.random(1, 100) <= Config.PoliceAlertChance then
         TriggerClientEvent('esx:showNotification', src, 'Quelqu\'un a appelé la police !')
         
         local house = Config.Houses[houseId]
         if house then
             exports['u_dispatch']:SendDispatchAlert('police', { 
                 title = "🚨 TENTATIVE DE CAMBRIOLAGE", 
                 description = "Un individu tente de forcer une serrure.", 
                 icon = "fas fa-user-secret", 
                 color = "#f1c40f", 
                 coords = house.coords, 
                 author = "Témoin" 
             })
         end
    end
end)

RegisterNetEvent('Exost_HouseRobbery:searchSpot')
AddEventHandler('Exost_HouseRobbery:searchSpot', function(houseId, tier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local lootTable = Config.Loot[tier]
    
    if lootTable then
        local loot = lootTable[math.random(1, #lootTable)]
        if math.random(1, 100) <= loot.chance then
            local count = math.random(loot.count[1], loot.count[2])
            
            if loot.isLarge then
                -- Si c'est un objet large, on demande au client de le porter
                TriggerClientEvent('Exost_HouseRobbery:pickupLargeObject', src, loot.item)
            else
                if xPlayer.canCarryItem(loot.item, count) then
                    xPlayer.addInventoryItem(loot.item, count)
                    TriggerClientEvent('esx:showNotification', src, 'Vous avez trouvé ' .. count .. 'x ' .. loot.item)
                else
                    TriggerClientEvent('esx:showNotification', src, 'Vous n\'avez plus de place !')
                end
            end
        else
            TriggerClientEvent('esx:showNotification', src, 'Rien d\'intéressant ici...')
        end
    end
end)

RegisterNetEvent('Exost_HouseRobbery:secureLargeObject')
AddEventHandler('Exost_HouseRobbery:secureLargeObject', function(item)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer.canCarryItem(item, 1) then
        xPlayer.addInventoryItem(item, 1)
        TriggerClientEvent('esx:showNotification', src, 'Butin sécurisé : 1x ' .. item)
    else
        TriggerClientEvent('esx:showNotification', src, 'Vous n\'avez plus de place !')
    end
end)

RegisterCommand('enterhouse', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() ~= 'user' then -- Admin only
        local houseId = tonumber(args[1])
        if houseId and Config.Houses[houseId] then
            -- On gère manuellement l'entrée pour éviter les problèmes de source avec TriggerEvent
            TriggerClientEvent('Exost_HouseRobbery:enterInstance', source, houseId, Config.Houses[houseId].interior)
            SetPlayerRoutingBucket(source, tonumber(source) + 1000)
            TriggerClientEvent('esx:showNotification', source, 'Téléportation admin dans la maison ' .. houseId)
        else
            TriggerClientEvent('esx:showNotification', source, 'ID de maison invalide.')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'Vous n\'avez pas la permission.')
    end
end, false)

