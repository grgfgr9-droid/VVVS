local ECM = exports['fb_context']
local currentHouse = nil
local inRobbery = false
local noiseLevel = 0
local searchedSpots = {}
local searchPoints = {}

-- Variable pour le lockpicking
local pendingHouseId = nil

-- Initialisation ESX
local ESX = exports['es_extended']:getSharedObject()

-- Callback du lockpicking
RegisterNetEvent('nui:nz_lockpicking:complete')
AddEventHandler('nui:nz_lockpicking:complete', function()
    print('DEBUG: Lockpick complete received. HouseId:', pendingHouseId)
    if pendingHouseId then
        TriggerServerEvent('Exost_HouseRobbery:enterHouse', pendingHouseId)
        pendingHouseId = nil
    end
end)

RegisterNetEvent('nui:nz_lockpicking:failure')
AddEventHandler('nui:nz_lockpicking:failure', function()
    print('DEBUG: Lockpick failure received. HouseId:', pendingHouseId)
    if pendingHouseId then
        ESX.ShowNotification('Le crochetage a échoué !')
        TriggerServerEvent('Exost_HouseRobbery:failedLockpick', pendingHouseId)
        pendingHouseId = nil
    end
end)

-- Gestion des entres de maisons
local HousePoints = {}

local function CreateHousePoint(id, data)
    if HousePoints[id] then HousePoints[id]:remove() end

    local point = lib.points.new({
        coords = data.coords,
        distance = 2,
        houseId = id
    })

    function point:nearby()
        ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour cambrioler')
        if IsControlJustReleased(0, 38) then
            AttemptRobbery(self.houseId)
        end
    end
    
    HousePoints[id] = point
end

RegisterNetEvent('Exost_HouseRobbery:syncAllHouses')
AddEventHandler('Exost_HouseRobbery:syncAllHouses', function(houses)
    for k, v in pairs(HousePoints) do v:remove() end
    HousePoints = {}
    
    Config.Houses = houses
    for k, v in pairs(Config.Houses) do
        CreateHousePoint(k, v)
    end
end)

RegisterNetEvent('Exost_HouseRobbery:syncOneHouse')
AddEventHandler('Exost_HouseRobbery:syncOneHouse', function(id, data)
    Config.Houses[id] = data
    CreateHousePoint(id, data)
end)

CreateThread(function()
    TriggerServerEvent('Exost_HouseRobbery:requestSync')
end)

function AttemptRobbery(houseId)
    local house = Config.Houses[houseId]

    -- Vérification de l'heure
    if Config.EnableTimeRestriction then
        local hours = GetClockHours()
        local min = Config.RobberyHours.min
        local max = Config.RobberyHours.max
        
        -- Logique pour gérer le passage minuit (ex: 22h à 6h)
        local isNight = false
        if min > max then
            if hours >= min or hours < max then isNight = true end
        else
            if hours >= min and hours < max then isNight = true end
        end

        if not isNight then
            ESX.ShowNotification('Il fait trop jour pour cambrioler ! Revenez la nuit.')
            return
        end
    end

    ESX.TriggerServerCallback('Exost_HouseRobbery:canRob', function(canRob)
        if canRob then
            pendingHouseId = houseId
            TriggerEvent('nui:nz_lockpicking:startLockpicking')
        else
            ESX.ShowNotification('Pas assez de policiers ou item manquant.')
        end
    end, houseId)
end

local currentExitPoint = nil
local currentSleeper = nil

RegisterNetEvent('Exost_HouseRobbery:enterInstance')
AddEventHandler('Exost_HouseRobbery:enterInstance', function(houseId, interiorType)
    local interior = Config.Interiors[interiorType]
    
    if not interior then
        print('ERROR: Interior type not found: ' .. tostring(interiorType))
        ESX.ShowNotification('Erreur: Type d\'intérieur introuvable (' .. tostring(interiorType) .. ')')
        return
    end

    inRobbery = true
    currentHouse = houseId
    noiseLevel = 0
    searchedSpots = {}
    
    DoScreenFadeOut(500)
    Wait(1000)
    SetEntityCoords(PlayerPedId(), interior.spawn)
    DoScreenFadeIn(500)

    -- Spawn Sleeper
    if interior.sleeper then
        local model = GetHashKey(interior.sleeper.model)
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end

        local animDict = interior.sleeper.anim.dict
        local animName = interior.sleeper.anim.name
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do Wait(10) end

        currentSleeper = CreatePed(4, model, interior.sleeper.coords.x, interior.sleeper.coords.y, interior.sleeper.coords.z, interior.sleeper.coords.w, false, true)
        SetEntityHeading(currentSleeper, interior.sleeper.coords.w)
        FreezeEntityPosition(currentSleeper, true)
        SetEntityInvincible(currentSleeper, true)
        SetBlockingOfNonTemporaryEvents(currentSleeper, true)
        TaskPlayAnim(currentSleeper, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
    end

    -- Setup search points logic
    searchPoints = interior.searchSpots
    
    -- Afficher le HUD (ajout d'un petit délai pour s'assurer que l'UI est prête)
    SetTimeout(1000, function()
        SendNUIMessage({ action = 'show' })
        SendNUIMessage({ action = 'updateNoise', value = 0, max = Config.NoiseThreshold })
    end)

    -- Création du point de sortie (plus fiable que le context menu)
    if currentExitPoint then currentExitPoint:remove() end
    currentExitPoint = lib.points.new({
        coords = interior.exit,
        distance = 1.5,
        nearby = function()
            ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour sortir')
            if IsControlJustReleased(0, 38) then
                ExitHouse()
            end
        end
    })

    -- Boucle de bruit
    StartNoiseLoop()
end)

function StartNoiseLoop()
    CreateThread(function()
        local nextUpdate = 0
        while inRobbery do
            local now = GetGameTimer()
            if now >= nextUpdate then
                local ped = PlayerPedId()
                if IsPedSprinting(ped) then
                    noiseLevel = noiseLevel + 50
                elseif IsPedRunning(ped) then
                    noiseLevel = noiseLevel + 30
                elseif IsPedJumping(ped) then
                    noiseLevel = noiseLevel + 70
                elseif IsPedWalking(ped) and not GetPedStealthMovement(ped) then
                    noiseLevel = noiseLevel + 20
                else
                    noiseLevel = math.max(0, noiseLevel - 2)
                end

                if noiseLevel > Config.NoiseThreshold then
                    ESX.ShowNotification('Vous faites trop de bruit ! La police a été alertée !')
                    TriggerServerEvent('Exost_HouseRobbery:alertPolice', currentHouse)
                    
                    -- Réveiller le dormeur
                    if DoesEntityExist(currentSleeper) then
                        ClearPedTasks(currentSleeper)
                        FreezeEntityPosition(currentSleeper, false)
                        TaskReactAndFleePed(currentSleeper, PlayerPedId())
                        PlayAmbientSpeech1(currentSleeper, "GENERIC_FRIGHTENED_MED", "SPEECH_PARAMS_FORCE")
                    end

                    noiseLevel = 0 -- Reset pour éviter spam
                end
                
                -- Debug
                if Config.Debug then
                    print('Noise Level:', noiseLevel)
                end
                
                nextUpdate = now + 1000
            end

            -- Affichage fb_timerbars
            local progress = noiseLevel / Config.NoiseThreshold
            if progress > 1.0 then progress = 1.0 end
            
            -- Couleur changeante selon le niveau de bruit (blanc -> rouge)
            local fgColor = {255, 255, 255, 255}
            if progress > 0.7 then
                fgColor = {255, 50, 50, 255}
            end

            exports['fb_timerbars']:DrawBarTimerBar('BRUIT', progress, {
                foregroundColor = fgColor
            })
            
            Wait(0)
        end
    end)
end

-- Intégration fb_context pour la fouille
ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if not inRobbery then return end

    local playerCoords = GetEntityCoords(PlayerPedId())

    -- Vérifier si on vise un point de fouille
    for i, spot in ipairs(searchPoints) do
        if not searchedSpots[i] then
            -- Distance augmentée pour faciliter l'interaction
            if #(worldPosition - spot.coords) < 2.0 and #(playerCoords - spot.coords) < 3.0 then
                local item = ECM:AddItem(0, spot.label or 'Fouiller')
                ECM:OnActivate(item, function()
                    SearchSpot(i, spot)
                end)
            end
        end
    end

    -- Sortie
    if currentHouse and Config.Houses[currentHouse] then
        local interior = Config.Interiors[Config.Houses[currentHouse].interior]
        if interior and interior.exit then
            if #(worldPosition - interior.exit) < 1.5 and #(playerCoords - interior.exit) < 2.0 then
                local item = ECM:AddItem(0, 'Quitter la maison')
                ECM:OnActivate(item, function()
                    ExitHouse()
                end)
            end
        end
    end
end)

function SearchSpot(index, spot)
    Citizen.CreateThread(function()
        local success = exports['fb_progressbar'].Progress({
            duration = 5000,
            label = 'Fouille en cours...',
            anim = {
                dict = 'missexile3',
                clip = 'ex03_dingy_search_case_base_michael',
            },
            disable = {
                mouse = false,
                move = true,
                combat = true,
                car = true
            }
        })

        if success then
            searchedSpots[index] = true
            TriggerServerEvent('Exost_HouseRobbery:searchSpot', currentHouse, spot.lootTier)
        else
            ESX.ShowNotification('Fouille annulée')
        end
    end)
end

local currentLargeObject = nil
local currentLargeObjectName = nil

RegisterNetEvent('Exost_HouseRobbery:pickupLargeObject')
AddEventHandler('Exost_HouseRobbery:pickupLargeObject', function(itemName)
    local config = Config.LargeItems[itemName]
    if not config then return end
    
    local ped = PlayerPedId()
    local modelName = config.model
    local model = GetHashKey(modelName)
    
    if not IsModelInCdimage(model) then
        print('^1ERROR: Invalid large object model: ' .. tostring(modelName) .. '^7')
        ESX.ShowNotification('Erreur: Modèle d\'objet invalide')
        return
    end

    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    
    local obj = CreateObject(model, 0, 0, 0, true, true, true)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, config.bone), config.offset.x, config.offset.y, config.offset.z, config.rot.x, config.rot.y, config.rot.z, true, true, false, true, 1, true)
    
    currentLargeObject = obj
    currentLargeObjectName = itemName
    
    -- Animation de portage
    RequestAnimDict("anim@heists@box_carry@")
    while not HasAnimDictLoaded("anim@heists@box_carry@") do Wait(10) end
    
    TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 50, 0, false, false, false)
    
    -- Gestion du portage
    CreateThread(function()
        while currentLargeObject do
            if not IsEntityPlayingAnim(ped, "anim@heists@box_carry@", "idle", 3) then
                TaskPlayAnim(ped, "anim@heists@box_carry@", "idle", 8.0, -8.0, -1, 50, 0, false, false, false)
            end
            
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 257, true) -- Attack 2
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 263, true) -- Melee
            DisableControlAction(0, 22, true) -- Jump
            DisableControlAction(0, 44, true) -- Cover
            DisableControlAction(0, 21, true) -- Sprint
            
            Wait(0)
        end
    end)
    
    ESX.ShowNotification('Sortez de la maison pour sécuriser le butin !')
end)

function ExitHouse()
    -- Sécurisation de l'objet large si on en porte un
    if currentLargeObject then
        TriggerServerEvent('Exost_HouseRobbery:secureLargeObject', currentLargeObjectName)
        DeleteEntity(currentLargeObject)
        currentLargeObject = nil
        currentLargeObjectName = nil
        ClearPedTasks(PlayerPedId())
    end

    if currentExitPoint then
        currentExitPoint:remove()
        currentExitPoint = nil
    end

    if DoesEntityExist(currentSleeper) then
        DeleteEntity(currentSleeper)
        currentSleeper = nil
    end

    inRobbery = false
    DoScreenFadeOut(500)
    Wait(1000)
    TriggerServerEvent('Exost_HouseRobbery:exitHouse')
    local houseCoords = Config.Houses[currentHouse].coords
    SetEntityCoords(PlayerPedId(), houseCoords)
    DoScreenFadeIn(500)
    currentHouse = nil
end
