local unlockVehicle = {}

local function fautLockLeVeh(vehicle)
    if not DoesEntityExist(vehicle) then
        return false
    end
    
    if IsEntityAMissionEntity(vehicle) then
        return false
    end
    
    if GetIsVehicleEngineRunning(vehicle) then
        return false
    end
    
    local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
    if unlockVehicle[vehicleNetId] then
        return false
    end
    
    return true
end 

function getLockVehicles()
    local lockVehicles = {}
    
    local vehicles = GetGamePool('CVehicle')
    
    for _, vehicle in ipairs(vehicles) do
        if fautLockLeVeh(vehicle) then
            local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
            
            SetVehicleDoorsLocked(vehicle, true and 2 or 0)
            SetVehicleEngineOn(vehicle, false, false, true)
            SetVehicleUndriveable(vehicle, true) 

            table.insert(lockVehicles, {
                netId = vehicleNetId,
                entity = vehicle,
                model = GetEntityModel(vehicle),
                coords = GetEntityCoords(vehicle)
            })
        end
    end
    
    return lockVehicles
end

local function unlockVeh(vehicle)
    if DoesEntityExist(vehicle) then
        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
        unlockVehicle[vehicleNetId] = true
    end
end

local function lockVeh(vehicle)
    if DoesEntityExist(vehicle) then
        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
        unlockVehicle[vehicleNetId] = nil
    end
end

Citizen.CreateThread(function()
    while true do  
        Citizen.Wait(250) 
        local lockVehicles = getLockVehicles()
        
        for _, vehicleData in ipairs(lockVehicles) do
            local vehicle = vehicleData.entity
            
            if GetVehicleDoorLockStatus(vehicle) < 2 then
                SetVehicleDoorsLocked(vehicle, 2) 
            end
        end
    end
end) 

local function LoadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(10)
    end
end

exports('useLockpick', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closestVehicle = nil
    local minDistance = 3.0 
    local closestDistance = minDistance
    local vehicles = GetGamePool('CVehicle')
    
    local dict = "mini@repair"
    local anim = "fixing_a_ped" 

    LoadAnimDict(dict)
    ExecuteCommand('crochete le véhicule')

    for _, vehicle in ipairs(vehicles) do
        if DoesEntityExist(vehicle) then
            local vehicleCoords = GetEntityCoords(vehicle)
            local distance = #(playerCoords - vehicleCoords)
            
            if distance < closestDistance then
                closestVehicle = vehicle
                closestDistance = distance
            end
        end
    end
    
    if closestVehicle and DoesEntityExist(closestVehicle) then
        local doorCoords = GetEntryPositionOfDoor(closestVehicle, 0)
        local distanceToDoor = #(playerCoords - doorCoords)
        
        if distanceToDoor <= 3.0 then
            TriggerServerEvent('nz:lockpick:removeItem')

            TaskPlayAnim(playerPed, dict, anim, 8.0, 8.0, -1, 1, 0, false, false, false)

            Wait(2000)

            StopAnimTask(playerPed, dict, anim, 1.0)
            SetVehicleDoorsLocked(closestVehicle, 1)
            unlockVeh(closestVehicle)
            PlayVehicleDoorOpenSound(closestVehicle, 0)
        end
    end
end)

local function GetEntryPositionOfDoor(vehicle, doorIndex)
    local doorBone = nil
    
    if doorIndex == 0 then doorBone = "door_dside_f" 
    elseif doorIndex == 1 then doorBone = "door_pside_f" 
    elseif doorIndex == 2 then doorBone = "door_dside_r" 
    elseif doorIndex == 3 then doorBone = "door_pside_r" 
    else return GetEntityCoords(vehicle) end
    
    local boneIndex = GetEntityBoneIndexByName(vehicle, doorBone)
    
    if boneIndex ~= -1 then
        return GetWorldPositionOfEntityBone(vehicle, boneIndex)
    else
        local vehicleCoords = GetEntityCoords(vehicle)
        local vehicleHeading = GetEntityHeading(vehicle)
        local forwardVector = GetEntityForwardVector(vehicle)
        local rightVector = vector3(-forwardVector.y, forwardVector.x, 0.0)
        
        if doorIndex == 0 then
            return vehicleCoords + (forwardVector * 0.5) - (rightVector * 1.0)
        end
        
        return vehicleCoords
    end
end 

local jackedVehicle = {}

RegisterNetEvent("nui:nz_lockpicking:complete", function() 

    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if DoesEntityExist(vehicle) then
        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
        local vehicleModel = GetEntityModel(vehicle)
        local modelName = GetDisplayNameFromVehicleModel(vehicleModel)
        local coords = GetEntityCoords(vehicle)
        
        SetVehicleEngineOn(vehicle, true, true, true)
        SetVehicleUndriveable(vehicle, false)

        jackedVehicle[vehicleNetId] = {
            entity = vehicle,
            model = vehicleModel,
            modelName = modelName,
            coords = coords,
            time = GetGameTimer(),
            plate = GetVehicleNumberPlateText(vehicle)
        } 
    end
    
    TriggerEvent('nui:nz_lockpicking:close')
end) 

RegisterNetEvent("nui:nz_lockpicking:failure", function() 
    TriggerEvent('nui:nz_lockpicking:close') 

    local coords = GetEntityCoords(PlayerPedId())
    exports['u_dispatch']:SendNotification('police', 'Vol de véhicule', 'Un vol de véhicule a été aperçu dans la zone', 'fas fa-bell', '#e74c3c', coords)

    local vehicle = GetVehiclePedIsIn(PlayerPedId())
    SetVehicleAlarm(vehicle, true)
end) 



local function isVehicleJacked(vehicle)
    if DoesEntityExist(vehicle) then
        local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
        return jackedVehicle[vehicleNetId] ~= nil
    end
    
    return false
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500) 
        
        local playerPed = PlayerPedId()

        if IsPedInAnyVehicle(playerPed, false) then
            local currentVehicle = GetVehiclePedIsIn(playerPed, false)
            
            if DoesEntityExist(currentVehicle) then
                local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                
                local isInLockVehicles = false
                local isInUnlockVehicles = false
                
                if not IsEntityAMissionEntity(currentVehicle) and 
                   not GetIsVehicleEngineRunning(currentVehicle) and
                   not unlockVehicle[vehicleNetId] then
                    isInLockVehicles = true
                end

                if unlockVehicle[vehicleNetId] then
                    isInUnlockVehicles = true
                end

                if (isInLockVehicles or isInUnlockVehicles) and not isVehicleJacked(currentVehicle) and IsControlPressed(0, 32)then
                    TriggerEvent('nui:nz_lockpicking:startLockpicking')
                end
            end
        end
    end
end)