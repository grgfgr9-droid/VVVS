ESX = exports['es_extended']:getSharedObject()

local vehiclesWithClamp = {}
local clampModel = "prop_clamp"

function LoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
end

RegisterNetEvent('qt_sabot:useSabot')
AddEventHandler('qt_sabot:useSabot', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
    
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité.")
        return
    end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    local pos = GetEntityCoords(vehicle)
    local heading = GetEntityHeading(vehicle)
    local model = GetEntityModel(vehicle)
    
    if vehiclesWithClamp[plate] then
        ESX.ShowNotification("~r~Ce véhicule a déjà un sabot.")
        return
    end
    
    LoadModel(clampModel)
    local boneIndex = GetEntityBoneIndexByName(vehicle, "wheel_lf")
    local obj = CreateObject(GetHashKey(clampModel), pos.x, pos.y, pos.z, true, true, false)
    AttachEntityToEntity(obj, vehicle, boneIndex, -0.1, 0.0, -0.2, 0.0, 0.0, -90.0, true, true, false, true, 1, true)
    
    FreezeEntityPosition(vehicle, true)
    vehiclesWithClamp[plate] = obj
    
    TriggerServerEvent('qt_sabot:storeClamp', plate, model, pos, heading)
    ESX.ShowNotification("~g~Sabot posé avec succès.")
end)

RegisterNetEvent('qt_sabot:useCleSabot')
AddEventHandler('qt_sabot:useCleSabot', function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
    
    if vehicle == 0 then
        ESX.ShowNotification("~r~Aucun véhicule à proximité.")
        return
    end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    
    if not vehiclesWithClamp[plate] then
        ESX.ShowNotification("~r~Ce véhicule n'a pas de sabot.")
        return
    end
    
    FreezeEntityPosition(vehicle, false)
    
    if DoesEntityExist(vehiclesWithClamp[plate]) then
        DeleteEntity(vehiclesWithClamp[plate])
    end
    
    vehiclesWithClamp[plate] = nil
    
    TriggerServerEvent('qt_sabot:removeClamp', plate)
    ESX.ShowNotification("~g~Sabot retiré avec succès.")
end)

AddEventHandler('onClientMapStart', function()
    TriggerServerEvent('qt_sabot:requestAllClamps')
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    TriggerServerEvent('qt_sabot:requestAllClamps')
end)

RegisterNetEvent('qt_sabot:applyClampOnSpawn')
AddEventHandler('qt_sabot:applyClampOnSpawn', function(vehicleData)
    local vehicle = GetClosestVehicle(vehicleData.posX, vehicleData.posY, vehicleData.posZ, 5.0, 0, 71)
    
    if vehicle ~= 0 then
        local plate = GetVehicleNumberPlateText(vehicle)
        
        if not vehiclesWithClamp[plate] then
            LoadModel(clampModel)
            local boneIndex = GetEntityBoneIndexByName(vehicle, "wheel_lf")
            local obj = CreateObject(GetHashKey(clampModel), vehicleData.posX, vehicleData.posY, vehicleData.posZ, true, true, false)
            AttachEntityToEntity(obj, vehicle, boneIndex, -0.1, 0.0, -0.2, 0.0, 0.0, -90.0, true, true, false, true, 1, true)
            FreezeEntityPosition(vehicle, true)
            vehiclesWithClamp[plate] = obj
        end
    end
end)

RegisterNetEvent('qt_sabot:forceRemoveProp')
AddEventHandler('qt_sabot:forceRemoveProp', function(plate)
    local vehicles = GetGamePool('CVehicle')
    for _, vehicle in ipairs(vehicles) do
        local vehiclePlate = GetVehicleNumberPlateText(vehicle)
        if vehiclePlate == plate then
            FreezeEntityPosition(vehicle, false)
            
            if vehiclesWithClamp[plate] and DoesEntityExist(vehiclesWithClamp[plate]) then
                DeleteEntity(vehiclesWithClamp[plate])
            else
                local boneIndex = GetEntityBoneIndexByName(vehicle, "wheel_lf")
                local bonePos = GetWorldPositionOfEntityBone(vehicle, boneIndex)
                local obj = GetClosestObjectOfType(bonePos, 5.0, GetHashKey(clampModel), false, false, false)
                
                if DoesEntityExist(obj) then
                    DeleteEntity(obj)
                end
            end
            
            vehiclesWithClamp[plate] = nil
            break
        end
    end
end)