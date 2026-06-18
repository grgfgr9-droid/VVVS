local ESX = exports[Config.Framework]:getSharedObject()
local isNearGarage = false
local currentGarage = nil
local lastInteraction = 0
local garagePeds = {}
local garagesBlips = {}

local lastEngineNotif = 0
local lastBodyNotif = 0
local lastFuelNotif = 0

local garageMenu = nil
local externalOpen = false
local externalSpawnPoint = nil
local externalPropertyId = nil
local isMenuOpen = false
local garages = {}
local refreshGarages = true

local isDetailViewOpen = false

local menuData = {
    name = "Non défini",
    position = "Non défini",
    heading = 0,
    spawnPoints = {},
    storePoint = "Non défini"
}

local RMenu = {}
local currentMenu = nil
local garageTypesRageUI = {
    { label = "Voitures", value = "car" },
    { label = "Bateaux", value = "boat" },
    { label = "Aéronefs", value = "plane" }
}
local garageTypeIndex = 1

function InitializeMenuSystem()
    if Config.StyleMenu == 'rageui' then
        if not RageUI then
            Config.StyleMenu = 'menulib'
        else
            RMenu.Garage = RageUI.CreateMenu("Création de garage", "BUILDER")
            RMenu.SpawnPoints = RageUI.CreateSubMenu(RMenu.Garage, "Points de spawn", "Gérer les points de spawn")
            RMenu.TypeGarage = RageUI.CreateSubMenu(RMenu.Garage, "Type de garage", "Choisir le type de véhicules")
            RMenu.GarageManager = RageUI.CreateMenu("Gestion des garages", "MANAGER")
            
        end
    end
end

function CloseActiveMenu()
    if Config.StyleMenu == 'menulib' then
        Menu.Close()
    elseif Config.StyleMenu == 'rageui' then
        if currentMenu then
            RageUI.CloseAll()
            currentMenu = nil
        end
    end
end

function CreateMenu(title, subtitle)
    if Config.StyleMenu == 'menulib' then
        return Menu.Create(title, subtitle)
    elseif Config.StyleMenu == 'rageui' then
        return RageUI.CreateMenu(title, subtitle)
    end
end

function CreateSubmenu(parentMenu, title, subtitle)
    if Config.StyleMenu == 'menulib' then
        return Menu.CreateSubmenu(parentMenu, title, subtitle)
    elseif Config.StyleMenu == 'rageui' then
        return RageUI.CreateSubMenu(parentMenu, title, subtitle)
    end
end

function SwitchToMenu(menu)
    if Config.StyleMenu == 'menulib' then
        Menu.SwitchTo(menu)
    elseif Config.StyleMenu == 'rageui' then
        currentMenu = menu
        RageUI.Visible(menu, true)
    end
end

function AddButton(menu, label, description, options, callback)
    if Config.StyleMenu == 'menulib' then
        return menu:Button(label, description, options, callback)
    elseif Config.StyleMenu == 'rageui' then
        return function()
            local rightLabel = options and options.rightlabel or ""
            local isDisabled = options and options.disabled or false
            local color = options and options.color or {r = 255, g = 255, b = 255}
            
            RageUI.Button(label, description, {
                RightLabel = rightLabel,
                Color = color,
                Enabled = not isDisabled
            }, not isDisabled, function(_, Active, Selected)
                if callback then callback(_, Active, Selected) end
            end)
        end
    end
end

function AddSeparator(menu)
    if Config.StyleMenu == 'menulib' then
        menu:Separator()
    elseif Config.StyleMenu == 'rageui' then
        return function()
            RageUI.Separator()
        end
    end
end

function UpdateButtonRightLabel(menu, buttonIndex, newLabel)
    if Config.StyleMenu == 'menulib' then
        Menu.UpdateButtonRightLabel(menu, buttonIndex, newLabel)
    elseif Config.StyleMenu == 'rageui' then
    end
end


function DisableButton(menu, buttonIndex, shouldDisable)
    if Config.StyleMenu == 'menulib' then
        Menu.DisableButton(menu, buttonIndex, shouldDisable)
    elseif Config.StyleMenu == 'rageui' then
    end
end

function CreateGaragePed(position, garageName)
    local model = GetHashKey(Config.Garage.Ped.Model)
    
    if not HasModelLoaded(model) then
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end
    end
    
    local ped = CreatePed(4, model, position.x, position.y, position.z - 1.0, Config.Garage.Ped.Heading, false, true)
    
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanBeTargetted(ped, false)
    SetPedCanRagdoll(ped, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    
    if Config.Garage.Ped.Animation and Config.Garage.Ped.Animation.Dict and Config.Garage.Ped.Animation.Name then
        RequestAnimDict(Config.Garage.Ped.Animation.Dict)
        while not HasAnimDictLoaded(Config.Garage.Ped.Animation.Dict) do
            Wait(10)
        end
        TaskPlayAnim(ped, Config.Garage.Ped.Animation.Dict, Config.Garage.Ped.Animation.Name, 8.0, -8.0, -1, Config.Garage.Ped.Animation.Flag or 1, 0, false, false, false)
    elseif Config.Garage.Ped.Scenario then
        TaskStartScenarioInPlace(ped, Config.Garage.Ped.Scenario, 0, true)
    end
    
    garagePeds[garageName] = ped
    return ped
end

function CleanupGaragePeds()
    for name, ped in pairs(garagePeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    garagePeds = {}
end

function CleanupGarageBlips()
    for key, blip in pairs(garagesBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    garagesBlips = {}
end

function NormalizeGarageData(garage)
    if not garage then return nil end
    
    local normalizedGarage = {}
    for k, v in pairs(garage) do
        normalizedGarage[k] = v
    end
    
    if normalizedGarage.storePoint and not normalizedGarage.store_point then
        normalizedGarage.store_point = normalizedGarage.storePoint
    elseif normalizedGarage.store_point and not normalizedGarage.storePoint then
        normalizedGarage.storePoint = normalizedGarage.store_point
    end
    
    if normalizedGarage.spawnPoints and not normalizedGarage.spawn_points then
        normalizedGarage.spawn_points = normalizedGarage.spawnPoints
    elseif normalizedGarage.spawn_points and not normalizedGarage.spawnPoints then
        normalizedGarage.spawnPoints = normalizedGarage.spawn_points
    end
    
    return normalizedGarage
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        CleanupGaragePeds()
        CleanupGarageBlips()
    end
end)

local function IsNearGarage()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for _, garage in pairs(garages) do
        local distance = #(playerCoords - vector3(garage.position.x, garage.position.y, garage.position.z))
        local interactionDistance = 3.0
        if Config.Garage.UsePed then
            interactionDistance = Config.Garage.Ped.Distance
        end
        
        if distance < interactionDistance then
            return true, garage.name
        end
    end
    
    return false, nil
end

local function IsNearStorePoint()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    
    if vehicle == 0 then return false, nil end
    
    for _, garage in pairs(garages) do
        local storePointCoords = nil
        if garage.store_point then
            storePointCoords = vector3(garage.store_point.x, garage.store_point.y, garage.store_point.z)
        elseif garage.storePoint then
            storePointCoords = vector3(garage.storePoint.x, garage.storePoint.y, garage.storePoint.z)
        else
            goto continue
        end
        
        local distance = #(playerCoords - storePointCoords)
        if distance < 3 then
            return true, garage.name, vehicle
        end
        
        ::continue::
    end
    
    return false, nil, nil
end

local function GetVehicleStats(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then 
        return {
            speed = 50,
            acceleration = 50,
            braking = 50,
            suspension = 50
        }
    end

    local baseStats = {
        speed = math.floor(GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveMaxFlatVel") * 0.7),
        acceleration = math.floor(GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce") * 100),
        braking = math.floor(GetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce") * 80),
        suspension = math.floor((GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveMax") * 30) + 
        (GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront") * 20))
    }

    for stat, value in pairs(baseStats) do
        baseStats[stat] = math.min(math.max(value, 0), 100)
    end

    local engineHealth = GetVehicleEngineHealth(vehicle)
    local bodyHealth = GetVehicleBodyHealth(vehicle)
    local fuelLevel = GetVehicleFuelLevel(vehicle)
    
    local enginePercent = (engineHealth / 1000.0) * 100
    local bodyPercent = (bodyHealth / 1000.0) * 100
    local fuelPercent = fuelLevel

    local stats = {}
    
    if enginePercent <= 15 then
        stats.speed = math.floor(baseStats.speed * 0.2) 
    elseif enginePercent <= 30 then
        stats.speed = math.floor(baseStats.speed * 0.3)
    elseif enginePercent <= 50 then
        stats.speed = math.floor(baseStats.speed * 0.5) 
    elseif enginePercent <= 70 then
        stats.speed = math.floor(baseStats.speed * 0.7) 
    else
        stats.speed = baseStats.speed
    end

    if enginePercent <= 15 then
        stats.acceleration = math.floor(baseStats.acceleration * 0.1) 
    elseif enginePercent <= 30 then
        stats.acceleration = math.floor(baseStats.acceleration * 0.2) 
    elseif enginePercent <= 50 then
        stats.acceleration = math.floor(baseStats.acceleration * 0.4) 
    elseif enginePercent <= 70 then
        stats.acceleration = math.floor(baseStats.acceleration * 0.6) 
    else
        stats.acceleration = baseStats.acceleration
    end

    if bodyPercent <= 30 then
        stats.braking = math.floor(baseStats.braking * 0.3) 
    elseif bodyPercent <= 50 then
        stats.braking = math.floor(baseStats.braking * 0.5) 
    elseif bodyPercent <= 70 then
        stats.braking = math.floor(baseStats.braking * 0.7) 
    else
        stats.braking = baseStats.braking
    end

    if bodyPercent <= 30 then
        stats.suspension = math.floor(baseStats.suspension * 0.2)
    elseif bodyPercent <= 50 then
        stats.suspension = math.floor(baseStats.suspension * 0.4)
    elseif bodyPercent <= 70 then
        stats.suspension = math.floor(baseStats.suspension * 0.6) 
    else
        stats.suspension = baseStats.suspension
    end

    if fuelPercent <= 10 then
        stats.speed = math.floor(stats.speed * 0.5)
        stats.acceleration = math.floor(stats.acceleration * 0.5)
    elseif fuelPercent <= 20 then
        stats.speed = math.floor(stats.speed * 0.7)
        stats.acceleration = math.floor(stats.acceleration * 0.7)
    end

    for stat, value in pairs(stats) do
        stats[stat] = math.min(math.max(value, 0), 100)
    end

    return stats
end

local function GetVehicleStatus(vehicle)
    if not vehicle or not DoesEntityExist(vehicle) then return nil end
    
    return {
        engineHealth = math.floor(GetVehicleEngineHealth(vehicle) / 10),
        bodyHealth = math.floor(GetVehicleBodyHealth(vehicle) / 10),
        tankHealth = math.floor(GetVehiclePetrolTankHealth(vehicle) / 10),
        dirtLevel = math.floor(GetVehicleDirtLevel(vehicle) / 15 * 100),
        fuelLevel = math.floor(GetVehicleFuelLevel(vehicle))
    }
end

CreateThread(function()
    while true do
        if externalOpen then
            isNearGarage = true
        else
            local isNear, garage = IsNearGarage()
            if isNear and not isNearGarage then
                isNearGarage = true
                currentGarage = garage
                ESX.ShowHelpNotification(Config.Garage.NotificationText)
            elseif not isNear and isNearGarage then
                isNearGarage = false
                currentGarage = nil
                SetNuiFocus(false, false)
                SendNUIMessage({
                    source = 'garage',
                    type = 'hide'
                })
            end
        end
        Wait(1000)
    end
end)

CreateThread(function()
    while true do
        local sleep = 300
        if isNearGarage and not externalOpen then
            if IsControlJustReleased(0, 38) then
                local currentTime = GetGameTimer()
                if currentTime - lastInteraction > (2 * 1000) then
                    lastInteraction = currentTime
                    TriggerServerEvent('garage:requestVehicles', currentGarage)
                end
            end
            sleep = 0
        end
        Wait(sleep)
    end
end)

local function GetVehicleCategory(model)
    local hash = nil
    
    if type(model) == "string" then
        hash = GetHashKey(model)
    elseif type(model) == "number" then
        hash = model
    else
        return "Automobile"
    end

    local vehicleClass = GetVehicleClassFromName(hash)
    
    local categories = {
        [0] = "Compacte",
        [1] = "Berline",
        [2] = "SUV",
        [3] = "Coupé",
        [4] = "Muscle",
        [5] = "Sport Classique",
        [6] = "Sport",
        [7] = "Super Sport",
        [8] = "Moto",
        [9] = "Off-road",
        [10] = "Industriel",
        [11] = "Utilitaire",
        [12] = "Van",
        [13] = "Vélo",
        [14] = "Bateau",
        [15] = "Hélicoptère",
        [16] = "Avion",
        [17] = "Service",
        [18] = "Secours",
        [19] = "Militaire",
        [20] = "Commercial",
        [21] = "Train"
    }
    
    return categories[vehicleClass] or "Automobile"
end

local function IsVehicleStolen(vehicle)
    local plate = GetVehicleNumberPlateText(vehicle)
    local isPlayerVehicle = false
    
    ESX.TriggerServerCallback('garage:checkVehicleOwner', function(exists)
        isPlayerVehicle = exists
    end, plate)
    Wait(300) 
    
    if isPlayerVehicle then
        return false
    end
    
    local popType = GetEntityPopulationType(vehicle)
    
    if popType >= 5 and popType <= 7 then
        return true
    end
    
    local handle, ped = FindFirstPed()
    local finished = false
    local hasNPCOwner = false
    
    repeat
        if DoesEntityExist(ped) then
            if not IsPedAPlayer(ped) then
                if GetVehiclePedIsIn(ped, true) == vehicle then
                    hasNPCOwner = true
                    break
                end
            end
        end
        finished, ped = FindNextPed(handle)
    until not finished
    
    EndFindPed(handle)
    
    if hasNPCOwner then
        return true
    end
    
    return false
end

CreateThread(function()
    while true do
        local isNearStore, garageName, vehicle = IsNearStorePoint()
        
        if isNearStore and vehicle then
            local helpText = 'E: Ranger personnel | G: Ranger entreprise/orga'
            ESX.ShowHelpNotification(helpText)
            
            if IsControlJustReleased(0, 38) or IsControlJustReleased(0, 47) then
                local storeAsOrg = IsControlJustReleased(0, 47)
                local plate = GetVehicleNumberPlateText(vehicle)
                
                local vehicleModel = GetEntityModel(vehicle)
                local displayName = GetDisplayNameFromVehicleModel(vehicleModel)
                local make = GetMakeNameFromVehicleModel(vehicleModel)
                
                local etat = {
                    engine_health = GetVehicleEngineHealth(vehicle),
                    body_health = GetVehicleBodyHealth(vehicle),
                    fuel_level = GetVehicleFuelLevel(vehicle)
                }

                local mods = {}
                
                local primaryColor, secondaryColor = GetVehicleColours(vehicle)
                local pearlColor, wheelColor = GetVehicleExtraColours(vehicle)
                
                local isPrimaryCustom = GetIsVehiclePrimaryColourCustom(vehicle)
                local isSecondaryCustom = GetIsVehicleSecondaryColourCustom(vehicle)
                
                local customPrimaryColor = {0, 0, 0}
                local customSecondaryColor = {0, 0, 0}
                
                if isPrimaryCustom then
                    customPrimaryColor = {GetVehicleCustomPrimaryColour(vehicle)}
                end
                
                if isSecondaryCustom then
                    customSecondaryColor = {GetVehicleCustomSecondaryColour(vehicle)}
                end
                
                mods = {
                    colors = {
                        primary = primaryColor,
                        secondary = secondaryColor,
                        pearl = pearlColor,
                        wheel = wheelColor,
                        isPrimaryCustom = isPrimaryCustom,
                        isSecondaryCustom = isSecondaryCustom,
                        customPrimary = isPrimaryCustom and {r = customPrimaryColor[1], g = customPrimaryColor[2], b = customPrimaryColor[3]} or nil,
                        customSecondary = isSecondaryCustom and {r = customSecondaryColor[1], g = customSecondaryColor[2], b = customSecondaryColor[3]} or nil,
                        dashboardColor = GetVehicleDashboardColour(vehicle),
                        interiorColor = GetVehicleInteriorColour(vehicle)
                    }
                }
                
                for i = 0, 49 do
                    local modValue = GetVehicleMod(vehicle, i)
                    if modValue ~= -1 then
                        local modToggle = GetVehicleModVariation(vehicle, i)
                        mods[tostring(i)] = {value = modValue, toggle = modToggle}
                    else
                        if i == 48 or i == 0 or i == 1 or i == 2 or i == 3 or i == 4 or i == 5 or i == 6 or i == 7 or i == 8 or i == 9 or i == 10 then
                            mods[tostring(i)] = {value = -1, toggle = false}
                        end
                    end
                end
                
                mods.extras = {}
                for i = 0, 14 do
                    if DoesExtraExist(vehicle, i) then
                        mods.extras[tostring(i)] = IsVehicleExtraTurnedOn(vehicle, i)
                    end
                end
                
                mods.neons = {
                    enabled = {
                        [0] = IsVehicleNeonLightEnabled(vehicle, 0),
                        [1] = IsVehicleNeonLightEnabled(vehicle, 1),
                        [2] = IsVehicleNeonLightEnabled(vehicle, 2),
                        [3] = IsVehicleNeonLightEnabled(vehicle, 3)
                    }
                }
                
                local neonR, neonG, neonB = GetVehicleNeonLightsColour(vehicle)
                mods.neons.color = {r = neonR, g = neonG, b = neonB}
                
                mods.windowTint = GetVehicleWindowTint(vehicle)
                mods.xenonColor = GetVehicleXenonLightsColour(vehicle)
                mods.plateIndex = GetVehicleNumberPlateTextIndex(vehicle)
                mods.livery = GetVehicleLivery(vehicle)
                mods.roofLivery = GetVehicleRoofLivery(vehicle)
                mods.wheels = GetVehicleWheelType(vehicle)
                mods.wheelWidth = GetVehicleWheelWidth(vehicle)
                mods.wheelSize = GetVehicleWheelSize(vehicle)
                
                if GetNumVehicleMods(vehicle, 48) > 0 then
                    mods.liveryMod = GetVehicleMod(vehicle, 48)
                end
                
                
                mods.doors = {}
                for i = 0, 5 do
                    mods.doors[tostring(i)] = IsVehicleDoorDamaged(vehicle, i)
                end
                
                mods.windows = {}
                for i = 0, 7 do
                    mods.windows[tostring(i)] = IsVehicleWindowIntact(vehicle, i)
                end
                
                mods.tyres = {}
                for i = 0, 7 do
                    mods.tyres[tostring(i)] = {
                        burst = IsVehicleTyreBurst(vehicle, i, false),
                        damage = GetVehicleWheelHealth(vehicle, i)
                    }
                end
                
                mods.damage = {
                    engine = GetVehicleEngineHealth(vehicle),
                    body = GetVehicleBodyHealth(vehicle),
                    petrol = GetVehiclePetrolTankHealth(vehicle),
                    dirt = GetVehicleDirtLevel(vehicle)
                }
                
                if IsToggleModOn(vehicle, 22) then
                    mods.modXenon = true
                    if GetIsVehicleXenonHeadlightsCustom ~= nil and type(GetIsVehicleXenonHeadlightsCustom) == 'function' then
                        if GetIsVehicleXenonHeadlightsCustom(vehicle) then
                mods.xenonColor = GetVehicleXenonLightsColour(vehicle)
                        end
                    end
                else
                    mods.modXenon = false
                end
                
                mods.suspension = {
                    height = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fSuspensionRaise")
                }
                
                mods.tyreSmoke = {}
                local r, g, b = GetVehicleTyreSmokeColor(vehicle)
                mods.tyreSmoke.color = {r = r, g = g, b = b}
                mods.tyreSmoke.enabled = IsToggleModOn(vehicle, 20)
                
                mods.driftTyres = GetDriftTyresEnabled(vehicle)
                
                mods.turbo = IsToggleModOn(vehicle, 18)
                
                mods.plateText = GetVehicleNumberPlateText(vehicle)
                
                displayName = displayName:lower()
                if displayName:match("^dom") and vehicleModel == GetHashKey("dominator") then
                    displayName = "dominator"
                end
                
                local label = ""
                if make ~= "" and make ~= "CARNOTFOUND" then
                    label = make .. " " .. GetLabelText(displayName:upper())
                else
                    label = GetLabelText(displayName:upper())
                end
                
                if label == "NULL" or label == "CARNOTFOUND" then
                    label = displayName:upper()
                end
                
                local playerData = ESX.GetPlayerData()
                local eligibleOrg = false
                if Config.OrgaType == 'job2' and playerData.job2 and playerData.job2.name ~= 'unemployed' then
                    eligibleOrg = true
                elseif Config.OrgaType == 'gang' and playerData.gang and playerData.gang.name ~= 'nogang' then
                    eligibleOrg = true
                end
                
                local function proceedStore(withEligible)
                    local isOrgVehicle = storeAsOrg and withEligible
                    ESX.TriggerServerCallback('garage:isVehicleStolen', function(isStolen)
                        TriggerServerEvent('garage:storeVehicle', {
                            plate = plate,
                            model = vehicleModel,
                            displayName = displayName,
                            label = label,
                            mods = json.encode(mods),
                            isStolen = isStolen,
                            garageName = garageName,
                            etat = json.encode(etat),
                            isOrgVehicle = isOrgVehicle,
                            vehicleClass = vehicleClass,
                            vehicleType = vehicleType
                        })
                        ESX.Game.DeleteVehicle(vehicle)
                    end, plate)
                end
                
                if Config.OrgaType == 'ex_gang' then
                    ESX.TriggerServerCallback('garage:checkPlayerInGroup', function(isInGroup)
                        proceedStore(isInGroup)
                    end)
                else
                    proceedStore(eligibleOrg)
                end
                
                local vehicleClass = GetVehicleClass(vehicle)
                local vehicleType = "car"
                
                if vehicleClass == 14 then  
                    vehicleType = "boat"
                elseif vehicleClass == 15 or vehicleClass == 16 then 
                    vehicleType = "plane"
                end
                

                
                
            end
        end
        
        local sleep = (isNearStore and vehicle) and 0 or 400
        Wait(sleep)
    end
end)

RegisterNetEvent('garage:receiveVehicles')
AddEventHandler('garage:receiveVehicles', function(vehicles)
    if not isNearGarage and not externalOpen then return end
    
    if externalOpen and currentGarage and type(vehicles) == 'table' then
        local filtered = {}
        for _, v in ipairs(vehicles) do
            local stored = (v.stored == true) or (type(v.stored) == 'number' and v.stored == 1)
            if stored and (v.garage_name == currentGarage) then
                table.insert(filtered, v)
            end
        end
        vehicles = filtered
    end

    local formattedVehicles = {}
    
    for _, vehicle in ipairs(vehicles) do
        local vehicleId = vehicle.id or math.random(1000, 9999)
        
        local model = vehicle.model
        if type(model) == "string" then
            if not tonumber(model) then
                model = GetHashKey(model)
            else
                model = tonumber(model)
            end
        end

        local vehicleName = vehicle.label or ""
        if vehicleName == "" or vehicleName == "NULL" then
            local displayName = GetDisplayNameFromVehicleModel(model)
            local make = GetMakeNameFromVehicleModel(model)
            
            if make ~= "" and make ~= "CARNOTFOUND" then
                vehicleName = make .. " " .. GetLabelText(displayName)
            else
                vehicleName = GetLabelText(displayName)
            end
            
            if vehicleName == "NULL" or vehicleName == "CARNOTFOUND" then
                vehicleName = displayName:upper()
            end
        end

        local vehicleStats = {
            speed = 50,
            acceleration = 50,
            braking = 50,
            suspension = 50
        }

        if IsModelInCdimage(model) then
            RequestModel(model)
            local timeoutCount = 0
            
            while not HasModelLoaded(model) do
                timeoutCount = timeoutCount + 1
                if timeoutCount >= 100 then break end
                Wait(10)
            end

            if HasModelLoaded(model) then
                local tempVehicle = CreateVehicle(model, 9999.9, 9999.9, 999.9, 0.0, false, false)
                if DoesEntityExist(tempVehicle) then
                    vehicleStats = GetVehicleStats(tempVehicle)
                    DeleteEntity(tempVehicle)
                end
                SetModelAsNoLongerNeeded(model)
            end
        end

        local displayName = vehicle.displayname
        if not displayName or displayName == "" then
            displayName = GetDisplayNameFromVehicleModel(model)
            if displayName then
                displayName = displayName:lower()
            else
                displayName = "unknown"
            end
        end

        local ownerDisplay = "Inconnu"
        if vehicle.job and vehicle.job ~= '' then
            ownerDisplay = "Entreprise: " .. vehicle.job:upper()
        elseif vehicle.job2 and vehicle.job2 ~= '' then
            ownerDisplay = vehicle.owner
        elseif vehicle.stolen == 1 then
            ownerDisplay = "Véhicule Volé"
        else
            ownerDisplay = "Personnel"
        end

        local isOut = not (vehicle.stored == true or vehicle.stored == 1)

        local vehicleData = {
            name = vehicleName or "Véhicule Inconnu",
            model = displayName or "unknown",
            id = vehicleId,
            plate = vehicle.plate or "INCONNU",
            owner = ownerDisplay,
            type = GetVehicleCategory(model) or "Automobile",
            vehicleType = vehicle.type or "car",
            stats = vehicleStats,
            isOut = isOut,
            garageName = vehicle.garage_name
        }

        if vehicle.etat then
            local success, etat = pcall(json.decode, vehicle.etat)
            if success and etat then
                vehicleData.engineHealth = math.floor((tonumber(etat.engine_health or 1000.0) / 1000.0) * 100)
                vehicleData.bodyHealth = math.floor((tonumber(etat.body_health or 1000.0) / 1000.0) * 100)
                vehicleData.fuelLevel = math.floor(tonumber(etat.fuel_level or 100.0))
            else
                vehicleData.engineHealth = 100
                vehicleData.bodyHealth = 100
                vehicleData.fuelLevel = 100
            end
        else
            vehicleData.engineHealth = 100
            vehicleData.bodyHealth = 100
            vehicleData.fuelLevel = 100
        end

        table.insert(formattedVehicles, vehicleData)
    end
    
    local garageType = "car"
    for _, garage in pairs(garages) do
        if garage.name == currentGarage then
            garageType = garage.type or "car"
            break
        end
    end
    
    local garageTypeLabel = ""
    if garageType == "car" then
        garageTypeLabel = "Garage Automobile"
    elseif garageType == "boat" then
        garageTypeLabel = "Port Maritime"
    elseif garageType == "plane" then
        garageTypeLabel = "Hangar Aérien"
    end
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        source = 'garage',
        type = 'show',
        vehicles = formattedVehicles,
        garageName = currentGarage,
        garageType = garageType,
        garageTypeLabel = garageTypeLabel,
        garageUnique = Config.Garage.GarageUnique
    })
end)

RegisterNUICallback('takeOutVehicle', function(data, cb)
    local vehicleId = data.vehicleId
    if not currentGarage then return end
    
    local currentGarageData = nil
    for _, garage in pairs(garages) do
        if garage.name == currentGarage then
            currentGarageData = garage
            break
        end
    end
    
    if not currentGarageData and not externalOpen then return end
    
    local spawnPoint = nil
    if externalOpen and externalSpawnPoint then
        spawnPoint = externalSpawnPoint
    elseif currentGarageData then
        for _, point in ipairs(currentGarageData.spawn_points) do
            local isSpawnPointClear = IsSpawnPointClear(vector3(point.x, point.y, point.z), 3.0)
            if isSpawnPointClear then
                spawnPoint = point
                break
            end
        end
    end
    
    if spawnPoint then
        SetNuiFocus(false, false)
        SendNUIMessage({
            source = 'garage',
            type = 'hide'
        })
        isNearGarage = false
        currentGarage = nil
        local usedExternal = externalOpen
        externalOpen = false
        externalSpawnPoint = nil
        
        if Config.Garage.GarageUnique then
            SendNUIMessage({
                source = 'garage',
                type = 'removeVehicle',
                vehicleId = vehicleId
            })
        end
        
        if usedExternal and externalPropertyId then
            TriggerServerEvent('sn_Property:takeOutVehicleById', externalPropertyId, vehicleId, spawnPoint)
        else
            TriggerServerEvent('garage:requestVehicleSpawn', vehicleId, spawnPoint)
        end
    else
        ESX.ShowNotification('Tous les points de spawn sont occupés', 'error')
    end
    
    cb('ok')
end)

RegisterNetEvent('garage:spawnVehicle')
AddEventHandler('garage:spawnVehicle', function(vehicleData, spawnPoint)
    SetNuiFocus(false, false)
    SendNUIMessage({
        source = 'garage',
        type = 'hide'
    })
    isNearGarage = false
    currentGarage = nil
    externalOpen = false
    externalSpawnPoint = nil
    TriggerServerEvent('sn_Property:exitProperty')
    
    -- Garde-fou: si aucun point de spawn valide n'est fourni, utilise la position du joueur
    if not spawnPoint or type(spawnPoint) ~= 'table' or not spawnPoint.x or not spawnPoint.y or not spawnPoint.z then
        local playerPed = PlayerPedId()
        local pos = GetEntityCoords(playerPed)
        local heading = GetEntityHeading(playerPed)
        spawnPoint = { x = pos.x, y = pos.y, z = pos.z + 0.5, w = heading }
    else
        -- Valeurs par défaut si l'orientation manque
        if not spawnPoint.w then
            local playerPed = PlayerPedId()
            spawnPoint.w = GetEntityHeading(playerPed)
        end
    end
    
    local model = nil
    
    if vehicleData.model then
        model = vehicleData.model
        if type(model) == "string" then
            if model:match("^%-?%d+$") then
                model = tonumber(model)
            else
                model = GetHashKey(model:lower())
            end
        end
    end
    
    if not model or not IsModelInCdimage(model) then
        if vehicleData.displayname then
            local displayName = vehicleData.displayname
            model = GetHashKey(displayName:lower())
        end
    end
    
    if not model or not IsModelInCdimage(model) then
        ESX.ShowNotification('Modèle de véhicule non trouvé: ' .. tostring(vehicleData.model), 'error')
        return
    end

    if not IsModelAVehicle(model) then
        ESX.ShowNotification('Modèle invalide', 'error')
        return
    end

    RequestModel(model)
    local timeoutCount = 0
    while not HasModelLoaded(model) and timeoutCount < 100 do
        timeoutCount = timeoutCount + 1
        Wait(10)
    end

    if not HasModelLoaded(model) then
        ESX.ShowNotification('Impossible de charger le modèle', 'error')
        return
    end

    ESX.Game.SpawnVehicle(model, vector3(spawnPoint.x, spawnPoint.y, spawnPoint.z), spawnPoint.w, function(vehicle)
        if DoesEntityExist(vehicle) then
            local playerPed = PlayerPedId()
            TaskWarpPedIntoVehicle(playerPed, vehicle, -1)
            
            SetVehicleNumberPlateText(vehicle, vehicleData.plate)
            SetEntityAsMissionEntity(vehicle, true, true)
            
            local etat = nil
            if type(vehicleData.etat) == "string" then
                etat = json.decode(vehicleData.etat)
            else
                etat = vehicleData.etat
            end
            
            if not etat then
                etat = {
                    engine_health = 1000.0,
                    body_health = 1000.0,
                    fuel_level = 100.0
                }
            end
            
            SetVehicleEngineHealth(vehicle, tonumber(etat.engine_health))
            SetVehicleBodyHealth(vehicle, tonumber(etat.body_health))
            SetVehicleFuelLevel(vehicle, tonumber(etat.fuel_level))

            local enginePercent = math.floor((tonumber(etat.engine_health) / 1000.0) * 100)
            local bodyPercent = math.floor((tonumber(etat.body_health) / 1000.0) * 100)
            local fuelPercent = math.floor(tonumber(etat.fuel_level))

            SendNUIMessage({
                type = 'updateVehicleStatus',
                status = {
                    engine = enginePercent,
                    body = bodyPercent,
                    fuel = fuelPercent
                }
            })
            
            if tonumber(etat.engine_health) < 200.0 then
                SetVehicleEngineOn(vehicle, false, true, true)
            else
                SetVehicleEngineOn(vehicle, true, true, true)
            end
            
            if vehicleData.mods then
                local success, mods = pcall(json.decode, vehicleData.mods)
                if success and mods then
                    if mods.colors then
                        if mods.colors.isPrimaryCustom and mods.colors.customPrimary then
                            SetVehicleCustomPrimaryColour(vehicle, 
                                mods.colors.customPrimary.r or 255,
                                mods.colors.customPrimary.g or 255,
                                mods.colors.customPrimary.b or 255
                            )
                        end
                        
                        if mods.colors.isSecondaryCustom and mods.colors.customSecondary then
                            SetVehicleCustomSecondaryColour(vehicle,
                                mods.colors.customSecondary.r or 255,
                                mods.colors.customSecondary.g or 255,
                                mods.colors.customSecondary.b or 255
                            )
                        end
                        
                        SetVehicleColours(vehicle, mods.colors.primary or 0, mods.colors.secondary or 0)
                        SetVehicleExtraColours(vehicle, mods.colors.pearl or 0, mods.colors.wheel or 0)
                        
                        if mods.colors.dashboardColor then
                            SetVehicleDashboardColour(vehicle, mods.colors.dashboardColor)
                        end
                        
                        if mods.colors.interiorColor then
                            SetVehicleInteriorColour(vehicle, mods.colors.interiorColor)
                        end
                    end
                    
                    for modType = 0, 49 do
                        if modType ~= 48 then
                            local modData = mods[tostring(modType)]
                            if modData then
                                if type(modData) == "table" then
                                    SetVehicleMod(vehicle, modType, modData.value, modData.toggle)
                                else
                                    SetVehicleMod(vehicle, modType, modData, false)
                                end
                            end
                        end
                    end
                    
                    if mods.extras then
                        for i = 0, 14 do
                            local extraState = mods.extras[tostring(i)]
                            if extraState ~= nil then
                                SetVehicleExtra(vehicle, i, not extraState)
                            end
                        end
                    end
                    
                    if mods.wheels then
                        SetVehicleWheelType(vehicle, mods.wheels)
                        if mods["23"] then
                            if type(mods["23"]) == "table" then
                                SetVehicleMod(vehicle, 23, mods["23"].value, mods["23"].toggle)
                            else
                                SetVehicleMod(vehicle, 23, mods["23"], false)
                            end
                        end
                        
                        if mods["24"] then
                            if type(mods["24"]) == "table" then
                                SetVehicleMod(vehicle, 24, mods["24"].value, mods["24"].toggle)
                            else
                                SetVehicleMod(vehicle, 24, mods["24"], false)
                            end
                        end
                    end

                    Wait(50)
                    
                    if mods.livery then
                        SetVehicleLivery(vehicle, mods.livery)
                    end
                    
                    if mods.roofLivery then
                        SetVehicleRoofLivery(vehicle, mods.roofLivery)
                    end
                    
                    Wait(50)
                    
                    local liveryMod48Applied = false
                    
                    if mods.liveryMod ~= nil and mods.liveryMod ~= -1 then
                        SetVehicleMod(vehicle, 48, mods.liveryMod, false)
                        liveryMod48Applied = true
                    end
                    
                    if not liveryMod48Applied and mods["48"] and type(mods["48"]) == "table" and mods["48"].value ~= -1 then
                        SetVehicleMod(vehicle, 48, mods["48"].value, mods["48"].toggle or false)
                        liveryMod48Applied = true
                    end
                    
                    if liveryMod48Applied then
                        Wait(50)
                        local currentMod48 = GetVehicleMod(vehicle, 48)
                        
                        local expectedMod48 = mods.liveryMod or (mods["48"] and mods["48"].value) or -1
                        if currentMod48 ~= expectedMod48 and expectedMod48 ~= -1 then
                            SetVehicleMod(vehicle, 48, expectedMod48, false)
                        end
                    end
                    
                    if mods.neons then
                        for i = 0, 3 do
                            SetVehicleNeonLightEnabled(vehicle, i, mods.neons.enabled[tostring(i)] or false)
                        end
                        
                        if mods.neons.color then
                            SetVehicleNeonLightsColour(vehicle, 
                                mods.neons.color.r or 255,
                                mods.neons.color.g or 255,
                                mods.neons.color.b or 255
                            )
                        end
                    end
                    
                    if mods.windowTint then
                        SetVehicleWindowTint(vehicle, mods.windowTint)
                    end
                    
                    if mods.xenonColor then
                        ToggleVehicleMod(vehicle, 22, true)
                        SetVehicleXenonLightsColour(vehicle, mods.xenonColor)
                    end
                    
                    if mods.plateIndex then
                        SetVehicleNumberPlateTextIndex(vehicle, mods.plateIndex)
                    end
                    
                    if mods.damage then
                        if mods.damage.dirt then
                            SetVehicleDirtLevel(vehicle, mods.damage.dirt)
                        end
                        
                        if mods.damage.petrol then
                            SetVehiclePetrolTankHealth(vehicle, mods.damage.petrol)
                        end
                    end
                    
                    if mods.doors then
                        for i = 0, 5 do
                            if mods.doors[tostring(i)] then
                                SetVehicleDoorBroken(vehicle, i, true)
                            end
                        end
                    end
                    
                    if mods.windows then
                        for i = 0, 7 do
                            if mods.windows[tostring(i)] == false then
                                SmashVehicleWindow(vehicle, i)
                            end
                        end
                    end
                    
                    if mods.tyres then
                        for i = 0, 7 do
                            if mods.tyres[tostring(i)] and mods.tyres[tostring(i)].burst then
                                SetVehicleTyreBurst(vehicle, i, true, 1000.0)
                            elseif mods.tyres[tostring(i)] and mods.tyres[tostring(i)].damage then
                                SetVehicleWheelHealth(vehicle, i, mods.tyres[tostring(i)].damage)
                            end
                        end
                    end
                    
                    if mods.suspension then
                        if type(SetVehicleSuspensionHeight) == 'function' then
                            SetVehicleSuspensionHeight(vehicle, mods.suspension.height)
                        else
                            SetVehicleHandlingFloat(vehicle, "CHandlingData", "fSuspensionRaise", mods.suspension.height)
                        end
                    end
                    
                    if mods.tyreSmoke and mods.tyreSmoke.enabled then
                        ToggleVehicleMod(vehicle, 20, true)
                        if mods.tyreSmoke.color then
                            SetVehicleTyreSmokeColor(vehicle,
                                mods.tyreSmoke.color.r or 255,
                                mods.tyreSmoke.color.g or 255,
                                mods.tyreSmoke.color.b or 255
                            )
                        end
                    end
                    
                    if mods.turbo then
                        ToggleVehicleMod(vehicle, 18, true)
                    end
                    
                    if mods.driftTyres then
                        SetDriftTyresEnabled(vehicle, true)
                    end
                    
                    if mods.xenonCustomColor then
                        SetVehicleXenonLightsCustomColor(vehicle,
                            mods.xenonCustomColor.r,
                            mods.xenonCustomColor.g,
                            mods.xenonCustomColor.b
                        )
                    end
                    
                    Wait(100)
                    local expectedMod48 = mods.liveryMod or (mods["48"] and mods["48"].value) or -1
                    if expectedMod48 ~= -1 then
                        SetVehicleMod(vehicle, 48, expectedMod48, false)
                        Wait(50)
                        local finalMod48 = GetVehicleMod(vehicle, 48)
                    end
                else
                    print("errorrrrr de bzzz")
                end
            end
            
            TriggerServerEvent('garage:giveKeys', vehicleData.plate)
        end
        SetModelAsNoLongerNeeded(model)
    end)
end)

RegisterNetEvent('garage:openUIExternal')
AddEventHandler('garage:openUIExternal', function(label, spawn)
    isNearGarage = true
    currentGarage = label or 'Propriété'
    externalOpen = true
    externalSpawnPoint = spawn
    externalPropertyId = tonumber((label or ''):match('Propriété%-(%d+)'))
end)

RegisterNetEvent('garage:closeUIExternal')
AddEventHandler('garage:closeUIExternal', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ source = 'garage', type = 'hide' })
    isNearGarage = false
    currentGarage = nil
    externalOpen = false
    externalSpawnPoint = nil
end)

RegisterNUICallback('closeUI', function(_, cb)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)

RegisterNUICallback('detailViewOpened', function(_, cb)
    isDetailViewOpen = true
    cb({ ok = true })
end)

RegisterNUICallback('detailViewClosed', function(_, cb)
    isDetailViewOpen = false
    cb({ ok = true })
end)

CreateThread(function()
    while true do
        local sleep = 0
        if isNearGarage then
            if isDetailViewOpen then
                DisableControlAction(0, 177, true)
                DisableControlAction(0, 200, true) 
                DisableControlAction(0, 202, true)
                DisableControlAction(0, 322, true)
                DisableControlAction(0, 73, true)
                DisableControlAction(0, 199, true)
                DisableControlAction(0, 200, true)
                DisableControlAction(0, 244, true)
                
                SetNuiFocus(true, true)
                
                if IsDisabledControlJustReleased(0, 177) or IsDisabledControlJustReleased(0, 322) or IsDisabledControlJustReleased(0, 200) then
                    SetNuiFocus(true, true) 
                    return
                end
            elseif IsControlJustReleased(0, 177) and not isDetailViewOpen then 
                SetNuiFocus(false, false)
                SendNUIMessage({
                    source = 'garage',
                    type = 'hide'
                })
            end
        end
        Wait(0) 
    end
end)

function IsSpawnPointClear(coords, radius)
    local vehicles = GetGamePool('CVehicle')
    for _, vehicle in ipairs(vehicles) do
        local vehicleCoords = GetEntityCoords(vehicle)
        local distance = #(coords - vehicleCoords)
        if distance < radius then
            return false
        end
    end
    return true
end

local function ShowDelayedNotification(message, type, lastNotifTime)
    local currentTime = GetGameTimer()
    if currentTime - lastNotifTime > 30000 then 
        ESX.ShowNotification(message, type)
        return currentTime
    end
    return lastNotifTime
end

local function HandleEngineState(vehicle, engineHealth)
    local enginePercent = (engineHealth / 1000.0) * 100
    
    if enginePercent <= 15 then
        lastEngineNotif = ShowDelayedNotification('~r~MOTEUR DÉTRUIT : Votre véhicule nécessite une réparation immédiate !', 'error', lastEngineNotif)
        SetVehicleEnginePowerMultiplier(vehicle, 0.2)
        SetVehicleMaxSpeed(vehicle, 5.0) 
        if math.random() < 0.2 then 
            SetVehicleEngineOn(vehicle, false, true, true)
            Wait(500)
            SetVehicleEngineOn(vehicle, true, true, true)
        end
    elseif enginePercent <= 30 then
        lastEngineNotif = ShowDelayedNotification('~o~MOTEUR CRITIQUE : Le moteur est sur le point de lâcher, rendez-vous chez un mécanicien de toute urgence !', 'error', lastEngineNotif)
        SetVehicleEnginePowerMultiplier(vehicle, 0.3)
        SetVehicleMaxSpeed(vehicle, 8.0)
        if math.random() < 0.1 then
            SetVehicleEngineHealth(vehicle, engineHealth - 0.5)
        end
    elseif enginePercent <= 50 then
        lastEngineNotif = ShowDelayedNotification('~y~MOTEUR ENDOMMAGÉ : Les performances de votre véhicule sont fortement réduites, une visite chez le mécanicien est conseillée.', 'warning', lastEngineNotif)
        SetVehicleEnginePowerMultiplier(vehicle, 0.4)
        SetVehicleMaxSpeed(vehicle, 15.0)
    elseif enginePercent <= 70 then
        lastEngineNotif = ShowDelayedNotification('~y~ATTENTION : Le moteur commence à montrer des signes de faiblesse.', 'info', lastEngineNotif)
        SetVehicleEnginePowerMultiplier(vehicle, 0.6)
        SetVehicleMaxSpeed(vehicle, 25.0)
    end
end

local function HandleBodyState(vehicle, bodyHealth)
    local bodyPercent = (bodyHealth / 1000.0) * 100
    
    if bodyPercent <= 30 then
        lastBodyNotif = ShowDelayedNotification('~r~VÉHICULE DÉTRUIT : Votre véhicule est dans un état catastrophique !', 'error', lastBodyNotif)
        
        for i = 0, 7 do
            if not IsVehicleWindowIntact(vehicle, i) and math.random() < 0.7 then
                SmashVehicleWindow(vehicle, i)
            end
        end
        
        for i = 0, 5 do
            if not IsVehicleDoorDamaged(vehicle, i) and math.random() < 0.5 then
                SetVehicleDoorBroken(vehicle, i, true)
            end
        end
        
        for i = 0, 7 do
            if not IsVehicleTyreBurst(vehicle, i, false) and math.random() < 0.3 then
                SetVehicleTyreBurst(vehicle, i, true, 1000.0)
            end
        end
        
        SetVehicleDeformationFixed(vehicle, false)
        if math.random() < 0.3 then
            PopOutVehicleWindscreen(vehicle)
        end
    elseif bodyPercent <= 50 then
        lastBodyNotif = ShowDelayedNotification('~o~CARROSSERIE CRITIQUE : Votre véhicule est sérieusement endommagé, une réparation est nécessaire !', 'warning', lastBodyNotif)
        for i = 0, 3 do
            if not IsVehicleWindowIntact(vehicle, i) and math.random() < 0.5 then
                SmashVehicleWindow(vehicle, i)
            end
        end
        
        for i = 0, 2 do
            if not IsVehicleDoorDamaged(vehicle, i) and math.random() < 0.3 then
                SetVehicleDoorBroken(vehicle, i, true)
            end
        end
        
        if not IsVehicleTyreBurst(vehicle, 1, false) and math.random() < 0.2 then
            SetVehicleTyreBurst(vehicle, 1, true, 1000.0)
        end
    elseif bodyPercent <= 70 then
        lastBodyNotif = ShowDelayedNotification('~y~CARROSSERIE ENDOMMAGÉE : Votre véhicule a subi des dégâts importants.', 'info', lastBodyNotif)
        if not IsVehicleWindowIntact(vehicle, 0) and math.random() < 0.3 then
            SmashVehicleWindow(vehicle, 0)
        end
        
        if not IsVehicleDoorDamaged(vehicle, 0) and math.random() < 0.2 then
            SetVehicleDoorBroken(vehicle, 0, true)
        end
    end
end

local function HandleFuelSystem(vehicle)
    local fuelLevel = GetVehicleFuelLevel(vehicle)
    
    if fuelLevel <= 0 then
        lastFuelNotif = ShowDelayedNotification('~r~RÉSERVOIR VIDE : Votre véhicule n\'a plus de carburant !', 'error', lastFuelNotif)
        SetVehicleEngineOn(vehicle, false, true, true)
        SetVehicleFuelLevel(vehicle, 0.0)
    elseif fuelLevel <= 10 then
        lastFuelNotif = ShowDelayedNotification('~o~ATTENTION : Niveau de carburant très bas, rendez-vous à une station service !', 'warning', lastFuelNotif)
    elseif fuelLevel <= 20 then
        lastFuelNotif = ShowDelayedNotification('~y~INFO : Pensez à faire le plein prochainement.', 'info', lastFuelNotif)
    end
    
    local speed = GetEntitySpeed(vehicle)
    local rpm = GetVehicleCurrentRpm(vehicle)
    
    local consumption = (speed * 0.0001) + (rpm * 0.001)
    
    if GetIsVehicleEngineRunning(vehicle) then
        SetVehicleFuelLevel(vehicle, math.max(0.0, fuelLevel - consumption))
    end
end

CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            local engineHealth = GetVehicleEngineHealth(vehicle)
            local bodyHealth = GetVehicleBodyHealth(vehicle)
            
            HandleEngineState(vehicle, engineHealth)
            HandleBodyState(vehicle, bodyHealth)
            HandleFuelSystem(vehicle)
            
            SendNUIMessage({
                type = 'updateVehicleStatus',
                status = {
                    engine = math.floor((engineHealth / 1000.0) * 100),
                    body = math.floor((bodyHealth / 1000.0) * 100),
                    fuel = math.floor(GetVehicleFuelLevel(vehicle))
                }
            })
        end
        Wait(1000) 
    end
end)

local function deepcopy(orig)
    local orig_type = type(orig)
    local copy
    if orig_type == 'table' then
        copy = {}
        for orig_key, orig_value in next, orig, nil do
            copy[deepcopy(orig_key)] = deepcopy(orig_value)
        end
        setmetatable(copy, deepcopy(getmetatable(orig)))
    else
        copy = orig
    end
    return copy
end

table.copy = deepcopy

Citizen.CreateThread(function()
    while ESX == nil do
        Wait(0)
    end

    Wait(1000)
    
    InitializeMenuSystem()

    if Config.StyleMenu == 'menulib' then
        if garageMenu == nil then
            garageMenu = Menu.Create('Création de garage', 'BUILDER')
            
            garageMenu:Button('Nom', 'Nom du garage', {
                rightlabel = "Non défini",
                disabled = false
            }, function(_, _, Selected)
                if Selected then
                    local input = lib.inputDialog('Nom', {'Entrez le nom du garage'})
                    if input then
                        menuData.name = input[1]
                    end
                end
            end)

            garageMenu:Button('Position', 'Position du point principal', {
                rightlabel = "Non défini",
                disabled = false
            }, function(_, _, Selected)
                if Selected then
                    local pos = GetEntityCoords(PlayerPedId())
                    local heading = GetEntityHeading(PlayerPedId())
                    menuData.position = pos
                    menuData.heading = heading
                    ESX.ShowNotification('Position définie')
                end
            end)

            garageMenu:Button('Points de spawn', 'Gérer les points de spawn', {
                rightlabel = "→",
                disabled = false
            }, function(_, _, Selected)
                if Selected then
                    OpenSpawnPointsMenu()
                end
            end)

            garageMenu:Button('Point de rangement', 'Position du point de rangement', {
                rightlabel = "Non défini",
                disabled = false
            }, function(_, _, Selected)
                if Selected then
                    local pos = GetEntityCoords(PlayerPedId())
                    menuData.storePoint = pos
                    ESX.ShowNotification('Point de rangement défini')
                end
            end)
            
            local garageTypes = {
                { label = "Voitures", value = "car" },
                { label = "Bateaux", value = "boat" },
                { label = "Aéronefs", value = "plane" }
            }
            
            menuData.type = "car"
            
            garageMenu:Button('Type de garage', 'Type de véhicules pour ce garage', {
                rightlabel = "Voitures",
                disabled = false
            }, function(_, _, Selected)
                if Selected then
                    local typeMenu = Menu.CreateSubmenu(garageMenu, 'Type de garage', 'Choisir le type de véhicules')
                    
                    for _, typeData in ipairs(garageTypes) do
                        typeMenu:Button(typeData.label, 'Garage pour ' .. typeData.label:lower(), {
                            rightlabel = (menuData.type == typeData.value) and "✓" or ""
                        }, function(_, _, TypeSelected)
                            if TypeSelected then
                                menuData.type = typeData.value
                                ESX.ShowNotification('Type de garage défini: ' .. typeData.label)
                                Menu.SwitchTo(garageMenu)
                            end
                        end)
                    end
                    
                    Menu.SwitchTo(typeMenu)
                end
            end)

            garageMenu:Button('Créer', 'Créer le garage', {
                rightlabel = "",
                disabled = true
            }, function(_, _, Selected)
                if Selected then
                    if menuData.name == "Non défini" or menuData.position == "Non défini" or 
                       menuData.storePoint == "Non défini" or #menuData.spawnPoints == 0 then
                        ESX.ShowNotification("Veuillez définir tous les éléments nécessaires")
                        return
                    end

                    ESX.TriggerServerCallback('garages:createGarage', function(success)
                        if success then
                            ESX.ShowNotification("Garage créé avec succès")
                            refreshGarages = true
                            Menu.Close()
                            isMenuOpen = false
                        else
                            ESX.ShowNotification("Erreur lors de la création")
                        end
                    end, menuData)
                end
            end)

            garageMenu:Separator()

            garageMenu:Button('Gestion des garages', 'Gérer tous les garages', {
                rightlabel = "→"
            }, function(_, _, Selected)
                if Selected then
                    OpenGarageManagerMenu()
                end
            end)

            CreateThread(function()
                while true do
                    Wait(100)
                    if isMenuOpen then
                        Menu.UpdateButtonRightLabel(garageMenu, 1, menuData.name)
                        Menu.UpdateButtonRightLabel(garageMenu, 2, menuData.position ~= "Non défini" and "✓" or "Non défini")
                        Menu.UpdateButtonRightLabel(garageMenu, 4, menuData.storePoint ~= "Non défini" and "✓" or "Non défini")
                        
                        local typeLabel = "Voitures"
                        for _, typeData in ipairs(garageTypes) do
                            if typeData.value == menuData.type then
                                typeLabel = typeData.label
                                break
                            end
                        end
                        Menu.UpdateButtonRightLabel(garageMenu, 5, typeLabel)
                        
                        Menu.DisableButton(garageMenu, 6, menuData.name == "Non défini" or 
                                                        menuData.position == "Non défini" or 
                                                        menuData.storePoint == "Non défini" or 
                                                        #menuData.spawnPoints == 0)
                    end
                end
            end)
        end
    elseif Config.StyleMenu == 'rageui' then
        CreateThread(function()
            while true do
                Wait(0)
                if isMenuOpen and currentMenu then
                    RageUI.IsVisible(RMenu.Garage, function()
                        RageUI.Button("Nom", "Nom du garage", {RightLabel = menuData.name ~= "Non défini" and menuData.name or "Non défini"}, true, function(_, _, Selected)
                            if Selected then
                                local input = lib.inputDialog('Nom', {'Entrez le nom du garage'})
                                if input then
                                    menuData.name = input[1]
                                end
                            end
                        end)
                        
                        RageUI.Button("Position", "Position du point principal", {RightLabel = menuData.position ~= "Non défini" and "✓" or "Non défini"}, true, function(_, _, Selected)
                            if Selected then
                                local pos = GetEntityCoords(PlayerPedId())
                                local heading = GetEntityHeading(PlayerPedId())
                                menuData.position = pos
                                menuData.heading = heading
                                ESX.ShowNotification('Position définie')
                            end
                        end)
                        
                        RageUI.Button("Points de spawn", "Gérer les points de spawn", {RightLabel = "→"}, true, function(_, _, Selected)
                            if Selected then
                                currentMenu = RMenu.SpawnPoints
                            end
                        end, RMenu.SpawnPoints)
                        
                        RageUI.Button("Point de rangement", "Position du point de rangement", {RightLabel = menuData.storePoint ~= "Non défini" and "✓" or "Non défini"}, true, function(_, _, Selected)
                            if Selected then
                                local pos = GetEntityCoords(PlayerPedId())
                                menuData.storePoint = pos
                                ESX.ShowNotification('Point de rangement défini')
                            end
                        end)
                        
                        local typeLabel = "Voitures"
                        for _, typeData in ipairs(garageTypesRageUI) do
                            if typeData.value == menuData.type then
                                typeLabel = typeData.label
                                break
                            end
                        end
                        
                        RageUI.Button("Type de garage", "Type de véhicules pour ce garage", {RightLabel = typeLabel}, true, function(_, _, Selected)
                            if Selected then
                                currentMenu = RMenu.TypeGarage
                                RageUI.Visible(RMenu.TypeGarage, true)
                            end
                        end)
                        
                        RageUI.Separator()
                        
                        RageUI.Button("Gestion des garages", "Gérer tous les garages", {RightLabel = "→"}, true, {
                            onSelected = function()
                                OpenGarageManagerMenu()
                            end
                        })
                    end)
                    
                    RageUI.IsVisible(RMenu.SpawnPoints, function()
                        RageUI.Button("Ajouter un point", "Ajouter un nouveau point de spawn", {RightLabel = "+"}, true, function(_, Active, Selected)
                            if Selected then
                                local pos = GetEntityCoords(PlayerPedId())
                                local heading = GetEntityHeading(PlayerPedId())
                                table.insert(menuData.spawnPoints, {x = pos.x, y = pos.y, z = pos.z, w = heading})
                                ESX.ShowNotification('Point de spawn ajouté')
                            end
                        end)
                        
                        for i, point in ipairs(menuData.spawnPoints) do
                            RageUI.Button(('Point de spawn %d'):format(i), "Supprimer ce point", {RightLabel = "❌"}, true, function(_, Active, Selected)
                                if Selected then
                                    table.remove(menuData.spawnPoints, i)
                                end
                            end)
                        end
                    end)
                    
                    RageUI.IsVisible(RMenu.TypeGarage, function()
                        for _, typeData in ipairs(garageTypesRageUI) do
                            RageUI.Button(typeData.label, "Garage pour " .. typeData.label:lower(), {RightLabel = (menuData.type == typeData.value) and "✓" or ""}, true, function(_, Active, Selected)
                                if Selected then
                                    menuData.type = typeData.value
                                    ESX.ShowNotification('Type de garage défini: ' .. typeData.label)
                                end
                            end)
                        end
                    end)
                end
                
                if not isMenuOpen then
                    Wait(500)
                end
            end
        end)
    end
end)

function OpenSpawnPointsMenu()
    if Config.StyleMenu == 'menulib' then
        local spawnMenu = Menu.CreateSubmenu(garageMenu, 'Points de spawn', 'Gérer les points de spawn')
        
        spawnMenu:Button('Ajouter un point', 'Ajouter un nouveau point de spawn', {}, function(_, _, Selected)
            if Selected then
                local pos = GetEntityCoords(PlayerPedId())
                local heading = GetEntityHeading(PlayerPedId())
                table.insert(menuData.spawnPoints, {x = pos.x, y = pos.y, z = pos.z, w = heading})
                ESX.ShowNotification('Point de spawn ajouté')
                OpenSpawnPointsMenu()
            end
        end)

        for i, point in ipairs(menuData.spawnPoints) do
            spawnMenu:Button(('Point de spawn %d'):format(i), 'Supprimer ce point', {
                rightlabel = "❌"
            }, function(_, _, Selected)
                if Selected then
                    table.remove(menuData.spawnPoints, i)
                    OpenSpawnPointsMenu()
                end
            end)
        end

        Menu.SwitchTo(spawnMenu)
    elseif Config.StyleMenu == 'rageui' then
        currentMenu = RMenu.SpawnPoints
        RageUI.Visible(RMenu.SpawnPoints, true)
    end
end

function OpenGarageManagerMenu()
    if Config.StyleMenu == 'menulib' then
        local managerMenu = Menu.Create('Gestion des garages', 'MANAGER')
        Wait(100)

        ESX.TriggerServerCallback('garages:getGarages', function(allGarages)
            local hasGarages = false
            if allGarages then
                for _, garage in pairs(allGarages) do
                    hasGarages = true
                    managerMenu:Button(garage.name or "Garage sans nom", 'Gérer le garage', {
                        rightlabel = "→"
                    }, function(_, _, Selected)
                        if Selected then
                            OpenGarageEditorMenu(garage, managerMenu)
                        end
                    end)
                end
            end

            if not hasGarages then
                managerMenu:Button('Aucun garage créé', 'Retournez en arrière pour créer un garage', {
                    disabled = true
                }, function(_, _, Selected)
                end)
            end

            Menu.SwitchTo(managerMenu)
        end)
    elseif Config.StyleMenu == 'rageui' then
        RMenu.GarageManager = RageUI.CreateMenu('Gestion des garages', 'MANAGER')
        ESX.TriggerServerCallback('garages:getGarages', function(allGarages)
            RageUI.Visible(RMenu.GarageManager, true)
            currentMenu = RMenu.GarageManager
            
            CreateThread(function()
                while currentMenu == RMenu.GarageManager do
                    Wait(0)
                    
                    RageUI.IsVisible(RMenu.GarageManager, function()
                        local hasGarages = false
                        if allGarages then
                            for _, garage in pairs(allGarages) do
                                hasGarages = true
                                RageUI.Button(garage.name or "Garage sans nom", "Gérer le garage", {RightLabel = "→"}, true, {
                                    onSelected = function()
                                        OpenGarageEditorRageUI(garage)
                                    end
                                })
                            end
                        end
                        
                        if not hasGarages then
                            RageUI.Button('Aucun garage créé', "Retournez en arrière pour créer un garage", {}, false, {
                                onSelected = function() end
                            })
                        end
                    end)
                    
                    if not RageUI.Visible(RMenu.GarageManager) then
                        currentMenu = nil
                        break
                    end
                end
            end)
        end)
    end
end

function OpenGarageEditorMenu(garage, parentMenu)
    if not garage then return end
    
    local editedGarage = table.copy(garage)
    editedGarage = NormalizeGarageData(editedGarage)
    
    local editorMenu = Menu.CreateSubmenu(parentMenu, editedGarage.name or "Garage sans nom", 'Éditer le garage')
    Wait(100)

    editorMenu:Button('Nom', 'Modifier le nom', {
        rightlabel = editedGarage.name
    }, function(_, _, Selected)
        if Selected then
            local input = lib.inputDialog('Modifier le nom', {'Nouveau nom'})
            if input then
                editedGarage.name = input[1]
                OpenGarageEditorMenu(editedGarage, parentMenu)
            end
        end
    end)

    editorMenu:Button('Position principale', 'Modifier la position', {
        rightlabel = "→"
    }, function(_, _, Selected)
        if Selected then
            local pos = GetEntityCoords(PlayerPedId())
            local heading = GetEntityHeading(PlayerPedId())
            editedGarage.position = pos
            editedGarage.heading = heading
            ESX.ShowNotification('Position mise à jour')
        end
    end)

    editorMenu:Button('Points de spawn', 'Gérer les points de spawn', {
        rightlabel = "→"
    }, function(_, _, Selected)
        if Selected then
            OpenGarageSpawnPointsMenu(editedGarage, editorMenu)
        end
    end)

    editorMenu:Button('Point de rangement', 'Modifier le point de rangement', {
        rightlabel = "→"
    }, function(_, _, Selected)
        if Selected then
            local pos = GetEntityCoords(PlayerPedId())
            editedGarage.store_point = pos
            ESX.ShowNotification('Point de rangement mis à jour')
        end
    end)
    
    local garageTypes = {
        { label = "Voitures", value = "car" },
        { label = "Bateaux", value = "boat" },
        { label = "Aéronefs", value = "plane" }
    }
    
    local currentTypeLabel = "Voitures"
    for _, typeData in ipairs(garageTypes) do
        if typeData.value == (editedGarage.type or "car") then
            currentTypeLabel = typeData.label
            break
        end
    end
    
    editorMenu:Button('Type de garage', 'Définir le type de véhicules pour ce garage', {
        rightlabel = currentTypeLabel
    }, function(_, _, Selected)
        if Selected then
            local typeMenu = Menu.CreateSubmenu(editorMenu, 'Type de garage', 'Choisir le type de véhicules')
            
            for _, typeData in ipairs(garageTypes) do
                typeMenu:Button(typeData.label, 'Garage pour ' .. typeData.label:lower(), {
                    rightlabel = (editedGarage.type == typeData.value) and "✓" or ""
                }, function(_, _, TypeSelected)
                    if TypeSelected then
                        editedGarage.type = typeData.value
                        ESX.ShowNotification('Type de garage défini: ' .. typeData.label)
                        Menu.SwitchTo(editorMenu)
                    end
                end)
            end
            
            Menu.SwitchTo(typeMenu)
        end
    end)

    editorMenu:Separator()

    editorMenu:Button('~g~Sauvegarder', 'Sauvegarder les modifications', {
        color = {r = 0, g = 255, b = 0}, rightlabel = "✅"
    }, function(_, _, Selected)
        if Selected then
            ESX.TriggerServerCallback('garages:updateGarage', function(success)
                if success then
                    ESX.ShowNotification('Garage mis à jour avec succès')
                    refreshGarages = true
                    Menu.Close()
                else
                    ESX.ShowNotification('Erreur lors de la mise à jour')
                end
            end, editedGarage)
        end
    end)

    editorMenu:Button('~r~Supprimer le garage', 'Supprimer définitivement', {
        color = {r = 255, g = 0, b = 0}, rightlabel = "❌"
    }, function(_, _, Selected)
        if Selected then
            ESX.TriggerServerCallback('garages:deleteGarage', function(success)
                if success then
                    ESX.ShowNotification('Garage supprimé avec succès')
                    refreshGarages = true
                    Menu.Close()
                else
                    ESX.ShowNotification('Erreur lors de la suppression')
                end
            end, editedGarage.id)
        end
    end)

    Menu.SwitchTo(editorMenu)
end

function OpenGarageSpawnPointsMenu(garage, parentMenu)
    local spawnMenu = Menu.CreateSubmenu(parentMenu, garage.name, 'Points de spawn')
    
    spawnMenu:Button('Ajouter un point', 'Ajouter un nouveau point', {
        rightlabel = "+"
    }, function(_, _, Selected)
        if Selected then
            local pos = GetEntityCoords(PlayerPedId())
            local heading = GetEntityHeading(PlayerPedId())
            if not garage.spawn_points then garage.spawn_points = {} end
            table.insert(garage.spawn_points, {x = pos.x, y = pos.y, z = pos.z, w = heading})
            ESX.ShowNotification('Point de spawn ajouté')
            OpenGarageSpawnPointsMenu(garage, parentMenu)
        end
    end)

    if garage.spawn_points then
        for i, point in ipairs(garage.spawn_points) do
            spawnMenu:Button(('Point de spawn %d'):format(i), 'Supprimer ce point', {
                rightlabel = "❌"
            }, function(_, _, Selected)
                if Selected then
                    table.remove(garage.spawn_points, i)
                    OpenGarageSpawnPointsMenu(garage, parentMenu)
                end
            end)
        end
    end

    Menu.SwitchTo(spawnMenu)
end

RegisterCommand('buildergarage', function()
    local playerGroup = ESX.GetPlayerData().group
    local playerIdentifier = ESX.GetPlayerData().identifier
    local hasPermission = false
    
    -- Vérification par groupe admin
    if Config.Locker.AdminGroups[playerGroup] then
        hasPermission = true
    end
    
    -- Vérification par identifiant
    if not hasPermission and Config.Locker.AuthorizedIdentifiers[playerIdentifier] then
        hasPermission = true
    end
    
    if hasPermission then
        menuData = {
            name = "Non défini",
            position = "Non défini",
            heading = 0,
            spawnPoints = {},
            storePoint = "Non défini",
            type = "car"
        }
        
        if Config.StyleMenu == 'menulib' then
            isMenuOpen = true
            Menu.SwitchTo(garageMenu)
        elseif Config.StyleMenu == 'rageui' then
            OpenGarageBuilderRageUI()
        end
    end
end)

CreateThread(function()
    while true do
        if refreshGarages then
            ESX.TriggerServerCallback('garages:getGarages', function(result)
                CleanupGaragePeds()
                CleanupGarageBlips()
                
                garages = {}
                if result then
                    for _, garage in pairs(result) do
                        table.insert(garages, NormalizeGarageData(garage))
                    end
                end
                
                refreshGarages = false
                
                if Config.Garage.UsePed then
                    for _, garage in pairs(garages) do
                        local position = vector3(garage.position.x, garage.position.y, garage.position.z)
                        CreateGaragePed(position, garage.name)
                    end
                end

                if Config.Garage.Blips and Config.Garage.Blips.Show then
                    for _, garage in pairs(garages) do
                        local blip = AddBlipForCoord(garage.position.x, garage.position.y, garage.position.z)
                        SetBlipSprite(blip, Config.Garage.Blips.Sprite or 50)
                        SetBlipColour(blip, Config.Garage.Blips.Color or 3)
                        SetBlipScale(blip, Config.Garage.Blips.Scale or 0.8)
                        SetBlipAsShortRange(blip, true)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentSubstringPlayerName(garage.name or "Garage")
                        EndTextCommandSetBlipName(blip)
                        local key = garage.id or garage.name or (tostring(garage.position.x) .. "_" .. tostring(garage.position.y))
                        garagesBlips[key] = blip
                    end
                end
            end)
        end
        Wait(1000)
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        if not Config.Garage.UsePed then
        for _, garage in pairs(garages) do
            local mainPos = vector3(garage.position.x, garage.position.y, garage.position.z)
            local distanceMain = #(playerCoords - mainPos)
            
                if distanceMain < Config.Garage.Markers.DrawDistance then
                sleep = 0
                    DrawMarker(
                        Config.Garage.Markers.Type,
                        mainPos.x, mainPos.y, mainPos.z + Config.Garage.Markers.Height,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                        Config.Garage.Markers.Size.x, Config.Garage.Markers.Size.y, Config.Garage.Markers.Size.z,
                        Config.Garage.Markers.Color.r, Config.Garage.Markers.Color.g, Config.Garage.Markers.Color.b, Config.Garage.Markers.Color.a,
                        Config.Garage.Markers.BobUpAndDown, Config.Garage.Markers.FaceCamera, 2, Config.Garage.Markers.Rotate, nil, nil, Config.Garage.Markers.RotationSpeed
                    )
                end
            end
        end
        
        for _, garage in pairs(garages) do
            if garage.store_point or garage.storePoint then
                local storePointCoords = nil
                if garage.store_point then
                    storePointCoords = vector3(garage.store_point.x, garage.store_point.y, garage.store_point.z)
                else
                    storePointCoords = vector3(garage.storePoint.x, garage.storePoint.y, garage.storePoint.z)
                end
                
                local distanceStore = #(playerCoords - storePointCoords)
                
                if distanceStore < Config.Garage.StoreMarkers.DrawDistance then
                    sleep = 0
                    DrawMarker(
                        Config.Garage.StoreMarkers.Type,
                        storePointCoords.x, storePointCoords.y, storePointCoords.z + Config.Garage.StoreMarkers.Height,
                        0.0, 0.0, 0.0,
                        0.0, 0.0, 0.0,
                        Config.Garage.StoreMarkers.Size.x, Config.Garage.StoreMarkers.Size.y, Config.Garage.StoreMarkers.Size.z,
                        Config.Garage.StoreMarkers.Color.r, Config.Garage.StoreMarkers.Color.g, Config.Garage.StoreMarkers.Color.b, Config.Garage.StoreMarkers.Color.a,
                        Config.Garage.StoreMarkers.BobUpAndDown, Config.Garage.StoreMarkers.FaceCamera, 2, Config.Garage.StoreMarkers.Rotate, nil, nil, Config.Garage.StoreMarkers.RotationSpeed
                    )
                end
            end
        end

        Wait(sleep)
    end
end)

function OpenGarageBuilderRageUI()
    if not isMenuOpen then
        isMenuOpen = true
        RageUI.Visible(RMenu.Garage, true)
        
        for i, typeData in ipairs(garageTypesRageUI) do
            if typeData.value == menuData.type then
                garageTypeIndex = i
                break
            end
        end
        
        Citizen.CreateThread(function()
            while isMenuOpen do
                RageUI.IsVisible(RMenu.Garage, function()
                    RageUI.Button("Nom", "Nom du garage", { RightLabel = menuData.name ~= "Non défini" and menuData.name or "Non défini" }, true, {
                        onSelected = function()
                            local input = lib.inputDialog('Nom', {'Entrez le nom du garage'})
                            if input and input[1] then
                                menuData.name = input[1]
                            end
                        end
                    })
                    
                    RageUI.Button("Position", "Position du point principal", { RightLabel = menuData.position ~= "Non défini" and "✓" or "Non défini" }, true, {
                        onSelected = function()
                            local pos = GetEntityCoords(PlayerPedId())
                            local heading = GetEntityHeading(PlayerPedId())
                            menuData.position = pos
                            menuData.heading = heading
                            ESX.ShowNotification('Position définie')
                        end
                    })
                    
                    RageUI.Button("Points de spawn", "Gérer les points de spawn", { RightLabel = "→" }, true, {
                        onSelected = function()
                        end
                    }, RMenu.SpawnPoints)
                    
                    RageUI.Button("Point de rangement", "Position du point de rangement", { RightLabel = menuData.storePoint ~= "Non défini" and "✓" or "Non défini" }, true, {
                        onSelected = function()
                            local pos = GetEntityCoords(PlayerPedId())
                            menuData.storePoint = pos
                            ESX.ShowNotification('Point de rangement défini')
                        end
                    })
                    
                    local typeLabels = {}
                    for _, typeData in ipairs(garageTypesRageUI) do
                        table.insert(typeLabels, typeData.label)
                    end
                    
                    RageUI.List("Type de garage", typeLabels, garageTypeIndex, "Type de véhicules pour ce garage", {}, true, {
                        onListChange = function(Index)
                            garageTypeIndex = Index
                            menuData.type = garageTypesRageUI[Index].value
                        end,
                        onSelected = function()
                            ESX.ShowNotification('Type de garage défini: ' .. garageTypesRageUI[garageTypeIndex].label)
                        end
                    })
                    
                    local isDisabled = menuData.name == "Non défini" or 
                                       menuData.position == "Non défini" or 
                                       menuData.storePoint == "Non défini" or 
                                       #menuData.spawnPoints == 0
                    
                    RageUI.Button("Créer", "Créer le garage", { RightLabel = "" }, not isDisabled, {
                        onSelected = function()
                            ESX.TriggerServerCallback('garages:createGarage', function(success)
                                if success then
                                    ESX.ShowNotification("Garage créé avec succès")
                                    refreshGarages = true
                                    RageUI.CloseAll()
                                    isMenuOpen = false
                                else
                                    ESX.ShowNotification("Erreur lors de la création")
                                end
                            end, menuData)
                        end
                    })
                    
                    RageUI.Separator()
                    
                    RageUI.Button("Gestion des garages", "Gérer tous les garages", { RightLabel = "→" }, true, {
                        onSelected = function()
                            OpenGarageManagerMenu()
                        end
                    })
                end)
                
                RageUI.IsVisible(RMenu.SpawnPoints, function()
                    RageUI.Button("Ajouter un point", "Ajouter un nouveau point de spawn", { RightLabel = "+" }, true, {
                        onSelected = function()
                            local pos = GetEntityCoords(PlayerPedId())
                            local heading = GetEntityHeading(PlayerPedId())
                            table.insert(menuData.spawnPoints, {x = pos.x, y = pos.y, z = pos.z, w = heading})
                            ESX.ShowNotification('Point de spawn ajouté')
                        end
                    })
                    
                    for i, point in ipairs(menuData.spawnPoints) do
                        RageUI.Button(('Point de spawn %d'):format(i), "Supprimer ce point", { RightLabel = "❌" }, true, {
                            onSelected = function()
                                table.remove(menuData.spawnPoints, i)
                                ESX.ShowNotification('Point de spawn supprimé')
                            end
                        })
                    end
                end)
                
                Wait(0)
                
                if not RageUI.Visible(RMenu.Garage) and 
                   not RageUI.Visible(RMenu.SpawnPoints) and 
                   not RageUI.Visible(RMenu.TypeGarage) and
                   not RageUI.Visible(RMenu.GarageManager) then
                    isMenuOpen = false
                    break
                end
            end
        end)
    end
end

function OpenGarageManagerRageUI()
    ESX.TriggerServerCallback('garages:getGarages', function(allGarages)
        RageUI.Visible(RMenu.GarageManager, true)
        currentMenu = RMenu.GarageManager
        
        Citizen.CreateThread(function()
            while RageUI.Visible(RMenu.GarageManager) do
                Wait(0)
                
                RageUI.IsVisible(RMenu.GarageManager, function()
                    local hasGarages = false
                    
                    if allGarages then
                        for _, garage in pairs(allGarages) do
                            hasGarages = true
                            RageUI.Button(garage.name or "Garage sans nom", "Gérer le garage", { RightLabel = "→" }, true, {
                                onSelected = function()
                                    OpenGarageEditorRageUI(garage)
                                end
                            })
                        end
                    end
                    
                    if not hasGarages then
                        RageUI.Button('Aucun garage créé', "Retournez en arrière pour créer un garage", {}, false, {
                            onSelected = function() end
                        })
                    end
                end)
            end
        end)
    end)
end

function OpenGarageEditorRageUI(garage)
    if not garage then return end
    
    local editedGarage = table.copy(garage)
    editedGarage = NormalizeGarageData(editedGarage)
    
    local editorMenu = RageUI.CreateMenu(editedGarage.name or "Garage sans nom", 'Éditer le garage')
    RageUI.Visible(editorMenu, true)
    currentMenu = editorMenu
    
    Citizen.CreateThread(function()
        while RageUI.Visible(editorMenu) do
            Wait(0)
            
            RageUI.IsVisible(editorMenu, function()
                RageUI.Button("Nom", "Modifier le nom", { RightLabel = editedGarage.name }, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Modifier le nom', {'Nouveau nom'})
                        if input and input[1] then
                            editedGarage.name = input[1]
                        end
                    end
                })
                
                RageUI.Button("Position principale", "Modifier la position", { RightLabel = "→" }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        local heading = GetEntityHeading(PlayerPedId())
                        editedGarage.position = pos
                        editedGarage.heading = heading
                        ESX.ShowNotification('Position mise à jour')
                    end
                })
                
                RageUI.Button("Points de spawn", "Gérer les points de spawn", { RightLabel = "→" }, true, {
                    onSelected = function()
                        OpenGarageSpawnPointsRageUI(editedGarage)
                    end
                })
                
                RageUI.Button("Point de rangement", "Modifier le point de rangement", { RightLabel = "→" }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        editedGarage.store_point = pos
                        ESX.ShowNotification('Point de rangement mis à jour')
                    end
                })
                
                local typeLabel = "Voitures"
                for _, typeData in ipairs(garageTypesRageUI) do
                    if typeData.value == (editedGarage.type or "car") then
                        typeLabel = typeData.label
                        break
                    end
                end
                
                local typeIndex = 1
                for i, typeData in ipairs(garageTypesRageUI) do
                    if typeData.value == (editedGarage.type or "car") then
                        typeIndex = i
                        break
                    end
                end
                
                local typeLabels = {}
                for _, typeData in ipairs(garageTypesRageUI) do
                    table.insert(typeLabels, typeData.label)
                end
                
                RageUI.List("Type de garage", typeLabels, typeIndex, "Type de véhicules pour ce garage", {}, true, {
                    onListChange = function(Index, Item)
                        editedGarage.type = garageTypesRageUI[Index].value
                    end,
                    onSelected = function(Index, Item)
                        ESX.ShowNotification('Type de garage défini: ' .. garageTypesRageUI[typeIndex].label)
                    end
                })
                
                RageUI.Separator()
                
                RageUI.Button("~g~Sauvegarder", "Sauvegarder les modifications", { Color = {R = 0, G = 255, B = 0}, RightLabel = "✅" }, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('garages:updateGarage', function(success)
                            if success then
                                ESX.ShowNotification('Garage mis à jour avec succès')
                                refreshGarages = true
                                RageUI.CloseAll()
                                currentMenu = nil
                            else
                                ESX.ShowNotification('Erreur lors de la mise à jour')
                            end
                        end, editedGarage)
                    end
                })
                
                RageUI.Button("~r~Supprimer le garage", "Supprimer définitivement", { Color = {R = 255, G = 0, B = 0}, RightLabel = "❌" }, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('garages:deleteGarage', function(success)
                            if success then
                                ESX.ShowNotification('Garage supprimé avec succès')
                                refreshGarages = true
                                RageUI.CloseAll()
                                currentMenu = nil
                            else
                                ESX.ShowNotification('Erreur lors de la suppression')
                            end
                        end, editedGarage.id)
                    end
                })
            end)
        end
    end)
end

function OpenGarageSpawnPointsRageUI(garage)
    if not garage then return end
    
    local spawnMenu = RageUI.CreateMenu(garage.name, 'Points de spawn')
    RageUI.Visible(spawnMenu, true)
    
    Citizen.CreateThread(function()
        while RageUI.Visible(spawnMenu) do
            Wait(0)
            
            RageUI.IsVisible(spawnMenu, function()
                RageUI.Button("Ajouter un point", "Ajouter un nouveau point", { RightLabel = "+" }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        local heading = GetEntityHeading(PlayerPedId())
                        if not garage.spawn_points then garage.spawn_points = {} end
                        table.insert(garage.spawn_points, {x = pos.x, y = pos.y, z = pos.z, w = heading})
                        ESX.ShowNotification('Point de spawn ajouté')
                    end
                })
                
                if garage.spawn_points then
                    for i, point in ipairs(garage.spawn_points) do
                        RageUI.Button(('Point de spawn %d'):format(i), "Supprimer ce point", { RightLabel = "❌" }, true, {
                            onSelected = function()
                                table.remove(garage.spawn_points, i)
                                ESX.ShowNotification('Point de spawn supprimé')
                            end
                        })
                    end
                end
            end)
            
            if not RageUI.Visible(spawnMenu) then
                break
            end
        end
    end)
end
RegisterNUICallback('showNotification', function(data, cb)
    local msg = (type(data) == 'table' and data.message) or 'Notification'
    if ESX and ESX.ShowNotification then ESX.ShowNotification(msg) end
    cb({ ok = true })
end)

RegisterNUICallback('changeStatus', function(data, cb)
    cb({ ok = true })
end)

RegisterNUICallback('sendAlarm', function(data, cb)
    cb({ ok = true })
end)
