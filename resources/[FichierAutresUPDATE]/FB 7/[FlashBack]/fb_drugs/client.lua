local isPlacingPot = false
local highlightedObject = nil
local placedPots = {}
local closestPotIndex = nil
local ox_inventory = exports.ox_inventory
local instructionalButtonsScaleform = nil

-- Drying System Variables
local spawnedSechoirs = {}
local sechoirWeedData = {}
local spawnedFans = {}
local sechoirProps = {}
local sechoirWeedProps = {}
local isPlacingSechoir = false
local isPlacingFan = false
local placementProp = nil

-- --- PORTED DRYING SYSTEM EVENTS & LOGIC ---

RegisterNetEvent('fb_drugs:syncSechoirs')
AddEventHandler('fb_drugs:syncSechoirs', function(sechoirs, weedData)
    print("DEBUG: Received syncSechoirs", json.encode(sechoirs))
    spawnedSechoirs = sechoirs
    sechoirWeedData = weedData or {}
    SpawnSechoirs()
    UpdateSechoirWeedProps()
end)

RegisterNetEvent('fb_drugs:updateSechoirsWithWeed')
AddEventHandler('fb_drugs:updateSechoirsWithWeed', function(weedData)
    sechoirWeedData = weedData
    UpdateSechoirWeedProps()
end)

RegisterNetEvent('fb_drugs:syncFans')
AddEventHandler('fb_drugs:syncFans', function(fans)
    -- Remove old fans
    for k, v in pairs(spawnedFans) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end
    spawnedFans = {}

    -- Spawn new fans
    for k, v in pairs(fans) do
        local model = v.model
        if type(model) == 'string' then model = GetHashKey(model) end
        
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end

        local fanObj = CreateObject(model, v.x, v.y, v.z, false, false, false)
        SetEntityHeading(fanObj, v.heading or 0.0)
        PlaceObjectOnGroundProperly(fanObj)
        FreezeEntityPosition(fanObj, true)
        
        -- Start fan animation if applicable
        if Config.FanBladeAnimSpeed and Config.FanBladeAnimSpeed > 0 then
            -- Note: Simple rotation logic might be needed if not using an animated prop
            -- For v_res_fa_fan, it might be an animated prop or need rotation
        end
        
        spawnedFans[k] = fanObj
    end
end)

function SpawnSechoirs()
    -- Sync props with spawnedSechoirs
    for id, sechoir in pairs(spawnedSechoirs) do
        if not sechoirProps[id] or not DoesEntityExist(sechoirProps[id]) then
             local model = sechoir.model or Config.SechoirModel or "bkr_prop_weed_dry_01a"
             if type(model) == 'string' then model = GetHashKey(model) end
             RequestModel(model)
             while not HasModelLoaded(model) do Wait(0) end
             
             local prop = CreateObject(model, sechoir.x, sechoir.y, sechoir.z, false, false, false)
             SetEntityHeading(prop, sechoir.heading or 0.0)
             PlaceObjectOnGroundProperly(prop)
             FreezeEntityPosition(prop, true)
             sechoirProps[id] = prop
        end
    end
    
    -- Cleanup removed sechoirs
    for id, prop in pairs(sechoirProps) do
        if not spawnedSechoirs[id] then
            if DoesEntityExist(prop) then DeleteEntity(prop) end
            sechoirProps[id] = nil
        end
    end
end

function UpdateSechoirWeedProps()
    -- Attach weed props to sechoirs if they have weed
    for id, data in pairs(sechoirWeedData) do
        if sechoirProps[id] and DoesEntityExist(sechoirProps[id]) then
             if not sechoirWeedProps[id] then
                 -- Spawn weed prop and attach
                 local weedModelName = Config.Buds and Config.Buds.Model or "bkr_prop_weed_bud_02b"
                 local weedModel = GetHashKey(weedModelName) 
                 RequestModel(weedModel)
                 while not HasModelLoaded(weedModel) do Wait(0) end
                 
                 local sechoirCoords = GetEntityCoords(sechoirProps[id])
                 local weedProp = CreateObject(weedModel, sechoirCoords.x, sechoirCoords.y, sechoirCoords.z, false, false, false)
                 
                 -- Attach to sechoir (adjust offset for table)
                 local heightOffset = Config.Buds and Config.Buds.HeightOffset or 0.25
                 AttachEntityToEntity(weedProp, sechoirProps[id], 0, 0.0, 0.0, heightOffset, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                 sechoirWeedProps[id] = weedProp
             end
        end
    end
    
    -- Cleanup weed props if no weed data
    for id, prop in pairs(sechoirWeedProps) do
        if not sechoirWeedData[id] then
            if DoesEntityExist(prop) then DeleteEntity(prop) end
            sechoirWeedProps[id] = nil
        end
    end
end

-- Interaction Thread for Sechoirs
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        for id, sechoir in pairs(spawnedSechoirs) do
            if sechoirProps[id] and DoesEntityExist(sechoirProps[id]) then
                local dist = #(coords - vector3(sechoir.x, sechoir.y, sechoir.z))
                if dist < 2.0 then
                    sleep = 0
                    local weedData = sechoirWeedData[id]
                    
                    if weedData then
                        -- Has weed, show progress
                        local progress = math.floor(weedData.dryingProgress or 0)
                        
                        -- Draw Text 3D
                        DrawText3D(sechoir.x, sechoir.y, sechoir.z + 1.5, "Séchage: " .. progress .. "%")
                        
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

-- Exports for Ox Inventory
exports('sechoir', function(data, slot)
    StartPlacingSechoir()
end)

exports('fan', function(data, slot)
    StartPlacingFan()
end)

local lightSources = {}
local showDUI = true

-- DUI Configuration
local DUIConfig = {
    width = 512,
    height = 512,
    scale = 1.0, 
    offsetZ = 1.0,
    aspect = 1.34 -- 430/320
}

local potDUIs = {}
local duiDrawDistance = 15.0
local createdPotObjects = {}

-- Variables pour le systeme de sechage (Portage)
local spawnedSechoirs = {}
local sechoirProps = {}
local sechoirWeedData = {}
local sechoirWeedProps = {}
local spawnedFans = {}
local isPlacingSechoir = false
local isPlacingFan = false
local placementProp = nil

local function normalizeVector(vec)
    local length = math.sqrt(vec.x * vec.x + vec.y * vec.y + vec.z * vec.z)
    if length > 0 then
        return vector3(vec.x / length, vec.y / length, vec.z / length)
    end
    return vec
end

local function destroyDUI(potIndex)
    if potDUIs[potIndex] then
        if potDUIs[potIndex].duiObj then
            DestroyDui(potDUIs[potIndex].duiObj)
        end
        potDUIs[potIndex] = nil
    end
end

local function UpdatePotDUI(potIndex, potData)
    if not potDUIs[potIndex] then return end
    
    local state = potData.state or "empty"
    local stateConfig = Config.PotStates[state]
    local stage = tonumber(potData.stage) or 1
    
    if stage < 1 then stage = 1 end
    if stage > 4 then stage = 4 end

    local title = stateConfig and stateConfig.title or "Pot"
    local subtitle = ""
    
    if state ~= "empty" and stateConfig and stateConfig.subtitle then
        if type(stateConfig.subtitle) == "table" then
            subtitle = stateConfig.subtitle[stage] or stateConfig.subtitle[1] or ""
        else
            subtitle = stateConfig.subtitle or ""
        end
    else
        subtitle = stateConfig and stateConfig.subtitle or ""
    end

    local icon = ""
    if state ~= "empty" and stateConfig then
        -- Assuming icons are named similarly to textures or just generic icons
        -- Adjust this mapping based on available icons in html/icons/
        icon = (state == "weed" and "weed.png") or (state == "coke" and "coke.png") or "default.png"
    end

    local growthValue = (state ~= "empty") and (stage * 25) or 0
    
    local message = {
        type = "updatePot",
        visible = true,
        title = title,
        subtitle = subtitle,
        icon = icon,
        evolution = growthValue,
        water = potData.waterLevel or 0,
        light = potData.lightLevel or 0,
        fertilizer = potData.fertilizerLevel or 0
    }
    
    SendDuiMessage(potDUIs[potIndex].duiObj, json.encode(message))
    -- print("DUI update sent for pot " .. potIndex)
end

local function getOrCreateDUI(potIndex, entity)
    if potDUIs[potIndex] then
        return potDUIs[potIndex]
    end
    
    if not DoesEntityExist(entity) then
        return nil
    end
    
    local resourceName = GetCurrentResourceName()
    local url = string.format("nui://%s/html/index.html", resourceName)
    local duiObj = CreateDui(url, DUIConfig.width, DUIConfig.height)
    if not duiObj then
        print("Failed to create DUI object")
        return nil
    end
    
    local txdName = string.format("potdui_txd_%s", potIndex)
    local txnName = string.format("potdui_txn_%s", potIndex)
    local txd = CreateRuntimeTxd(txdName)
    CreateRuntimeTextureFromDuiHandle(txd, txnName, GetDuiHandle(duiObj))
    
    print("DUI created for pot " .. potIndex .. " handle: " .. GetDuiHandle(duiObj))

    potDUIs[potIndex] = {
        duiObj = duiObj,
        txdName = txdName,
        txnName = txnName,
        scale = DUIConfig.scale,
        offsetZ = DUIConfig.offsetZ
    }
    
    -- Send initial data
    if placedPots[potIndex] then
        UpdatePotDUI(potIndex, placedPots[potIndex])
    end
    
    return potDUIs[potIndex]
end

local function drawDUI(potIndex, entity)
    if not showDUI then return end
    
    local dui = potDUIs[potIndex]
    if not dui then return end
    
    if not DoesEntityExist(entity) then
        destroyDUI(potIndex)
        return
    end
    
    local camPos = GetGameplayCamCoord()
    local entityPos = GetEntityCoords(entity)
    local distance = #(camPos - entityPos)
    
    if distance > duiDrawDistance then
        return
    end
    
    local pos = vector3(entityPos.x, entityPos.y, entityPos.z + dui.offsetZ)
    local forward = vector3(pos.x - camPos.x, pos.y - camPos.y, 0.0)
    forward = normalizeVector(forward)
    
    local halfWidth = dui.scale / 2.0
    local halfHeight = halfWidth * (1.0 / DUIConfig.aspect)
    
    local up = vector3(0.0, 0.0, 1.0)
    local right = normalizeVector(vector3(
        forward.y * up.z - forward.z * up.y,
        forward.z * up.x - forward.x * up.z,
        forward.x * up.y - forward.y * up.x
    ))
    
    local topLeft = pos - (right * halfWidth) + (up * halfHeight)
    local bottomLeft = pos - (right * halfWidth) - (up * halfHeight)
    local bottomRight = pos + (right * halfWidth) - (up * halfHeight)
    local topRight = pos + (right * halfWidth) + (up * halfHeight)
    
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

Citizen.CreateThread(function()
    while true do
        local wait = 500
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        
        if showDUI and createdPotObjects and next(createdPotObjects) then
            for potIndex, entity in pairs(createdPotObjects) do
                if DoesEntityExist(entity) then
                    local dist = #(coords - GetEntityCoords(entity))
                    if dist < duiDrawDistance then
                        wait = 0
                        local dui = getOrCreateDUI(potIndex, entity)
                        if dui then
                            drawDUI(potIndex, entity)
                        end
                    else
                        destroyDUI(potIndex)
                    end
                end
            end
        end
        
        Wait(wait)
    end
end)

function SetupInstructionalButtons()
    if instructionalButtonsScaleform then
        SetScaleformMovieAsNoLongerNeeded(instructionalButtonsScaleform)
    end
    
    instructionalButtonsScaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    
    while not HasScaleformMovieLoaded(instructionalButtonsScaleform) do
        Wait(0)
    end
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "CLEAR_ALL")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "SET_CLEAR_SPACE")
    PushScaleformMovieFunctionParameterInt(200)
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(0)
    ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, 24, true)) 
    PushScaleformMovieFunctionParameterString("Placer un objet")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(1)
    ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(2, 73, true)) 
    PushScaleformMovieFunctionParameterString("Arrêter de placer")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(instructionalButtonsScaleform, "SET_BACKGROUND_COLOUR")
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(80)
    PopScaleformMovieFunctionVoid()
    
    return instructionalButtonsScaleform
end

function CreatePotObjects()
    if not createdPotObjects then
        createdPotObjects = {}
    end
    if not placedPots or not next(placedPots) then
        return
    end

    local defaultModel = Config.PotModel
    if type(defaultModel) == "string" then
        defaultModel = GetHashKey(defaultModel)
    end
    RequestModel(defaultModel)
    Citizen.Wait(100)
    local newPots = {}
    for i, pot in pairs(placedPots) do
        if not createdPotObjects[i] or not DoesEntityExist(createdPotObjects[i]) then
            newPots[i] = pot
        end
    end

    for i, pot in pairs(newPots) do
        local hash = defaultModel
        
        if pot.model then
            if type(pot.model) == "string" then
                if tonumber(pot.model) ~= nil then
                    hash = tonumber(pot.model)
                else
                    hash = GetHashKey(pot.model)
                end
            elseif type(pot.model) == "number" then
                hash = pot.model
            end
        end
        
        if not HasModelLoaded(hash) then
            RequestModel(hash)
            Citizen.Wait(50)
        end
        
        if HasModelLoaded(hash) then
            local zOffset = 0.0
            if pot.stage >= 3 then
                if pot.state == "weed" then
                    if pot.stage == 3 then
                        zOffset = -2.5
                    elseif pot.stage == 4 then
                        zOffset = -2.5
                    end
                elseif pot.state == "coke" then
                    if pot.stage == 3 then
                        zOffset = -2.5
                    elseif pot.stage == 4 then
                        zOffset = -2.5
                    end
                end
            end
            
            local object = CreateObject(hash, pot.x, pot.y, pot.z + zOffset, false, false, true)
            SetEntityHeading(object, pot.heading or 0.0)
            FreezeEntityPosition(object, true)
            SetEntityAsMissionEntity(object, true, true)
            SetEntityDrawOutlineColor(object, 0, 0, 0, 0)
            SetEntityLodDist(object, 500)
            createdPotObjects[i] = object
        elseif HasModelLoaded(defaultModel) then
            local object = CreateObject(defaultModel, pot.x, pot.y, pot.z, false, false, true)
            SetEntityHeading(object, pot.heading or 0.0)
            FreezeEntityPosition(object, true)
            SetEntityAsMissionEntity(object, true, true)
            createdPotObjects[i] = object
        end
    end

    SetModelAsNoLongerNeeded(defaultModel)
end

function IsPotOwnedByPlayer(pot)
    local playerServerId = GetPlayerServerId(PlayerId())
    return pot.owner == playerServerId
end

RegisterNetEvent('fb_growing:syncPots')
AddEventHandler('fb_growing:syncPots', function(pots)
    for potIndex, object in pairs(createdPotObjects) do
        if not pots[potIndex] then
            if DoesEntityExist(object) then
                DeleteEntity(object)
            end
            createdPotObjects[potIndex] = nil
        end
    end
    
    placedPots = pots
    CreatePotObjects()
end)

RegisterNetEvent('fb_growing:updatePot')
AddEventHandler('fb_growing:updatePot', function(index, data)
    if placedPots[index] then
        local x = placedPots[index].x
        local y = placedPots[index].y
        local z = placedPots[index].z
        local heading = placedPots[index].heading
        for k, v in pairs(data) do
            placedPots[index][k] = v
        end
        placedPots[index].x = x
        placedPots[index].y = y
        placedPots[index].z = z
        placedPots[index].heading = heading
        if data.model and createdPotObjects[index] then
            DeleteEntity(createdPotObjects[index])
            createdPotObjects[index] = nil
            local hash = GetHashKey(data.model)
            RequestModel(hash)
            
            Citizen.CreateThread(function()
                local timeout = 1000
                local start = GetGameTimer()
                
                while not HasModelLoaded(hash) and GetGameTimer() - start < timeout do
                    Citizen.Wait(0)
                end
                
                if HasModelLoaded(hash) then
                    local zOffset = 0.0
                    if data.model == "bkr_prop_weed_lrg_01a" then
                        zOffset = -2.5 
                    elseif data.model == "bkr_prop_weed_lrg_01b" then
                        zOffset = -2.5 
                    end
                    
                    local object = CreateObject(hash, x, y, z + zOffset, false, false, true)
                    SetEntityHeading(object, heading or 0.0)
                    FreezeEntityPosition(object, true)
                    SetEntityAsMissionEntity(object, true, true)
                    createdPotObjects[index] = object
                else
                    print(string.format("^1Erreur lors du chargement du modèle %s^7", data.model))
                end
                
                SetModelAsNoLongerNeeded(hash)
            end)
        end
        
        UpdatePotDUI(index, placedPots[index])
    end
end)

-- Dans client.lua, modifiez la fonction RegisterNetEvent('fb_drugs:syncPot')
RegisterNetEvent('fb_drugs:syncPot')
AddEventHandler('fb_drugs:syncPot', function(potIndex, potData)
    if placedPots[potIndex] then
        local oldStage = placedPots[potIndex].stage
        local newStage = potData.stage
        
        -- Mettre à jour toutes les données
        placedPots[potIndex] = potData
        
        -- Si le stage ou le modèle a changé, recréer l'objet
        if oldStage ~= newStage or potData.model ~= placedPots[potIndex].model then
            -- Supprimer l'ancien objet s'il existe
            if createdPotObjects[potIndex] and DoesEntityExist(createdPotObjects[potIndex]) then
                DeleteEntity(createdPotObjects[potIndex])
                createdPotObjects[potIndex] = nil
            end
            
            -- Créer le nouvel objet avec le bon modèle
            local hash = potData.model
            if type(hash) == "string" then
                hash = GetHashKey(hash)
            end
            
            if not HasModelLoaded(hash) then
                RequestModel(hash)
                while not HasModelLoaded(hash) do
                    Wait(10)
                end
            end
            
            -- Calculer le zOffset en fonction du stage
            local zOffset = 0.0
            if potData.stage >= 3 then
                if potData.state == "weed" then
                    if potData.stage == 3 then
                        zOffset = -2.5
                    elseif potData.stage == 4 then
                        zOffset = -2.5
                    end
                elseif potData.state == "coke" then
                    if potData.stage == 3 then
                        zOffset = -2.5
                    elseif potData.stage == 4 then
                        zOffset = -2.5
                    end
                end
            end
            
            -- Créer le nouvel objet
            local object = CreateObject(hash, potData.x, potData.y, potData.z + zOffset, false, false, true)
            SetEntityHeading(object, potData.heading or 0.0)
            FreezeEntityPosition(object, true)
            SetEntityAsMissionEntity(object, true, true)
            createdPotObjects[potIndex] = object
        end
        
        UpdatePotDUI(potIndex, placedPots[potIndex])
    end
end)

RegisterNetEvent('fb_growing:updatePotWater')
AddEventHandler('fb_growing:updatePotWater', function(potIndex, newWaterLevel)
    if placedPots[potIndex] then
        placedPots[potIndex].waterLevel = newWaterLevel
        UpdatePotDUI(potIndex, placedPots[potIndex])
    end
end)

function StartPlacingLight()
    local playerPed = PlayerPedId()
    local remainingLights = exports.ox_inventory:GetItemCount('purplelight', nil, true) or 0

    if remainingLights <= 0 then
        ESX.ShowNotification("~r~Vous n'avez pas de lumières dans votre inventaire")
        return
    end

    isPlacingLight = true

    -- Animation de portage
    if Config.Animations.PlacingLight then
        LoadAnimDict(Config.Animations.PlacingLight.Dictionary)
        TaskPlayAnim(playerPed, Config.Animations.PlacingLight.Dictionary, Config.Animations.PlacingLight.Clip, 8.0, -8.0, -1, Config.Animations.PlacingLight.Flag, 0, false, false, false)
    end

    local instructionalButtonsScaleform = SetupInstructionalButtons()
    DisableControlActions(true)
    
    Citizen.CreateThread(function()
        local validPlacement = false
        local lightPosition = nil
        local continuePlacing = true
        
        while isPlacingLight and continuePlacing do
            Wait(0)
            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 24, true) -- LEFT CLICK
            DisableControlAction(0, 25, true) -- RIGHT CLICK
            DisableControlAction(0, 140, true) -- R
            DisableControlAction(0, 141, true) -- Q
            DisableControlAction(0, 142, true) -- RIGHT CLICK
            
            DrawScaleformMovieFullscreen(instructionalButtonsScaleform, 255, 255, 255, 255, 0)
            
            local playerCoords = GetEntityCoords(playerPed)
            local playerHeading = GetEntityHeading(playerPed)
            local lightHeading = (playerHeading + 180.0) % 360.0
            local forward = 1.5
            local forwardX = playerCoords.x + forward * math.sin(-math.rad(playerHeading))
            local forwardY = playerCoords.y + forward * math.cos(-math.rad(playerHeading))
            local groundZ = playerCoords.z - 0.95
            local found, groundZ = GetGroundZFor_3dCoord(forwardX, forwardY, playerCoords.z + 1.0, true)
            
            if not found then
                groundZ = playerCoords.z - 0.95
            end
            
            lightPosition = vector3(forwardX, forwardY, groundZ)
            
            if highlightedObject and DoesEntityExist(highlightedObject) then
                DeleteEntity(highlightedObject)
                highlightedObject = nil
            end
            
            highlightedObject = CreateObject(`prop_worklight_01a`, lightPosition.x, lightPosition.y, lightPosition.z, false, false, false)
            SetEntityHeading(highlightedObject, lightHeading)
            SetEntityAlpha(highlightedObject, 150, false)
            SetEntityCollision(highlightedObject, false, false)

            local lightDir = vector3(math.sin(-math.rad(lightHeading)), math.cos(-math.rad(lightHeading)), 0)
            local markerPos = vector3(
                lightPosition.x + lightDir.x * Config.LightRange * 0.5, 
                lightPosition.y + lightDir.y * Config.LightRange * 0.5, 
                lightPosition.z - 0.9
            )
            
            if IsDisabledControlJustPressed(0, 24) then 
                local lightId = "light_" .. math.random(100000, 999999)
                TriggerServerEvent('fb_growing:placeLight', {
                    id = lightId,
                    x = lightPosition.x,
                    y = lightPosition.y, 
                    z = lightPosition.z,
                    heading = lightHeading
                })
                
                Wait(500)
                remainingLights = exports.ox_inventory:GetItemCount('purplelight', nil, true) or 0
                
                if remainingLights <= 0 then
                    continuePlacing = false
                end
            end
            
            if IsControlJustPressed(0, 73) then -- X key to cancel
                continuePlacing = false
            end
        end
        
        -- Cleanup
        if highlightedObject and DoesEntityExist(highlightedObject) then
            DeleteEntity(highlightedObject)
            highlightedObject = nil
        end
        
        ClearPedTasks(playerPed)
        isPlacingLight = false
        
        if instructionalButtonsScaleform then
            SetScaleformMovieAsNoLongerNeeded(instructionalButtonsScaleform)
            instructionalButtonsScaleform = nil
        end
        
        DisableControlActions(false)
    end)
end

function DeleteLight(lightId)
    if lightObjects and lightObjects[lightId] and DoesEntityExist(lightObjects[lightId].object) then
        DeleteEntity(lightObjects[lightId].object)
        lightObjects[lightId] = nil
        UpdatePotsLightLevelAfterRemoval()
        TriggerServerEvent('fb_growing:deleteLight', lightId)
    end
end

function UpdatePotsLightLevelAfterRemoval()
    if not placedPots then
        placedPots = {}
        return
    end

    for potIndex, pot in pairs(placedPots) do
        if pot.x and pot.y and pot.z then
            local potCoords = vector3(pot.x, pot.y, pot.z)
            local highestLightLevel = 0

            if lightObjects and next(lightObjects) then
                for _, light in pairs(lightObjects) do
                    if light and light.position then
                        local distance = #(light.position - potCoords)
                        if distance < light.range then
                            local intensity = 100 - (distance / light.range * 100)
                            local lightVector = vector3(
                                math.sin(-math.rad(light.heading)), 
                                math.cos(-math.rad(light.heading)), 
                                0.0
                            )
                            
                            local potVector = vector3(
                                potCoords.x - light.position.x, 
                                potCoords.y - light.position.y, 
                                0.0
                            )
                            
                            -- Normaliser potVector
                            local length = math.sqrt(potVector.x * potVector.x + potVector.y * potVector.y)
                            if length > 0 then
                                potVector = vector3(potVector.x / length, potVector.y / length, 0.0)
                            else
                                potVector = vector3(0.0, 0.0, 0.0)
                            end
                            
                            -- Calculer le produit scalaire pour déterminer l'angle
                            local dotProduct = lightVector.x * potVector.x + lightVector.y * potVector.y
                            
                            -- Ajuster l'intensité en fonction de l'angle
                            if dotProduct > 0 then
                                intensity = intensity * dotProduct
                            else
                                intensity = intensity * 0.2
                            end
                            
                            if intensity > highestLightLevel then
                                highestLightLevel = math.floor(intensity)
                            end
                        end
                    end
                end
            end
            
            -- Mettre à jour le niveau de lumière du pot
            if placedPots[potIndex].lightLevel ~= highestLightLevel then
                placedPots[potIndex].lightLevel = highestLightLevel
                TriggerServerEvent('fb_drugs:updatePotLight', potIndex, highestLightLevel)
            end
        end
    end
end

Citizen.CreateThread(function()
    while true do
        Wait(0)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        if lightObjects and next(lightObjects) then
            local closestLightId = nil
            local closestDistance = 2.0 
            for id, light in pairs(lightObjects) do
                if light and light.position then
                    local distance = #(playerCoords - light.position)
                    if distance < closestDistance then
                        closestLightId = id
                        closestDistance = distance
                    end
                end
            end
            if closestLightId then
                DrawText3D(
                    lightObjects[closestLightId].position.x, 
                    lightObjects[closestLightId].position.y, 
                    lightObjects[closestLightId].position.z + 0.5, 
                    "Appuyez sur ~y~E~w~ pour ramasser la lumière"
                )
                if IsControlJustReleased(0, 38) then 
                    TriggerServerEvent('fb_growing:pickupLight', closestLightId)
                    DeleteLight(closestLightId)
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        if IsControlJustPressed(0, 74) then 
            showDUI = not showDUI
        end

        for i, pot in pairs(placedPots) do
            if pot.x and pot.y and pot.z then
                local distance = #(playerCoords - vector3(pot.x, pot.y, pot.z))
                
                if distance < 2.0 then
                    wait = 0
                    if pot.stage >= 3 then
                        BeginTextCommandDisplayHelp('STRING')
                        AddTextComponentSubstringPlayerName('~INPUT_VEH_HEADLIGHT~ pour afficher/cacher l\'overlay')
                        EndTextCommandDisplayHelp(0, false, false, -1)
                        if IsControlJustPressed(0, 38) then 
                            local scissors = CreateObject(GetHashKey("prop_scissors"), 0, 0, 0, true, true, true)
                            AttachEntityToEntity(scissors, playerPed, GetPedBoneIndex(playerPed, 28422), 
                                0.05, 0.00, 0.00,
                                0.0, 0.0, 0.0, 
                                true, true, false, true, 1, true)
                            
                            exports.rprogress:Custom({
                                Duration = 2000,
                                Label = " ",
                                Animation = {
                                    animationDictionary = "anim@amb@business@weed@weed_inspecting_lo_med_hi@",
                                    animationName = "weed_crouch_checkingleaves_idle_01_inspector",
                                    flag = 1
                                },
                                DisableControls = {
                                    Mouse = false,
                                    Player = true,
                                    Vehicle = true
                                },
                                onComplete = function(cancelled)
                                    DeleteEntity(scissors)
                                    ClearPedTasks(playerPed)
                                    
                                    if not cancelled then
                                        TriggerServerEvent('fb_drugs:tryHarvest', i)
                                    end
                                end
                            })
                        end
                    end
                end
            end
        end
        Wait(wait)
    end
end)

function CreateLightObjects()
    if not lightObjects then
        lightObjects = {}
    end
    
    -- Supprimer les objets existants
    for _, handle in pairs(lightObjects) do
        if DoesEntityExist(handle.object) then
            DeleteEntity(handle.object)
        end
    end
    
    lightObjects = {}
    
    -- Ne rien faire si pas de lumières
    if not Config.PlacedLights or not next(Config.PlacedLights) then
        return
    end
    
    -- Créer les lumières
    for id, light in pairs(Config.PlacedLights) do
        local object = CreateObject(`prop_worklight_01a`, light.x, light.y, light.z, false, false, true)
        SetEntityHeading(object, light.heading or 0.0)
        FreezeEntityPosition(object, true)
        SetEntityAsMissionEntity(object, true, true)
        
        -- Ajouter un effet de lumière
        local lightHandle = nil
        if DoesEntityExist(object) then
            lightHandle = CreateLightAtCoords(light.x, light.y, light.z + 1.0, 147, 0, 147, Config.LightRange * 3.0, 8.0)
        end
        
        lightObjects[id] = {
            object = object,
            light = lightHandle,
            position = vector3(light.x, light.y, light.z),
            heading = light.heading or 0.0,
            range = Config.LightRange
        }
    end
end

function normalize(vec)
    local length = math.sqrt(vec.x * vec.x + vec.y * vec.y + vec.z * vec.z)
    if length > 0 then
        return vector3(vec.x / length, vec.y / length, vec.z / length)
    else
        return vector3(0, 0, 0)
    end
end

function CreateLightAtCoords(x, y, z, r, g, b, range, intensity)
    return {x = x, y = y, z = z, color = {r = r, g = g, b = b}, range = range, intensity = intensity}
end


function UpdatePotsLightLevel()
    if not placedPots then
        placedPots = {}
        return
    end
    
    for potIndex, pot in pairs(placedPots) do
        if pot.x and pot.y and pot.z then
            local potCoords = vector3(pot.x, pot.y, pot.z)
            local highestLightLevel = 0
            
            if Config.PlacedLights and next(Config.PlacedLights) then
                for lightId, light in pairs(Config.PlacedLights) do
                    local lightCoords = vector3(light.x, light.y, light.z)
                    local distance = #(potCoords - lightCoords)
                    
                    -- Vérifier si le pot est dans la portée maximale
                    if distance < Config.LightRange then
                        local lightDir = vector3(
                            -math.sin(-math.rad(light.heading)), 
                            -math.cos(-math.rad(light.heading)), 
                            0.0
                        )
                        
                        local lightToPotVector = vector3(
                            potCoords.x - lightCoords.x,
                            potCoords.y - lightCoords.y,
                            0.0
                        )
                        
                        local length = math.sqrt(lightToPotVector.x * lightToPotVector.x + lightToPotVector.y * lightToPotVector.y)
                        if length > 0 then
                            lightToPotVector = vector3(lightToPotVector.x / length, lightToPotVector.y / length, 0.0)
                        end
                        
                        local dot = lightDir.x * lightToPotVector.x + lightDir.y * lightToPotVector.y
                        
                        -- Si le pot est dans le faisceau (dot > 0.5) et pas trop loin, c'est 100%
                        if dot > Config.LightMinimumDot then
                            highestLightLevel = 100
                            break -- On sort de la boucle car on a trouvé une lumière valide
                        end
                    end
                end
            end
            
            -- Mettre à jour le niveau de lumière du pot (soit 0 soit 100)
            if placedPots[potIndex] then
                placedPots[potIndex].lightLevel = highestLightLevel
                TriggerServerEvent('fb_drugs:updatePotLight', potIndex, highestLightLevel)
            end
        end
    end
end

Citizen.CreateThread(function()
    while true do
        Wait(0)
        
        if Config.PlacedLights and next(Config.PlacedLights) then
            -- Ne dessiner les effets que lorsque le joueur est à proximité
            local playerCoords = GetEntityCoords(PlayerPedId())
            
            for lightId, light in pairs(Config.PlacedLights) do
                local lightCoords = vector3(light.x, light.y, light.z)
                local distance = #(playerCoords - lightCoords)
                
                if distance < 20.0 then -- N'afficher que si le joueur est près
                    -- Direction où pointe la lampe
                    local lightDir = vector3(
                        -math.sin(-math.rad(light.heading)), 
                        -math.cos(-math.rad(light.heading)), 
                        0.0
                    )
                    
                    -- Position du spot au sol (devant la lumière)
                    local spotPos = vector3(
                        lightCoords.x + lightDir.x * Config.LightRange * 0.5,
                        lightCoords.y + lightDir.y * Config.LightRange * 0.5,
                        lightCoords.z - 0.5
                    )
                    
                    -- Dessiner un effet subtil de lumière violette
                    DrawLightWithRange(
                        lightCoords.x + lightDir.x * 0.5, -- Déplacez légèrement la source de lumière vers l'avant
                        lightCoords.y + lightDir.y * 0.5, 
                        lightCoords.z + 0.5, 
                        147, 0, 147, -- Couleur violette
                        Config.LightRange * 0.8, -- Portée réduite pour l'effet visuel
                        0.8 -- Intensité plus forte pour mieux voir
                    )
                    
                    -- Dessiner un marqueur conique pour montrer la zone affectée
                    local coneLength = Config.LightRange
                    local coneWidth = Config.LightRange * 0.8
                    
                    -- Dessiner un disque au sol pour montrer la zone d'impact
                    DrawMarker(
                        1, -- Type de marqueur (disque)
                        spotPos.x, spotPos.y, spotPos.z,
                        0, 0, 0, -- Direction
                        0, 0, 0, -- Rotation
                        coneWidth, coneWidth, 0.1, -- Taille
                        147, 0, 147, 30, -- Couleur violette transparente
                        false, false, 2, false, nil, nil, false
                    )
                end
            end
        end
    end
end)

RegisterNetEvent('fb_growing:syncLights')
AddEventHandler('fb_growing:syncLights', function(lights)
    Config.PlacedLights = lights
    CreateLightObjects()
    Citizen.SetTimeout(500, function()
        UpdatePotsLightLevel()
    end)
end)

function StartPlacingPot()
    local playerPed = PlayerPedId()
    local remainingPots = exports.ox_inventory:GetItemCount('flowerpot', nil, true) or 0

    if not placedPots then
        placedPots = {}
    end

    local playerPotCount = 0
    local playerServerId = GetPlayerServerId(PlayerId())

    for _, pot in pairs(placedPots) do
        if pot and pot.owner == playerServerId then
            playerPotCount = playerPotCount + 1
        end
    end

    if playerPotCount >= (Config.MaxPots or 20) then
        ESX.ShowNotification("~r~Vous avez atteint votre limite de " .. (Config.MaxPots or 20) .. " pots")
        return
    end

    if remainingPots <= 0 then
        ESX.ShowNotification("~r~Vous n'avez pas de pot dans votre inventaire")
        return
    end

    isPlacingPot = true
    LoadAnimDict("anim@heists@box_carry@")
    TaskPlayAnim(playerPed, "anim@heists@box_carry@", "idle", 8.0, 8.0, -1, 50, 0, false, false, false)
    local pot = CreateObject(`bkr_prop_weed_01_small_01c`, 0, 0, 0, true, true, true)
    AttachEntityToEntity(pot, playerPed, GetPedBoneIndex(playerPed, 60309), 
        0.138, -0.05, 0.23,  
        -50.0, 290.0, 0.0,   
        true, true, false, true, 1, true)

    local instructionalButtonsScaleform = SetupInstructionalButtons()
    DisableControlActions(true)
    
    Citizen.CreateThread(function()
        local validPlacement = false
        local potPosition = nil
        local continuePlacing = true
        
        while isPlacingPot and continuePlacing do
            Wait(0)
            DisablePlayerFiring(PlayerId(), true) 
            DisableControlAction(0, 24, true) 
            DisableControlAction(0, 25, true) 
            DisableControlAction(0, 140, true) 
            DisableControlAction(0, 141, true) 
            DisableControlAction(0, 142, true) 
            DisableControlAction(0, 257, true) 
            DrawScaleformMovieFullscreen(instructionalButtonsScaleform, 255, 255, 255, 255, 0)
            
            local playerCoords = GetEntityCoords(playerPed)
            local playerHeading = GetEntityHeading(playerPed)
            local forward = 1.5 
            local forwardX = playerCoords.x + forward * math.sin(-math.rad(playerHeading))
            local forwardY = playerCoords.y + forward * math.cos(-math.rad(playerHeading))
            local groundZ = playerCoords.z - 0.95
            local found, groundZ = GetGroundZFor_3dCoord(forwardX, forwardY, playerCoords.z + 1.0, true)
            if not found then
                groundZ = playerCoords.z - 0.95 
            end
            potPosition = vector3(forwardX, forwardY, groundZ)
            validPlacement = IsLocationValid(potPosition, placedPots)
            
            if highlightedObject then
                DeleteEntity(highlightedObject)
                highlightedObject = nil
            end
            highlightedObject = CreateHighlightObject(Config.PotModel, potPosition, validPlacement)
            SetEntityHeading(highlightedObject, playerHeading) 
            
            if not validPlacement then
                DrawTextOnScreen(Config.Texts.TooClose, 0.5, 0.70, 0.5, 255, 0, 0, 255)
            end
            
            if IsDisabledControlJustPressed(0, 24) then 
                if validPlacement then
                    TriggerServerEvent('fb_growing:placePot', {
                        x = potPosition.x,
                        y = potPosition.y, 
                        z = potPosition.z,
                        heading = playerHeading,
                        growth = 0,
                        stage = 1,
                        plantTime = GetGameTimer()
                    })
                    Wait(500)
                    remainingPots = exports.ox_inventory:GetItemCount('flowerpot') or 0
                    
                    if remainingPots <= 0 then
                        DeleteObject(pot)
                        if highlightedObject then
                            DeleteEntity(highlightedObject)
                            highlightedObject = nil
                        end
                        ClearPedTasks(PlayerPedId())
                        isPlacingPot = false
                        continuePlacing = false
                    end
                end
            end
        
            if IsControlJustPressed(0, 73) then 
                DeleteObject(pot)
                if highlightedObject then
                    DeleteEntity(highlightedObject)
                    highlightedObject = nil
                end
                ClearPedTasks(playerPed)
                isPlacingPot = false
                continuePlacing = false
            end
        end
        Wait(2000)
        isPlacingPot = false
        if instructionalButtonsScaleform then
            SetScaleformMovieAsNoLongerNeeded(instructionalButtonsScaleform)
            instructionalButtonsScaleform = nil
        end
        
        DisableControlActions(false)
    end)
end

RegisterNetEvent('fb_growing:placePotResponse')
AddEventHandler('fb_growing:placePotResponse', function(success, message)
    if not success then
        ESX.ShowNotification(message)
        isPlacingPot = false
        if highlightedObject then
            DeleteEntity(highlightedObject)
            highlightedObject = nil
        end
        ClearPedTasks(PlayerPedId())
        DisableControlActions(false)
    end
end)

function DisableControlActions(disable)
    if disable then
        SetPlayerCanDoDriveBy(PlayerId(), false)
        DisablePlayerFiring(PlayerId(), true)
    else
        SetPlayerCanDoDriveBy(PlayerId(), true)
        DisablePlayerFiring(PlayerId(), false)
    end
end
function GetClosestPot()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closestDistance = 999999.0
    local closestPot = nil
    local closestIndex = nil
    
    for i, pot in pairs(placedPots) do
        local distance = GetDistanceBetweenCoords(
            playerCoords.x, playerCoords.y, playerCoords.z,
            pot.x, pot.y, pot.z
        )
        
        if distance < closestDistance and distance < 10.0 then
            closestDistance = distance
            closestPot = pot
            closestIndex = i
        end
    end
    
    return closestPot, closestIndex, closestDistance
end

function CheckYTDLoaded()
    if not HasStreamedTextureDictLoaded("fb_drugs") then
        RequestStreamedTextureDict("fb_drugs")
        local timeout = 1000
        local start = GetGameTimer()
        while not HasStreamedTextureDictLoaded("fb_drugs") and GetGameTimer() - start < timeout do
            Wait(10)
        end
        
        if HasStreamedTextureDictLoaded("fb_drugs") then
            print("YTD fb_drugs chargé avec succès")
            return true
        else
            print("ERREUR: Impossible de charger le dictionnaire de texture fb_drugs")
            return false
        end
    end
    return true
end

Citizen.CreateThread(function()
    -- Charger les dictionnaires de texture
    for _, dict in ipairs({"fb_drugs", "fb_weed", "fb_pot"}) do
        RequestStreamedTextureDict(dict)
    end
end)

RegisterCommand('checktexture', function()
    if HasStreamedTextureDictLoaded("fb_drugs") then
        DrawSprite("fb_drugs", "pot_stage1", 0.5, 0.5, 0.2, 0.2, 0.0, 255, 255, 255, 255)
        print("^2Texture trouvée et chargée^7")
    else
        print("^1Texture non chargée^7")
        RequestStreamedTextureDict("fb_drugs")
    end
end, false)

function norm(vec)
    local length = #vec
    if length == 0 then
        return vector3(0, 0, 1) 
    end
    return vec / length
end

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local pX, pY, pZ = table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
end


RegisterCommand("finishgrowth", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local closestPotIndex = nil
    local closestDist = 2.0

    for i, pot in pairs(placedPots) do
        if pot.x and pot.y and pot.z then
            local dist = #(coords - vector3(pot.x, pot.y, pot.z))
            if dist < closestDist then
                closestDist = dist
                closestPotIndex = i
            end
        end
    end

    if closestPotIndex then
        TriggerServerEvent('fb_drugs:adminFinishGrowth', closestPotIndex)
    else
        ESX.ShowNotification("~r~Aucun pot à proximité.")
    end
end, false)

RegisterNetEvent('ox_inventory:itemUsed')
AddEventHandler('ox_inventory:itemUsed', function(data)
    if data.name == 'flowerpot' then 
        StartPlacingPot()
    elseif data.name == 'purplelight' then
        StartPlacingLight()
    end
end)

RegisterNetEvent('fb_drugs:useFlowerPot')
AddEventHandler('fb_drugs:useFlowerPot', function()
    StartPlacingPot()
end)

RegisterNetEvent('fb_drugs:placePot')
AddEventHandler('fb_drugs:placePot', function()
    StartPlacingPot()
end)

RegisterNetEvent('fb_drugs:usePurpleLight')
AddEventHandler('fb_drugs:usePurpleLight', function()
    StartPlacingLight()
end)

Citizen.CreateThread(function()
    while true do
        Wait(5000) -- Vérifier l'effet des lumières toutes les 5 secondes
        UpdatePotsLightLevel()
    end
end)

-- Événement pour synchroniser les lumières depuis le serveur
RegisterNetEvent('fb_growing:syncLights')
AddEventHandler('fb_growing:syncLights', function(lights)
    Config.PlacedLights = lights
    CreateLightObjects()
end)

RegisterNetEvent('fb_drugs:setPoliceBlip')
AddEventHandler('fb_drugs:setPoliceBlip', function(coords)
    local blip = AddBlipForCoord(coords)
    SetBlipSprite(blip, Config.BlipSprite or 161)
    SetBlipScale(blip, Config.BlipScale or 1.0)
    SetBlipColour(blip, Config.BlipColor or 1)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Activité Suspecte")
    EndTextCommandSetBlipName(blip)
    
    local duration = Config.BlipDuration or 30
    Citizen.SetTimeout(duration * 1000, function()
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end)
end)

RegisterNetEvent('fb_drugs:syncPot', function(potIndex, potData)
    if placedPots[potIndex] then
        placedPots[potIndex].state = potData.state
        placedPots[potIndex].stage = potData.stage
        placedPots[potIndex].plantTime = potData.plantTime
        placedPots[potIndex].waterLevel = potData.waterLevel
        placedPots[potIndex].lightLevel = potData.lightLevel
        placedPots[potIndex].fertilizerLevel = potData.fertilizerLevel
        placedPots[potIndex].growth = potData.growth
    end
end)

exports('weed_seed', function(data, slot)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local foundPot = false

    for i, pot in pairs(placedPots) do
        if pot.x and pot.y and pot.z then
            local distance = #(playerCoords - vector3(pot.x, pot.y, pot.z))
            
            if distance < 2.0 then
                if not pot.state or pot.state == "empty" then
                    foundPot = true
                    -- Animation de plantation
                    TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_GARDENER_PLANT", 0, true)
                    Wait(3000)
                    ClearPedTasks(playerPed)

                    -- Mettre à jour l'état
                    local newData = {
                        state = "weed",
                        stage = 1,
                        plantTime = GetGameTimer(),
                        waterLevel = 0,
                        lightLevel = 0,
                        fertilizerLevel = 0,
                        growth = 25
                    }

                    -- Envoyer la mise à jour au serveur
                    TriggerServerEvent('fb_drugs:plantSeed', i, newData)
                    
                    -- Mettre à jour localement
                    placedPots[i].state = newData.state
                    placedPots[i].stage = newData.stage
                    placedPots[i].plantTime = newData.plantTime
                    placedPots[i].waterLevel = newData.waterLevel
                    placedPots[i].lightLevel = newData.lightLevel
                    placedPots[i].fertilizerLevel = newData.fertilizerLevel
                    placedPots[i].growth = newData.growth
                    
                    exports.ox_inventory:useItem(data)
                    ESX.ShowNotification("~g~Graine plantée avec succès")
                    return
                end
            end
        end
    end
    
    if not foundPot then
        ESX.ShowNotification("~r~Aucun pot vide à proximité")
    end
end)

exports('coke_seed', function(data, slot)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local foundPot = false
    local potIndex = nil

    for i, pot in pairs(placedPots) do
        if pot.x and pot.y and pot.z then
            local distance = #(playerCoords - vector3(pot.x, pot.y, pot.z))
            
            if distance < 2.0 then
                if not pot.state or pot.state == "empty" then
                    foundPot = true
                    potIndex = i
                    TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_GARDENER_PLANT", 0, true)
                    Wait(3000)
                    ClearPedTasks(playerPed)
                    local newData = {
                        state = "coke",
                        stage = 1,
                        plantTime = GetGameTimer(),
                        waterLevel = 0,
                        lightLevel = 0,
                        fertilizerLevel = 0,
                        growth = 25
                    }
                    TriggerServerEvent('fb_drugs:plantSeed', i, newData)
                    exports.ox_inventory:useItem(data)
                    ESX.ShowNotification("~g~Graine plantée avec succès")
                    return
                end
            end
        end
    end
    
    if not foundPot then
        ESX.ShowNotification("~r~Aucun pot vide à proximité")
    end
end)

exports('water', function(data, slot)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    local closestPot, closestIndex = nil, nil
    local closestDistance = 2.0
    
    for i, pot in pairs(placedPots) do
        local distance = #(playerCoords - vector3(pot.x, pot.y, pot.z))
        if distance < closestDistance then
            closestDistance = distance
            closestPot = pot
            closestIndex = i
        end
    end

    if closestPot then
        if closestPot.state == "empty" then
            return
        end
        LoadAnimDict(Config.Animations.Watering.Dictionary)
        
        exports.ox_inventory:useItem(data, function(data)
            if data then
                exports.rprogress:Custom({
                    Duration = 2000,
                    Label = " ",
                    DisableControls = {
                        Mouse = false,
                        Player = true,
                        Vehicle = true
                    },
                    Animation = {
                        animationDictionary = Config.Animations.Watering.Dictionary,
                        animationName = Config.Animations.Watering.Clip,
                        flag = Config.Animations.Watering.Flag
                    },
                    onComplete = function(cancelled)
                        if not cancelled then
                            local newWaterLevel = math.min((closestPot.waterLevel or 0) + 20, 100)
                            placedPots[closestIndex].waterLevel = newWaterLevel
                            TriggerServerEvent('fb_drugs:updatePotWater', closestIndex, newWaterLevel)
                            if closestPot.scaleform and HasScaleformMovieLoaded(closestPot.scaleform) then
                                SetScaleformMovieAsNoLongerNeeded(closestPot.scaleform)
                                placedPots[closestIndex].scaleform = nil
                            end
                        end
                        
                        ClearPedTasks(playerPed)
                    end
                })
            end
        end)
    else
        exports.ox_inventory:useItem(data, function(data)
            if data then
                TriggerEvent('esx_status:add', 'thirst', 200000)
            end
        end)
    end
end)

exports('fertilizer', function(data, slot)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    local closestPot = nil
    local closestIndex = nil
    local closestDistance = 2.0
    
    for i, pot in pairs(placedPots) do
        local distance = #(playerCoords - vector3(pot.x, pot.y, pot.z))
        if distance < closestDistance then
            closestDistance = distance
            closestPot = pot
            closestIndex = i
        end
    end

    if closestPot then
        if closestPot.state == "empty" then
            return
        end
        LoadAnimDict(Config.Animations.Fertilizing.Dictionary)
        
        local propObj = nil
        if Config.Animations.Fertilizing.Prop then
            local p = Config.Animations.Fertilizing.Prop
            local model = GetHashKey(p.Model)
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(0) end
            
            local coords = GetEntityCoords(playerPed)
            propObj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
            AttachEntityToEntity(propObj, playerPed, GetPedBoneIndex(playerPed, p.Bone), 
                p.Pos[1], p.Pos[2], p.Pos[3], 
                p.Rot[1], p.Rot[2], p.Rot[3], 
                true, true, false, true, 1, true)
        end

        exports.ox_inventory:useItem(data, function(data)
            if data then
                exports.rprogress:Custom({
                    Duration = 2000,
                    Label = " ",
                    DisableControls = {
                        Mouse = false,
                        Player = true,
                        Vehicle = true
                    },
                    Animation = {
                        animationDictionary = Config.Animations.Fertilizing.Dictionary,
                        animationName = Config.Animations.Fertilizing.Clip,
                        flag = Config.Animations.Fertilizing.Flag
                    },
                    onComplete = function(cancelled)
                        if propObj and DoesEntityExist(propObj) then
                            DeleteEntity(propObj)
                        end

                        if not cancelled then
                            local newFertilizerLevel = math.min((closestPot.fertilizerLevel or 0) + 60, 100)
                            placedPots[closestIndex].fertilizerLevel = newFertilizerLevel
                            TriggerServerEvent('fb_drugs:updatePotFertilizer', closestIndex, newFertilizerLevel)
                            if closestPot.scaleform and HasScaleformMovieLoaded(closestPot.scaleform) then
                                SetScaleformMovieAsNoLongerNeeded(closestPot.scaleform)
                                placedPots[closestIndex].scaleform = nil
                            end
                        end
                        
                        ClearPedTasks(playerPed)
                    end
                })
            end
        end)
    else
        ESX.ShowNotification("~r~Pas de pot à proximité")
    end
end)

function DrawTextOnScreen(text, x, y, scale, r, g, b, a)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, a)
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end


AddEventHandler('playerSpawned', function()
    TriggerServerEvent('fb_growing:requestPots')
end)

Citizen.CreateThread(function()
    while true do
        Wait(60000) 
        TriggerServerEvent('fb_growing:updateGrowth')
    end
end)

createdPotObjects = {}

function PreloadAllTextures()
    -- Dictionnaires à précharger
    local textureDicts = {"fb_drugs", "fb_weed", "fb_pot"}
    
    -- Précharger tous les dictionnaires de base
    for _, dict in ipairs(textureDicts) do
        if not HasStreamedTextureDictLoaded(dict) then
            RequestStreamedTextureDict(dict)
            local timeout = 5000 -- Timeout plus long pour s'assurer que tout se charge
            local startTime = GetGameTimer()
            
            while not HasStreamedTextureDictLoaded(dict) and GetGameTimer() - startTime < timeout do
                Wait(10)
            end
            
            if HasStreamedTextureDictLoaded(dict) then
                print(string.format("^2Dictionnaire %s chargé avec succès^7", dict))
            else
                print(string.format("^1Erreur lors du chargement du dictionnaire %s^7", dict))
            end
        end
    end
    for state, config in pairs(Config.PotStates) do
        if config.texture_dict then
            if not HasStreamedTextureDictLoaded(config.texture_dict) then
                RequestStreamedTextureDict(config.texture_dict)
                Wait(100)
            end
            if state ~= "empty" and config.texture_name then
                for i = 1, 4 do
                    local textureName = config.texture_name .. i
                    if HasStreamedTextureDictLoaded(config.texture_dict) then
                    else
                        print(string.format("^1Impossible de charger la texture %s:%s^7", config.texture_dict, textureName))
                    end
                end
            end
        end
    end
    
    -- Maintenir les textures en mémoire
    Citizen.CreateThread(function()
        while true do
            Wait(10000) -- Vérifier toutes les 10 secondes
            
            for _, dict in ipairs(textureDicts) do
                if not HasStreamedTextureDictLoaded(dict) then
                    print(string.format("^3Rechargement du dictionnaire %s^7", dict))
                    RequestStreamedTextureDict(dict)
                    Wait(100)
                end
            end
        end
    end)
end

-- Ajouter dans l'événement onResourceStart
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        -- Charger les dictionnaires de texture
        local textureDicts = {"fb_drugs", "fb_weed", "fb_pot"}
        
        for _, dict in ipairs(textureDicts) do
            RequestStreamedTextureDict(dict)
            local timeout = 1000
            local startTime = GetGameTimer()
            
            while not HasStreamedTextureDictLoaded(dict) and GetGameTimer() - startTime < timeout do
                Wait(0)
            end
            
            if HasStreamedTextureDictLoaded(dict) then
                print(string.format("^2Dictionnaire %s chargé avec succès^7", dict))
            else
                print(string.format("^1Erreur lors du chargement du dictionnaire %s^7", dict))
            end
        end
        
        -- Précharger toutes les textures pour tous les stades
        PreloadAllTextures()
        
        placedPots = {}
        lightObjects = {}
        Wait(1000)
        TriggerServerEvent('fb_growing:requestPots')
        TriggerServerEvent('fb_growing:requestLights')
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        for _, handle in pairs(createdPotObjects or {}) do
            if DoesEntityExist(handle) then
                DeleteEntity(handle)
            end
        end

        if gtaui and gtaui.activeScaleform then
            gtaui.activeScaleform:release()
        end
    end
end)

exports('purplelight', function(data, slot)
    StartPlacingLight()
end)

-- Helper for table count (if not exists)
if not table.count then
    table.count = function(tbl)
        local count = 0
        for _ in pairs(tbl) do count = count + 1 end
        return count
    end
end

-- ====================================================================================
-- SYSTEME DE SECHAGE ET VENTILATEURS (Portage fb_drugsmihara)
-- ====================================================================================

-- Helpers
function RotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z
    }
    local direction = {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x)
    }
    return direction
end

function RayCastGamePlayCamera(distance)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = {
        x = cameraCoord.x + direction.x * distance,
        y = cameraCoord.y + direction.y * distance,
        z = cameraCoord.z + direction.z * distance
    }
    local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0))
    return b, c, e
end

local function DrawText3D_Sechoir(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
    local factor = (string.len(text)) / 370
    DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
end

function StartPlacingFan()
    print("DEBUG: StartPlacingFan called")
    if isPlacingFan then 
        print("DEBUG: Already placing fan")
        return 
    end
    isPlacingFan = true

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Try to find a valid model from the list
    local model = "v_res_fa_fan" -- Default fallback
    local foundValidModel = false
    
    if Config.FanModels and #Config.FanModels > 0 then
        for _, m in ipairs(Config.FanModels) do
            local hash
            if type(m) == 'string' then
                if tonumber(m) then
                    hash = tonumber(m)
                else
                    hash = GetHashKey(m)
                end
            else
                hash = m
            end
            
            if IsModelInCdimage(hash) then
                model = hash
                foundValidModel = true
                print("DEBUG: Found valid fan model: " .. tostring(m))
                break
            else
                print("DEBUG: Invalid fan model (not in cdimage): " .. tostring(m))
            end
        end
    end
    
    if not foundValidModel and not IsModelInCdimage(GetHashKey("v_res_fa_fan")) then
         print("ERROR: No valid fan model found!")
         ESX.ShowNotification("~r~Erreur: Aucun modèle de ventilateur valide trouvé.")
         isPlacingFan = false
         return
    end

    if type(model) == 'string' then model = GetHashKey(model) end
    
    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 100 do
        Wait(10)
        timeout = timeout + 1
    end
    
    if not HasModelLoaded(model) then
        print("ERROR: Timeout loading fan model")
        ESX.ShowNotification("~r~Erreur: Timeout chargement modèle ventilateur.")
        isPlacingFan = false
        return
    end
    
    placementProp = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityAlpha(placementProp, 200, false)
    SetEntityCollision(placementProp, false, false)
    
    Citizen.CreateThread(function()
        print("DEBUG: Starting fan placement loop")
        while isPlacingFan do
            local hit, coords, normal = RayCastGamePlayCamera(10.0)
            
            if hit then
                SetEntityCoords(placementProp, coords.x, coords.y, coords.z)
                PlaceObjectOnGroundProperly(placementProp)
            end

            -- Rotation avec molette
            if IsControlPressed(0, 14) then -- Molette bas
                local heading = GetEntityHeading(placementProp)
                SetEntityHeading(placementProp, heading - 2.0)
            end
            if IsControlPressed(0, 15) then -- Molette haut
                local heading = GetEntityHeading(placementProp)
                SetEntityHeading(placementProp, heading + 2.0)
            end

            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Placer\n~INPUT_DETONATE~ Annuler\n~INPUT_WEAPON_WHEEL_NEXT~ / ~INPUT_WEAPON_WHEEL_PREV~ Pivoter")

            if IsControlJustPressed(0, 38) then -- E
                print("DEBUG: Placing fan (E pressed)")
                local finalCoords = GetEntityCoords(placementProp)
                local heading = GetEntityHeading(placementProp)
                TriggerServerEvent('fb_drugs:placeFan', finalCoords, heading, model)
                isPlacingFan = false
                DeleteEntity(placementProp)
                placementProp = nil
            end

            if IsControlJustPressed(0, 73) then -- X
                print("DEBUG: Canceling fan placement")
                isPlacingFan = false
                DeleteEntity(placementProp)
                placementProp = nil
            end

            Wait(0)
        end
    end)
end

function StartPlacingSechoir()
    if isPlacingSechoir then return end
    isPlacingSechoir = true

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local model = Config.SechoirModel or "b98_p_weedshelf_ext"
    
    if type(model) == 'string' then model = GetHashKey(model) end
    RequestModel(model)
    
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 500 do
        Wait(10)
        timeout = timeout + 1
    end

    if not HasModelLoaded(model) then
        ESX.ShowNotification("~r~Erreur: Impossible de charger le modele (" .. tostring(Config.SechoirModel) .. ")")
        isPlacingSechoir = false
        return
    end
    
    placementProp = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityAlpha(placementProp, 200, false)
    SetEntityCollision(placementProp, false, false)
    
    Citizen.CreateThread(function()
        while isPlacingSechoir do
            local hit, coords, normal = RayCastGamePlayCamera(10.0)
            
            if hit then
                SetEntityCoords(placementProp, coords.x, coords.y, coords.z)
                PlaceObjectOnGroundProperly(placementProp)
            end

            -- Rotation avec molette
            if IsControlPressed(0, 14) then -- Molette bas
                local heading = GetEntityHeading(placementProp)
                SetEntityHeading(placementProp, heading - 2.0)
            end
            if IsControlPressed(0, 15) then -- Molette haut
                local heading = GetEntityHeading(placementProp)
                SetEntityHeading(placementProp, heading + 2.0)
            end

            ESX.ShowHelpNotification("~INPUT_CONTEXT~ Placer\n~INPUT_DETONATE~ Annuler\n~INPUT_VEH_DUCK~ / ~INPUT_WEAPON_WHEEL_PREV~ Pivoter")

            if IsControlJustPressed(0, 38) then -- E
                print("DEBUG: E key pressed for Sechoir placement")
                local finalCoords = GetEntityCoords(placementProp)
                local heading = GetEntityHeading(placementProp)
                print("DEBUG: Triggering server event fb_drugs:placeSechoir", finalCoords, heading)
                TriggerServerEvent('fb_drugs:placeSechoir', finalCoords, heading)
                isPlacingSechoir = false
                DeleteEntity(placementProp)
                placementProp = nil
            end

            if IsControlJustPressed(0, 73) then -- X
                isPlacingSechoir = false
                DeleteEntity(placementProp)
                placementProp = nil
            end

            Wait(0)
        end
    end)
end

function SpawnSechoirs()
    print("DEBUG: SpawnSechoirs called with " .. table.count(spawnedSechoirs) .. " items")
    for id, sechoir in pairs(spawnedSechoirs) do
        if not sechoirProps[id] or not DoesEntityExist(sechoirProps[id]) then
             local model = sechoir.model or Config.SechoirModel or "b98_p_weedshelf_ext"
             
             -- Fix: Handle model being a stringified hash
             if type(model) == 'string' then
                if tonumber(model) then
                    model = tonumber(model)
                else
                    model = GetHashKey(model)
                end
             end
             
             if not IsModelInCdimage(model) then
                 print("ERROR: Model not found in cdimage: " .. tostring(model))
                 -- Skip this sechoir to avoid hanging
             else
                 RequestModel(model)
                 local timeout = 0
                 while not HasModelLoaded(model) and timeout < 100 do
                    Wait(10)
                    timeout = timeout + 1
                 end
                 
                 if HasModelLoaded(model) then
                     local prop = CreateObject(model, sechoir.x, sechoir.y, sechoir.z, false, false, false)
                     SetEntityHeading(prop, sechoir.heading or 0.0)
                     PlaceObjectOnGroundProperly(prop)
                     FreezeEntityPosition(prop, true)
                     sechoirProps[id] = prop
                     print("DEBUG: Spawned sechoir " .. id .. " with model " .. tostring(model))
                 else
                     print("ERROR: Failed to load model " .. tostring(model) .. " for sechoir " .. id)
                 end
             end
        end
    end
    
    -- Cleanup removed sechoirs
    for id, prop in pairs(sechoirProps) do
        if not spawnedSechoirs[id] then
            if DoesEntityExist(prop) then DeleteEntity(prop) end
            sechoirProps[id] = nil
        end
    end
end

function UpdateSechoirWeedProps()
    for id, data in pairs(sechoirWeedData) do
        if sechoirProps[id] and DoesEntityExist(sechoirProps[id]) then
             if not sechoirWeedProps[id] then
                 local weedModel = GetHashKey("bkr_prop_weed_bud_02b") 
                 RequestModel(weedModel)
                 while not HasModelLoaded(weedModel) do Wait(0) end
                 
                 local sechoirCoords = GetEntityCoords(sechoirProps[id])
                 local weedProp = CreateObject(weedModel, sechoirCoords.x, sechoirCoords.y, sechoirCoords.z, false, false, false)
                 
                 AttachEntityToEntity(weedProp, sechoirProps[id], 0, 0.0, 0.0, 0.85, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
                 sechoirWeedProps[id] = weedProp
             end
        end
    end
    
    for id, prop in pairs(sechoirWeedProps) do
        if not sechoirWeedData[id] then
            if DoesEntityExist(prop) then DeleteEntity(prop) end
            sechoirWeedProps[id] = nil
        end
    end
end

RegisterNetEvent('fb_drugs:syncSechoirs')
AddEventHandler('fb_drugs:syncSechoirs', function(sechoirs, weedData)
    spawnedSechoirs = sechoirs
    sechoirWeedData = weedData or {}
    SpawnSechoirs()
    UpdateSechoirWeedProps()
end)

RegisterNetEvent('fb_drugs:updateSechoirsWithWeed')
AddEventHandler('fb_drugs:updateSechoirsWithWeed', function(weedData)
    sechoirWeedData = weedData
    UpdateSechoirWeedProps()
end)

RegisterNetEvent('fb_drugs:syncFans')
AddEventHandler('fb_drugs:syncFans', function(fans)
    for k, v in pairs(spawnedFans) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end
    spawnedFans = {}

    for k, v in pairs(fans) do
        local model = v.model
        -- Fix: Handle model being a stringified hash
        if type(model) == 'string' then
            if tonumber(model) then
                model = tonumber(model)
            else
                model = GetHashKey(model)
            end
        end
        
        if IsModelInCdimage(model) then
            RequestModel(model)
            local timeout = 0
            while not HasModelLoaded(model) and timeout < 100 do 
                Wait(10)
                timeout = timeout + 1
            end

            if HasModelLoaded(model) then
                local fanObj = CreateObject(model, v.x, v.y, v.z, false, false, false)
                SetEntityHeading(fanObj, v.heading or 0.0)
                PlaceObjectOnGroundProperly(fanObj)
                FreezeEntityPosition(fanObj, true)
                
                spawnedFans[k] = fanObj
            else
                 print("ERROR: Timeout loading fan model for fan " .. k)
            end
        else
             print("ERROR: Invalid fan model in sync: " .. tostring(v.model))
        end
    end
end)

RegisterNetEvent('fb_drugs:startPlacingSechoir')
AddEventHandler('fb_drugs:startPlacingSechoir', function()
    StartPlacingSechoir()
end)

RegisterNetEvent('fb_drugs:useFan')
AddEventHandler('fb_drugs:useFan', function()
    StartPlacingFan()
end)

-- Thread d'interaction Sechoirs
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        for id, sechoir in pairs(spawnedSechoirs) do
            if sechoirProps[id] and DoesEntityExist(sechoirProps[id]) then
                local dist = #(coords - vector3(sechoir.x, sechoir.y, sechoir.z))
                if dist < 2.0 then
                    sleep = 0
                    local weedData = sechoirWeedData[id]
                
                end
            end
        end
        Wait(sleep)
    end
end)