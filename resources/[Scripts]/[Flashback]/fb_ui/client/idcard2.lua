local cam = nil
local cameraActive = false
local photoTaken = false
local targetCoords = vector3(-8.5494, -669.2, -29.7)
local targetHeading = 272.125977
local _CH_ESX_TYPE = Config._CH_VERSION_ESX

if _CH_ESX_TYPE == 'old' then
    ESX = nil

    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
elseif _CH_ESX_TYPE == 'new' then
    ESX = exports[Config._CH_NOM_FRAMEWORK]:getSharedObject()
end

function SetCameraToFocusOnPlayer()
    local playerPed = PlayerPedId()

    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 10
    local camHeight = 0
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, camHeight)

    SetCamCoord(cam, targetCoords.x, targetCoords.y, targetCoords.z)
    SetCamRot(cam, 0.0, 0.0, targetHeading)
    SetCamFov(cam, 21.0)
    RenderScriptCams(true, false, 1500, true, true)
    SetCamActive(cam, true)
    FreezeEntityPosition(playerPed, true)
end

local function ResetCameraAndPlayer()
    if cam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        cam = nil
    end

    local playerPed = PlayerPedId()
    FreezeEntityPosition(playerPed, false)
    SetPlayerControl(PlayerId(), true, 0)
    cameraActive = false
    photoTaken = false
end

AddEventHandler('playerDropped', function()
    if cameraActive then
        ResetCameraAndPlayer()
    end
end)

RegisterNetEvent("_CH:_CH_CREATE_GREY_CARD")
AddEventHandler("_CH:_CH_CREATE_GREY_CARD", function(plate, ownerInfos, vehiclePropsOverride)
    local playerPed = PlayerPedId()
    local playerPedID = GetPlayerServerId(PlayerId())

    -- Attendre 2,5 secondes avant de vérifier si le joueur est dans un véhicule
    Citizen.Wait(2500)

    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if vehiclePropsOverride and type(vehiclePropsOverride) == 'table' then
        minimap = true
        Citizen.CreateThread(function()
            while minimap do
                DisplayRadar(false)
                DrawBox(
                    2.918506, -660.486389, -50.482962,
                    2.918506, -673.635132, 10.510971,
                    20, 20, 20, 255
                )
                Wait(1)
            end
        end)
        local playerCoords = GetEntityCoords(playerPed)
        local playerHeading = GetEntityHeading(playerPed)
        SetCameraToFocusOnPlayer()
        SetEntityCoords(playerPed, 1.883476, -668.893799, -35.338087)
        local playerCoords2 = vector3(1.883476, -668.893799, -30.338087)
        local playerHeading2 = 40.8346

        ESX.Game.SpawnVehicle(vehiclePropsOverride.model, playerCoords2, playerHeading2, function(spawnedVehicle)
            ESX.Game.SetVehicleProperties(spawnedVehicle, vehiclePropsOverride)
            SetVehicleNumberPlateText(spawnedVehicle, plate or vehiclePropsOverride.plate or 'TEMP')
            FreezeEntityPosition(spawnedVehicle, true)
            TriggerServerEvent('_CH:_CH_CAR_CARD_SCREENSHOT', playerPedID, plate or vehiclePropsOverride.plate or 'TEMP', ownerInfos)
            Wait(3000)
            DeleteEntity(spawnedVehicle)
            ResetCameraAndPlayer()
            SetEntityCoords(playerPed, playerCoords, false, false, false, true)
            SetEntityHeading(playerPed, playerHeading)
            DisplayRadar(true)
            minimap = false
        end)
    elseif vehicle and vehicle ~= 0 then
        minimap = true
        Citizen.CreateThread(function()
            while minimap do
                DisplayRadar(false)
                DrawBox(
                    2.918506, -660.486389, -50.482962,
                    2.918506, -673.635132, 10.510971,
                    20, 20, 20, 255
                )
                Wait(1)
            end
        end)
        local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
        local playerCoords = GetEntityCoords(playerPed)
        local playerHeading = GetEntityHeading(playerPed)
        SetCameraToFocusOnPlayer()
        SetEntityCoords(playerPed, 1.883476, -668.893799, -35.338087)
        local playerCoords2 = vector3(1.883476, -668.893799, -30.338087)
        local playerHeading2 = 40.8346

        ESX.Game.SpawnVehicle(vehicleProps.model, playerCoords2, playerHeading2, function(spawnedVehicle)
            ESX.Game.SetVehicleProperties(spawnedVehicle, vehicleProps)
            FreezeEntityPosition(spawnedVehicle, true)
            TriggerServerEvent('_CH:_CH_CAR_CARD_SCREENSHOT', playerPedID, vehicleProps.plate, ownerInfos)
            Wait(3000)
            DeleteEntity(spawnedVehicle)
            ResetCameraAndPlayer()
            SetEntityCoords(playerPed, playerCoords, false, false, false, true)
            TaskWarpPedIntoVehicle(playerPed, vehicle, 1)
            SetEntityHeading(playerPed, playerHeading)
            DisplayRadar(true)
            minimap = false
        end)
    else
        minimap = true
        Citizen.CreateThread(function()
            while minimap do
                DisplayRadar(false)
                DrawBox(
                    2.918506, -660.486389, -50.482962,
                    2.918506, -673.635132, 10.510971,
                    20, 20, 20, 255
                )
                Wait(1)
            end
        end)
        local playerCoords = GetEntityCoords(playerPed)
        local playerHeading = GetEntityHeading(playerPed)
        SetCameraToFocusOnPlayer()
        SetEntityCoords(playerPed, 1.883476, -668.893799, -35.338087)
        local playerCoords2 = vector3(1.883476, -668.893799, -30.338087)
        local playerHeading2 = 40.8346

        ESX.ShowNotification('~r~Plaque inconnue: capture annulée')
        ResetCameraAndPlayer()
    end
end)
