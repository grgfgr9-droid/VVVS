local ECM = exports["fb_context"]
local object = nil
local frozenProps = {}
local lastSearchedTrash = {} 



local ESX = exports["es_extended"]:getSharedObject()



CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(50) end
    ESX.PlayerData = ESX.GetPlayerData()
end)

-- État global de l'animation sitchair et index courant
sitchairActive = false
currentSitchairIndex = 1

bedLayActive = false
currentBedEntity = nil

local function PlayHarvestAnim()
    local playerPed = PlayerPedId()
    local animDict = "anim@amb@business@weed@weed_inspecting_lo_med_hi@"
    local animName = "weed_crouch_checkingleaves_idle_02_inspector"
    local propModel = "p_cs_scissors_s"

    if not HasAnimDictLoaded(animDict) then
        RequestAnimDict(animDict)
        local timeout = 0
        while not HasAnimDictLoaded(animDict) and timeout < 50 do 
            Wait(10) 
            timeout = timeout + 1
        end
    end
    
    if not HasModelLoaded(propModel) then
        RequestModel(propModel)
        local timeout = 0
        while not HasModelLoaded(propModel) and timeout < 50 do 
            Wait(10) 
            timeout = timeout + 1
        end
    end
    
    FreezeEntityPosition(playerPed, true)
    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)

    local x,y,z = table.unpack(GetEntityCoords(playerPed))
    local prop = CreateObject(GetHashKey(propModel), x, y, z+0.2, true, true, true)
    local boneIndex = GetPedBoneIndex(playerPed, 28422) -- Main droite
    
    -- Ajustement de la position des ciseaux pour qu'ils soient bien tenus
    AttachEntityToEntity(prop, playerPed, boneIndex, 0.1, 0.05, -0.05, -90.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    Wait(3000)
    
    DeleteEntity(prop)
    ClearPedTasks(playerPed)
    FreezeEntityPosition(playerPed, false)
    SetModelAsNoLongerNeeded(propModel)
    RemoveAnimDict(animDict)
end

local HarvestZones = {
    { coords = vector3(2867.98, 4602.55, 47.92), radius = 20.0 }
}

local FryerZones = {
    { coords = vector3(-1187.931, -903.277, 14.381), radius = 2.0 } -- Exemple de coordonnées (BurgerShot)
}

-- Synchronisation des pots de fb_drugs pour l'interaction
local placedPots = {}
local placedSechoirs = {}

RegisterNetEvent('fb_growing:syncPots', function(pots)
    placedPots = pots
end)

RegisterNetEvent('fb_drugs:syncPot', function(index, data)
    if placedPots then placedPots[index] = data end
end)

RegisterNetEvent('fb_drugs:syncSechoirs', function(sechoirs, weedData)
    placedSechoirs = sechoirs
end)

CreateThread(function()
    if GetResourceState('fb_drugs') == 'started' then
        TriggerServerEvent('fb_growing:requestPots')
        TriggerServerEvent('fb_drugs:requestSechoirs')
    end
end)

-- ====================================================================
-- BURGER SHOT LOGIC (INTEGRATION)
-- ====================================================================

local BurgerConfig = {
    Props = {
        cheese = "cheese_props",
        salad = "salade_props",
        tomato = "tomate_props",
        bun_bottom = "pain_bas_props",
        bun_top = "pain_haut_props",
        tray = "prop_food_bs_tray_01",
        meat = "steak_cuit_props", 
        box = "burger_props",
        grill = "prop_pot_05",
        raw_meat = "prop_cs_steak",
        cooked_meat = "prop_cs_steak_cooked"
    },
    Items = {
        cheese = 'cheese',
        salad = 'salade',
        tomato = 'tomato',
        bun = 'buns',
        meat = 'steak',
        raw_meat = 'viande_1',
        cooked_meat = 'steak',
        potato = 'patate',
        fries = 'patatecuite'
    },
    Offsets = {
        base = 0.05,
        increment = 0.02
    }
}

-- État global de l'assemblage
local burgerAssembly = {
    meatPlaced = false,
    bottomBunPlaced = false,
    topBunPlaced = false,
    hasIngredients = false,
    stackOrder = {},
    attachedEntities = {} 
}
local currentTray = nil

local function isBurgerTrayProp(entity)
    return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.tray)
end

local function GetNearestBurgerTray(coords)
    local trayModel = GetHashKey(BurgerConfig.Props.tray)
    local tray = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, trayModel, false, false, false)
    if tray and DoesEntityExist(tray) then
        return tray
    end
    return nil
end

local function isCheeseIngredient(entity) return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.cheese) end
local function isSaladIngredient(entity) return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.salad) end
local function isTomatoIngredient(entity) return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.tomato) end
local function isBunIngredient(entity) 
    local model = GetEntityModel(entity)
    return model == GetHashKey(BurgerConfig.Props.bun_bottom) or model == GetHashKey(BurgerConfig.Props.bun_top)
end
local function isMeatIngredient(entity) return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.meat) end

local GrillState = {}
local function isGrillProp(entity)
    return GetEntityModel(entity) == GetHashKey(BurgerConfig.Props.grill)
end

local function CleanupBurgerAndReset()
    if burgerAssembly.attachedEntities then
        for _, ent in ipairs(burgerAssembly.attachedEntities) do
            if DoesEntityExist(ent) then DeleteEntity(ent) end
        end
    end
    burgerAssembly = {
        meatPlaced = false,
        bottomBunPlaced = false,
        topBunPlaced = false,
        hasIngredients = false,
        stackOrder = {},
        attachedEntities = {}
    }
    currentTray = nil
end

local function AddBurgerIngredient(ingredient, trayEntity)
    if currentTray ~= trayEntity then
        -- Si on change de plateau, on reset l'état interne (ou on pourrait charger l'état du nouveau plateau si on avait un système de persistance)
        -- Pour l'instant, on suppose un seul assemblage à la fois par le client
        CleanupBurgerAndReset()
        currentTray = trayEntity
    end
    
    local propModel = nil
    local itemName = nil
    
    if ingredient == "cheese" then 
        propModel = BurgerConfig.Props.cheese
        itemName = BurgerConfig.Items.cheese
    elseif ingredient == "salad" then 
        propModel = BurgerConfig.Props.salad
        itemName = BurgerConfig.Items.salad
    elseif ingredient == "tomato" then 
        propModel = BurgerConfig.Props.tomato
        itemName = BurgerConfig.Items.tomato
    elseif ingredient == "meat" then 
        propModel = BurgerConfig.Props.meat 
        itemName = BurgerConfig.Items.cooked_meat
        if exports.ox_inventory:GetItemCount(itemName) <= 0 then
            return -- Should be checked by UI before calling, but safety check
        end
    elseif ingredient == "bun_bottom" then 
        itemName = BurgerConfig.Items.bun
        propModel = BurgerConfig.Props.bun_bottom
        burgerAssembly.bottomBunPlaced = true
    elseif ingredient == "bun_top" then 
        itemName = BurgerConfig.Items.bun
        propModel = BurgerConfig.Props.bun_top
        burgerAssembly.topBunPlaced = true
    end
    
    if not propModel then return end
    
    -- Consommer l'item (sauf pour la viande qui est gérée par l'état hasMeat pour l'instant)
    if itemName then
        TriggerServerEvent('fb_burger:removeIngredient', itemName)
    end
    
    local stackHeight = #burgerAssembly.stackOrder * BurgerConfig.Offsets.increment
    local x, y, z = table.unpack(GetEntityCoords(trayEntity))
    
    RequestModel(propModel)
    while not HasModelLoaded(propModel) do Wait(0) end
    
    local prop = CreateObject(GetHashKey(propModel), x, y, z + BurgerConfig.Offsets.base + stackHeight, true, true, true)
    -- Ajustement simple : empiler sur le plateau
    AttachEntityToEntity(prop, trayEntity, 0, 0.0, 0.0, BurgerConfig.Offsets.base + stackHeight, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    table.insert(burgerAssembly.attachedEntities, prop)
    table.insert(burgerAssembly.stackOrder, ingredient)
    burgerAssembly.hasIngredients = true
    
    if ingredient == "meat" then burgerAssembly.meatPlaced = true end
end

local function CollectBurger(trayEntity)
    -- Donne l'item au joueur via un event serveur
    TriggerServerEvent('fb_burger:giveItem', 'burger_complete', 'Burger Complet') 
    CleanupBurgerAndReset()
end

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    ESX.PlayerData = ESX.GetPlayerData()

    -- Intégration Lockers fb_bankrobbery
    if GetResourceState('fb_bankrobbery') == 'started' and worldPosition then
        local bankId, lockerId = exports['fb_bankrobbery']:GetNearestLockerAtPosition(worldPosition)
        if lockerId then
            -- On vérifie aussi que le joueur est assez proche du point visé (2.5m max)
            local pPos = GetEntityCoords(PlayerPedId())
            if #(pPos - worldPosition) <= 2.5 then
                local lockerItem = ECM:AddItem(0, "Rentrer le code")
                ECM:OnActivate(lockerItem, function()
                    exports['fb_bankrobbery']:OpenLockerCodePrompt(bankId, lockerId)
                end)
            end
        end
    end

    if not hitSomething or not DoesEntityExist(hitEntity) or not IsEntityAnObject(hitEntity) then
        object = nil
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local inZone = false
        for i=1, #(HarvestZones or {}) do
            local z = HarvestZones[i]
            if #(pos - z.coords) <= (z.radius or 3.0) then inZone = true break end
        end
        if inZone then
            local harvestZoneItem = ECM:AddItem(0, "Récolter")
            ECM:OnActivate(harvestZoneItem, function()
                exports['fb_ui']:displayPrompt("Récolte", "Voulez-vous récolter ici ?", false, {
                    {
                        text = 'Récolter',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            TaskStartScenarioInPlace(ped, "WORLD_HUMAN_GARDENER_PLANT", 0, 1)
                            exports['fb_progressbar']:Progress({
                                duration = 8500,
                                label = "Récolte...",
                                disable = { mouse = false, move = true, combat = true, car = true },
                                anim = nil
                            })
                            Wait(4000)
                            ClearPedTasks(ped)
                            FreezeEntityPosition(ped, false)
                            Interact = false
                           -- exports.ox_inventory:AddItem('tabacmouille', 1)
                            TriggerServerEvent("tabac:recolte", "tabachumide")
                            ESX.ShowNotification("~g~Récolte terminée.")
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        end

        local inFryerZone = false
        for i=1, #(FryerZones or {}) do
            local z = FryerZones[i]
            if #(pos - z.coords) <= (z.radius or 2.0) then inFryerZone = true break end
        end

        if inFryerZone then
             local cookFriesItem = ECM:AddItem(0, "Cuire des frites")
             ECM:OnActivate(cookFriesItem, function()
                local hasPotato = exports.ox_inventory:GetItemCount(BurgerConfig.Items.potato) > 0
                if not hasPotato then
                    ESX.ShowNotification("~r~Vous n'avez pas de patate.")
                    return
                end

                exports['fb_ui']:displayPrompt("Cuisine", "Cuire des frites ?", false, {
                    {
                        text = 'Cuire',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            TriggerServerEvent('fb_burger:removeIngredient', BurgerConfig.Items.potato)
                            TriggerServerEvent('InteractSound_SV:PlayOnSource', 'frite', 0.3)
            
                            TaskStartScenarioInPlace(ped, "PROP_HUMAN_BBQ", 0, true)
                            
                            local pCoords = GetEntityCoords(ped)
                            local pForward = GetEntityForwardVector(ped)
                            local duiCoords = pCoords + (pForward * 0.8) + vector3(0.0, 0.0, 0.4)
            
                            -- Lancement du DUI (NomResource, Durée, Position)
                            exports['fb_burgershot']:StartDUI(GetCurrentResourceName(), 7000, duiCoords)
            
                            exports['fb_progressbar']:Progress({
                               duration = 8500,
                               label = "Cuisson des frites...",
                               disable = { mouse = false, move = true, combat = true, car = true },
                               anim = nil
                            })
            
                            Wait(10000)
                            ClearPedTasks(ped)
                            TriggerServerEvent('fb_burger:giveItem', BurgerConfig.Items.fries, 'Frites')
                            ESX.ShowNotification("~g~Les frites sont cuites!")
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
             end)
        end
        return
    end

    object = hitEntity
    local entityModel = GetEntityModel(object)
    
    -- === PROP LARGE GOLD ===
    if entityModel == GetHashKey("prop_large_gold") then
        local lootItem = ECM:AddItem(0, "Récupérer le butin")
        ECM:OnActivate(lootItem, function()
            exports['fb_ui']:displayPrompt("Butin", "Récupérer le butin ?", false, {
                {
                    text = 'Récupérer',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local ped = PlayerPedId()
                        local animDict = "anim@heists@ornate_bank@grab_cash"
                        local animName = "grab"
                        local bagModel = "hei_p_m_bag_var22_arm_s"
                        local duration = 60000
            
                        if not HasAnimDictLoaded(animDict) then
                            RequestAnimDict(animDict)
                            while not HasAnimDictLoaded(animDict) do Wait(10) end
                        end
            
                        if not HasModelLoaded(bagModel) then
                            RequestModel(bagModel)
                            while not HasModelLoaded(bagModel) do Wait(10) end
                        end
            
                        -- Attach bag
                        local bag = CreateObject(GetHashKey(bagModel), 0, 0, 0, true, true, true)
                        AttachEntityToEntity(bag, ped, GetPedBoneIndex(ped, 57005), 0.0, 0.0, -0.16, 250.0, -30.0, 0.0, false, false, false, false, 2, true)
            
                        TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
            
                        exports['fb_progressbar']:Progress({
                            duration = duration,
                            label = "Récupération du butin...",
                            disable = { mouse = false, move = true, combat = true, car = true },
                            anim = nil
                        })
            
                        -- Boucle de récompense toutes les 3 secondes
                        local interval = 3000
                        local elapsedTime = 0
                        
                        while elapsedTime < duration do
                            Wait(interval)
                            elapsedTime = elapsedTime + interval
                            
                            -- Vérifier si le joueur est toujours en train d'animer/vivant
                            if not IsEntityPlayingAnim(ped, animDict, animName, 3) or IsEntityDead(ped) then
                                break
                            end
                            
                            TriggerServerEvent("fb_context:lootLargeGold")
                        end
            
                        if DoesEntityExist(bag) then
                            DeleteEntity(bag)
                        end
                        ClearPedTasks(ped)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end

    -- === SÉCHOIR À CANNABIS ===
    if entityModel == GetHashKey("p_w_manny") then
        local sechoirMenu = ECM:AddSubmenu(0, "Séchoir à cannabis")
        
        -- Identifier le séchoir
        local sechoirId = nil
        local entityCoords = GetEntityCoords(object)
        
        if placedSechoirs then
            for id, data in pairs(placedSechoirs) do
                local dist = #(vector3(data.x, data.y, data.z) - entityCoords)
                if dist < 1.5 then
                    sechoirId = id
                    break
                end
            end
        end

        
        
        
        -- Option pour poser du cannabis
        local placeWeedItem = ECM:AddItem(sechoirMenu, "Poser sur le séchoir")
        ECM:CloseOnActivate(placeWeedItem, true)
        ECM:OnActivate(placeWeedItem, function()
            exports['fb_ui']:displayPrompt("Séchoir", "Poser du cannabis ?", false, {
                {
                    text = 'Poser',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local sechoirFunctions = Sechoir
                        if sechoirFunctions and sechoirFunctions.isSechoirBusy and sechoirFunctions.isSechoirBusy(object) then
                            ESX.ShowNotification("~r~Ce séchoir contient déjà des plantes en cours de séchage.")
                            return
                        end
                        
                        local weedCount = exports.ox_inventory:GetItemCount('weed')
                        if weedCount <= 0 then
                            ESX.ShowNotification("~r~Vous n'avez pas de cannabis à faire sécher.")
                            return
                        end
                        
                        if not NetworkGetEntityIsNetworked(object) then
                            NetworkRegisterEntityAsNetworked(object)
                            Wait(100)
                        end
                        
                        if not NetworkGetEntityIsNetworked(object) then
                            ESX.ShowNotification("~r~Impossible de synchroniser ce séchoir avec le serveur.")
                            return
                        end
                        
                        local sechoirNetId = NetworkGetNetworkIdFromEntity(object)
                        if sechoirNetId == 0 then
                            ESX.ShowNotification("~r~Erreur réseau: impossible d'identifier le séchoir.")
                            return
                        end
                        
                        local plantsToPlace = math.min(weedCount, 8)
                        
                        local configs = {
                            {-0.6, -0.17, 0.20, 0.7, 180}, 
                            {-0.0, 0.17, 0.20, 0.7, 0},   
                            {-0.2, -0.17, 0.20, 0.7, 0},     
                            {-0.4, 0.17, 0.20, 0.7, 0},      
                            {0.2, -0.17, 0.20, 0.7, 45},     
                            {0.4, 0.17, 0.20, 0.7, 270},     
                            {0.8, 0.17, 0.20, 0.7, 135},      
                            {0.6, -0.17, 0.20, 0.7, 90},     
                        }
                        
                        local plantConfig = {}
                        for i = 1, plantsToPlace do
                            table.insert(plantConfig, configs[i])
                        end
                        
                        local sechoirCoords = GetEntityCoords(object)
                        local sechoirHeading = GetEntityHeading(object)
                        local playerPed = PlayerPedId()
                        
                        TaskStartScenarioInPlace(playerPed, "PROP_HUMAN_BUM_BIN", 0, true)
                        Citizen.Wait(3000)
                        ClearPedTasks(playerPed)
                        
                        TriggerServerEvent('fb_drugs:placeWeedOnSechoir', sechoirNetId, plantsToPlace, {
                            coords = {x = sechoirCoords.x, y = sechoirCoords.y, z = sechoirCoords.z},
                            heading = sechoirHeading,
                            config = plantConfig
                        })
                        
                        -- Créer les plantes visuellement
                        local plantModel = GetHashKey("bkr_prop_weed_drying_01a")
                        RequestModel(plantModel)
                        while not HasModelLoaded(plantModel) do
                            Wait(50)
                        end
                        
                        for i, plantPos in ipairs(plantConfig) do
                            local offsetX = plantPos[1] or 0.0
                            local offsetY = plantPos[2] or 0.0
                            local offsetZ = plantPos[3] or 0.92
                            local scale = plantPos[4] or 0.7
                            local rotation = plantPos[5] or 0.0
                            
                            local headingRad = math.rad(sechoirHeading)
                            local plantX = sechoirCoords.x + (offsetX * math.cos(headingRad) - offsetY * math.sin(headingRad))
                            local plantY = sechoirCoords.y + (offsetX * math.sin(headingRad) + offsetY * math.cos(headingRad))
                            local plantZ = sechoirCoords.z + offsetZ
                            
                            local plant = CreateObject(plantModel, plantX, plantY, plantZ, false, false, false)
                            SetEntityAsMissionEntity(plant, true, true)
                            SetEntityHeading(plant, sechoirHeading + rotation)
                            SetEntityMatrix(
                                plant,
                                vector3(scale, 0.0, 0.0),
                                vector3(0.0, scale, 0.0),
                                vector3(0.0, 0.0, scale),
                                vector3(plantX, plantY, plantZ)
                            )
                            FreezeEntityPosition(plant, true)
                            
                            -- Stocker la référence pour la suppression ultérieure
                            if not _G.SechoirPlants then
                                _G.SechoirPlants = {}
                            end
                            if not _G.SechoirPlants[sechoirNetId] then
                                _G.SechoirPlants[sechoirNetId] = {}
                            end
                            table.insert(_G.SechoirPlants[sechoirNetId], plant)
                        end
                        
                        SetModelAsNoLongerNeeded(plantModel)
                        ESX.ShowNotification(string.format("~g~Vous avez placé %d cannabis sur le séchoir.", plantsToPlace))
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
        
        -- Option pour récupérer les plantes séchées
        local harvestItem = ECM:AddItem(sechoirMenu, "Récupérer cannabis séché")
        ECM:CloseOnActivate(harvestItem, true)
        ECM:OnActivate(harvestItem, function()
            exports['fb_ui']:displayPrompt("Séchoir", "Récupérer le cannabis séché ?", false, {
                {
                    text = 'Récupérer',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local sechoirFunctions = Sechoir
                        if sechoirFunctions and sechoirFunctions.isSechoirReady and sechoirFunctions.isSechoirReady(object) then
                            local playerPed = PlayerPedId()
                            TaskStartScenarioInPlace(playerPed, "PROP_HUMAN_BUM_BIN", 0, true)
                            Citizen.Wait(3000)
                            ClearPedTasks(playerPed)
                            
                            local sechoirNetId = NetworkGetNetworkIdFromEntity(object)
                            TriggerServerEvent('fb_drugs:harvestDriedWeed', sechoirNetId)
                            
                            -- Supprimer les plantes visuelles
                            if _G.SechoirPlants and _G.SechoirPlants[sechoirNetId] then
                                for _, plant in ipairs(_G.SechoirPlants[sechoirNetId]) do
                                    if DoesEntityExist(plant) then
                                        DeleteEntity(plant)
                                    end
                                end
                                _G.SechoirPlants[sechoirNetId] = nil
                            end
                        else
                            ESX.ShowNotification("~r~Les plantes ne sont pas encore complètement séchées.")
                        end
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end


    -- === POTS DE WEED (fb_drugs) ===
    if entityModel == GetHashKey("bkr_prop_weed_med_01a") or entityModel == GetHashKey("bkr_prop_weed_lrg_01a") then
        -- Chercher le pot correspondant
        local potIndex = nil
        local entityCoords = GetEntityCoords(object)
        
        if placedPots then
            for id, pot in pairs(placedPots) do
                local potCoords = vector3(pot.x, pot.y, pot.z)
                -- Le prop est décalé de -2.5 en Z pour ces modèles dans fb_drugs
                local dist = #(vector2(entityCoords.x, entityCoords.y) - vector2(potCoords.x, potCoords.y))
                
                -- On compare avec une tolérance raisonnable (augmentée à 1.5m car les coords peuvent varier selon le placement)
                if dist < 1.5 then
                    potIndex = id
                    break
                end
            end
        end

        if potIndex then
            local harvestItem = ECM:AddItem(0, "Couper la weed")
            ECM:OnActivate(harvestItem, function()
                exports['fb_ui']:displayPrompt("Weed", "Couper la weed ?", false, {
                    {
                        text = 'Couper',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            Citizen.CreateThread(function()
                                PlayHarvestAnim()
                                TriggerServerEvent('fb_drugs:tryHarvest', potIndex)
                            end)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        end
    end


    if entityModel == GetHashKey('prop_tree_pine_01') then
        local itemId = ECM:AddItem(0, "Couper l'arbre")
        ECM:CloseOnActivate(itemId, true)
        ECM:OnActivate(itemId, function()
            exports['fb_ui']:displayPrompt("Arbre", "Couper l'arbre ?", false, {
                {
                    text = 'Couper',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local ped = PlayerPedId()
                        local pcoords = GetEntityCoords(ped)
                        local objCoords = GetEntityCoords(object)
                        if #(pcoords - objCoords) > 3.0 then return end
                        if Config.Lumberjack and Config.Lumberjack.zoneCenter and Config.Lumberjack.radius then
                            if #(objCoords - Config.Lumberjack.zoneCenter) > (Config.Lumberjack.radius + 3.0) then return end
                        end
                        local dict = 'melee@large_wpn@streamed_core'
                        exports['fb_progressbar']:Progress({
                            duration = 5500,
                            label = "Récolte...",
                            disable = { mouse = false, move = true, combat = true, car = true },
                            anim = nil
                        })
                        RequestAnimDict(dict)
                        while not HasAnimDictLoaded(dict) do Citizen.Wait(0) end
                        TaskPlayAnim(ped, dict, 'ground_attack_on_spot', 8.0, -8.0, -1, 1, 0, false, false, false)
                        Citizen.Wait(((Config.Lumberjack and Config.Lumberjack.chopTime) or 5) * 1000)
                        ClearPedTasksImmediately(ped)
                        ESX.TriggerServerCallback('0harvest0:lumberjack:reward', function(ok)
                            if ok then
                                TriggerEvent('0harvest0:lumberjack:chopFromObject', object)
                                Notification(nil, "Bois récupéré", 2500)
                            else
                                Notification(nil, "Action invalide", 2500)
                            end
                        end)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end

    if entityModel == GetHashKey('prop_wheelchair_01') then
        local pickupItem = ECM:AddItem(0, "Ranger le fauteuil")
        ECM:OnActivate(pickupItem, function()
            exports['fb_ui']:displayPrompt("Fauteuil", "Ranger le fauteuil ?", false, {
                {
                    text = 'Ranger',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local ped = PlayerPedId()
                        local pcoords = GetEntityCoords(ped)
                        local objCoords = GetEntityCoords(object)
                        if #(pcoords - objCoords) > 2.5 then 
                            ESX.ShowNotification("~r~Trop loin du fauteuil")
                            return 
                        end
                        
                        local netId = NetworkGetNetworkIdFromEntity(object)
                        TriggerServerEvent('fb_context:pickupWheelchair', netId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end


    local atmModels = {
        -870868698,     -- prop_atm_01
        -1126237515,    -- prop_atm_02
        -1364697528,    -- prop_atm_03
        506770882,      -- prop_fleeca_atm
    }
    
    for _, atmModel in pairs(atmModels) do
        if entityModel == atmModel then
            local atmMenu = ECM:AddSubmenu(0, "Banque")
            local openAtm = ECM:AddItem(atmMenu, "Ouvrir l'ATM")

            ECM:OnActivate(openAtm, function()
                local playerCoords = GetEntityCoords(PlayerPedId())
                local atmCoords = GetEntityCoords(object)
                local distance = #(playerCoords - atmCoords)

                if distance > 2.0 then
                    Notification(nil, "~r~Trop loin de l'ATM", 3500)
                    return
                end

                if GetResourceState('fb_bankv2') == 'started' then
                    local ok, err = pcall(function()
                        exports['fb_bankv2']:OpenATM()
                    end)
                    if not ok then
                        Notification(nil, "~r~Erreur ouverture ATM: " .. tostring(err), 4000)
                    end
                else
                    Notification(nil, "~r~Ressource banque indisponible (fb_bankv2).", 4000)
                end
            end)

            break
        end
    end
    
    

local trashModels = {
    1614656839,
    -206690185,   -- prop_bin_01a
    1511880420,   -- prop_bin_05a
    -1096777189,  -- prop_bin_06a
    666561306,     -- prop_bin_07a
    -58485588,      --  prop_dumpster_02b
    -228596739, -- prop_bin_07a
    -130812911, -- prop_bin_03a
    -1426008804, -- prop_bin_07c
    218085040 -- prop_dumpster_01a

}

for _, model in pairs(trashModels) do
    if entityModel == model then
        local searchTrash = ECM:AddItem(0, "Fouiller la poubelle")

        ECM:OnActivate(searchTrash, function()
            exports['fb_ui']:displayPrompt("Fouille", "Voulez-vous fouiller cette poubelle ?", false, {
                {
                    text = 'Fouiller',
                    style = { color = 'green', active = true, icon = 'search' },
                    cb = function()
                        local playerCoords = GetEntityCoords(PlayerPedId())
                        local trashCoords = GetEntityCoords(object)
                        local distance = #(playerCoords - trashCoords)
                
                        if distance > 2.0 then
                            Notification(nil, "~r~Trop loin de la poubelle", 3500)
                            return
                        end
                
                        local x, y, z = table.unpack(trashCoords)
                        local trashKey = string.format("%.2f_%.2f_%.2f", x, y, z)
                        local now = GetGameTimer()
                
                        if lastSearchedTrash[trashKey] and now - lastSearchedTrash[trashKey] < 1800000 then
                            local minutesLeft = math.ceil((1800000 - (now - lastSearchedTrash[trashKey])) / 60000)
                            Notification(nil, "~o~Tu as déjà fouillé cette poubelle\n~s~Reviens dans ~y~" .. minutesLeft .. " min", 5000)
                            return
                        end
                
                        lastSearchedTrash[trashKey] = now
                
                        local ped = PlayerPedId()
                        RequestAnimDict("mini@repair")
                        while not HasAnimDictLoaded("mini@repair") do Wait(10) end
                        TaskPlayAnim(ped, "mini@repair", "fixing_a_ped", 8.0, -8.0, -1, 1, 0, false, false, false)
                
                        exports['fb_progressbar']:Progress({
                            duration = 3000,
                            label = "Fouille de la poubelle...",
                            disable = { mouse = false, move = true, combat = true, car = true },
                            anim = nil
                        })
                
                        Wait(3000)
                        ClearPedTasks(ped)
                
                        local items = { "bread", "water", "lockpick", "trash_bread", "trash_burgershot" }
                        local item = items[math.random(1, #items)]
                        ESX.TriggerServerCallback("fb_context:GiveItemTrash", function(label)
                            ESX.ShowNotification("~g~Tu as trouvé : ~s~" .. label)
                        end, item)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function()
                        Notification(nil, "Fouille annulée.", 3500)
                    end
                }
            })
        end)
    end
end        


local teleModels = {
    608950395,
    -1394674526,   -- prop_bin_01a
    1194029334,   -- prop_bin_05a
    1503218008,  -- prop_bin_06a
    -698352776,     -- prop_bin_07a
    2054093856,      --  prop_dumpster_02b
    -228596739, -- prop_bin_07a
    -130812911

}

for _, model in pairs(teleModels) do
        if entityModel == model then
            local tele = ECM:AddItem(0, "Mettre la télévision")

            ECM:OnActivate(tele, function()
                exports['fb_ui']:displayPrompt("TV", "Mettre la télévision ?", false, {
                    {
                        text = 'Allumer',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            ExecuteCommand('pmms')
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        end
    end    

    -- Modèles de sièges pour lancer des animations d'assise
    local seatModels = {
        GetHashKey('prop_bench_01a'),
        GetHashKey('prop_bench_01b'),
        GetHashKey('prop_chair_01a'),
        GetHashKey('prop_bench_05'),
        GetHashKey('prop_bench_09'),
        GetHashKey('prop_bench_08'),
        GetHashKey('prop_bench_02'),
        GetHashKey('prop_bench_10'),
        GetHashKey('prop_bench_07'),
        GetHashKey('prop_cs_office_chair'),
        GetHashKey('p_armchair_01_s'),
        GetHashKey('v_ilev_chair02_ped'),
        GetHashKey('prop_bench_01c'),
        GetHashKey('prop_bench_03'),
        GetHashKey('prop_bench_04'),
        GetHashKey('prop_bench_06'),
        GetHashKey('prop_bench_11'),
        GetHashKey('prop_bench_12'),
        GetHashKey('prop_bench_13'),
        GetHashKey('prop_bench_14'),
        GetHashKey('prop_chair_01b'),
        GetHashKey('prop_chair_02'),
        GetHashKey('prop_chair_03'),
        GetHashKey('prop_chair_04a'),
        GetHashKey('prop_chair_04b'),
        GetHashKey('prop_chair_05'),
        GetHashKey('prop_chair_06'),
        GetHashKey('prop_chair_07'),
        GetHashKey('prop_chair_08'),
        GetHashKey('prop_off_chair_01'),
        GetHashKey('prop_off_chair_03'),
        GetHashKey('prop_off_chair_04'),
        GetHashKey('prop_off_chair_04b'),
        GetHashKey('prop_chair_pile_01'),
        GetHashKey('v_ret_gc_chair02'),
        GetHashKey('v_ret_gc_chair03'),
        GetHashKey('v_corp_offchair'),
        GetHashKey('v_corp_bk_chair3'),
        GetHashKey('v_corp_cd_chair'),
        GetHashKey('v_corp_lazychair'),
        GetHashKey('v_serv_bs_chair02'),
        GetHashKey('v_med_p_deskchair'),
        1037469683,
        867556671,
        GetHashKey('p_ilev_p_easychair_s')
    }

    do
        local enginePropHash = GetHashKey('prop_car_engine_01')
        if entityModel == enginePropHash then
            if ESX and ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name == 'mechanic' then
                local repairEngineItem = ECM:AddItem(0, "Réparer le moteur")

                ECM:OnActivate(repairEngineItem, function()
                    exports['fb_ui']:displayPrompt("Moteur", "Réparer le moteur ?", false, {
                        {
                            text = 'Réparer',
                            style = { color = 'green', active = true, icon = 'confirm' },
                            cb = function()
                                local ped = PlayerPedId()
                                local playerCoords = GetEntityCoords(ped)
                                local engineCoords = GetEntityCoords(object)
                                local distance = #(playerCoords - engineCoords)

                                if distance > 2.0 then
                                    Notification(nil, "~r~Trop loin du moteur", 3500)
                                    return
                                end

                                RequestAnimDict("mini@repair")
                                while not HasAnimDictLoaded("mini@repair") do Wait(10) end
                                TaskPlayAnim(ped, "mini@repair", "fixing_a_ped", 8.0, -8.0, -1, 1, 0, false, false, false)

                                exports['fb_progressbar']:Progress({
                                    duration = 8000,
                                    label = "Réparation du moteur...",
                                    disable = { mouse = false, move = true, combat = true, car = true },
                                    anim = nil
                                })

                                Wait(8000)
                                ClearPedTasksImmediately(ped)

                                ESX.ShowNotification("~g~Moteur réparé.")
                                TriggerEvent("benewww:mechanic:markEngineRepaired", object)
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end)
            end
        end
    end

    do
        local enginePropHash = GetHashKey('uniqx_burgershot_orderam')
        if entityModel == enginePropHash then
            local orderItem = ECM:AddItem(0, "Passer une commande BurgerShot")

            ECM:OnActivate(orderItem, function()
                exports['fb_ui']:displayPrompt("Burger Shot", "Passer une commande ?", false, {
                    {
                        text = 'Commander',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            local ped = PlayerPedId()
                            local playerCoords = GetEntityCoords(ped)
                            local engineCoords = GetEntityCoords(object)
                            local distance = #(playerCoords - engineCoords)
                            if distance > 2.0 then
                                Notification(nil, "~r~Trop loin du kiosque", 3500)
                                return
                            end

                            if GetResourceState and GetResourceState('burgershot_kiosk') == 'started' then
                                TriggerEvent("burgershot_kiosk:openCustomer")
                            else
                                ESX.ShowNotification("~r~Interface BurgerShot indisponible")
                            end
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        end
    end
    local sitVariants = {
        { label = 'sitchair',  type = 'command', command = 'e sitchair'  },
        { label = 'sitchair2', type = 'command', command = 'e sitchair2' },
        { label = 'sitchair3', type = 'command', command = 'e sitchair3' },
        { label = 'sitchair4', type = 'command', command = 'e sitchair4' },
        { label = 'sitchair5', type = 'command', command = 'e sitchair5' },
        { label = 'sitchair6', type = 'command', command = 'e sitchair6' },
        { label = 'sitchair7', type = 'command', command = 'e sitchair7' },
        { label = 'sitchair8', type = 'command', command = 'e sitchair8' }
    }

    local function isSeatModel(hash)
        for _, m in ipairs(seatModels) do
            if hash == m then return true end
        end
        return false
    end

    if isSeatModel(entityModel) then
        local sitMenu = ECM:AddSubmenu(0, "S'asseoir")

        for _, v in ipairs(sitVariants) do
            local item = ECM:AddItem(sitMenu, v.label)
            ECM:OnActivate(item, function()
                local ped = PlayerPedId()
                local playerCoords = GetEntityCoords(ped)
                local objCoords = GetEntityCoords(object)
                local dist = #(playerCoords - objCoords)
                if dist > 2.0 then
                    return Notification(nil, "~r~Trop loin du siège", 3000)
                end

                ExecuteCommand(v.command)
                local idx = tonumber(v.label:match('^sitchair(%d+)$')) or 1
                currentSitchairIndex = idx
                sitchairActive = true
            end)
        end

        local cancelItem = ECM:AddItem(sitMenu, "Se lever")
        ECM:OnActivate(cancelItem, function()
            ExecuteCommand('e c')
            sitchairActive = false
        end)
    end

    -- ====================================================================
    -- BURGER SHOT MENU
    -- ====================================================================
    if isBurgerTrayProp(object) and ESX.PlayerData.job and ESX.PlayerData.job.name == 'burgershot' then
        local burgerMenu = ECM:AddSubmenu(0, "Plateau Burger")
        
        -- AJOUTER PAIN DU BAS
        local btnBunBottom = ECM:AddItem(burgerMenu, "Ajouter pain (bas)")
        ECM:OnActivate(btnBunBottom, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter pain du bas ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Pain du bas déjà mis!") 
                             return 
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.bun) > 0 then
                             AddBurgerIngredient("bun_bottom", object)
                         else
                             ESX.ShowNotification("~r~Pas de pain!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- AJOUTER FROMAGE
        local btnCheese = ECM:AddItem(burgerMenu, "Ajouter fromage")
        ECM:OnActivate(btnCheese, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter fromage ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if not burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Mettez le pain du bas d'abord!") 
                             return 
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.cheese) > 0 then
                             AddBurgerIngredient("cheese", object)
                         else
                             ESX.ShowNotification("~r~Pas de fromage!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- AJOUTER SALADE
        local btnSalad = ECM:AddItem(burgerMenu, "Ajouter salade")
        ECM:OnActivate(btnSalad, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter salade ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if not burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Mettez le pain du bas d'abord!") 
                             return 
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.salad) > 0 then
                             AddBurgerIngredient("salad", object)
                         else
                             ESX.ShowNotification("~r~Pas de salade!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- AJOUTER TOMATE
        local btnTomato = ECM:AddItem(burgerMenu, "Ajouter tomate")
        ECM:OnActivate(btnTomato, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter tomate ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if not burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Mettez le pain du bas d'abord!") 
                             return 
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.tomato) > 0 then
                             AddBurgerIngredient("tomato", object)
                         else
                             ESX.ShowNotification("~r~Pas de tomate!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- AJOUTER VIANDE
        local btnMeat = ECM:AddItem(burgerMenu, "Ajouter steak")
        ECM:OnActivate(btnMeat, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter steak ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if not burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Mettez le pain du bas d'abord!") 
                             return 
                         end
                         if burgerAssembly.meatPlaced then
                             ESX.ShowNotification("~r~Steak déjà mis!")
                             return
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.cooked_meat) > 0 then
                             AddBurgerIngredient("meat", object)
                         else
                             ESX.ShowNotification("~r~Vous n'avez pas de steak cuit!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- AJOUTER PAIN DU HAUT
        local btnBunTop = ECM:AddItem(burgerMenu, "Ajouter pain (haut)")
        ECM:OnActivate(btnBunTop, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Ajouter pain du haut ?", false, {
                 {
                     text = 'Ajouter',
                     style = { color = 'green', active = true, icon = 'confirm' },
                     cb = function()
                         if not burgerAssembly.bottomBunPlaced then 
                             ESX.ShowNotification("~r~Mettez le pain du bas d'abord!") 
                             return 
                         end
                         if burgerAssembly.topBunPlaced then
                             ESX.ShowNotification("~r~Pain du haut déjà mis!")
                             return
                         end
                         if exports.ox_inventory:GetItemCount(BurgerConfig.Items.bun) > 0 then
                             AddBurgerIngredient("bun_top", object)
                         else
                             ESX.ShowNotification("~r~Pas de pain!")
                         end
                     end
                 },
                 {
                     text = 'Annuler',
                     style = { color = 'red', active = true, icon = 'cancel' },
                     cb = function() end
                 }
             })
        end)

        -- RECUPERER LE BURGER
        local btnCollect = ECM:AddItem(burgerMenu, "Récupérer le burger")
        ECM:OnActivate(btnCollect, function()
             local hasBottom = burgerAssembly.bottomBunPlaced
             local hasTop = burgerAssembly.topBunPlaced
             local hasCheese, hasSalad, hasTomato, hasMeat = false, false, false, false
             
             if burgerAssembly.stackOrder then
                for _, ing in ipairs(burgerAssembly.stackOrder) do
                    if ing == 'cheese' then hasCheese = true end
                    if ing == 'salad' then hasSalad = true end
                    if ing == 'tomato' then hasTomato = true end
                    if ing == 'meat' then hasMeat = true end
                end
             end
             
             if burgerAssembly.meatPlaced then hasMeat = true end 

             local complete = hasBottom and hasTop and hasCheese and hasSalad and hasTomato and hasMeat

             if complete then
                 exports['fb_ui']:displayPrompt("Burger Shot", "Le burger est complet. Le récupérer ?", false, {
                    {
                        text = 'Récupérer',
                        style = { color = 'green', active = true, icon = 'check' },
                        cb = function()
                             CollectBurger(object)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'close' },
                        cb = function()
                            ESX.ShowNotification("~r~Récupération annulée.")
                        end
                    }
                 })
                 return
             end

             -- Burger incomplet : feedback détaillé
             local missing = {}
             if not hasBottom then table.insert(missing, 'le pain du bas') end
             if not hasCheese then table.insert(missing, 'le fromage') end
             if not hasSalad then table.insert(missing, 'la salade') end
             if not hasTomato then table.insert(missing, 'la tomate') end
             if not hasMeat then table.insert(missing, 'le steak') end
             if not hasTop then table.insert(missing, 'le pain du haut') end
             
             local msg
             if not hasBottom then
                 msg = "~r~Ce burger n'a pas le pain du bas pour le tenir..."
             elseif not hasTop then
                 msg = "~r~Ce burger n'a pas le pain du haut pour le tenir..."
             else
                 msg = "~r~Vous avez oublié " .. table.concat(missing, ', ')
             end

             exports['fb_progressbar']:Progress({
                 duration = 1500,
                 label = "Vérification...",
                 disable = { mouse = false, move = true, combat = true, car = true },
                 anim = nil
             })
             Wait(1500)
             
             Wait(200)
             CleanupBurgerAndReset()
             ESX.ShowNotification(msg)
        end)

        -- VIDER LE PLATEAU
        local btnClear = ECM:AddItem(burgerMenu, "Vider le plateau")
        ECM:OnActivate(btnClear, function()
             exports['fb_ui']:displayPrompt("Burger Shot", "Voulez-vous vider le plateau ? (Irréversible)", false, {
                {
                    text = 'Vider',
                    style = { color = 'red', active = true, icon = 'trash' },
                    cb = function()
                         exports['fb_progressbar']:Progress({
                             duration = 1500,
                             label = "Nettoyage...",
                             disable = { mouse = false, move = true, combat = true, car = true },
                             anim = nil
                         })
                         Wait(1500)
                         
                         CleanupBurgerAndReset()
                         ESX.ShowNotification("~y~Plateau vidé.")
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'green', active = true, icon = 'close' },
                    cb = function()
                        ESX.ShowNotification("~g~Nettoyage annulé.")
                    end
                }
             })
        end)
    end

    -- ====================================================================
    -- GRILL LOGIC (BURGER SHOT)
    -- ====================================================================
    if isGrillProp(object) and ESX.PlayerData.job and ESX.PlayerData.job.name == 'burgershot' then
        local grillMenu = ECM:AddSubmenu(0, "Grill")
        local state = GrillState[object]
        
        if not state then
            -- Mettre un steak cru
            local btnCook = ECM:AddItem(grillMenu, "Cuire un steak")
            ECM:OnActivate(btnCook, function()
                exports['fb_ui']:displayPrompt("Grill", "Cuire un steak ?", false, {
                    {
                        text = 'Cuire',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            local hasRawMeatItem = exports.ox_inventory:GetItemCount(BurgerConfig.Items.raw_meat) > 0
                            if not hasRawMeatItem then
                                ESX.ShowNotification("~r~Vous n'avez pas de viande crue.")
                                return
                            end
                            
                            -- Consommer la viande crue
                            TriggerServerEvent('fb_burger:removeIngredient', BurgerConfig.Items.raw_meat)
                            TriggerServerEvent('InteractSound_SV:PlayOnSource', 'steak', 0.3)
                            
                            TaskStartScenarioInPlace(PlayerPedId(), "PROP_HUMAN_BBQ", 0, true)
                            
                            -- On lance la cuisson
                            GrillState[object] = { status = "cooking", endTime = GetGameTimer() + 7500 }
                            exports['fb_progressbar']:Progress({
                               duration = 7000,
                               label = "Cuisson du steak...",
                               disable = { mouse = false, move = true, combat = true, car = true },
                               anim = nil
                            })
                            -- Récupération de la position du prop pour placer le DUI
                            local coords = GetEntityCoords(object)
                            -- Petit ajustement Z pour qu'il soit au dessus du steak (0.35 comme dans la config)
                            local offsetZ = 0.35 
                            local duiCoords = vector3(coords.x, coords.y, coords.z + offsetZ)
            
                            -- Lancement du DUI (NomResource, Durée, Position)
                            exports['fb_burgershot']:StartDUI(GetCurrentResourceName(), 7000, duiCoords)
            
            
                    
                            Wait(5000)
            
                            ClearPedTasks(PlayerPedId())
                            if GrillState[object] then
                                GrillState[object].status = "cooked"
                                ESX.ShowNotification("~g~Le steak est cuit!")
                            end
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        elseif state.status == "cooking" then
            local timeLeft = math.max(0, math.ceil((state.endTime - GetGameTimer()) / 1000))
            local btnWait = ECM:AddItem(grillMenu, "Cuisson en cours... (" .. timeLeft .. "s)")
            ECM:CloseOnActivate(btnWait, false)
        elseif state.status == "cooked" then
            local btnPickup = ECM:AddItem(grillMenu, "Récupérer steak cuit")
            ECM:OnActivate(btnPickup, function()
                exports['fb_ui']:displayPrompt("Grill", "Récupérer le steak cuit ?", false, {
                    {
                        text = 'Récupérer',
                        style = { color = 'green', active = true, icon = 'confirm' },
                        cb = function()
                            TriggerServerEvent('fb_burger:giveItem', BurgerConfig.Items.cooked_meat, "Steak Cuit")
                            GrillState[object] = nil -- Reset grill
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)
        end
    end

    -- Interactions directes avec les ingrédients (Cheese, Salad, Tomato, Bun, Meat)
    if (isCheeseIngredient(object) or isSaladIngredient(object) or isTomatoIngredient(object) or isBunIngredient(object) or isMeatIngredient(object)) and ESX.PlayerData.job and ESX.PlayerData.job.name == 'burgershot' then
        local btnAdd = ECM:AddItem(0, "Ajouter au burger")
        ECM:OnActivate(btnAdd, function()
            local pCoords = GetEntityCoords(PlayerPedId())
            local tray = GetNearestBurgerTray(pCoords)
            if not tray then
                ESX.ShowNotification("~r~Aucun plateau à proximité.")
                return
            end
            
            local ingType = nil
            if isCheeseIngredient(object) then ingType = "cheese"
            elseif isSaladIngredient(object) then ingType = "salad"
            elseif isTomatoIngredient(object) then ingType = "tomato"
            elseif isBunIngredient(object) then ingType = "bun"
            elseif isMeatIngredient(object) then ingType = "meat" end
            
            if ingType then
                AddBurgerIngredient(ingType, tray)
            end
        end)
    end

    -- Modèles de lits hospitaliers pour s'allonger
    local bedModels = {
        GetHashKey('wx__hoispital__surgerybed'),
        GetHashKey('wx__hospital__bed'),
        GetHashKey('wx_hospital_surgerybed'),
        GetHashKey('wx_hospital_bed'),
        GetHashKey('v_med_bed1'),
        GetHashKey('v_med_bed2')
    }
    local function isBedModel(hash)
        for _, m in ipairs(bedModels) do
            if hash == m then return true end
        end
        return false
    end

    if isBedModel(entityModel) then
        local bedMenu = ECM:AddSubmenu(0, "S'allonger")

        local bedHeadingOffset = -90.0 -- orientation par défaut par rapport au lit
        local bedVariants = {
            -- Les offsets sont relatifs au prop (x/y) et à la hauteur (z)
            { label = "Sur le dos (sunbathe)",           kind = "anim", dict = "amb@world_human_sunbathe@male@back@base",  name = "base",  ox = 0.0,  oy = 0.05, oz = 0.0, hoff = 90.0 },
            { label = "Sur le ventre (sunbathe)",        kind = "anim", dict = "amb@world_human_sunbathe@male@front@base", name = "base",  ox = 0.0,  oy = 0.05, oz = 0.0, hoff = 90.0 },
            { label = "Sommeil (Tracy)",                 kind = "anim", dict = "timetable@tracy@sleep@",                    name = "idle_c", ox = 0.0,  oy = 0.02, oz = 0.0, hoff = 0.0 },
            { label = "Couché latéral gauche (Bum)",     kind = "anim", dict = "amb@world_human_bum_slumped@male@laying_on_left_side@base",  name = "base", ox = 0.0,  oy = 0.02, oz = 0.0, hoff = 90.0 },
            { label = "Couché latéral droite (Bum)",     kind = "anim", dict = "amb@world_human_bum_slumped@male@laying_on_right_side@base", name = "base", ox = 0.0,  oy = 0.02, oz = 0.0, hoff = 90.0 }
        }

        for _, v in ipairs(bedVariants) do
            local item = ECM:AddItem(bedMenu, v.label)
            ECM:OnActivate(item, function()
                local ped = PlayerPedId()
                local playerCoords = GetEntityCoords(ped)
                local objCoords = GetEntityCoords(object)
                local dist = #(playerCoords - objCoords)
                if dist > 2.5 then
                    return Notification(nil, "~r~Trop loin du lit", 3000)
                end

                local _, maxDim = GetModelDimensions(entityModel)
                local offsetX = v.ox or 0.0
                local offsetY = v.oy or 0.0
                local offsetZ = v.oz or 0.0
                local topPos = GetOffsetFromEntityInWorldCoords(object, offsetX, offsetY, (maxDim.z - 0.02) + offsetZ)

                local bedHeading = (GetEntityHeading(object) + bedHeadingOffset + (v.hoff or 0.0)) % 360
                SetEntityCoords(ped, topPos.x, topPos.y, topPos.z)
                SetEntityHeading(ped, bedHeading)

                if v.kind == "anim" then
                    FreezeEntityPosition(ped, true)
                    RequestAnimDict(v.dict)
                    while not HasAnimDictLoaded(v.dict) do Wait(0) end
                    TaskPlayAnim(ped, v.dict, v.name, 8.0, -8.0, -1, 1, 0.0, false, false, false)
                else
                    ClearPedTasksImmediately(ped)
                    TaskStartScenarioAtPosition(ped, v.scenario, topPos.x, topPos.y, topPos.z, bedHeading, 0, true, true)
                end

                bedLayActive = true
                currentBedEntity = object
            end)
        end

        -- Sortie: appuyez sur X pour se relever (pas de bouton)
    end

    local isBalise = false

    if type(activeSpots) == "table" then
        for i, spot in ipairs(activeSpots) do
            if DoesEntityExist(spot.object) and NetworkGetNetworkIdFromEntity(spot.object) == netId then
                if not spot.cooldown and spot.visible then
                    local diveContext = ECM:AddSubmenu(0, "Balise de plongée")
                    local searchItem = ECM:AddItem(diveContext, "Fouiller la balise")
                    ECM:OnActivate(searchItem, function()
                        exports['fb_ui']:displayPrompt("Balise", "Fouiller la balise ?", false, {
                            {
                                text = 'Fouiller',
                                style = { color = 'green', active = true, icon = 'search' },
                                cb = function()
                                    TriggerServerEvent("gold_dive:tryCollect", i)
                                end
                            },
                            {
                                text = 'Annuler',
                                style = { color = 'red', active = true, icon = 'cancel' },
                                cb = function() end
                            }
                        })
                    end)
                    isBalise = true
                    break
                end
            end
        end
    end

    -- Pompes à essence: option de faire le plein
    local pumpModels = {
        1694452750, -2007231801, 1339433404, 1933174915, -462817101, -469694731, -164877493
    }
    local function isPumpModel(hash)
        for _, m in ipairs(pumpModels) do
            if hash == m then return true end
        end
        return false
    end

    if isPumpModel(entityModel) then
        local fuelItem = ECM:AddItem(0, "Faire le plein")
        ECM:CloseOnActivate(fuelItem, true)
        ECM:OnActivate(fuelItem, function()
            exports['fb_ui']:displayPrompt("Station Service", "Faire le plein ?", false, {
                {
                    text = 'Remplir',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        local ped = PlayerPedId()
                        local pcoords = GetEntityCoords(ped)
            
                        -- Doit être à pied
                        if IsPedInAnyVehicle(ped, false) then
                            if ESX and ESX.ShowNotification then
                                ESX.ShowNotification("Sors du véhicule pour le remplir")
                            end
                            return
                        end
            
                        local vehicle = GetVehiclePedIsIn(ped, false)
                        if vehicle == 0 then
                            vehicle = GetClosestVehicle(pcoords.x, pcoords.y, pcoords.z, 4.0, 0, 71)
                        end
                        if vehicle == 0 or not DoesEntityExist(vehicle) then
                            if ESX and ESX.ShowNotification then
                                ESX.ShowNotification("~y~Aucun véhicule à proximité.")
                            end
                            return
                        end
            
                        -- Siège conducteur libre
                        if DoesEntityExist(GetPedInVehicleSeat(vehicle, -1)) then
                            if ESX and ESX.ShowNotification then
                                ESX.ShowNotification("~y~Le siège conducteur doit être libre.")
                            end
                            return
                        end
            
                        -- Distance raisonnable
                        if #(GetEntityCoords(vehicle) - pcoords) > 3.0 then
                            if ESX and ESX.ShowNotification then
                                ESX.ShowNotification("~y~Rapproche-toi du véhicule.")
                            end
                            return
                        end
            
                        -- Réservoir déjà plein
                        if GetVehicleFuelLevel(vehicle) >= 95.0 then
                            if ESX and ESX.ShowNotification then
                                ESX.ShowNotification("~g~Réservoir déjà plein.")
                            end
                            return
                        end
            
                        local function LoadAnimDict(dict)
                            RequestAnimDict(dict)
                            local tries = 0
                            while not HasAnimDictLoaded(dict) and tries < 100 do
                                Citizen.Wait(10)
                                tries = tries + 1
                            end
                        end
                        LoadAnimDict("timetable@gardener@filling_can")
                        
                        -- Entité de la pompe sélectionnée
                        local pumpObject = object
                        TriggerEvent('fb_fuel:startRefuelFromContext', pumpObject, ped, vehicle)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end

    

    -- Caméras de sécurité: ouvrir les menus depuis le prop
    local cctvModels = {
        GetHashKey('prop_cctv_cam_01a'),
        GetHashKey('prop_cctv_cam_05a')
    }
    local function isCctvModel(hash)
        for _, m in ipairs(cctvModels) do
            if hash == m then return true end
        end
        return false
    end

    if isCctvModel(entityModel) then
        local openCamsItem = ECM:AddItem(0, "Regarder les caméras")
        ECM:CloseOnActivate(openCamsItem, true)
        ECM:OnActivate(openCamsItem, function()
            local ped = PlayerPedId()
            local pcoords = GetEntityCoords(ped)
            local objCoords = GetEntityCoords(object)
            if #(pcoords - objCoords) > 15.0 then
                return Notification(nil, "~r~Trop loin de la caméra", 3000)
            end

            -- Demander au resource Caméras d'ouvrir la caméra la plus proche de ce prop
            TriggerEvent('videoRecordingCameras:WatchNearestCamera', { x = objCoords.x, y = objCoords.y, z = objCoords.z })
        end)

        local openRecordingsItem = ECM:AddItem(0, "Visualiser les enregistrements")
        ECM:CloseOnActivate(openRecordingsItem, true)
        ECM:OnActivate(openRecordingsItem, function()
            local ped = PlayerPedId()
            local pcoords = GetEntityCoords(ped)
            local objCoords = GetEntityCoords(object)
            if #(pcoords - objCoords) > 15.0 then
                return Notification(nil, "~r~Trop loin de la caméra", 3000)
            end
            -- Ouvrir directement les enregistrements de la caméra la plus proche du prop
            TriggerEvent('videoRecordingCameras:OpenRecordingsForNearestCamera', { x = objCoords.x, y = objCoords.y, z = objCoords.z })
        end)
    end

        -- Option ouverte à tous: déplacer son propre prop via Gizmo
        local gizmoOwnProp = ECM:AddItem(0, "Déplacer mon prop (Gizmo)")
        ECM:OnActivate(gizmoOwnProp, function()
            if not DoesEntityExist(object) or not IsEntityAnObject(object) then return end

            -- Ownership par identifier si disponible, sinon fallback sur ownership réseau (serverId)
            local myIdentifier = ESX.PlayerData and ESX.PlayerData.identifier
            local placedOwner = Entity(object).state and Entity(object).state.placedPropOwnerIdentifier
            if placedOwner and myIdentifier and placedOwner ~= myIdentifier then
                Notification(nil, "~r~Vous ne pouvez déplacer que vos propres props.", 3500)
                return
            end

            if not placedOwner then
                local ownerPlayerId = NetworkGetEntityOwner(object)
                local isOwner = (ownerPlayerId == PlayerId())
                if not isOwner then
                    NetworkRequestControlOfEntity(object)
                    local tries = 0
                    while tries < 30 and not NetworkHasControlOfEntity(object) do
                        tries = tries + 1
                        Wait(10)
                    end
                    if not NetworkHasControlOfEntity(object) then
                        Notification(nil, "~r~Vous ne pouvez déplacer que vos propres props.", 3500)
                        return
                    end
                end

                -- Si on a le contrôle et qu'aucun owner n'est défini, marque l'owner pour les prochains checks
                if myIdentifier and IsEntityAMissionEntity(object) and not placedOwner then
                    local state = Entity(object).state
                    if state and state.set then
                        state:set('placedPropOwnerIdentifier', myIdentifier, true)
                    end
                end
            end

            local gizmo = exports.object_gizmo:useGizmo(object)
            if gizmo and gizmo.position and gizmo.rotation then
                NetworkRequestControlOfEntity(object)
                Wait(100)

                local entityCoords = vector3(gizmo.position.x, gizmo.position.y, gizmo.position.z)
                local entityRotation = vector3(gizmo.rotation.x, gizmo.rotation.y, gizmo.rotation.z)

                SetEntityCoords(object, entityCoords)
                SetEntityRotation(object, entityRotation)

                -- Si prop persistant, notifier le serveur pour mise à jour afin de sync tous les clients
                local placedId = Entity(object).state and Entity(object).state.placedPropId
                if placedId then
                    TriggerServerEvent("admin:updatePlacedProp", placedId, entityCoords.x, entityCoords.y, entityCoords.z, entityRotation.z)
                end

                Notification(nil, "✅ Prop déplacé avec Gizmo.", 2500)
            else
                Notification(nil, "❌ Gizmo annulé ou données invalides.", 3000)
            end
        end)

        if ESX.PlayerData and ESX.PlayerData.group and (
            ESX.PlayerData.group == 'superadmin' or
            ESX.PlayerData.group == 'admin' or
            ESX.PlayerData.group == 'mod' or
            ESX.PlayerData.group == 'moderateur' or
            ESX.PlayerData.group == 'fondateur'
        ) then
        local adminMenu = ECM:AddSubmenu(0, "~r~(Admin) Props")

        local delProp = ECM:AddItem(adminMenu, "Supprimer le prop")
        local rotateProp = ECM:AddItem(adminMenu, "Tourner le prop")
        local freezeBtn = ECM:AddItem(adminMenu, "Freeze le prop")
        local unfreezeBtn = ECM:AddItem(adminMenu, "Unfreeze le prop")
        local duplicateProp = ECM:AddItem(adminMenu, "Dupliquer le prop")
        local cloneRight = ECM:AddItem(adminMenu, "Cloner à droite")
        local cloneLeft = ECM:AddItem(adminMenu, "Cloner à gauche")
        local cloneFront = ECM:AddItem(adminMenu, "Cloner devant")
        local cloneBack = ECM:AddItem(adminMenu, "Cloner derrière")
        local cloneUp = ECM:AddItem(adminMenu, "Cloner en haut")
        local cloneDown = ECM:AddItem(adminMenu, "Cloner en bas")
        local gizmoProp = ECM:AddItem(adminMenu, "Déplacer avec Gizmo")

        ECM:OnActivate(delProp, function()
            exports['fb_ui']:displayPrompt("Admin", "Supprimer ce prop ?", false, {
                {
                    text = 'Supprimer',
                    style = { color = 'green', active = true, icon = 'trash' },
                    cb = function()
                        NetworkRequestControlOfEntity(object)
                        Wait(100)
                        SetEntityAsMissionEntity(object, true, true)
                        DeleteEntity(object)
                        Notification(nil, "✅ Prop supprimé.", 2500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        ECM:OnActivate(freezeBtn, function()
            exports['fb_ui']:displayPrompt("Admin", "Figer ce prop ?", false, {
                {
                    text = 'Figer',
                    style = { color = 'green', active = true, icon = 'lock' },
                    cb = function()
                        local netId = NetworkGetNetworkIdFromEntity(object)
                        NetworkRequestControlOfEntity(object)
                        Wait(100)
                        FreezeEntityPosition(object, true)
                        SetEntityAsMissionEntity(object, true, true)
                        SetEntityDynamic(object, false)
                        SetEntityCollision(object, true, true)
                        frozenProps[netId] = true
                        Notification(nil, "✅ Prop figé (immobile).", 2500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        ECM:OnActivate(unfreezeBtn, function()
            exports['fb_ui']:displayPrompt("Admin", "Libérer ce prop ?", false, {
                {
                    text = 'Libérer',
                    style = { color = 'green', active = true, icon = 'lock_open' },
                    cb = function()
                        local netId = NetworkGetNetworkIdFromEntity(object)
                        NetworkRequestControlOfEntity(object)
                        Wait(100)
                        FreezeEntityPosition(object, false)
                        SetEntityDynamic(object, true)
                        frozenProps[netId] = false
                        Notification(nil, "💨 Prop libéré (peut bouger).", 2500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        ECM:OnActivate(duplicateProp, function()
            exports['fb_ui']:displayPrompt("Admin", "Dupliquer ce prop ?", false, {
                {
                    text = 'Dupliquer',
                    style = { color = 'green', active = true, icon = 'content_copy' },
                    cb = function()
                        if not DoesEntityExist(object) or not IsEntityAnObject(object) then return end
                        local model = GetEntityModel(object)
                        if not IsModelInCdimage(model) then return end
                        RequestModel(model)
                        local t = GetGameTimer()
                        while not HasModelLoaded(model) and GetGameTimer() - t < 5000 do Wait(0) end
                        if not HasModelLoaded(model) then return end
                        local pos = GetEntityCoords(object)
                        local fwd = GetEntityForwardVector(object)
                        local rx, ry, rz = table.unpack(GetEntityRotation(object, 2))
                        local nx = pos.x + (fwd.x or 0.0) * 0.6
                        local ny = pos.y + (fwd.y or 0.0) * 0.6
                        local nz = pos.z
                        local newObj = CreateObject(model, nx, ny, nz, true, true, false)
                        SetEntityRotation(newObj, rx or 0.0, ry or 0.0, rz or 0.0, 2, true)
                        PlaceObjectOnGroundProperly(newObj)
                        SetEntityCollision(newObj, true, true)
                        SetEntityAsMissionEntity(newObj, true, true)
                        local isFrozen = IsEntityPositionFrozen(object)
                        if isFrozen then
                            FreezeEntityPosition(newObj, true)
                            SetEntityDynamic(newObj, false)
                        else
                            SetEntityDynamic(newObj, true)
                        end
                        local stateSrc = Entity(object).state
                        local ownerId = stateSrc and stateSrc.placedPropOwnerIdentifier
                        if ownerId then
                            Entity(newObj).state:set('placedPropOwnerIdentifier', ownerId, true)
                        end
                        SetModelAsNoLongerNeeded(model)
                        Notification(nil, "✅ Prop dupliqué.", 2500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local function dup(dx, dy, dz, label)
            if not DoesEntityExist(object) or not IsEntityAnObject(object) then return end
            local model = GetEntityModel(object)
            if not IsModelInCdimage(model) then return end
            RequestModel(model)
            local t = GetGameTimer()
            while not HasModelLoaded(model) and GetGameTimer() - t < 5000 do Wait(0) end
            if not HasModelLoaded(model) then return end
            local off = GetOffsetFromEntityInWorldCoords(object, dx, dy, dz)
            local rx, ry, rz = table.unpack(GetEntityRotation(object, 2))
            local newObj = CreateObject(model, off.x, off.y, off.z, true, true, false)
            SetEntityRotation(newObj, rx or 0.0, ry or 0.0, rz or 0.0, 2, true)
            if dz == 0.0 then
                PlaceObjectOnGroundProperly(newObj)
            end
            SetEntityCollision(newObj, true, true)
            SetEntityAsMissionEntity(newObj, true, true)
            local isFrozen = IsEntityPositionFrozen(object)
            if isFrozen then
                FreezeEntityPosition(newObj, true)
                SetEntityDynamic(newObj, false)
            else
                SetEntityDynamic(newObj, true)
            end
            local stateSrc = Entity(object).state
            local ownerId = stateSrc and stateSrc.placedPropOwnerIdentifier
            if ownerId then
                Entity(newObj).state:set('placedPropOwnerIdentifier', ownerId, true)
            end
            SetModelAsNoLongerNeeded(model)
            Notification(nil, label or "✅ Prop cloné.", 2500)
        end

        ECM:OnActivate(cloneRight, function()
            dup(0.6, 0.0, 0.0, "✅ Prop cloné à droite.")
        end)
        ECM:OnActivate(cloneLeft, function()
            dup(-0.6, 0.0, 0.0, "✅ Prop cloné à gauche.")
        end)
        ECM:OnActivate(cloneFront, function()
            dup(0.0, 0.6, 0.0, "✅ Prop cloné devant.")
        end)
        ECM:OnActivate(cloneBack, function()
            dup(0.0, -0.6, 0.0, "✅ Prop cloné derrière.")
        end)
        ECM:OnActivate(cloneUp, function()
            dup(0.0, 0.0, 0.6, "✅ Prop cloné en haut.")
        end)
        ECM:OnActivate(cloneDown, function()
            dup(0.0, 0.0, -0.6, "✅ Prop cloné en bas.")
        end)

        ECM:OnActivate(rotateProp, function()
            exports['fb_ui']:displayPrompt("Admin", "Tourner le prop ?", false, {
                {
                    text = 'Tourner',
                    style = { color = 'green', active = true, icon = 'rotate_right' },
                    cb = function()
                        local heading = GetEntityHeading(object) + 45.0
                        SetEntityHeading(object, heading)
                        Notification(nil, "🔁 Prop tourné de 45°", 2500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        ECM:OnActivate(gizmoProp, function()
            exports['fb_ui']:displayPrompt("Admin", "Utiliser Gizmo ?", false, {
                {
                    text = 'Modifier',
                    style = { color = 'green', active = true, icon = 'build' },
                    cb = function()
                        if not DoesEntityExist(object) then return end

                        local gizmo = exports.object_gizmo:useGizmo(object)
                        if gizmo and gizmo.position and gizmo.rotation then
                            NetworkRequestControlOfEntity(object)
                            Wait(100)

                            local entityCoords = vector3(gizmo.position.x, gizmo.position.y, gizmo.position.z)
                            local entityRotation = vector3(gizmo.rotation.x, gizmo.rotation.y, gizmo.rotation.z)

                            SetEntityCoords(object, entityCoords)
                            SetEntityRotation(object, entityRotation)

                            -- Sync des props persistants si l'entité est liée à un ID
                            local placedId = Entity(object).state and Entity(object).state.placedPropId
                            if placedId then
                                TriggerServerEvent("admin:updatePlacedProp", placedId, entityCoords.x, entityCoords.y, entityCoords.z, entityRotation.z)
                            end

                            Notification(nil, "✅ Prop déplacé avec Gizmo.", 2500)
                        else
                            Notification(nil, "❌ Gizmo annulé ou données invalides.", 3000)
                        end
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end

    if not isBalise then
        local debugMenu = ECM:AddSubmenu(0, "Outils de debug")
        local hashItem = ECM:AddItem(debugMenu, GetEntityArchetypeName(object))
        local coordsItem = ECM:AddItem(debugMenu, GetVector3(object))
        local intHashItem = ECM:AddItem(debugMenu, "Hash (Int32) : " .. tostring(entityModel))

        ECM:OnActivate(intHashItem, function()
            lib.setClipboard(tostring(entityModel))
            Notification(nil, "📋 Hash copié : " .. tostring(entityModel), 3500)
        end)
        

        ECM:OnActivate(hashItem, function()
            lib.setClipboard(GetEntityArchetypeName(object))
            Notification(GetEntityArchetypeName(object), "Copié dans le presse-papier", 3500)
        end)

        ECM:OnActivate(coordsItem, function()
            local coords = GetVector3(object)
            lib.setClipboard(coords)
            Notification(coords, "Coordonnées copiées", 3500)
        end)
    end
end)

CreateThread(function()
    while true do
        local now = GetGameTimer()
        for netId, timestamp in pairs(lastSearchedTrash) do
            if now - timestamp >= 1800000 then 
                lastSearchedTrash[netId] = nil
            end
        end
        Wait(60000) 
    end
end)

-- Surveiller et gérer la sortie du lit via la touche X
CreateThread(function()
    while true do
        Citizen.Wait(0)
        if bedLayActive then
            local ped = PlayerPedId()
            -- X = 73
            if IsControlJustPressed(0, 73) then
                FreezeEntityPosition(ped, false)
                ClearPedTasksImmediately(ped)
                if currentBedEntity and DoesEntityExist(currentBedEntity) then
                    local exitPos = GetOffsetFromEntityInWorldCoords(currentBedEntity, 0.0, -0.75, 0.0)
                    SetEntityCoords(ped, exitPos.x, exitPos.y, exitPos.z)
                end
                bedLayActive = false
                currentBedEntity = nil
            else
                -- Sécurité: si le ped meurt/est ragdoll/entre en véhicule, on annule
                if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) or IsPedRagdoll(ped) then
                    FreezeEntityPosition(ped, false)
                    ClearPedTasksImmediately(ped)
                    bedLayActive = false
                    currentBedEntity = nil
                end
            end
        else
            Citizen.Wait(200)
        end
    end
end)

-- Raccourcis clavier: flèches gauche/droite pour changer d'animation sitchair
local SITCHAIR_VARIANTS = { 'sitchair', 'sitchair2', 'sitchair3', 'sitchair4', 'sitchair5', 'sitchair6', 'sitchair7', 'sitchair8' }
-- Utiliser l'index global pour le partager avec le menu
currentSitchairIndex = currentSitchairIndex or 1

CreateThread(function()
    while true do
        Citizen.Wait(0)
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then
            Citizen.Wait(200)
        else
            -- Ne permettre le cycle que si une anim sitchair est active (ou un scénario d'assise)
            local canCycle = sitchairActive or IsPedActiveInScenario(ped) or IsPedUsingAnyScenario(ped)
            if canCycle then
                -- Flèche droite: variante suivante
                if IsControlJustPressed(0, 175) then -- INPUT_CELLPHONE_RIGHT
                    currentSitchairIndex = (currentSitchairIndex % #SITCHAIR_VARIANTS) + 1
                    ExecuteCommand('e ' .. SITCHAIR_VARIANTS[currentSitchairIndex])
                    sitchairActive = true
                    if ESX and ESX.ShowNotification then
                        ESX.ShowNotification(('Animation: %s'):format(SITCHAIR_VARIANTS[currentSitchairIndex]))
                    end
                -- Flèche gauche: variante précédente
                elseif IsControlJustPressed(0, 174) then -- INPUT_CELLPHONE_LEFT
                    currentSitchairIndex = (currentSitchairIndex - 2) % #SITCHAIR_VARIANTS + 1
                    ExecuteCommand('e ' .. SITCHAIR_VARIANTS[currentSitchairIndex])
                    sitchairActive = true
                    if ESX and ESX.ShowNotification then
                        ESX.ShowNotification(('Animation: %s'):format(SITCHAIR_VARIANTS[currentSitchairIndex]))
                    end
                end
            end
        end
    end
end)

-- Surveiller et désactiver le mode sitchair si le joueur sort du contexte
CreateThread(function()
    while true do
        Citizen.Wait(500)
        if sitchairActive then
            local ped = PlayerPedId()
            if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) or IsPedRagdoll(ped) then
                sitchairActive = false
            else
                -- Si on n'est pas dans un scénario d'assise et que le joueur bouge, on désactive
                if not IsPedActiveInScenario(ped) and not IsPedUsingAnyScenario(ped) then
                    local speed = GetEntitySpeed(ped)
                    if speed > 0.15 then
                        sitchairActive = false
                    end
                end
            end
        end
    end
end)

