ESX = exports['es_extended']:getSharedObject()

local placedPots = {}
local placedLights = {}
local ox_inventory = exports.ox_inventory

-- Helper: vérifier si un job appartient à la liste police
local function isPoliceJob(jobName)
    for _, j in ipairs(Config.PoliceJobs or {}) do
        if j == jobName then return true end
    end
    return false
end

function NotifyPolice(coords)
    if not Config.EnablePoliceNotification then return end
    if math.random(100) > Config.PoliceNotificationChance then return end
    local offsetX = math.random(-Config.NotificationCoordOffset, Config.NotificationCoordOffset)
    local offsetY = math.random(-Config.NotificationCoordOffset, Config.NotificationCoordOffset)
    local blipCoords = vector3(coords.x + offsetX, coords.y + offsetY, coords.z)
    local xPlayers = ESX.GetPlayers()
    for i=1, #xPlayers do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        -- Remplacer l'appel invalide à table.indexOf par la fonction helper
        if xPlayer and isPoliceJob(xPlayer.job and xPlayer.job.name) then
            TriggerClientEvent('lotso_drugs:policeNotification', xPlayer.source, blipCoords)
        end
    end
end

RegisterNetEvent('lotso_drugs:confiscatePot')
AddEventHandler('lotso_drugs:confiscatePot', function(potIndex)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or (xPlayer.job.name ~= 'police' and xPlayer.job.name ~= 'sheriff') then
        return
    end
    
    if not placedPots[potIndex] then
        return
    end
    exports.ox_inventory:AddItem(source, 'tablevide_coke', 1)
    local pot = placedPots[potIndex]
    if pot.state ~= "empty" and pot.stage >= 2 then
        local itemToAdd = 'coke'
        
        local amount = math.ceil(pot.stage / 2) 
        exports.ox_inventory:AddItem(source, itemToAdd, amount)
    else
        TriggerClientEvent('esx:showNotification', source, "~g~Vous avez confisqué un pot vide")
    end

    MySQL.Async.execute('DELETE FROM placed_pots WHERE id = @id', {
        ['@id'] = potIndex
    })

    placedPots[potIndex] = nil

    TriggerClientEvent('lotso_growing:syncPots', -1, placedPots)
end)

RegisterNetEvent('lotso_drugs:plantSeed', function(potIndex, data)
    local source = source
    if placedPots[potIndex] then
        print(string.format("^3[SERVER DEBUG] plantSeed reçu - Index: %s, Model reçu: %s^7", potIndex, tostring(data.model)))
        
        placedPots[potIndex].state = data.state
        placedPots[potIndex].stage = data.stage
        placedPots[potIndex].plantTime = data.plantTime
        placedPots[potIndex].waterLevel = data.waterLevel
        placedPots[potIndex].lightLevel = data.lightLevel
        placedPots[potIndex].fertilizerLevel = data.fertilizerLevel
        placedPots[potIndex].growth = data.growth
        
        -- Si un nouveau modèle est fourni, on le change
        if data.model then
            placedPots[potIndex].model = data.model
            print(string.format("^2[SERVER DEBUG] Model mis à jour: %s^7", data.model))
        end
        
        MySQL.Async.execute([[
            UPDATE placed_pots SET 
                state = @state, 
                stage = @stage, 
                plantTime = @plantTime, 
                waterLevel = @waterLevel, 
                lightLevel = @lightLevel, 
                fertilizerLevel = @fertilizerLevel, 
                growth = @growth,
                model = @model
            WHERE id = @id
        ]], {
            ['@id'] = potIndex,
            ['@state'] = data.state,
            ['@stage'] = data.stage,
            ['@plantTime'] = data.plantTime,
            ['@waterLevel'] = data.waterLevel,
            ['@lightLevel'] = data.lightLevel,
            ['@fertilizerLevel'] = data.fertilizerLevel,
            ['@growth'] = data.growth,
            ['@model'] = data.model or placedPots[potIndex].model
        })
        print(string.format("^2[SERVER DEBUG] Envoi syncPot - Index: %s, Model final: %s^7", potIndex, tostring(placedPots[potIndex].model)))
        TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

RegisterNetEvent('lotso_growing:deleteLight', function(lightId)
    if placedLights[lightId] then
        placedLights[lightId] = nil
        TriggerClientEvent('lotso_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('DELETE FROM placed_lights WHERE id = @id', {
            ['@id'] = lightId
        })
    end
end)
RegisterNetEvent('lotso_growing:pickupLight', function(lightId)
    local src = source
    
    if placedLights[lightId] then
        exports.ox_inventory:AddItem(src, 'acide', 1)
        placedLights[lightId] = nil
        TriggerClientEvent('lotso_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('DELETE FROM placed_lights WHERE id = @id', {
            ['@id'] = lightId
        })
        TriggerClientEvent('esx:showNotification', src, "~g~Vous avez ramassé une lumière violette")
    end
end)



function LoadLightsFromDatabase()
    MySQL.Async.fetchAll('SELECT * FROM placed_lights', {}, function(results)
        placedLights = {} 
        
        if results and #results > 0 then
            for _, light in pairs(results) do
                placedLights[light.id] = {
                    x = tonumber(light.x),
                    y = tonumber(light.y),
                    z = tonumber(light.z),
                    heading = tonumber(light.heading) or 0.0
                }
            end
        end
        TriggerClientEvent('lotso_growing:syncLights', -1, placedLights)
    end)
end

RegisterNetEvent('lotso_growing:placeLight', function(lightData)
    local src = source
    local hasItem = exports.ox_inventory:GetItem(src, 'acide', nil, true) > 0
    
    if hasItem then
        exports.ox_inventory:RemoveItem(src, 'acide', 1)
        if not lightData.id then
            lightData.id = "light_" .. math.random(100000, 999999)
        end
        placedLights[lightData.id] = {
            x = lightData.x,
            y = lightData.y,
            z = lightData.z,
            heading = lightData.heading
        }
        TriggerClientEvent('lotso_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('INSERT INTO placed_lights (id, x, y, z, heading) VALUES (@id, @x, @y, @z, @heading) ON DUPLICATE KEY UPDATE x = @x, y = @y, z = @z, heading = @heading', {
            ['@id'] = lightData.id,
            ['@x'] = lightData.x,
            ['@y'] = lightData.y,
            ['@z'] = lightData.z,
            ['@heading'] = lightData.heading
        })
    else
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas de lumière dans votre inventaire")
    end
end)

RegisterNetEvent('lotso_growing:requestLights', function()
    local src = source
    TriggerClientEvent('lotso_growing:syncLights', src, placedLights)
end)

RegisterNetEvent('lotso_drugs:updatePotLight', function(potIndex, newLightLevel)
    local source = source
    
    if placedPots[potIndex] then
        newLightLevel = math.max(0, math.min(100, newLightLevel))
        
        -- Garde: ne pas baisser la température sur les tables coke via sync
        if placedPots[potIndex].state == "coke" then
            local previous = placedPots[potIndex].lightLevel or 0
            if newLightLevel < previous then
                TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
                return
            end
        end
        
        -- Sauvegarder d'abord la nouvelle valeur
        placedPots[potIndex].lightLevel = newLightLevel
        
        -- Pour la coke : vérifier si toutes les barres sont à 100% pour faire progresser
        if placedPots[potIndex].state == "coke" then
            local currentStage = placedPots[potIndex].stage or 1
            if currentStage < 2 then
                -- Pour la coke : uniquement Température (acide) et Ammoniaque requis
                if newLightLevel >= 100 
                and placedPots[potIndex].fertilizerLevel >= 100 then
                    
                    local newStage = currentStage + 1
                    placedPots[potIndex].stage = newStage
                    
                    -- Réinitialiser les barres utilisées pour le prochain cycle
                    placedPots[potIndex].lightLevel = 0
                    placedPots[potIndex].fertilizerLevel = 0
                    
                    print(string.format("^2[COKE] Stage %d -> %d | Production terminée, prêt à récolter!^7", currentStage, newStage))
                    
                    MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, lightLevel = 0, fertilizerLevel = 0 WHERE id = @id', {
                        ['@stage'] = newStage,
                        ['@id'] = potIndex
                    })
                    
                    TriggerClientEvent('esx:showNotification', source, "~g~Production terminée ! Vous pouvez récolter la cocaïne")
                    TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
                    return
                end
            end
        end
        
        MySQL.Async.execute('UPDATE placed_pots SET lightLevel = @level WHERE id = @id', {
            ['@level'] = newLightLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

function SavePotsToDatabase()
    for id, pot in pairs(placedPots) do
        MySQL.Async.execute('INSERT INTO placed_pots (id, owner, x, y, z, heading, model, plantTime, waterLevel, lightLevel, fertilizerLevel, growth, stage) VALUES (@id, @owner, @x, @y, @z, @heading, @model, @plantTime, @waterLevel, @lightLevel, @fertilizerLevel, @growth, @stage) ON DUPLICATE KEY UPDATE waterLevel = @waterLevel, lightLevel = @lightLevel, fertilizerLevel = @fertilizerLevel, growth = @growth, stage = @stage', {
            ['@id'] = id,
            ['@owner'] = pot.owner,
            ['@x'] = pot.x,
            ['@y'] = pot.y,
            ['@z'] = pot.z,
            ['@heading'] = pot.heading,
            ['@model'] = pot.model,
            ['@plantTime'] = pot.plantTime,
            ['@waterLevel'] = pot.waterLevel or 0,
            ['@lightLevel'] = pot.lightLevel or 0,
            ['@fertilizerLevel'] = pot.fertilizerLevel or 0,
            ['@growth'] = pot.growth or 0,
            ['@stage'] = pot.stage or 1
        })
    end
end

RegisterNetEvent('lotso_drugs:updatePotWater')
AddEventHandler('lotso_drugs:updatePotWater', function(potIndex, newWaterLevel)
    local source = source
    
    if placedPots[potIndex] then
        -- Sauvegarder d'abord la nouvelle valeur
        placedPots[potIndex].waterLevel = newWaterLevel
        
        -- Pour la coke : vérifier si toutes les barres sont à 100% pour faire progresser
        if placedPots[potIndex].state == "coke" then
            local currentStage = placedPots[potIndex].stage or 1
            if currentStage < 2 then
                -- Si les 3 barres sont à 100%, on passe au stage suivant
                if newWaterLevel >= 100 
                and placedPots[potIndex].lightLevel >= 100 
                and placedPots[potIndex].fertilizerLevel >= 100 then
                    
                    local newStage = currentStage + 1
                    placedPots[potIndex].stage = newStage
                    
                    -- Réinitialiser les barres pour le prochain cycle
                    placedPots[potIndex].waterLevel = 0
                    placedPots[potIndex].lightLevel = 0
                    placedPots[potIndex].fertilizerLevel = 0
                    
                    print(string.format("^2[COKE] Stage %d -> %d | Production terminée, prêt à récolter!^7", currentStage, newStage))
                    
                    MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, waterLevel = 0, lightLevel = 0, fertilizerLevel = 0 WHERE id = @id', {
                        ['@stage'] = newStage,
                        ['@id'] = potIndex
                    })
                    
                    TriggerClientEvent('esx:showNotification', source, "~g~Production terminée ! Vous pouvez récolter la cocaïne")
                    TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
                    return
                end
            end
        end
        
        MySQL.Async.execute('UPDATE placed_pots SET waterLevel = @water WHERE id = @id', {
            ['@water'] = newWaterLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

RegisterNetEvent('lotso_drugs:tryHarvest')
AddEventHandler('lotso_drugs:tryHarvest', function(potIndex)
    local source = source
    local pot = placedPots[potIndex]
    
    if pot then
        -- Pour la coke, stage 2 = prêt à récolter. Pour weed/coke, stage 3+
        local minStageToHarvest = (pot.state == "coke") and 2 or 3
        
        if pot.stage >= minStageToHarvest then
            local potState = Config.PotStates[pot.state]
            local rewardConfig = potState.rewards[pot.stage]
            
            if rewardConfig then
                local canCarry = exports.ox_inventory:CanCarryItem(source, rewardConfig.item, rewardConfig.max)
                
                if canCarry then
                    local amount = math.random(rewardConfig.min, rewardConfig.max)
                    if exports.ox_inventory:AddItem(source, rewardConfig.item, amount) then
                        MySQL.Async.execute('DELETE FROM placed_pots WHERE id = @id', {
                            ['@id'] = potIndex
                        })
                        placedPots[potIndex] = nil
                        TriggerClientEvent('lotso_growing:syncPots', -1, placedPots)
                        TriggerClientEvent('esx:showNotification', source, string.format("~g~Vous avez récolté %d %s", amount, rewardConfig.item))
                    end
                else
                    TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas assez de place dans votre inventaire")
                end
            end
        end
    end
end)

RegisterNetEvent('lotso_drugs:updatePotFertilizer')
AddEventHandler('lotso_drugs:updatePotFertilizer', function(potIndex, newLevel)
    local source = source
    
    if placedPots[potIndex] then
        -- Sauvegarder d'abord la nouvelle valeur
        placedPots[potIndex].fertilizerLevel = newLevel
        
        -- Pour la coke : vérifier si toutes les barres sont à 100% pour faire progresser
        if placedPots[potIndex].state == "coke" then
            local currentStage = placedPots[potIndex].stage or 1
            if currentStage < 2 then
                -- Si les 3 barres sont à 100%, on passe au stage suivant
                if placedPots[potIndex].waterLevel >= 100 
                and placedPots[potIndex].lightLevel >= 100 
                and newLevel >= 100 then
                    
                    local newStage = currentStage + 1
                    placedPots[potIndex].stage = newStage
                    
                    -- Réinitialiser les barres pour le prochain cycle
                    placedPots[potIndex].waterLevel = 0
                    placedPots[potIndex].lightLevel = 0
                    placedPots[potIndex].fertilizerLevel = 0
                    
                    print(string.format("^2[COKE] Stage %d -> %d | Production terminée, prêt à récolter!^7", currentStage, newStage))
                    
                    MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, waterLevel = 0, lightLevel = 0, fertilizerLevel = 0 WHERE id = @id', {
                        ['@stage'] = newStage,
                        ['@id'] = potIndex
                    })
                    
                    TriggerClientEvent('esx:showNotification', source, "~g~Production terminée ! Vous pouvez récolter la cocaïne")
                    TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
                    return
                end
            end
        end
        
        MySQL.Async.execute('UPDATE placed_pots SET fertilizerLevel = @level WHERE id = @id', {
            ['@level'] = newLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('lotso_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

function LoadPotsFromDatabase()
    MySQL.Async.fetchAll('SELECT * FROM placed_pots', {}, function(results)
        placedPots = {}
        
        if results and #results > 0 then
            for _, pot in pairs(results) do
                placedPots[pot.id] = {
                    owner = pot.owner,
                    x = tonumber(pot.x),
                    y = tonumber(pot.y),
                    z = tonumber(pot.z),
                    heading = tonumber(pot.heading) or 0.0,
                    model = pot.model or "bkr_prop_weed_01_small_01c",
                    plantTime = tonumber(pot.plantTime),
                    waterLevel = tonumber(pot.waterLevel) or 0,
                    lightLevel = tonumber(pot.lightLevel) or 0,
                    fertilizerLevel = tonumber(pot.fertilizerLevel) or 0,
                    growth = tonumber(pot.growth) or 0,
                    stage = tonumber(pot.stage) or 1,
                    state = pot.state or "empty"  
                }
            end
        end
        TriggerClientEvent('lotso_growing:syncPots', -1, placedPots)
    end)
end

RegisterCommand('clearpots', function(source, args, rawCommand)
    MySQL.Async.execute('TRUNCATE TABLE placed_pots', {}, function()
        placedPots = {}
        TriggerClientEvent('lotso_growing:syncPots', -1, placedPots)
        print("^2[lotso_coke] Tous les pots ont été supprimés de la base de données^7")
    end)
end, true) -- true = commande admin uniquement

RegisterNetEvent('lotso_growing:placePot', function(potData)
    local src = source
    local identifier = GetPlayerIdentifier(src, 0)
    local maxPots = Config.MaxPots or 20 

    local hasItem = exports.ox_inventory:GetItem(src, 'tablevide_coke', nil, true) > 0
    
    if hasItem then
        local playerPotCount = 0
        for _, pot in pairs(placedPots) do
            if pot.owner == identifier then
                playerPotCount = playerPotCount + 1
            end
        end
        
        if playerPotCount >= maxPots then
            TriggerClientEvent('lotso_growing:placePotResponse', src, false, "~r~Vous avez atteint votre limite de " .. maxPots .. " pots")
            return
        end

        exports.ox_inventory:RemoveItem(src, 'tablevide_coke', 1)
        local potId = #placedPots + 1

        if type(Config.PotModel) == "number" then
            potData.model = tostring(Config.PotModel)
        else
            potData.model = Config.PotModel
        end
        
        potData.owner = identifier 
        potData.waterLevel = 0
        potData.lightLevel = 0
        potData.fertilizerLevel = 0
        potData.growth = 0  
        potData.stage = 1   
        potData.plantTime = GetGameTimer()
        
        placedPots[potId] = potData
        
        TriggerClientEvent('lotso_growing:syncPots', -1, placedPots)
        SavePotsToDatabase()
        TriggerClientEvent('lotso_growing:placePotResponse', src, true, "")
    else
        TriggerClientEvent('lotso_growing:placePotResponse', src, false, "~r~Vous n'avez pas de pot de fleurs dans votre inventaire")
    end
end)

RegisterNetEvent('lotso_growing:requestPots', function()
    local src = source
    TriggerClientEvent('lotso_growing:syncPots', src, placedPots)
end)
function table.count(tbl)
    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

RegisterNetEvent('lotso_growing:updateGrowth')
AddEventHandler('lotso_growing:updateGrowth', function()
    local currentTime = os.time() * 1000 
    
    for i, pot in pairs(placedPots) do
        if pot.state ~= "empty" then
            local currentStage = pot.stage or 1
            local canGrow = false
            local duration = 0
            
            -- Système spécifique pour la méthamphétamine
            if pot.state == "coke" then
                local methStage = Config.CokeProductionStages[currentStage]
                if methStage then
                    -- Coke : Température + Ammoniaque uniquement
                    if pot.lightLevel >= methStage.minTemperature 
                    and pot.fertilizerLevel >= methStage.minAmoniaque then
                        canGrow = true
                        duration = methStage.duration
                    end
                end
            else
                -- Système classique pour les autres types
                local growthStage = Config.GrowthStages[currentStage]
                if growthStage then
                    if pot.waterLevel >= growthStage.minWater 
                    and pot.lightLevel >= growthStage.minLight 
                    and pot.fertilizerLevel >= growthStage.minFertilizer then
                        canGrow = true
                        duration = growthStage.duration
                    end
                end
            end
            
            if canGrow then
                local elapsedTime = currentTime - (pot.plantTime or 0)

                if elapsedTime >= duration then
                    local newStage = currentStage + 1
                    if newStage == 3 then
                        NotifyPolice(vector3(pot.x, pot.y, pot.z))
                    end
                    
                    if newStage <= 4 then
                        pot.stage = newStage
                        pot.plantTime = currentTime
                        
                        -- Consommer les ressources pour la meth
                        if pot.state == "coke" then
                            local methStage = Config.CokeProductionStages[currentStage]
                            if methStage then
                                -- Coke : consommation uniquement Température et Ammoniaque
                                pot.lightLevel = math.max(0, pot.lightLevel - methStage.consumeTemperature)
                                pot.fertilizerLevel = math.max(0, pot.fertilizerLevel - methStage.consumeAmoniaque)
                            end
                        else
                            -- Consommation classique pour les autres
                            local growthStage = Config.GrowthStages[currentStage]
                            if growthStage then
                                pot.waterLevel = math.max(0, pot.waterLevel - growthStage.waterConsumption)
                                pot.lightLevel = math.max(0, pot.lightLevel - growthStage.lightConsumption)
                                pot.fertilizerLevel = math.max(0, pot.fertilizerLevel - growthStage.fertilizerConsumption)
                            end
                        end

                        -- Changement de modèle selon le type
                        if pot.state == "coke" then
                            -- La machine de coke garde le même modèle à tous les stages
                            pot.model = Config.CokeModels and Config.CokeModels[1] or "bkr_prop_coke_table01a"
                        elseif pot.state == "weed" then
                            if newStage == 2 then
                                pot.model = `bkr_prop_weed_01_small_01b`
                            elseif newStage == 3 then
                                pot.model = `bkr_prop_weed_med_01a`
                            elseif newStage == 4 then
                                pot.model = `bkr_prop_weed_lrg_01a`
                            end
                        elseif pot.state == "coke" then
                            if newStage == 2 then
                                pot.model = `bkr_prop_weed_01_small_01b`
                            elseif newStage == 3 then
                                pot.model = `bkr_prop_weed_med_01b`
                            elseif newStage == 4 then
                                pot.model = `bkr_prop_weed_lrg_01b`
                            end
                        end

                        MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, plantTime = @plantTime, model = @model, lightLevel = @light, fertilizerLevel = @fert WHERE id = @id', {
                            ['@stage'] = newStage,
                            ['@plantTime'] = currentTime,
                            ['@model'] = pot.model,
                            ['@light'] = pot.lightLevel,
                            ['@fert'] = pot.fertilizerLevel,
                            ['@id'] = i
                        })

                        TriggerClientEvent('lotso_drugs:syncPot', -1, i, pot)
                    end
                end
            end
        end
    end
end)

exports('tablevide_coke', function(event, item, inventory, slot, data)
    print("### EXPORT batterie_coke APPELÉ ###", event)
    if event ~= 'using' then return false end
    TriggerClientEvent('ox_inventory:itemUsed', inventory.id, { name = 'tablevide_coke' })
    return true
end)

exports('machinecoke', function(event, item, inventory, slot, data)
    print("### EXPORT machine_coke APPELÉ ###", event)
    if event ~= 'using' then return false end
    TriggerClientEvent('ox_inventory:itemUsed', inventory.id, { name = 'machinecoke' })
    return true
end)

exports('methylamine_coke', function(event, item, inventory, slot, data)
    print("### EXPORT mmethymamine_coke APPELÉ ###", event)
    if event ~= 'using' then return false end
    TriggerClientEvent('ox_inventory:itemUsed', inventory.id, { name = 'methylamine_coke' })
    return true
end)

exports('amoniaque_coke', function(event, item, inventory, slot, data)
    print("### EXPORT amoniaque_coke APPELÉ ###", event)
    if event ~= 'using' then return false end
    TriggerClientEvent('ox_inventory:itemUsed', inventory.id, { name = 'amoniaque_coke' })
    return true
end)

exports('batterie_coke', function(event, item, inventory, slot, data)
    print("### EXPORT batterie_coke APPELÉ ###", event)
    if event ~= 'using' then return false end
    TriggerClientEvent('ox_inventory:itemUsed', inventory.id, { name = 'batterie_coke' })
    return true
end)
