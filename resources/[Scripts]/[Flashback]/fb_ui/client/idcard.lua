local _CH_ESX_TYPE = Config._CH_VERSION_ESX

if _CH_ESX_TYPE == 'old' then
    ESX = nil

    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
elseif _CH_ESX_TYPE == 'new' then
    ESX = exports[Config._CH_NOM_FRAMEWORK]:getSharedObject()
end

exports('setIdCards', function(data)
    SendReactMessage('IdCard:setIdCards', data)
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= 'fb' then return end
    exports[GetCurrentResourceName()]:setIdCards({})
end)


local idcardDisplayed = false

RegisterNetEvent('_CH:_CH_OPEN_ID_CARD')
AddEventHandler('_CH:_CH_OPEN_ID_CARD', function(first, item)
    print("Event _CH:_CH_OPEN_ID_CARD reçu pour item : "..tostring(item.name))
    print("Metadata de l'item : "..json.encode(item.metadata))

    if Config._CH_CARTE[item.name] then
        ExecuteCommand('e idcardi')
        local firstname = item.metadata.firstname or "Inconnu"
        local lastname = item.metadata.lastname or "Inconnu"
        local dateofbirth = item.metadata.dateofbirth or "Inconnu"
        local sex = item.metadata.sex or "Inconnu"
        local height = item.metadata.height or "Inconnu"
        local imageurl = item.metadata.image_url or ""
        local fullName = firstname .. " " .. lastname

        local idCardData = {
            title = Config._CH_CARTE[item.name].title,
            subtitle = Config._CH_CARTE[item.name].subtitle,
            color = Config._CH_CARTE[item.name].color,
            name = fullName,
            signature = lastname,
            dob = dateofbirth,
            sex = sex,
            url = imageurl
        }

        if item.name == Config._CH_ITEM_CARTE_GRISE then
            idCardData.extraDataTitle = "PLAQUE"
            idCardData.extraData = item.metadata.extradata or "Inconnu"
            idCardData.carCard = "!0"
        end
        if itemname == "driver_license" then
            metaData = {
                firstname = xPlayer.get("firstName"),
                lastname = xPlayer.get("lastName"),
                dateofbirth = xPlayer.get("dateofbirth"),
                sex = xPlayer.get("sex"),
                height = xPlayer.get("height"),
                image_url = imageData.url
            }
        end
        if itemname == "card_hunter" then
            metaData = {
                firstname = xPlayer.get("firstName"),
                lastname = xPlayer.get("lastName"),
                dateofbirth = xPlayer.get("dateofbirth"),
                sex = xPlayer.get("sex"),
                height = xPlayer.get("height"),
                image_url = imageData.url
            }
        end
        if itemname == "ppa" then
            metaData = {
                firstname = xPlayer.get("firstName"),
                lastname = xPlayer.get("lastName"),
                dateofbirth = xPlayer.get("dateofbirth"),
                sex = xPlayer.get("sex"),
                height = xPlayer.get("height"),
                image_url = imageData.url
            }
        end

        TriggerServerEvent('_CH:_CH_SHOW_ID_CARD_NEARBY', idCardData)
        Wait(3000)
        ExecuteCommand("e c")
    else
        print("Pas de config trouvée pour cet item : "..tostring(item.name))
    end
end)

local cam = nil
local cameraActive = false
local photoTaken = false
local targetCoords = vector3(4.54, -664.56, 31.48)
local targetHeading = 181.84
local function SetCameraToFocusOnPlayer()
    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, targetCoords, false, false, false, true)
    SetEntityHeading(playerPed, targetHeading)
    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 3.1
    local camHeight = 0
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, camHeight)

    local playerCoords = GetEntityCoords(playerPed)
    SetCamCoord(cam, camCoords.x-0.1, camCoords.y, camCoords.z + 0.3)
    SetCamFov(cam, 45.0)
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
    SetEntityCoords(playerPed, -555.61, -603.11, 34.67, false, false, false, true)
    SetEntityHeading(playerPed, 0)
    cameraActive = false
    photoTaken = false
end

local function IlluminateEntity(entity, lightColor)
    local entityCoords = GetEntityCoords(entity)
    local forwardVector = GetEntityForwardVector(entity)
    local lightPos = entityCoords + forwardVector * 5.0

    DrawSpotLight(
        lightPos.x, lightPos.y, lightPos.z,
        forwardVector.x, -forwardVector.y, -forwardVector.z,
        lightColor.r, lightColor.g, lightColor.b,
        100.0,
        1.0,
        1.0,
        13.0,
        1.0
    )
end
local cameraActive = false
local draw = false

local _CH_CARTE_COORDS = Config._CH_CARTE_COORDS

Citizen.CreateThread(function()
    while true do
        local sleep = 500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isNearPoint = false
        local currentPoint = nil 
        local playerJob = nil
        
        for _, point in ipairs(_CH_CARTE_COORDS) do
            if #(playerCoords - point.coords) < 2.0 then
                    sleep = 10
                    isNearPoint = true
                    currentPoint = point
                    if not cameraActive then
                        ESX.ShowHelpNotification(point.notification)
                        if IsControlJustPressed(0, 51) then
                            ESX.PlayerData = ESX.GetPlayerData()
                            if ESX.PlayerData.job then
                                playerJob = ESX.PlayerData.job.name
                            end
                            if point.RequiredJob == nil or point.RequiredJob == playerJob then
                                SetCameraToFocusOnPlayer()
                                cameraActive = true
                            else
                                ESX.ShowNotification("Vous n'avez pas le métier requis.")
                            end
                        end
                    end
            end
        end
        

        if cameraActive and currentPoint then
            sleep = 5
            draw = true

            CreateThread(function()
                while draw do
                    DrawBox(
                        2.9374, -664.4868, 31.58,
                        6.157, -664.1793, 38.1418,
                        20, 20, 20, 255 
                    )
                    local lightColor = {r = 255, g = 255, b = 255}
                    local playerPed = PlayerPedId()
                    IlluminateEntity(playerPed, lightColor)
                    Wait(0)
                end
            end)

            local lightColor = {r = 255, g = 255, b = 255}
            ExecuteCommand("e crossarms5")
            IlluminateEntity(playerPed, lightColor)
            ESX.ShowHelpNotification("Veuillez patientez le temps de la photo")
            if IsControlJustPressed(0, 51) then
                local playerPedID = GetPlayerServerId(PlayerId())
                ExecuteCommand("e crossarms5")
                Wait(500)
                IlluminateEntity(playerPed, lightColor)
                draw = true
                local itemName = currentPoint.itemName
                TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, itemName)
                
                Wait(1000)
                draw = false
                ResetCameraAndPlayer()
              --  ExecuteCommand("emotecancel")
                SetEntityCoords(playerPed, currentPoint.coords.x, currentPoint.coords.y, currentPoint.coords.z, false, false, false, true)
                SetEntityHeading(playerPed, 0)
                cameraActive = false
            end
        end

        Wait(sleep)
    end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 2500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for _, point in ipairs(_CH_CARTE_COORDS) do
            local distance = #(playerCoords - point.coords)

            if distance <= 20.0 then
                sleep = 1
                DrawMarker(23, point.coords.x, point.coords.y, point.coords.z, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.75, 0.75, 0.75, 255, 255, 255, 100, false, true, 2, false, false, false, false)
            end
        end

        Citizen.Wait(sleep)
    end
end)

RegisterNetEvent('_CH:_CH_DISPLAY_ID_CARD')
AddEventHandler('_CH:_CH_DISPLAY_ID_CARD', function(idCardData)
    SendReactMessage('IdCard:setIdCards', {idCardData})
    Wait(5000)
    SendReactMessage('IdCard:setIdCards', {})
end)
