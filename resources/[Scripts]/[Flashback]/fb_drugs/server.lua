local placedPots = {}
local placedLights = {}
local placedFans = {}
local placedSechoirs = {}
local sechoirWeedData = {}
local ox_inventory = exports.ox_inventory

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        -- CrÃ©er la table pour les pots
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS placed_pots (
                id INT AUTO_INCREMENT,
                owner VARCHAR(60) NOT NULL,
                x FLOAT NOT NULL,
                y FLOAT NOT NULL,
                z FLOAT NOT NULL,
                heading FLOAT DEFAULT 0.0,
                model VARCHAR(255),
                plantTime INT NOT NULL,
                waterLevel FLOAT DEFAULT 0,
                lightLevel FLOAT DEFAULT 0,
                fertilizerLevel FLOAT DEFAULT 0,
                growth FLOAT DEFAULT 0,
                stage INT DEFAULT 1,
                state VARCHAR(50) DEFAULT 'empty',
                PRIMARY KEY (id)
            );
        ]], {}, function()
            LoadPotsFromDatabase()
        end)
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS placed_lights (
                id VARCHAR(60) PRIMARY KEY,
                x FLOAT NOT NULL,
                y FLOAT NOT NULL,
                z FLOAT NOT NULL,
                heading FLOAT DEFAULT 0.0
            );
        ]], {}, function()
            LoadLightsFromDatabase()
        end)
        
        -- Create placed_fans table
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS placed_fans (
                id INT AUTO_INCREMENT,
                owner VARCHAR(60) NOT NULL,
                x FLOAT NOT NULL,
                y FLOAT NOT NULL,
                z FLOAT NOT NULL,
                heading FLOAT DEFAULT 0.0,
                model VARCHAR(255),
                PRIMARY KEY (id)
            );
        ]], {}, function()
            LoadFansFromDatabase()
        end)

        -- Create placed_sechoirs table
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS placed_sechoirs (
                id INT AUTO_INCREMENT,
                owner VARCHAR(60) NOT NULL,
                x FLOAT NOT NULL,
                y FLOAT NOT NULL,
                z FLOAT NOT NULL,
                heading FLOAT DEFAULT 0.0,
                model VARCHAR(255),
                PRIMARY KEY (id)
            );
        ]], {}, function()
            LoadSechoirsFromDatabase()
        end)

        -- Create sechoirs_weed table
        MySQL.Async.execute([[
            CREATE TABLE IF NOT EXISTS sechoirs_weed (
                id INT AUTO_INCREMENT,
                sechoir_id INT,
                owner VARCHAR(60),
                weed_amount INT,
                timestamp BIGINT,
                coords_x FLOAT,
                coords_y FLOAT,
                coords_z FLOAT,
                heading FLOAT,
                drying_progress FLOAT DEFAULT 0,
                PRIMARY KEY (id)
            );
        ]], {}, function()
        end)
    end
end)

RegisterNetEvent('fb_drugs:adminFinishGrowth')
AddEventHandler('fb_drugs:adminFinishGrowth', function(potIndex)
    local src = source
    if placedPots[potIndex] then
        local pot = placedPots[potIndex]
        
        -- Mettre au max
        pot.stage = 4
        pot.waterLevel = 100
        pot.lightLevel = 100
        pot.fertilizerLevel = 100
        pot.growth = 100
        
        -- Update Model based on state
        if pot.state == "weed" then
            pot.model = `bkr_prop_weed_lrg_01a`
        elseif pot.state == "coke" then
            pot.model = `bkr_prop_weed_lrg_01b`
        end

        -- Save DB
        MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, waterLevel = @water, lightLevel = @light, fertilizerLevel = @fertilizer, growth = @growth, model = @model WHERE id = @id', {
            ['@stage'] = pot.stage,
            ['@water'] = pot.waterLevel,
            ['@light'] = pot.lightLevel,
            ['@fertilizer'] = pot.fertilizerLevel,
            ['@growth'] = pot.growth,
            ['@model'] = pot.model,
            ['@id'] = potIndex
        })
        
        TriggerClientEvent('fb_drugs:syncPot', -1, potIndex, pot)
        TriggerClientEvent('esx:showNotification', src, "~g~Plante poussée au max !")
    end
end)

RegisterNetEvent('fb_drugs:plantSeed', function(potIndex, data)
    local source = source
    if placedPots[potIndex] then
        placedPots[potIndex].state = data.state
        placedPots[potIndex].stage = data.stage
        placedPots[potIndex].plantTime = data.plantTime
        placedPots[potIndex].waterLevel = data.waterLevel
        placedPots[potIndex].lightLevel = data.lightLevel
        placedPots[potIndex].fertilizerLevel = data.fertilizerLevel
        placedPots[potIndex].growth = data.growth
        MySQL.Async.execute([[
            UPDATE placed_pots SET 
                state = @state, 
                stage = @stage, 
                plantTime = @plantTime, 
                waterLevel = @waterLevel, 
                lightLevel = @lightLevel, 
                fertilizerLevel = @fertilizerLevel, 
                growth = @growth 
            WHERE id = @id
        ]], {
            ['@id'] = potIndex,
            ['@state'] = data.state,
            ['@stage'] = data.stage,
            ['@plantTime'] = data.plantTime,
            ['@waterLevel'] = data.waterLevel,
            ['@lightLevel'] = data.lightLevel,
            ['@fertilizerLevel'] = data.fertilizerLevel,
            ['@growth'] = data.growth
        })
        TriggerClientEvent('fb_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

RegisterNetEvent('fb_growing:deleteLight', function(lightId)
    if placedLights[lightId] then
        placedLights[lightId] = nil
        TriggerClientEvent('fb_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('DELETE FROM placed_lights WHERE id = @id', {
            ['@id'] = lightId
        })
    end
end)
RegisterNetEvent('fb_growing:pickupLight', function(lightId)
    local src = source
    
    if placedLights[lightId] then
        exports.ox_inventory:AddItem(src, 'purplelight', 1)
        placedLights[lightId] = nil
        TriggerClientEvent('fb_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('DELETE FROM placed_lights WHERE id = @id', {
            ['@id'] = lightId
        })
        TriggerClientEvent('esx:showNotification', src, "~g~Vous avez ramassÃ© une lumiÃ¨re violette")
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
        TriggerClientEvent('fb_growing:syncLights', -1, placedLights)
    end)
end

RegisterNetEvent('fb_growing:placeLight', function(lightData)
    local src = source
    local hasItem = exports.ox_inventory:GetItem(src, 'purplelight', nil, true) > 0
    
    if hasItem then
        exports.ox_inventory:RemoveItem(src, 'purplelight', 1)
        if not lightData.id then
            lightData.id = "light_" .. math.random(100000, 999999)
        end
        placedLights[lightData.id] = {
            x = lightData.x,
            y = lightData.y,
            z = lightData.z,
            heading = lightData.heading
        }
        TriggerClientEvent('fb_growing:syncLights', -1, placedLights)
        MySQL.Async.execute('INSERT INTO placed_lights (id, x, y, z, heading) VALUES (@id, @x, @y, @z, @heading) ON DUPLICATE KEY UPDATE x = @x, y = @y, z = @z, heading = @heading', {
            ['@id'] = lightData.id,
            ['@x'] = lightData.x,
            ['@y'] = lightData.y,
            ['@z'] = lightData.z,
            ['@heading'] = lightData.heading
        })
    else
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas de lumiÃ¨re dans votre inventaire")
    end
end)

RegisterNetEvent('fb_growing:requestLights', function()
    local src = source
    TriggerClientEvent('fb_growing:syncLights', src, placedLights)
end)

RegisterNetEvent('fb_drugs:updatePotLight', function(potIndex, newLightLevel)
    if placedPots[potIndex] then
        newLightLevel = math.max(0, math.min(100, newLightLevel))
        
        placedPots[potIndex].lightLevel = newLightLevel
        MySQL.Async.execute('UPDATE placed_pots SET lightLevel = @level WHERE id = @id', {
            ['@level'] = newLightLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('fb_drugs:syncPot', -1, potIndex, placedPots[potIndex])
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

RegisterNetEvent('fb_drugs:updatePotWater')
AddEventHandler('fb_drugs:updatePotWater', function(potIndex, newWaterLevel)
    local source = source
    
    if placedPots[potIndex] then
        placedPots[potIndex].waterLevel = newWaterLevel
        MySQL.Async.execute('UPDATE placed_pots SET waterLevel = @water WHERE id = @id', {
            ['@water'] = newWaterLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('fb_drugs:syncPot', -1, potIndex, placedPots[potIndex])
    end
end)

RegisterNetEvent('fb_drugs:tryHarvest')
AddEventHandler('fb_drugs:tryHarvest', function(potIndex)
    local source = source
    local pot = placedPots[potIndex]
    
    if pot then
        if pot.stage >= 3 then
            local potState = Config.PotStates[pot.state]
            local rewardConfig = potState.rewards[pot.stage]
            
            -- Check for Buds reward override (from fb_drugsmihara merge)
            if Config.Buds and pot.stage == 4 and Config.Buds.RewardItem then
                local budsCount = Config.Buds.CountPerStage[4] or 0
                local rewardPerBud = Config.Buds.RewardPerBud[4]
                if budsCount > 0 and rewardPerBud then
                    local totalMin = rewardPerBud.min * budsCount
                    local totalMax = rewardPerBud.max * budsCount
                    rewardConfig = {
                        item = Config.Buds.RewardItem,
                        min = totalMin,
                        max = totalMax
                    }
                end
            end
            
            if rewardConfig then
                local canCarry = exports.ox_inventory:CanCarryItem(source, rewardConfig.item, rewardConfig.max)
                
                if canCarry then
                    local amount = math.random(rewardConfig.min, rewardConfig.max)
                    if exports.ox_inventory:AddItem(source, rewardConfig.item, amount) then
                        MySQL.Async.execute('DELETE FROM placed_pots WHERE id = @id', {
                            ['@id'] = potIndex
                        })
                        placedPots[potIndex] = nil
                        TriggerClientEvent('fb_growing:syncPots', -1, placedPots)
                        TriggerClientEvent('esx:showNotification', source, string.format("~g~Vous avez récolté %d %s", amount, rewardConfig.item))
                    end
                else
                    TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas assez de place dans votre inventaire")
                end
            end
        end
    end
end)

RegisterNetEvent('fb_drugs:updatePotFertilizer')
AddEventHandler('fb_drugs:updatePotFertilizer', function(potIndex, newLevel)
    if placedPots[potIndex] then
        placedPots[potIndex].fertilizerLevel = newLevel
        MySQL.Async.execute('UPDATE placed_pots SET fertilizerLevel = @level WHERE id = @id', {
            ['@level'] = newLevel,
            ['@id'] = potIndex
        })
        TriggerClientEvent('fb_drugs:syncPot', -1, potIndex, placedPots[potIndex])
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
        TriggerClientEvent('fb_growing:syncPots', -1, placedPots)
    end)
end

RegisterNetEvent('fb_growing:placePot', function(potData)
    local src = source
    local identifier = GetPlayerIdentifier(src, 0)
    local maxPots = Config.MaxPots or 20 

    local hasItem = exports.ox_inventory:GetItem(src, 'flowerpot', nil, true) > 0
    
    if hasItem then
        local playerPotCount = 0
        for _, pot in pairs(placedPots) do
            if pot.owner == identifier then
                playerPotCount = playerPotCount + 1
            end
        end
        
        if playerPotCount >= maxPots then
            TriggerClientEvent('fb_growing:placePotResponse', src, false, "~r~Vous avez atteint votre limite de " .. maxPots .. " pots")
            return
        end

        exports.ox_inventory:RemoveItem(src, 'flowerpot', 1)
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
        
        TriggerClientEvent('fb_growing:syncPots', -1, placedPots)
        SavePotsToDatabase()
        TriggerClientEvent('fb_growing:placePotResponse', src, true, "")
    else
        TriggerClientEvent('fb_growing:placePotResponse', src, false, "~r~Vous n'avez pas de pot de fleurs dans votre inventaire")
    end
end)

RegisterNetEvent('fb_growing:requestPots', function()
    local src = source
    TriggerClientEvent('fb_growing:syncPots', src, placedPots)
end)
function table.count(tbl)
    local count = 0
    for _ in pairs(tbl) do
        count = count + 1
    end
    return count
end

function NotifyPolice(coords)
    if not Config.EnablePoliceNotification then return end
    
    if math.random(1, 100) <= Config.PoliceNotificationChance then
        local xPlayers = ESX.GetPlayers()
        for i=1, #xPlayers, 1 do
            local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
            if xPlayer then
                for _, job in pairs(Config.PoliceJobs) do
                    if xPlayer.job.name == job then
                        TriggerClientEvent('esx:showAdvancedNotification', xPlayers[i], "Centrale", "Activité Suspecte", Config.NotificationText, "CHAR_CALL911", 1)
                        
                        -- Add fuzziness to coords
                        local offsetX = math.random(-Config.NotificationCoordOffset, Config.NotificationCoordOffset)
                        local offsetY = math.random(-Config.NotificationCoordOffset, Config.NotificationCoordOffset)
                        local blipCoords = vector3(coords.x + offsetX, coords.y + offsetY, coords.z)
                        
                        TriggerClientEvent('fb_drugs:setPoliceBlip', xPlayers[i], blipCoords)
                    end
                end
            end
        end
    end
end

RegisterNetEvent('fb_growing:updateGrowth')
AddEventHandler('fb_growing:updateGrowth', function()
    local currentTime = os.time() * 1000 
    
    for i, pot in pairs(placedPots) do
        if pot.waterLevel >= Config.GrowthStages[pot.stage or 1].minWater 
        and pot.lightLevel >= Config.GrowthStages[pot.stage or 1].minLight 
        and pot.fertilizerLevel >= Config.GrowthStages[pot.stage or 1].minFertilizer 
        and pot.state ~= "empty" then
            local elapsedTime = currentTime - (pot.plantTime or 0)
            local currentStage = pot.stage or 1

            if elapsedTime >= Config.GrowthStages[currentStage].duration then
                local newStage = currentStage + 1
                if newStage <= 4 then
                    pot.stage = newStage
                    pot.plantTime = currentTime

                    -- Notify Police at Stage 3 (Flowering)
                    if newStage == 3 then
                        NotifyPolice(vector3(pot.x, pot.y, pot.z))
                    end

                    if pot.state == "weed" then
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

                    MySQL.Async.execute('UPDATE placed_pots SET stage = @stage, plantTime = @plantTime, model = @model WHERE id = @id', {
                        ['@stage'] = newStage,
                        ['@plantTime'] = currentTime,
                        ['@model'] = pot.model,
                        ['@id'] = i
                    })

                    TriggerClientEvent('fb_drugs:syncPot', -1, i, pot)
                end
            end
        end
    end
end)

ESX.RegisterUsableItem('flowerpot', function(source)
    TriggerClientEvent('fb_drugs:useFlowerPot', source)
end)

ESX.RegisterUsableItem('purplelight', function(source)
    TriggerClientEvent('fb_drugs:usePurpleLight', source)
end)

-- ============================================================================
-- Sechoir (Drying Rack) Events
-- ============================================================================

-- Handle placing weed on drying rack
RegisterServerEvent('fb_drugs:placeWeedOnSechoir')
AddEventHandler('fb_drugs:placeWeedOnSechoir', function(sechoirId, weedAmount)
    local playerId = source
    local player = ESX.GetPlayerFromId(playerId)
    
    if not placedSechoirs[sechoirId] then
        TriggerClientEvent('esx:showNotification', playerId, "~r~Erreur: SÃ©choir introuvable.")
        return
    end

    if sechoirWeedData[sechoirId] then
        TriggerClientEvent('esx:showNotification', playerId, "~r~Ce sÃ©choir est dÃ©jÃ  utilisÃ©.")
        return
    end

    local weedCount = exports.ox_inventory:GetItemCount(playerId, "weed")
    
    if weedAmount <= weedCount then
        -- Remove weed from inventory
        exports.ox_inventory:RemoveItem(playerId, "weed", weedAmount)
        
        -- Store drying data
        local dryingEntry = {
            id = nil, -- Will be set after insert
            sechoir_id = sechoirId,
            weedAmount = weedAmount,
            owner = player.identifier,
            timestamp = os.time(),
            dryingProgress = 0,
            dryingStartTime = os.time(),
            hasFan = false,
        }
        
        -- Save to database
        MySQL.Async.insert(
            "INSERT INTO sechoirs_weed (sechoir_id, owner, weed_amount, timestamp, drying_progress) VALUES (@sechoir_id, @owner, @amount, @timestamp, @progress)",
            {
                ['@sechoir_id'] = sechoirId,
                ['@owner'] = player.identifier,
                ['@amount'] = weedAmount,
                ['@timestamp'] = os.time(),
                ['@progress'] = 0,
            },
            function(insertId)
                dryingEntry.id = insertId
                sechoirWeedData[sechoirId] = dryingEntry
                
                -- Sync to all clients
                TriggerClientEvent('fb_drugs:updateSechoirsWithWeed', -1, sechoirWeedData)
                TriggerClientEvent('esx:showNotification', playerId, "~g~Weed placÃ©e sur le sÃ©choir.")
            end
        )
    else
        TriggerClientEvent('esx:showNotification', playerId, "~r~Vous n'avez pas assez de cannabis.")
    end
end)

-- Harvest dried weed
RegisterServerEvent('fb_drugs:harvestSechoir')
AddEventHandler('fb_drugs:harvestSechoir', function(sechoirId)
    local playerId = source
    local player = ESX.GetPlayerFromId(playerId)
    local data = sechoirWeedData[sechoirId]

    if data and data.dryingProgress >= 100 then
        -- Calculate reward (e.g. 1 pouch per 1 weed, or whatever ratio)
        -- Assuming 1 weed -> 1 dried weed pouch (or similar item)
        -- Let's check config for reward item. If not set, default to 'weed_pooch' or 'marijuana'
        local rewardItem = "marijuana" 
        local rewardAmount = data.weedAmount

        if exports.ox_inventory:CanCarryItem(playerId, rewardItem, rewardAmount) then
            exports.ox_inventory:AddItem(playerId, rewardItem, rewardAmount)
            
            -- Remove from memory
            sechoirWeedData[sechoirId] = nil
            
            -- Remove from DB
            if data.id then
                MySQL.Async.execute("DELETE FROM sechoirs_weed WHERE id = @id", {
                    ['@id'] = data.id
                })
            end

            -- Sync
            TriggerClientEvent('fb_drugs:updateSechoirsWithWeed', -1, sechoirWeedData)
            TriggerClientEvent('esx:showNotification', playerId, "~g~Vous avez rÃ©coltÃ© " .. rewardAmount .. "x Marijuana")
        else
            TriggerClientEvent('esx:showNotification', playerId, "~r~Votre inventaire est plein.")
        end
    else
        TriggerClientEvent('esx:showNotification', playerId, "~r~Ce n'est pas encore sec ou vide.")
    end
end)

RegisterNetEvent('fb_drugs:placeSechoir')
AddEventHandler('fb_drugs:placeSechoir', function(position, rotation)
    print("DEBUG: Received fb_drugs:placeSechoir", source)
    local playerId = source
    local player = ESX.GetPlayerFromId(playerId)
    local identifier = player.identifier

    -- Check inventory item
    local count = exports.ox_inventory:GetItemCount(playerId, "sechoir")
    print("DEBUG: Item count for sechoir:", count)
    if count >= 1 then
        exports.ox_inventory:RemoveItem(playerId, "sechoir", 1)

        local newSechoir = {
            owner = identifier,
            x = position.x,
            y = position.y,
            z = position.z,
            heading = rotation,
            model = Config.SechoirModel or "bkr_prop_weed_dry_01a"
        }
        print("DEBUG: Inserting sechoir into DB", json.encode(newSechoir))

        MySQL.Async.insert('INSERT INTO placed_sechoirs (owner, x, y, z, heading, model) VALUES (@owner, @x, @y, @z, @heading, @model)', {
            ['@owner'] = newSechoir.owner,
            ['@x'] = newSechoir.x,
            ['@y'] = newSechoir.y,
            ['@z'] = newSechoir.z,
            ['@heading'] = newSechoir.heading,
            ['@model'] = newSechoir.model
        }, function(insertId)
            print("DEBUG: Inserted with ID", insertId)
            newSechoir.id = insertId
            placedSechoirs[insertId] = newSechoir
            TriggerClientEvent('fb_drugs:syncSechoirs', -1, placedSechoirs, sechoirWeedData)
            TriggerClientEvent('esx:showNotification', playerId, "~g~SÃ©choir placÃ©")
        end)
    else
        print("DEBUG: Player does not have sechoir item")
        TriggerClientEvent('esx:showNotification', playerId, "~r~Vous n'avez pas de sÃ©choir")
    end
end)

RegisterNetEvent('fb_drugs:placeFan')
AddEventHandler('fb_drugs:placeFan', function(position, rotation, modelHash)
    print("DEBUG: Received fb_drugs:placeFan", source)
    local playerId = source
    local player = ESX.GetPlayerFromId(playerId)
    local identifier = player.identifier

    -- Check inventory item
    local count = exports.ox_inventory:GetItemCount(playerId, "fan")
    print("DEBUG: Item count for fan:", count)
    
    if count >= 1 then
        exports.ox_inventory:RemoveItem(playerId, "fan", 1)

        local newFan = {
            owner = identifier,
            x = position.x,
            y = position.y,
            z = position.z,
            heading = rotation,
            model = modelHash or Config.FanModels[1] or "v_res_fa_fan"
        }
        print("DEBUG: Inserting fan into DB", json.encode(newFan))

        MySQL.Async.insert('INSERT INTO placed_fans (owner, x, y, z, heading, model) VALUES (@owner, @x, @y, @z, @heading, @model)', {
            ['@owner'] = newFan.owner,
            ['@x'] = newFan.x,
            ['@y'] = newFan.y,
            ['@z'] = newFan.z,
            ['@heading'] = newFan.heading,
            ['@model'] = newFan.model
        }, function(insertId)
            print("DEBUG: Inserted fan with ID", insertId)
            newFan.id = insertId
            placedFans[insertId] = newFan
            TriggerClientEvent('fb_drugs:syncFans', -1, placedFans)
            TriggerClientEvent('esx:showNotification', playerId, "~g~Ventilateur placÃ©")
        end)
    else
        print("DEBUG: Player does not have fan item")
        TriggerClientEvent('esx:showNotification', playerId, "~r~Vous n'avez pas de ventilateur")
    end
end)

function LoadFansFromDatabase()
    MySQL.Async.fetchAll('SELECT * FROM placed_fans', {}, function(fans)
        if fans then
            for _, fan in ipairs(fans) do
                placedFans[fan.id] = fan
            end
        end
        TriggerClientEvent('fb_drugs:syncFans', -1, placedFans)
    end)
end

function LoadSechoirsFromDatabase()
    MySQL.Async.fetchAll('SELECT * FROM placed_sechoirs', {}, function(sechoirs)
        if sechoirs then
            for _, sechoir in ipairs(sechoirs) do
                placedSechoirs[sechoir.id] = sechoir
            end
        end
        
        -- Load weed on sechoirs
         MySQL.Async.fetchAll('SELECT * FROM sechoirs_weed', {}, function(weeds)
            if weeds then
                for _, weed in ipairs(weeds) do
                    sechoirWeedData[weed.sechoir_id] = {
                        id = weed.id,
                        sechoir_id = weed.sechoir_id,
                        weedAmount = weed.weed_amount,
                        owner = weed.owner,
                        timestamp = weed.timestamp,
                        dryingProgress = weed.drying_progress or 0
                    }
                end
            end
            TriggerClientEvent('fb_drugs:syncSechoirs', -1, placedSechoirs, sechoirWeedData)
        end)
    end)
end

Citizen.CreateThread(function()
	while true do
		Wait(60000) -- Update every 60 seconds
		
        -- Update sechoir drying progress
        for sechoirId, data in pairs(sechoirWeedData) do
            if data.dryingProgress < 100 then
                -- Calculate increment based on 60s interval
                -- Config.DryingTime is in seconds.
                -- Progress per minute = 100 / (TotalMinutes) = 100 / (DryingTime / 60)
                local increment = 100 / (Config.DryingTime / 60)
                
                -- Check for fans (simple check from stored status or distance)
                -- We can check distance to placedFans if we want dynamic check
                local sechoir = placedSechoirs[sechoirId]
                if sechoir then
                    for _, fan in pairs(placedFans) do
                        local dist = #(vector3(sechoir.x, sechoir.y, sechoir.z) - vector3(fan.x, fan.y, fan.z))
                        if dist < (Config.FanDetectionRange or 3.0) then
                            increment = increment * (Config.FanBoostMultiplier or 2.0)
                            break
                        end
                    end
                end

                data.dryingProgress = data.dryingProgress + increment
                if data.dryingProgress > 100 then data.dryingProgress = 100 end
                
                -- Update DB (using sechoirs_weed table)
                if data.id then
                     MySQL.Async.execute("UPDATE sechoirs_weed SET drying_progress = @progress WHERE id = @id", {
                         ['@progress'] = data.dryingProgress,
                         ['@id'] = data.id
                     })
                end
            end
        end
        TriggerClientEvent('fb_drugs:updateSechoirsWithWeed', -1, sechoirWeedData)
    end
end)
RegisterNetEvent('fb_drugs:requestSechoirs', function()
    local src = source
    TriggerClientEvent('fb_drugs:syncSechoirs', src, placedSechoirs, sechoirWeedData)
end)

RegisterNetEvent('fb_drugs:pickupSechoir', function(sechoirId)
    local src = source
    local sechoir = placedSechoirs[sechoirId]
    
    if sechoir then
        if sechoirWeedData[sechoirId] and sechoirWeedData[sechoirId].weedAmount > 0 then
            TriggerClientEvent('esx:showNotification', src, "~r~Videz le séchoir avant de le récupérer.")
            return
        end
        
        if exports.ox_inventory:CanCarryItem(src, 'sechoir', 1) then
            if exports.ox_inventory:AddItem(src, 'sechoir', 1) then
                placedSechoirs[sechoirId] = nil
                MySQL.Async.execute('DELETE FROM placed_sechoirs WHERE id = @id', {['@id'] = sechoirId})
                TriggerClientEvent('fb_drugs:syncSechoirs', -1, placedSechoirs, sechoirWeedData)
                TriggerClientEvent('esx:showNotification', src, '~g~Séchoir récupéré.')
            end
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Pas assez de place dans l'inventaire.")
        end
    end
end)
