-- Animal Management System - Client Side
-- Handles animal spawning, stats, UI, and interactions

-- Initialize ESX and ox_inventory
local ESX = exports.es_extended:getSharedObject()
local oxInventory = exports.ox_inventory

-- State tracking
local spawnedAnimals = {}  -- Entity -> animal data mapping
local animalDUIs = {}  -- Entity -> DUI object mapping
local duiVisibility = {}  -- Entity -> visibility boolean
local isProgressBusy = false
local syncAnimalMetadata = nil  -- Function reference (defined later)
local updateAnimalUI = nil  -- Function reference (defined later)
local maxDisplayedFaces = 5

-- Critical thresholds tracking
local criticalAlerts = {}  -- Entity -> {stat -> alerted}

-- Follow task tracking
local followTasks = {}  -- Entity -> follow task data

-- Stat decay timer
local statDecayTickInterval = 60000
local followTaskRefreshInterval = 3500

-- DUI configuration from Config
local duiScale = Config.DUI.scale
local duiOffsetZ = Config.DUI.offsetZ
local duiDrawDistance = Config.DUI.drawDistance
local duiRemoveDistance = Config.DUI.removeDistance

-- Valid stat names
local validStats = {
    thirst = true,
    hunger = true,
    energy = true,
    happiness = true
}

-- Critical threshold messages
local criticalMessages = {
    thirst = "~o~Votre animal a très soif",
    hunger = "~o~Votre animal a très faim",
    energy = "~o~Votre animal est épuisé",
    happiness = "~o~Votre animal semble triste"
}

-- Utility: Extract label from various input formats
local function extractLabel(input)
    if input == nil then
        return nil
    end
    
    if type(input) == "table" then
        input = input.label or input.name or input.value or input[1]
    end
    
    if input == nil then
        return nil
    end
    
    -- Trim whitespace
    local str = tostring(input):gsub("^%s+", ""):gsub("%s+$", "")
    
    if str == "" then
        return nil
    end
    
    -- Limit to 60 characters
    if #str > 60 then
        str = str:sub(1, 60)
    end
    
    return str
end

-- Utility: Process face memory list (friends/enemies)
local function processFaceList(input, maxCount)
    if input == nil then
        return nil
    end
    
    local result = {}
    local seen = {}
    
    local function addFace(face)
        local label = extractLabel(face)
        if not label then return end
        
        local lowerLabel = label:lower()
        if seen[lowerLabel] then return end
        
        table.insert(result, label)
        seen[lowerLabel] = true
    end
    
    if type(input) == "table" then
        for _, face in ipairs(input) do
            addFace(face)
            if maxCount and #result >= maxCount then
                break
            end
        end
        
        -- Check for value/label/name field
        local singleValue = input.value or input.label or input.name
        if singleValue and (not maxCount or #result < maxCount) then
            addFace(singleValue)
        end
    else
        addFace(input)
    end
    
    -- Trim if over limit
    if maxCount and #result > maxCount then
        while #result > maxCount do
            table.remove(result)
        end
    end
    
    return #result > 0 and result or nil
end

-- Utility: Process face memory structure
local function processFaceMemory(input)
    local memory = {
        friend = nil,
        enemy = nil
    }
    
    if type(input) == "table" then
        memory.friend = processFaceList(input.friend or input.friends, maxDisplayedFaces)
        memory.enemy = processFaceList(input.enemy or input.enemies, maxDisplayedFaces)
    else
        local label = extractLabel(input)
        if label then
            memory.friend = {label}
        end
    end
    
    return memory
end

-- Utility: Format face list for display
local function formatFaceList(list)
    if type(list) ~= "table" or #list == 0 then
        return "nil"
    end
    
    return table.concat(list, ", ")
end

-- Create default animal metadata
local function createDefaultMetadata()
    return {
        thirst = 100,
        hunger = 100,
        energy = 100,
        happiness = 100,
        customName = nil,
        phoneNumber = nil,
        animalId = nil,
        appearance = nil,
        faceMemory = {
            friend = nil,
            enemy = nil
        }
    }
end

-- Sanitize and validate animal metadata
local function sanitizeMetadata(metadata)
    local result = createDefaultMetadata()
    
    if not metadata then
        metadata = {}
    end
    
    -- Process face memory
    result.faceMemory = processFaceMemory(metadata.faceMemory)
    
    -- Copy and validate each field
    for key, value in pairs(metadata) do
        if key == "appearance" then
            if type(value) == "table" then
                result.appearance = {
                    component = tonumber(value.component) or 0,
                    drawable = tonumber(value.drawable) or 0,
                    texture = tonumber(value.texture) or 0
                }
            end
        elseif key == "animalId" then
            if value ~= nil and value ~= "" then
                result.animalId = tostring(value)
            end
        elseif key ~= "faceMemory" then
            result[key] = value
        end
    end
    
    return result
end

-- Clamp stat value between 0 and 100
local function clampStat(value)
    value = tonumber(value) or 0
    if value < 0 then return 0 end
    if value > 100 then return 100 end
    return value
end

-- Check and notify critical stat thresholds
local function checkCriticalThresholds(entity, metadata)
    if not Config.CriticalThresholds then return end
    
    criticalAlerts[entity] = criticalAlerts[entity] or {}
    local alerts = criticalAlerts[entity]
    
    for stat, threshold in pairs(Config.CriticalThresholds) do
        if validStats[stat] then
            local value = clampStat(metadata[stat])
            
            if value <= threshold then
                if not alerts[stat] then
                    local message = criticalMessages[stat] or "~o~Votre animal est dans un état critique"
                    ESX.ShowNotification(string.format("%s", message, math.floor(value)))
                    alerts[stat] = true
                end
            else
                alerts[stat] = nil
            end
        end
    end
    
    -- Clean up if no alerts
    if next(alerts) == nil then
        criticalAlerts[entity] = nil
    end
end

-- Adjust animal stats by delta values
local function adjustStats(entity, deltas, options)
    options = options or {}
    
    if type(deltas) ~= "table" then
        return false, "INVALID_DELTAS"
    end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    local metadata = animalData.metadata
    local changed = false
    
    for stat, delta in pairs(deltas) do
        if validStats[stat] and delta ~= 0 then
            local oldValue = clampStat(metadata[stat])
            local newValue = clampStat(oldValue + delta)
            
            if newValue ~= oldValue then
                metadata[stat] = newValue
                changed = true
            end
        end
    end
    
    if changed then
        if options.updateUi ~= false then
            updateAnimalUI(entity)
        end
        
        if options.sync ~= false then
            syncAnimalMetadata(entity)
        end
        
        if options.skipAlerts ~= true then
            checkCriticalThresholds(entity, metadata)
        end
    end
    
    return changed, metadata
end

-- Apply deltas with multiplier
local function applyDeltas(targetDeltas, sourceDeltas, multiplier)
    if type(sourceDeltas) ~= "table" then return end
    
    multiplier = multiplier or 1.0
    
    for stat, delta in pairs(sourceDeltas) do
        if validStats[stat] and delta ~= 0 then
            targetDeltas[stat] = (targetDeltas[stat] or 0) + (delta * multiplier)
        end
    end
end

-- Attempt an action with cost/reward system
local function attemptAction(entity, actionName, params)
    params = params or {}
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    local metadata = animalData.metadata
    local actions = Config.AnimalActions or {}
    local action = actions[actionName]
    
    if not action then
        return true, nil, metadata
    end
    
    -- Check if action should be refused
    local refusalReason = nil
    local energy = clampStat(metadata.energy)
    local hunger = clampStat(metadata.hunger)
    local thirst = clampStat(metadata.thirst)
    local happiness = clampStat(metadata.happiness)
    
    -- Critical checks
    if energy <= 0 then
        refusalReason = "LOW_ENERGY_CRITICAL"
    elseif hunger <= 0 then
        refusalReason = "LOW_HUNGER"
    elseif thirst <= 0 then
        refusalReason = "LOW_THIRST"
    elseif happiness <= 0 then
        refusalReason = "LOW_HAPPINESS"
    end
    
    -- Force refusal check
    if not refusalReason and action.forceRefuseBelowEnergy then
        if energy < action.forceRefuseBelowEnergy then
            refusalReason = "LOW_ENERGY_CRITICAL"
        end
    end
    
    -- Probabilistic refusals
    if not refusalReason and action.minEnergy and energy < action.minEnergy then
        local chance = action.refusalChanceLowEnergy or action.refusalChance or 0.5
        if chance >= 1.0 or chance > math.random() then
            refusalReason = "LOW_ENERGY"
        end
    end
    
    if not refusalReason and action.minHunger and hunger < action.minHunger then
        local chance = action.refusalChanceLowHunger or action.refusalChance or 0.5
        if chance >= 1.0 or chance > math.random() then
            refusalReason = "LOW_HUNGER"
        end
    end
    
    if not refusalReason and action.minThirst and thirst < action.minThirst then
        local chance = action.refusalChanceLowThirst or action.refusalChance or 0.5
        if chance >= 1.0 or chance > math.random() then
            refusalReason = "LOW_THIRST"
        end
    end
    
    if not refusalReason and action.minHappiness and happiness < action.minHappiness then
        local chance = action.refusalChanceLowHappiness or action.refusalChance or 0.5
        if chance >= 1.0 or chance > math.random() then
            refusalReason = "LOW_HAPPINESS"
        end
    end
    
    -- Base refusal chance
    if not refusalReason and action.baseRefusalChance and action.baseRefusalChance > 0 then
        if math.random() < action.baseRefusalChance then
            refusalReason = "BASE_REFUSAL"
        end
    end
    
    -- Apply refusal penalty
    if refusalReason then
        if action.refusalPenalty then
            adjustStats(entity, action.refusalPenalty)
        end
        return false, refusalReason, metadata
    end
    
    -- Calculate costs and rewards
    local costs = {}
    local rewards = {}
    
    applyDeltas(costs, action.costs, -1)
    
    if action.costsPerVariant and params.variant then
        applyDeltas(costs, action.costsPerVariant[params.variant], -1)
    end
    
    if params.extraCosts then
        applyDeltas(costs, params.extraCosts, -1)
    end
    
    if action.costsPerDistance and params.distance then
        local multiplier = action.costsPerDistance.multiplier or 1.0
        local distanceCosts = action.costsPerDistance.costs
        if type(distanceCosts) == "table" then
            applyDeltas(costs, distanceCosts, -params.distance * multiplier)
        end
    end
    
    applyDeltas(rewards, action.rewards, 1)
    
    if action.rewardsPerVariant and params.variant then
        applyDeltas(rewards, action.rewardsPerVariant[params.variant], 1)
    end
    
    if params.extraRewards then
        applyDeltas(rewards, params.extraRewards, 1)
    end
    
    -- Apply costs and rewards
    local statsChanged = false
    
    if next(costs) then
        if adjustStats(entity, costs, {sync = false}) then
            statsChanged = true
        end
    end
    
    if next(rewards) then
        if adjustStats(entity, rewards, {sync = false}) then
            statsChanged = true
        end
    end
    
    if statsChanged then
        syncAnimalMetadata(entity)
    end
    
    return true, nil, metadata, costs, rewards
end

-- Get a copy of animal metadata
local function getAnimalStats(entity)
    local animalData = spawnedAnimals[entity]
    if not animalData or not animalData.metadata then
        return nil
    end
    
    local copy = {}
    for key, value in pairs(animalData.metadata) do
        if type(value) == "table" then
            local innerCopy = {}
            for k, v in pairs(value) do
                innerCopy[k] = v
            end
            copy[key] = innerCopy
        else
            copy[key] = value
        end
    end
    
    return copy
end

-- Convert various coordinate formats to vector3
local function toVector3(input)
    if not input then return nil end
    
    if type(input) == "vector3" then
        return input
    end
    
    if type(input) == "table" then
        local x = tonumber(input.x)
        local y = tonumber(input.y)
        local z = tonumber(input.z)
        
        if x and y and z then
            return vector3(x + 0.0, y + 0.0, z + 0.0)
        end
    end
    
    if type(input) == "number" then
        return vector3(input + 0.0, 0.0, 0.0)
    end
    
    return nil
end

-- Stop follow task for an animal
local function stopFollowTask(entity, options)
    local taskData = followTasks[entity]
    if taskData then
        followTasks[entity] = nil
    end
    
    if DoesEntityExist(entity) and IsEntityAPed(entity) then
        if not (options and options.keepTask) then
            ClearPedTasks(entity)
            TaskStandStill(entity, 1000)
        end
        SetPedKeepTask(entity, false)
    end
    
    return taskData ~= nil
end

-- Helper: Set follow task on ped
local function applyFollowTask(animalPed, targetPed, preset)
    if not DoesEntityExist(animalPed) or not DoesEntityExist(targetPed) then
        return
    end
    
    local offsetY = preset.offsetY
    if offsetY == nil then
        offsetY = -(preset.distance or 1.5)
    end
    
    TaskFollowToOffsetOfEntity(
        animalPed,
        targetPed,
        preset.offsetX or 0.0,
        offsetY,
        preset.offsetZ or 0.0,
        preset.taskSpeed or preset.speed or 4.0,
        -1,
        preset.distance or 1.0,
        true
    )
    
    SetPedKeepTask(animalPed, true)
    SetBlockingOfNonTemporaryEvents(animalPed, true)
    SetPedMoveRateOverride(animalPed, preset.moveRate or 1.0)
    SetPedMinMoveBlendRatio(animalPed, preset.moveRate or 1.0)
end

-- Command: Follow player
local function commandFollow(entity, variant, options)
    if not DoesEntityExist(entity) or not IsEntityAPed(entity) then
        return false, "INVALID_ENTITY"
    end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    variant = tonumber(variant) or 1
    if variant < 1 then variant = 1 end
    
    local ownerPed = (options and options.ownerPed) or PlayerPedId()
    
    if not DoesEntityExist(ownerPed) then
        return false, "NO_OWNER"
    end
    
    local animalPos = GetEntityCoords(entity)
    local ownerPos = GetEntityCoords(ownerPed)
    local distance = #(animalPos - ownerPos)
    
    -- Check if action is allowed
    local success, reason, metadata = attemptAction(entity, "follow", {
        variant = variant,
        distance = distance
    })
    
    if not success then
        return false, reason, metadata
    end
    
    stopFollowTask(entity, {keepTask = true})
    
    local preset = (Config.FollowSpeeds and Config.FollowSpeeds[variant]) or {}
    
    ClearPedTasks(entity)
    applyFollowTask(entity, ownerPed, preset)
    
    -- Get drain configuration
    local actionConfig = (Config.AnimalActions and Config.AnimalActions.follow) or {}
    local drainPerMin = actionConfig.drainPerMinute and actionConfig.drainPerMinute[variant]
    
    local drainDeltas = nil
    if drainPerMin then
        drainDeltas = {}
        for stat, value in pairs(drainPerMin) do
            if validStats[stat] and value ~= 0 then
                drainDeltas[stat] = -math.abs(value)
            end
        end
        
        if next(drainDeltas) == nil then
            drainDeltas = nil
        end
    end
    
    if not drainDeltas then
        drainDeltas = {energy = -1.0}
    end
    
    -- Register follow task
    followTasks[entity] = {
        ownerPed = ownerPed,
        variant = variant,
        preset = preset,
        drainDeltas = drainDeltas,
        nextDrain = GetGameTimer() + statDecayTickInterval,
        nextTaskRefresh = GetGameTimer() + followTaskRefreshInterval,
        exhaustedNotified = false
    }
    
    return true, nil, metadata
end

-- Command: Go to location
local function commandGoTo(entity, coords)
    if not DoesEntityExist(entity) or not IsEntityAPed(entity) then
        return false, "INVALID_ENTITY"
    end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    coords = toVector3(coords)
    if not coords then
        return false, "INVALID_COORDS"
    end
    
    local animalPos = GetEntityCoords(entity)
    local distance = #(animalPos - coords)
    
    local success, reason, metadata = attemptAction(entity, "go_to", {
        distance = distance
    })
    
    if not success then
        return false, reason, metadata
    end
    
    stopFollowTask(entity, {keepTask = true})
    ClearPedTasks(entity)
    
    TaskGoToCoordAnyMeans(entity, coords.x, coords.y, coords.z, 2.0, 0, 0, 786603, 0.0)
    SetPedKeepTask(entity, true)
    
    -- Monitor completion
    CreateThread(function()
        local timeout = GetGameTimer() + 20000
        
        repeat
            if not DoesEntityExist(entity) then break end
            
            local currentPos = GetEntityCoords(entity)
            if #(currentPos - coords) <= 1.2 then break end
            if GetGameTimer() >= timeout then break end
            
            Wait(300)
        until false
        
        if DoesEntityExist(entity) then
            ClearPedTasks(entity)
            TaskStandStill(entity, 4000)
            SetPedKeepTask(entity, false)
        end
    end)
    
    return true, nil, metadata
end

-- Command: Look at location
local function commandLookAt(entity, coords)
    if not DoesEntityExist(entity) or not IsEntityAPed(entity) then
        return false, "INVALID_ENTITY"
    end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    coords = toVector3(coords)
    if not coords then
        return false, "INVALID_COORDS"
    end
    
    local animalPos = GetEntityCoords(entity)
    local distance = #(animalPos - coords)
    
    local success, reason, metadata = attemptAction(entity, "look", {
        distance = distance
    })
    
    if not success then
        return false, reason, metadata
    end
    
    stopFollowTask(entity, {keepTask = true})
    ClearPedTasks(entity)
    TaskStandStill(entity, 1500)
    TaskTurnPedToFaceCoord(entity, coords.x, coords.y, coords.z, 1500)
    
    CreateThread(function()
        Wait(2000)
        if DoesEntityExist(entity) then
            TaskLookAtCoord(entity, coords.x, coords.y, coords.z, 5000, 2048, 2)
            TaskStandStill(entity, 4000)
            SetPedKeepTask(entity, false)
        end
    end)
    
    return true, nil, metadata
end

-- Get entity attached to player (if any)
-- Exported for external use
local function GetMyCarriedAnimal()
    local playerPed = PlayerPedId()
    for entity, _ in pairs(spawnedAnimals) do
        if DoesEntityExist(entity) and IsEntityAttachedToEntity(entity, playerPed) then
            return entity
        end
    end
    return nil
end

exports("GetMyCarriedAnimal", GetMyCarriedAnimal)

-- Helper: Play caress animation
local function playCaressAnimation(animalPed, playerPed)
    if not DoesEntityExist(animalPed) or not IsEntityAPed(animalPed) then
        return
    end
    
    RequestAnimDict("creatures@rottweiler@player_action@")
    while not HasAnimDictLoaded("creatures@rottweiler@player_action@") do
        Wait(10)
    end
    
    TaskTurnPedToFaceEntity(animalPed, playerPed, 1000)
    TaskPlayAnim(animalPed, "creatures@rottweiler@player_action@", "dog_action_a", 6.0, -6.0, 3000, 0, 0, false, false, false)
    RemoveAnimDict("creatures@rottweiler@player_action@")
end

-- Command: Caress animal
local function commandCaress(entity, options)
    if not DoesEntityExist(entity) or not IsEntityAPed(entity) then
        return false, "INVALID_ENTITY"
    end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    local playerPed = (options and options.playerPed) or PlayerPedId()
    
    local success, reason, metadata = attemptAction(entity, "caress", {})
    
    if not success then
        return false, reason, metadata
    end
    
    stopFollowTask(entity, {keepTask = true})
    playCaressAnimation(entity, playerPed)
    
    return true, nil, metadata
end

-- Thread: Monitor follow tasks
CreateThread(function()
    while true do
        if next(followTasks) == nil then
            Wait(1000)
        else
            local now = GetGameTimer()
            local toRemove = {}
            
            for entity, task in pairs(followTasks) do
                if not DoesEntityExist(entity) or not spawnedAnimals[entity] then
                    table.insert(toRemove, {entity = entity})
                else
                    -- Validate owner
                    local ownerPed = task.ownerPed
                    if not ownerPed or not DoesEntityExist(ownerPed) then
                        ownerPed = PlayerPedId()
                        task.ownerPed = ownerPed
                    end
                    
                    if not ownerPed or not DoesEntityExist(ownerPed) then
                        table.insert(toRemove, {entity = entity})
                    else
                        -- Ensure preset exists
                        if not task.preset then
                            task.preset = (Config.FollowSpeeds and Config.FollowSpeeds[task.variant]) or {}
                        end
                        
                        -- Refresh follow task periodically
                        if task.nextTaskRefresh == nil or now >= task.nextTaskRefresh then
                            applyFollowTask(entity, ownerPed, task.preset)
                            task.nextTaskRefresh = now + followTaskRefreshInterval
                        end
                        
                        -- Apply stat drain
                        if task.drainDeltas and (task.nextDrain == nil or now >= task.nextDrain) then
                            adjustStats(entity, task.drainDeltas)
                            task.nextDrain = now + statDecayTickInterval
                            
                            -- Check for exhaustion
                            local metadata = spawnedAnimals[entity] and spawnedAnimals[entity].metadata
                            if metadata then
                                if metadata.energy <= 0.5 then
                                    if not task.exhaustedNotified then
                                        ESX.ShowNotification("~r~Votre animal est trop fatigué pour continuer à suivre.")
                                        task.exhaustedNotified = true
                                    end
                                    table.insert(toRemove, {entity = entity})
                                else
                                    task.exhaustedNotified = false
                                end
                            end
                        end
                    end
                end
            end
            
            -- Clean up removed tasks
            for _, item in ipairs(toRemove) do
                stopFollowTask(item.entity)
            end
            
            Wait(300)
        end
    end
end)

-- Apply item effects to animal
local function applyItemEffects(entity, itemConfig)
    if not itemConfig then return end
    
    local deltas = {}
    
    -- Process effects table
    if type(itemConfig.effects) == "table" then
        applyDeltas(deltas, itemConfig.effects, 1)
    end
    
    -- Process single effect
    if itemConfig.effect and itemConfig.amount then
        if validStats[itemConfig.effect] then
            deltas[itemConfig.effect] = (deltas[itemConfig.effect] or 0) + itemConfig.amount
        end
    end
    
    -- Apply thirst penalty for food
    local thirstPenalty = Config.ThirstPenaltyPerHunger or 0
    if thirstPenalty > 0 and itemConfig.hydrationPenalty ~= false then
        local hungerGain = deltas.hunger
        if hungerGain and hungerGain > 0 then
            local penalty = hungerGain * thirstPenalty
            if penalty > 0 then
                deltas.thirst = (deltas.thirst or 0) - penalty
            end
        end
    end
    
    if next(deltas) then
        adjustStats(entity, deltas)
    end
end

-- Sync metadata to server
syncAnimalMetadata = function(entity)
    local animalData = spawnedAnimals[entity]
    if not animalData or not animalData.metadata then return end
    
    local animalId = animalData.metadata.animalId
    if not animalId or animalId == "" then return end
    
    TriggerServerEvent("fb_animals:syncAnimalMetadata", animalData.itemName, animalData.metadata)
end

-- Build UI update payload
local function buildUIPayload(entity)
    local animalData = spawnedAnimals[entity]
    if not animalData or not animalData.metadata then
        return nil
    end
    
    local metadata = animalData.metadata
    local hasName = metadata.customName ~= nil
    
    return {
        action = "updatePot",
        data = {
            visible = duiVisibility[entity] ~= false,
            title = hasName and metadata.customName or "???",
            subtitle = hasName and (metadata.phoneNumber or "Sans numéro") or "Sans collier",
            icon = animalData.animalConfig.icon,
            plantType = hasName and animalData.animalConfig.type or "empty",
            growthLevel = hasName and 100 or 0,
            waterLevel = math.floor(metadata.thirst or 100),
            lightLevel = math.floor(metadata.hunger or 100),
            fertilizerLevel = math.floor(metadata.energy or 100),
            happinessLevel = math.floor(metadata.happiness or 100)
        }
    }
end

-- Generate hash for UI state
local function hashUIState(payload)
    if not payload or not payload.data then
        return nil
    end
    
    local data = payload.data
    local hasStats = data.plantType ~= "empty"
    
    if hasStats then
        return table.concat({
            data.visible and 1 or 0,
            data.title or "",
            data.subtitle or "",
            data.waterLevel or 0,
            data.lightLevel or 0,
            data.fertilizerLevel or 0,
            data.happinessLevel or 0
        }, ":")
    else
        return table.concat({
            data.visible and 1 or 0,
            data.title or "",
            data.subtitle or ""
        }, ":")
    end
end

-- Set progress busy state
local function setProgressBusy(busy)
    isProgressBusy = busy or false
end

RegisterNetEvent("fb_animals:setProgressBusy")
AddEventHandler("fb_animals:setProgressBusy", setProgressBusy)

-- Continuation of Animal Management System - Client Side

-- Wait for progress completion (continued)
local function waitForProgress(callback)
    if isProgressBusy then
        Citizen.CreateThread(function()
            repeat
                Wait(50)
            until not isProgressBusy
            callback()
        end)
        return
    end
    
    -- Check for rprogress
    local rprogress = exports and exports.rprogress
    if rprogress then
        local success, isRunning = pcall(function()
            if rprogress.IsRunning then
                return rprogress:IsRunning()
            end
            return false
        end)
        
        if success and isRunning then
            Citizen.CreateThread(function()
                local stillRunning = true
                while stillRunning do
                    Wait(50)
                    local ok, running = pcall(function()
                        return rprogress:IsRunning()
                    end)
                    if not ok or not running then
                        stillRunning = false
                    end
                end
                callback()
            end)
            return
        end
    end
    
    callback()
end

-- Get or create DUI for entity
local function getOrCreateDUI(entity)
    if animalDUIs[entity] then
        return animalDUIs[entity]
    end
    
    if not DoesEntityExist(entity) then
        return nil
    end
    
    local url = string.format("nui://fb_animals/html/index.html?animal=%s", entity)
    local duiObj = CreateDui(url, Config.DUI.width, Config.DUI.height)
    
    if not duiObj then
        return nil
    end
    
    local txdName = string.format("animaldui_txd_%s", entity)
    local txnName = string.format("animaldui_txn_%s", entity)
    
    local txd = CreateRuntimeTxd(txdName)
    CreateRuntimeTextureFromDuiHandle(txd, txnName, GetDuiHandle(duiObj))
    
    animalDUIs[entity] = {
        duiObj = duiObj,
        txdName = txdName,
        txnName = txnName,
        scale = Config.DUI.scale,
        offsetZ = Config.DUI.offsetZ,
        lastHash = nil,
        lastSent = 0
    }
    
    return animalDUIs[entity]
end

-- Destroy DUI for entity
local function destroyDUI(entity)
    local dui = animalDUIs[entity]
    if not dui then return end
    
    SetDuiUrl(dui.duiObj, "about:blank")
    DestroyDui(dui.duiObj)
    animalDUIs[entity] = nil
end

-- Update DUI with current state
updateAnimalUI = function(entity)
    local dui = animalDUIs[entity]
    if not dui or not dui.duiObj then return end
    
    local payload = buildUIPayload(entity)
    if not payload then return end
    
    local hash = hashUIState(payload)
    local now = GetGameTimer()
    
    -- Only send if changed or enough time passed
    if hash ~= dui.lastHash or (now - dui.lastSent) > Config.DUI.updateInterval then
        SendDuiMessage(dui.duiObj, json.encode(payload))
        dui.lastHash = hash
        dui.lastSent = now
    end
end

-- Normalize vector
local function normalizeVector(vec)
    local length = math.sqrt(vec.x * vec.x + vec.y * vec.y + vec.z * vec.z)
    if length > 0 then
        return vector3(vec.x / length, vec.y / length, vec.z / length)
    end
    return vec
end

-- Draw DUI in 3D space
local function drawDUI(entity)
    local dui = animalDUIs[entity]
    if not dui or not duiVisibility[entity] then
        return
    end
    
    if not DoesEntityExist(entity) then
        destroyDUI(entity)
        return
    end
    
    local camPos = GetGameplayCamCoord()
    local entityPos = GetEntityCoords(entity)
    local distance = #(camPos - entityPos)
    
    if distance > duiDrawDistance then
        return
    end
    
    -- Calculate DUI position and orientation
    local pos = vector3(entityPos.x, entityPos.y, entityPos.z + dui.offsetZ)
    local forward = vector3(pos.x - camPos.x, pos.y - camPos.y, 0.0)
    forward = normalizeVector(forward)
    
    local halfWidth = dui.scale / 2.0
    local halfHeight = halfWidth * Config.DUI.aspect
    
    local up = vector3(0.0, 0.0, 1.0)
    local right = normalizeVector(vector3(
        forward.y * up.z - forward.z * up.y,
        forward.z * up.x - forward.x * up.z,
        forward.x * up.y - forward.y * up.x
    ))
    
    -- Calculate corners
    local topLeft = pos - (right * halfHeight) + (up * halfWidth)
    local bottomLeft = pos - (right * halfHeight) - (up * halfWidth)
    local bottomRight = pos + (right * halfHeight) - (up * halfWidth)
    local topRight = pos + (right * halfHeight) + (up * halfWidth)
    
    -- Draw two triangles
    DrawTexturedPoly(
        topLeft.x, topLeft.y, topLeft.z,
        bottomLeft.x, bottomLeft.y, bottomLeft.z,
        bottomRight.x, bottomRight.y, bottomRight.z,
        255, 255, 255, 255,
        dui.txdName, dui.txnName,
        0.0, 0.0, 1.0, 0.0, 1.0, 1.0,
        1.0, 1.0, 1.0
    )
    
    DrawTexturedPoly(
        topLeft.x, topLeft.y, topLeft.z,
        bottomRight.x, bottomRight.y, bottomRight.z,
        topRight.x, topRight.y, topRight.z,
        255, 255, 255, 255,
        dui.txdName, dui.txnName,
        0.0, 0.0, 1.0, 1.0, 1.0, 1.0,
        1.0, 0.0, 1.0
    )
end

-- Spawn animal entity
local function spawnAnimal(itemName, slot, metadata)
    local animalConfig = Config.Animals[itemName]
    if not animalConfig then
        ESX.ShowNotification("~r~Configuration animale introuvable")
        return
    end
    
    -- Ensure only one animal at a time
    for entity, data in pairs(spawnedAnimals) do
        if DoesEntityExist(entity) then
            ESX.ShowNotification("~r~Vous avez déjà un animal de sorti")
            return
        else
            destroyDUI(entity)
            spawnedAnimals[entity] = nil
            duiVisibility[entity] = nil
        end
    end
    
    metadata = sanitizeMetadata(metadata)
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local playerHeading = GetEntityHeading(playerPed)
    local forward = GetEntityForwardVector(playerPed)
    local spawnPos = playerPos + (forward * 2.0)
    
    local modelHash = GetHashKey(animalConfig.model)
    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(10)
    end
    
    local ped = CreatePed(28, modelHash, spawnPos.x, spawnPos.y, spawnPos.z, playerHeading, true, false)
    
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 17, true)
    SetPedRelationshipGroupHash(ped, GetHashKey("PLAYER"))
    SetPedDefaultComponentVariation(ped)
    
    -- Apply appearance
    if metadata.appearance then
        local app = metadata.appearance
        SetPedComponentVariation(ped, app.component, app.drawable, app.texture, 0)
    end
    
    spawnedAnimals[ped] = {
        itemName = itemName,
        slot = slot,
        metadata = metadata,
        animalConfig = animalConfig
    }
    
    duiVisibility[ped] = true
    
    SetModelAsNoLongerNeeded(modelHash)
    return ped
end

-- Despawn animal entity
local function despawnAnimal(entity, saveToInventory)
    if not DoesEntityExist(entity) then return end
    
    local animalData = spawnedAnimals[entity]
    if not animalData then return end
    
    if saveToInventory then
        TriggerServerEvent("fb_animals:updateItemMetadata", animalData.itemName, animalData.slot, animalData.metadata)
    end
    
    stopFollowTask(entity)
    DeleteEntity(entity)
    destroyDUI(entity)
    spawnedAnimals[entity] = nil
    duiVisibility[entity] = nil
    criticalAlerts[entity] = nil
end

-- Thread: Manage DUI creation/destruction based on distance
Citizen.CreateThread(function()
    while true do
        local waitTime = 1000
        local playerPos = GetEntityCoords(PlayerPedId())
        
        for entity, data in pairs(spawnedAnimals) do
            if DoesEntityExist(entity) then
                local entityPos = GetEntityCoords(entity)
                local distance = #(playerPos - entityPos)
                
                if distance < duiRemoveDistance then
                    if not animalDUIs[entity] then
                        getOrCreateDUI(entity)
                        updateAnimalUI(entity)
                    end
                    waitTime = 500
                elseif distance > duiRemoveDistance + 5.0 then
                    destroyDUI(entity)
                end
            end
        end
        
        Wait(waitTime)
    end
end)

-- Thread: Draw all DUIs
Citizen.CreateThread(function()
    while true do
        for entity, dui in pairs(animalDUIs) do
            drawDUI(entity)
        end
        Wait(0)
    end
end)

-- Thread: Update DUI states periodically
Citizen.CreateThread(function()
    while true do
        for entity, dui in pairs(animalDUIs) do
            updateAnimalUI(entity)
        end
        Wait(Config.DUI.updateInterval or 1500)
    end
end)

-- Thread: Automatic stat decay
Citizen.CreateThread(function()
    while true do
        local interval = Config.StatsTickInterval or 15000
        Wait(interval)
        
        if next(spawnedAnimals) ~= nil then
            local deltaSeconds = interval / 1000.0
            local degradation = Config.StatsDegradation or {}
            
            local toSync = {}
            
            for entity, data in pairs(spawnedAnimals) do
                if DoesEntityExist(entity) then
                    local deltas = {}
                    
                    for stat, rate in pairs(degradation) do
                        if validStats[stat] and rate ~= 0 then
                            deltas[stat] = -(rate * deltaSeconds)
                        end
                    end
                    
                    if next(deltas) then
                        if adjustStats(entity, deltas, {sync = false}) then
                            toSync[entity] = true
                        end
                    end
                end
            end
            
            for entity in pairs(toSync) do
                if spawnedAnimals[entity] then
                    syncAnimalMetadata(entity)
                end
            end
        end
    end
end)

-- Event: Update metadata from server
RegisterNetEvent("fb_animals:updateMetadata")
AddEventHandler("fb_animals:updateMetadata", function(entityOrNetId, updates)
    local entity = entityOrNetId
    if type(entity) == "number" and not spawnedAnimals[entity] and NetworkDoesNetworkIdExist(entity) then
        entity = NetworkGetEntityFromNetworkId(entity)
    end

    local animalData = spawnedAnimals[entity]
    if not animalData then return end
    
    for key, value in pairs(updates) do
        animalData.metadata[key] = value
    end
    
    syncAnimalMetadata(entity)
    updateAnimalUI(entity)
    checkCriticalThresholds(entity, animalData.metadata)
end)

-- Event: Start item use animation
RegisterNetEvent("fb_animals:startItemAnimation")
AddEventHandler("fb_animals:startItemAnimation", function(entityOrNetId, itemConfig)
    local entity = entityOrNetId
    -- Si c'est un NetID (envoyé par le serveur), on le convertit en entité
    if type(entity) == "number" and not spawnedAnimals[entity] and NetworkDoesNetworkIdExist(entity) then
        entity = NetworkGetEntityFromNetworkId(entity)
    end

    local animalData = spawnedAnimals[entity]
    if not animalData or not DoesEntityExist(entity) then return end
    
    local playerPed = PlayerPedId()
    local animalPos = GetEntityCoords(entity)
    local playerPos = GetEntityCoords(playerPed)
    local distance = #(animalPos - playerPos)
    
    if distance > 3.0 then
        ESX.ShowNotification("~r~Vous êtes trop loin de l'animal")
        return
    end
    
    TaskTurnPedToFaceEntity(playerPed, entity, 1000)
    Wait(1000)
    
    local rprogress = exports and exports.rprogress
    if rprogress and rprogress.Custom then
        TriggerEvent("fb_animals:setProgressBusy", true)
        rprogress:Custom({
            Duration = itemConfig.duration or 4000,
            Label = "",
            DisableControls = {Mouse = false, Player = true, Vehicle = false},
            Animation = {
                animDict = itemConfig.animation.dict,
                anim = itemConfig.animation.name,
                flags = itemConfig.animation.flag
            },
            onComplete = function()
                TriggerEvent("fb_animals:setProgressBusy", false)
                applyItemEffects(entity, itemConfig)
            end,
            onCancel = function()
                TriggerEvent("fb_animals:setProgressBusy", false)
            end
        })
    else
        Wait(itemConfig.duration or 4000)
        applyItemEffects(entity, itemConfig)
    end
end)

-- Exports
function IsAnimalEntity(entity)
    return spawnedAnimals[entity] ~= nil
end

exports("IsAnimalEntity", IsAnimalEntity)

function GetAnimalData(entity)
    return spawnedAnimals[entity]
end

exports("GetAnimalData", GetAnimalData)
exports("GetAnimalStats", getAnimalStats)
exports("AdjustAnimalStats", adjustStats)
exports("AttemptAnimalAction", attemptAction)
exports("CommandAnimalFollow", commandFollow)
exports("StopAnimalFollow", stopFollowTask)
exports("CommandAnimalGoTo", commandGoTo)
exports("CommandAnimalLookAt", commandLookAt)
exports("CommandAnimalCaress", commandCaress)

function ToggleAnimalDUI(entity, visible)
    if not spawnedAnimals[entity] then
        return false
    end
    
    duiVisibility[entity] = visible
    
    if not visible then
        destroyDUI(entity)
    else
        getOrCreateDUI(entity)
        updateAnimalUI(entity)
    end
    
    return true
end

exports("ToggleAnimalDUI", ToggleAnimalDUI)

function IsAnimalDUIVisible(entity)
    return duiVisibility[entity] or false
end

exports("IsAnimalDUIVisible", IsAnimalDUIVisible)

function GetClosestOwnedAnimal(maxDistance)
    maxDistance = maxDistance or 25.0
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    
    local closest = nil
    local closestDist = maxDistance
    
    for entity, data in pairs(spawnedAnimals) do
        if DoesEntityExist(entity) then
            local entityPos = GetEntityCoords(entity)
            local distance = #(playerPos - entityPos)
            
            if distance < closestDist then
                closest = entity
                closestDist = distance
            end
        end
    end
    
    return closest, closestDist
end

exports("GetClosestOwnedAnimal", GetClosestOwnedAnimal)

function CycleAnimalAppearance(entity)
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false, "NOT_SPAWNED"
    end
    
    if not DoesEntityExist(entity) then
        return false, "ENTITY_GONE"
    end
    
    -- Find component with variations
    local component = nil
    for i = 0, 11 do
        if GetNumberOfPedDrawableVariations(entity, i) > 1 then
            component = i
            break
        end
    end
    
    -- Try texture variations
    if not component then
        for i = 0, 11 do
            local drawable = GetPedDrawableVariation(entity, i)
            if GetNumberOfPedTextureVariations(entity, i, drawable) > 1 then
                component = i
                break
            end
        end
    end
    
    if not component then
        return false, "NO_VARIATIONS"
    end
    
    local currentDrawable = GetPedDrawableVariation(entity, component)
    local currentTexture = GetPedTextureVariation(entity, component)
    local maxDrawables = GetNumberOfPedDrawableVariations(entity, component)
    local maxTextures = GetNumberOfPedTextureVariations(entity, component, currentDrawable)
    
    local newDrawable = currentDrawable
    local newTexture = currentTexture + 1
    
    if newTexture >= maxTextures then
        newTexture = 0
        newDrawable = currentDrawable + 1
        if newDrawable >= maxDrawables then
            newDrawable = 0
        end
    end
    
    SetPedComponentVariation(entity, component, newDrawable, newTexture, 0)
    
    animalData.metadata.appearance = {
        component = component,
        drawable = newDrawable,
        texture = newTexture
    }
    
    syncAnimalMetadata(entity)
    
    return true, animalData.metadata.appearance
end

exports("CycleAnimalAppearance", CycleAnimalAppearance)

-- Extract slot from various formats
local function extractSlot(itemData, slotData)
    local slot = nil
    
    if type(slotData) == "table" then
        slot = slotData.slot or slotData.id or slotData[1]
    elseif slotData then
        slot = slotData
    end
    
    if not slot and type(itemData) == "table" then
        if type(itemData.slot) == "table" then
            slot = itemData.slot.slot
        else
            slot = itemData.slot or (itemData.metadata and itemData.metadata.slot)
        end
    end
    
    if type(slot) == "string" then
        slot = tonumber(slot)
    end
    
    if type(slot) ~= "number" then
        return nil
    end
    
    slot = math.floor(slot)
    if slot < 1 then
        return nil
    end
    
    return slot
end

-- Event: Use animal item
RegisterNetEvent("fb_animals:useAnimalItem")
AddEventHandler("fb_animals:useAnimalItem", function(itemData, slotData)
    local itemName = itemData.name
    local slot = extractSlot(itemData, slotData)
    
    if not slot then
        ESX.ShowNotification("~r~Impossible d'identifier l'emplacement de l'animal dans l'inventaire")
        return
    end
    
    ESX.TriggerServerCallback("fb_animals:getItemMetadata", function(metadata)
        metadata = sanitizeMetadata(metadata)
        
        ESX.TriggerServerCallback("fb_animals:consumeAnimalItem", function(success, result)
            if not success then return end
            
            local finalMetadata = (result and result.metadata) or metadata
            finalMetadata = sanitizeMetadata(finalMetadata)
            
            local entity = spawnAnimal(itemName, slot, finalMetadata)
            if entity then
                local currentData = GetAnimalData(entity)
                local syncMetadata = (currentData and currentData.metadata) or finalMetadata
                TriggerServerEvent("fb_animals:syncAnimalMetadata", itemName, syncMetadata)
            end
        end, itemName, slot, metadata)
    end, itemName, slot)
end)

-- Wrapper for spawning
local function useAnimalItem(itemData, slotData)
    TriggerEvent("fb_animals:useAnimalItem", itemData, slotData)
end

exports("useAnimalItem", useAnimalItem)
exports("spawnAnimal", useAnimalItem)

-- Retrieve animal back to inventory
function RetrieveAnimal(entity)
    local animalData = spawnedAnimals[entity]
    if not animalData then
        return false
    end
    
    TriggerServerEvent("fb_animals:retrieveAnimal", animalData.itemName, animalData.metadata)
    
    stopFollowTask(entity)
    DeleteEntity(entity)
    destroyDUI(entity)
    spawnedAnimals[entity] = nil
    duiVisibility[entity] = nil
    
    return true
end

exports("RetrieveAnimal", RetrieveAnimal)

-- Event: Client use item request (Food/Water)
RegisterNetEvent("fb_animals:client:useItem")
AddEventHandler("fb_animals:client:useItem", function(itemName, itemConfig)
    local entity, distance = GetClosestOwnedAnimal(3.0)
    
    if not entity then
        ESX.ShowNotification("~r~Aucun animal à proximité pour donner cet item")
        return
    end

    if itemConfig.allowedTypes then
        local animalData = spawnedAnimals[entity]
        local animalType = animalData.animalConfig.type
        local allowed = false
        for _, type in ipairs(itemConfig.allowedTypes) do
            if type == animalType then
                allowed = true
                break
            end
        end
        
        if not allowed then
            ESX.ShowNotification("~r~Cet item n'est pas adapté pour cet animal")
            return
        end
    end

    -- Gestion du collier (nommer l'animal)
    if itemConfig.effect == "collar" then
        Citizen.CreateThread(function()
            AddTextEntry('FBA_NAME_ANIMAL', "Nom de l'animal")
            DisplayOnscreenKeyboard(1, "FBA_NAME_ANIMAL", "", "", "", "", "", 30)
            
            while UpdateOnscreenKeyboard() == 0 do
                DisableAllControlActions(0)
                Wait(0)
            end
            
            if UpdateOnscreenKeyboard() == 1 then
                local name = GetOnscreenKeyboardResult()
                if name and name ~= "" then
                    local netId = NetworkGetNetworkIdFromEntity(entity)
                    TriggerServerEvent("fb_animals:setAnimalName", netId, name, itemName)
                else
                    ESX.ShowNotification("~r~Nom invalide")
                end
            end
        end)
        return
    end
    
    local netId = NetworkGetNetworkIdFromEntity(entity)
    TriggerServerEvent("fb_animals:consumeItem", itemName, netId)
end)