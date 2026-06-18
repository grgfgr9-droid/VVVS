local gmHelperShown = false
Citizen.CreateThread(function()
    while true do
        local sleep = 3000
        
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        
        if IsInCookingMode() then
            sleep = 1
            if not gmHelperShown and GetResourceState('_GM') == 'started' then
                exports['_GM']:UTILS():showHelperKeys({ ['F'] = 'Maintenir F pour sortir' })
                gmHelperShown = true
            end
            if IsDisabledControlJustPressed(0, Config.keybinds.exit.input) then
                StartExitVan(GetActiveVehicle())
            end
        else
            if gmHelperShown and GetResourceState('_GM') == 'started' then
                exports['_GM']:UTILS():hideHelperKeys()
                gmHelperShown = false
            end
            local vehicle, distance, model = GetClosestCookingVehicle(5.0)
            local vehicleSettings = Settings.vehicles[model]
            
            sleep = 1000
            if vehicle and CanEnterVan(vehicle) and NetworkGetEntityIsNetworked(vehicle) then
                sleep = 500
                local enterZone = UseCache('enterZone' .. vehicle, function()
                    return GetOffsetFromEntityInWorldCoords(vehicle, vehicleSettings.enterZone.offset)
                end)
                
                local enterDistance = #(playerCoords - enterZone)
                
                if enterDistance < vehicleSettings.enterZone.radius then
                    sleep = 1
                    if IsControlJustPressed(0, Config.keybinds.enter.input) then
                        if not IsWearingRequiredClothing() then
                            exports.kq_link:Notify('Vous devez avoir une tenue Hazmat pour pouvoir rentrer.', 'error')
                        elseif not IsVanOccupied(vehicle) and GetPedInVehicleSeat(vehicle, -1) == 0 then
                            if not IsVehicleUnderground(vehicle) then
                                SetEntityAsMissionEntity(vehicle, false, false)
                                NetworkRegisterEntityAsNetworked(vehicle)
                                StartEnterVan(vehicle)
                            else
                                exports.kq_link:Notify(L('You can not cook when underground'), 'error')
                                Citizen.Wait(500)
                            end
                        else
                            Debug('Someone else is inside in this vehicle already')
                        end
                    end
                end
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

function IsWearingAGasMask()
    if not Config.gasMask or not Config.gasMask.enabled then
        return false
    end
    
    local playerPed = PlayerPedId()
    local model = GetEntityModel(playerPed)
    local maskConfig = nil
    
    -- Recherche de la config pour le modèle du joueur
    for modelName, allowedMasks in pairs(Config.gasMask.ids) do
        if GetHashKey(modelName) == model then
            maskConfig = allowedMasks
            break
        end
    end
    
    -- Si le modèle n'est pas dans la config
    if not maskConfig then
        return false 
    end
    
    local currentMask = GetPedDrawableVariation(playerPed, 1)
    
    return Contains(maskConfig, currentMask)
end

function GetClosestCookingVehicle(maxDistance)
    return UseCache('GetClosestCookingVehicle' .. maxDistance, function()
        local closestDist = maxDistance
        local closestVehicle = nil
        local closestModel = nil
        
        for model, settings in pairs(Settings.vehicles) do
            if settings.enabled then
                local vehicle, distance = GetClosestVehicleWithModel(model, maxDistance)
                if distance < closestDist then
                    closestVehicle = vehicle
                    closestDist = distance
                    closestModel = model
                end
            end
        end
        
        return closestVehicle, closestDist, closestModel
    end, 1000)
end

function CreateBlip(coords, sprite, color, alpha, scale, message)
    local blip = AddBlipForCoord(coords)
    
    SetBlipSprite(blip, sprite)
    SetBlipHighDetail(blip, true)
    SetBlipColour(blip, color)
    SetBlipAlpha(blip, alpha)
    SetBlipScale(blip, scale)
    
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(message)
    EndTextCommandSetBlipName(blip)
    
    return blip
end

function CanEnterVan(vehicle)
    return UseCache('canEnterVan' .. vehicle, function()
        local playerPed = PlayerPedId()
        
        if GetEntitySpeed(vehicle) > 0.5 then
            return false
        end
        
        if IsPlayerUnreachable(playerPed) or GetVehicleEngineHealth(vehicle) <= 0.0 then
            return false
        end
        
        if Contains({2, 3, 4, 10}, GetVehicleDoorLockStatus(vehicle)) then
            return false
        end
        
        return true
    end, 200)
end

function IsPlayerUnreachable()
    local playerPed = PlayerPedId()
    return IsPedInAnyVehicle(playerPed) or IsPedRagdoll(playerPed) or IsEntityDead(playerPed)
end

function IsVehicleUnderground(vehicle)
    if Config.production.disallowCookingWhenUnderground == false then
        return false
    end
    
    local coords = GetEntityCoords(vehicle)
    
    local tunnels = {9, 12, 6, 15, 7, 3, 21, 4, 18, 5}
    if Contains(tunnels, GetInteriorGroupId(GetInteriorAtCoords(coords))) then
        return true
    end
    
    local _, z = GetGroundZFor_3dCoord(coords.x, coords.y, 900.0, true)
    if z == 0.0 then
        z = GetHeightmapTopZForPosition(coords.x, coords.y)
    end
    
    return (z - 6) > coords.z
end

function IsWearingRequiredClothing()
    if not Config.requiredClothing or not Config.requiredClothing.enabled then
        return true
    end
    
    local playerPed = PlayerPedId()
    local model = GetEntityModel(playerPed)
    local clothingConfig = nil
    
    -- Recherche de la config pour le modèle du joueur
    for modelName, config in pairs(Config.requiredClothing.models) do
        if GetHashKey(modelName) == model then
            clothingConfig = config
            break
        end
    end
    
    -- Si le modèle n'est pas dans la config, on refuse l'accès
    if not clothingConfig then
        return false 
    end
    
    for k, v in pairs(clothingConfig) do
        if k == 'props' then
            for propId, allowedIds in pairs(v) do
                local currentProp = GetPedPropIndex(playerPed, propId)
                -- Si -1 est requis (cleared), GetPedPropIndex renvoie -1 s'il n'y a rien.
                if not Contains(allowedIds, currentProp) then
                    return false
                end
            end
        elseif type(k) == 'number' then
            local currentDrawable = GetPedDrawableVariation(playerPed, k)
            if not Contains(v, currentDrawable) then
                return false
            end
        end
    end
    
    return true
end

--------------------------------------------------------------------------------
-- Gestion de l'item Hazmat (Tenue de protection)
--------------------------------------------------------------------------------
local savedOutfit = nil

RegisterNetEvent('kq_meth:client:toggleHazmat')
AddEventHandler('kq_meth:client:toggleHazmat', function()
    local ped = PlayerPedId()
    local model = GetEntityModel(ped)
    local modelName = nil
    
    if model == GetHashKey('mp_m_freemode_01') then
        modelName = 'mp_m_freemode_01'
    elseif model == GetHashKey('mp_f_freemode_01') then
        modelName = 'mp_f_freemode_01'
    end
    
    if not modelName or not Config.requiredClothing.models[modelName] then
        exports.kq_link:Notify('Votre modèle de personnage n\'est pas compatible avec la tenue Hazmat.', 'error')
        return
    end

    if savedOutfit then
        -- Restaurer la tenue précédente
        if savedOutfit.components then
            for component, data in pairs(savedOutfit.components) do
                SetPedComponentVariation(ped, component, data.drawable, data.texture, data.palette)
            end
        end
        if savedOutfit.props then
            for propId, data in pairs(savedOutfit.props) do
                if data.drawable ~= -1 then
                    SetPedPropIndex(ped, propId, data.drawable, data.texture, true)
                else
                    ClearPedProp(ped, propId)
                end
            end
        end
        savedOutfit = nil
        exports.kq_link:Notify('Vous avez retiré la tenue de protection.', 'success')
    else
        -- Sauvegarder et appliquer la tenue Hazmat
        savedOutfit = { components = {}, props = {} }
        local requirements = Config.requiredClothing.models[modelName]
        
        -- Sauvegarde et application
        for k, v in pairs(requirements) do
            if k == 'props' then
                -- Gestion des accessoires (chapeaux, lunettes...)
                for propId, allowedIds in pairs(v) do
                    savedOutfit.props[propId] = {
                        drawable = GetPedPropIndex(ped, propId),
                        texture = GetPedPropTextureIndex(ped, propId)
                    }
                    if #allowedIds > 0 then
                        if allowedIds[1] == -1 then
                            ClearPedProp(ped, propId)
                        else
                            SetPedPropIndex(ped, propId, allowedIds[1], 0, true)
                        end
                    end
                end
            elseif type(k) == 'number' then
                -- Gestion des vêtements (composants)
                savedOutfit.components[k] = {
                    drawable = GetPedDrawableVariation(ped, k),
                    texture = GetPedTextureVariation(ped, k),
                    palette = GetPedPaletteVariation(ped, k)
                }
                if #v > 0 then
                    SetPedComponentVariation(ped, k, v[1], 0, 0)
                end
            end
        end
        
        exports.kq_link:Notify('Vous avez enfilé la tenue de protection.', 'success')
    end
end)

--------------------------------------------------------------------------------
-- Notification informative lors de l'entrée conducteur sans tenue
--------------------------------------------------------------------------------
Citizen.CreateThread(function()
    local wasInVehicle = false
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        
        if IsPedInAnyVehicle(playerPed, false) then
            local vehicle = GetVehiclePedIsIn(playerPed, false)
            
            -- Si on vient d'entrer et qu'on est conducteur
            if not wasInVehicle and GetPedInVehicleSeat(vehicle, -1) == playerPed then
                local entModel = GetEntityModel(vehicle)
                local isMethVan = false
                
                -- Vérifier si c'est un véhicule de meth
                for modelName, settings in pairs(Settings.vehicles) do
                    if settings.enabled and GetHashKey(settings.model) == entModel then
                        isMethVan = true
                        break
                    end
                end
                
                -- Si c'est un véhicule de meth et qu'on a pas la tenue
                if isMethVan and not IsWearingRequiredClothing() then
                    -- Notification informative
                    exports.kq_link:Notify('Rappel : Vous devez porter la tenue Hazmat pour cuisiner à l\'arrière.', 'info')
                end
            end
            wasInVehicle = true
        else
            wasInVehicle = false
        end
        
        Citizen.Wait(sleep)
    end
end)
