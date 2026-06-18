
local playerPed = PlayerPedId()
local playerCoords = vector3(0, 0, 0)
local nearestCamDistance, nearestCamCoords
menuOpen = false
local files
local openRecordingsForCamId = nil
local pendingRecordingRequests = {}

local function updatePlayerCoords()
    playerCoords = GetEntityCoords(playerPed)
end

local function findNearestCam()
    nearestCamDistance = Config.Distance + 1
    nearestCamCoords = nil

    for _, cam in pairs(Config.Cams) do
        if cam.controlPoint then
            local camDistance = #(playerCoords - cam.controlPoint)
            if camDistance < nearestCamDistance then
                nearestCamDistance = camDistance
                nearestCamCoords = cam.controlPoint
            end
        end
    end
end

local function handleMarkerDisplay()
    if nearestCamDistance < Config.Distance and not menuOpen then
        DrawMarker(
            Config.Marker.settings.type, nearestCamCoords.x, nearestCamCoords.y, nearestCamCoords.z,
            0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
            Config.Marker.settings.scale, Config.Marker.settings.scale, Config.Marker.settings.scale,
            Config.Marker.settings.color.r, Config.Marker.settings.color.g, Config.Marker.settings.color.b, Config.Marker.settings.color.a,
            Config.Marker.settings.bobUpAndDown, Config.Marker.settings.faceCamera, false, false, false, false, false
        )

        local activationRadius = Config.ControlPointActivationRadius or Config.Marker.settings.scale or 1.5
        if nearestCamDistance < activationRadius then
            if not menuOpen then
                ShowHelpNotification(Locales.ShowHelpNotification)
            end
            if IsControlJustPressed(0, 38) then
                Citizen.CreateThread(function()
                    TriggerServerEvent('videoRecordingCameras:requestCamerasPermission')
                end)
                SendNUIMessage({action = "open"})
                SetNuiFocus(true, true)
                menuOpen = true
            end
        end
    end
end

Citizen.CreateThread(function()
    while true do
        playerPed = PlayerPedId()
        updatePlayerCoords()

        findNearestCam()
        handleMarkerDisplay()

        Citizen.Wait(nearestCamDistance < Config.Distance and not menuOpen and 0 or 2500)
    end
end)

function ShowHelpNotification(msg)
    AddTextEntry('helpNotify', msg)
    DisplayHelpTextThisFrame('helpNotify', false)
end

RegisterNUICallback('close', function()
    menuOpen = false
    SetNuiFocus(false, false)
end)

RegisterNUICallback('watchRecording', function(cam)
    local cam, video = table.unpack(cam)
    TriggerServerEvent('videoRecordingCameras:watchVideo', cam, video)
end)

RegisterNUICallback('deleteRecording', function(cam)
    local cam, video = table.unpack(cam)
    TriggerServerEvent('videoRecordingCameras:deleteVideo', cam, video)
end)

RegisterNetEvent('videoRecordingCameras:watchVideo:denied')
AddEventHandler('videoRecordingCameras:watchVideo:denied', function(message)
    local msg = message or 'Vous n\'avez pas le job pour regarder les caméras'
    -- ESX
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification(msg)
        return
    end
end)

local function startWatchCamera(id, returnToMenu)
    local ped = PlayerPedId()
    local oldCoords = GetEntityCoords(ped)
    local camCoords = nil
    local stop = false
    local reopenMenuAfterExit = (returnToMenu ~= false)

    Citizen.CreateThread(function()

        local function isEntityVisibleToCamera(camCoords, entity)
            local entityCoords = GetEntityCoords(entity)
            local success, screenX, screenY = GetScreenCoordFromWorldCoord(entityCoords.x, entityCoords.y, entityCoords.z)
            if not success then
                return false
            end

            local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, entityCoords.x, entityCoords.y, entityCoords.z, 17, PlayerPedId(), 0)
            local _, hit, _, _, entityHit = GetShapeTestResult(rayHandle)

            return hit and (entityHit == entity or entityHit == 0)
        end

        local rects = {}
        local activeRectsCount = 0

        local function round(num)
            return num + (2^52 + 2^51) - (2^52 + 2^51)
        end

        function DrawRectAroundPed(ped)
            if not rects[ped] and ped then
                rects[ped] = ped
                activeRectsCount = activeRectsCount + 1

                Citizen.CreateThread(function()
                    local breakLoop = false
                    while not stop and not breakLoop and rects[ped] do
                        local pedPos = GetEntityCoords(ped)

                        local onScreen, x, y = GetScreenCoordFromWorldCoord(pedPos.x, pedPos.y, pedPos.z)

                        if onScreen and isEntityVisibleToCamera(GetEntityCoords(PlayerPedId()), ped) then
                            local rectWidth = 0.025
                            local rectHeight = 0.05

                            if IsEntityAVehicle(ped) then
                                DrawRectOutline(x, y, rectWidth, rectHeight, 255, 0, 0, 255)
                                Draw2DText(x, y, 0.3, 255, 0, 0, 255, round(GetEntitySpeed(ped) * 3.6).."Km/h")
                                Draw2DText(x, y + 0.015, 0.3, 255, 0, 0, 255, GetVehicleNumberPlateText(ped))
                            else
                                if IsPedInAnyVehicle(ped, false) then
                                    rectWidth = rectWidth / 2
                                    rectHeight = rectHeight / 2

                                    local headPos = GetPedBoneCoords(ped, 12844, 0.0, 0.0, 0.0)
                                    onScreen, x, y = GetScreenCoordFromWorldCoord(headPos.x, headPos.y, headPos.z)
                                    DrawRectOutline(x, y, rectWidth, rectHeight, 0, 255, 0, 255)
                                    Draw2DText(x, y, 0.3, 0, 255, 0, 255, ped)
                                else
                                    DrawRectOutline(x, y, rectWidth / 2, rectHeight, 0, 0, 255, 255)
                                    Draw2DText(x, y, 0.3, 0, 0, 255, 255, ped)
                                end
                            end
                        else
                            rects[ped] = nil
                            activeRectsCount = activeRectsCount - 1
                        end

                        local sleep = activeRectsCount * 5
                        if sleep > 50 then
                            sleep = 35
                        end
                        Citizen.Wait(sleep)
                    end
                end)
            end
        end

        function DrawRectOutline(x, y, width, height, r, g, b, a)
            local thickness = 0.0015

            DrawRect(x, y - height / 2, width, thickness, r, g, b, a)
            DrawRect(x, y + height / 2, width, thickness, r, g, b, a)
            DrawRect(x - width / 2, y, thickness, height, r, g, b, a)
            DrawRect(x + width / 2, y, thickness, height, r, g, b, a)
        end

        function Draw2DText(x, y, scale, r, g, b, a, text)
            SetTextFont(0)
            SetTextProportional(1)
            SetTextScale(scale, scale)
            SetTextColour(r, g, b, a)
            SetTextEntry("STRING")
            AddTextComponentString(text)

            DrawText(x, y)
        end

        while true do
            while not camCoords do
                Citizen.Wait(100)
            end
            local peds = GetGamePool('CPed')
            local vehicles = GetGamePool('CVehicle')

            for k, vehicle in pairs(vehicles) do
                if isEntityVisibleToCamera(camCoords, vehicle) then
                    DrawRectAroundPed(vehicle, false)
                end
            end

            for k, ped in pairs(peds) do
                if isEntityVisibleToCamera(camCoords, ped) then
                    DrawRectAroundPed(ped, true)
                end
            end

            Citizen.Wait(2000)
        end
    end)

    local function setupCamera(camCoords, camHeading, fov)
        local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetTimecycleModifier("CAMERA_secuirity_FUZZ")
        SetTimecycleModifierStrength(0.2)
        SetCamCoord(cam, camCoords.x, camCoords.y, camCoords.z - 0.25)
        SetCamFov(cam, fov)
        SetCamRot(cam, -7.5, 0.0, camHeading, 2)
        RenderScriptCams(true, false, 0, true, true)
        DisplayHud(false)
        DisplayRadar(false)
        return cam
    end

    local function resetCamera(cam)
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(cam, false)
        SetTimecycleModifierStrength(0.0)
        DisplayHud(true)
        DisplayRadar(true)
    end

    for _, v in pairs(Config.Cams) do
        if v.id == id then
            camCoords = v.camCoords
            FreezeEntityPosition(ped, true)
            SetEntityCoords(ped, v.camCoords.x, v.camCoords.y, v.camCoords.z, 0.0, 0.0, 0.0, false)
            SetEntityAlpha(ped, 0.0, -1)

            local cam = setupCamera(v.camCoords, v.camHeading, v.maxFov / 1.7)
            local horizontal, vertical = 0, -7.5
            local fov = v.maxFov / 1.7
            local minFov, maxFov = v.minFov, v.maxFov
            local horizLimit     = (Config.CameraControls and Config.CameraControls.horizontalLimit) or 35.0
            local vertMax        = (Config.CameraControls and Config.CameraControls.verticalMax) or 10.0
            local vertMin        = (Config.CameraControls and Config.CameraControls.verticalMin) or -50.0
            local rotSpeedFactor = (Config.CameraControls and Config.CameraControls.rotationSpeedFactor) or 100.0
            local zoomStep       = (Config.CameraControls and Config.CameraControls.zoomStep) or 5.0
            menuOpen = false
            SetNuiFocus(false, false)

            while true do
                local step = fov / rotSpeedFactor
                if IsControlPressed(0, 34) then -- gauche
                    horizontal = math.min(horizLimit, horizontal + step)
                elseif IsControlPressed(0, 9) then -- droite
                    horizontal = math.max(-horizLimit, horizontal - step)
                end

                if IsControlPressed(0, 32) then -- haut
                    vertical = math.min(vertMax, vertical + step)
                elseif IsControlPressed(0, 8) then -- bas
                    vertical = math.max(vertMin, vertical - step)
                end

                if IsControlPressed(0, 17) then
                    fov = math.max(minFov, fov - zoomStep)
                elseif IsControlPressed(0, 16) then
                    fov = math.min(maxFov, fov + zoomStep)
                end

                SetCamRot(cam, vertical, 0.0, v.camHeading + horizontal)
                SetCamFov(cam, fov)
                DisableControlAction(0, 200, true)

                if IsControlJustPressed(0, 202) then
                    FreezeEntityPosition(ped, false)
                    SetEntityCoords(ped, oldCoords)
                    SetEntityAlpha(ped, 255, false)
                    SetTimecycleModifierStrength(0.0)

                    if reopenMenuAfterExit then
                        TriggerServerEvent('videoRecordingCameras:requestCamerasPermission')
                        menuOpen = true
                        SetNuiFocus(true, true)
                        SendNUIMessage({action = "open"})
                    else
                        menuOpen = false
                        SetNuiFocus(false, false)
                    end

                    DisableControlAction(0, 200, false)
                    stop = true
                    resetCamera()
                    break
                end
                
                Citizen.Wait(0)
            end
        end
    end
end

local pendingCameraRequests = {}

RegisterNUICallback('watchCam', function(id)
    local camId = id
    if type(camId) == 'table' then camId = camId[1] end
    if type(camId) == 'string' then camId = tonumber(camId) or camId end
    pendingCameraRequests[camId] = true
    TriggerServerEvent('videoRecordingCameras:authorizeCameraAccess', camId)
end)

RegisterNetEvent('videoRecordingCameras:WatchCameraDirect')
AddEventHandler('videoRecordingCameras:WatchCameraDirect', function(id)
    pendingCameraRequests[id] = false
    TriggerServerEvent('videoRecordingCameras:authorizeCameraAccess', id)
end)

RegisterNetEvent('videoRecordingCameras:WatchNearestCamera')
AddEventHandler('videoRecordingCameras:WatchNearestCamera', function(pos)
    local ped = PlayerPedId()
    local targetPos
    if type(pos) == 'table' and pos.x and pos.y and pos.z then
        targetPos = vector3(pos.x, pos.y, pos.z)
    else
        targetPos = GetEntityCoords(ped)
    end

    local closestId = nil
    local closestDist = 999999.0
    for _, cam in ipairs(Config.Cams or {}) do
        local dist = #(targetPos - cam.camCoords)
        if dist < closestDist then
            closestDist = dist
            closestId = cam.id
        end
    end

    if closestId then
        pendingCameraRequests[closestId] = false
        TriggerServerEvent('videoRecordingCameras:authorizeCameraAccess', closestId)
    else
        SendNUIMessage({action = "open"})
        SetNuiFocus(true, true)
        menuOpen = true
    end
end)

RegisterNetEvent('videoRecordingCameras:authorizeCameraAccessResult')
AddEventHandler('videoRecordingCameras:authorizeCameraAccessResult', function(camId, allowed, reason)
    if pendingRecordingRequests[camId] ~= nil then
        pendingRecordingRequests[camId] = nil
        if allowed then
            openRecordingsForCamId = camId
            SendNUIMessage({action = "prepareRecordings", cameraId = camId})
            Citizen.CreateThread(function()
                TriggerServerEvent('videoRecordingCameras:requestCamerasPermission')
            end)
            SendNUIMessage({action = "open"})
            SetNuiFocus(true, true)
            menuOpen = true
            return
        end
    end

    local reopen = pendingCameraRequests[camId]
    pendingCameraRequests[camId] = nil
    if allowed and reopen ~= nil then
        startWatchCamera(camId, reopen and true or false)
        return
    end

    local msg = reason or 'Vous n\'avez pas le job pour regarder les caméras'
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification(msg)
        return
    end
end)

local function openCamerasMenu()
    Citizen.CreateThread(function()
        TriggerServerEvent('videoRecordingCameras:requestCamerasPermission')
    end)
    SendNUIMessage({action = "open"})
    SetNuiFocus(true, true)
    menuOpen = true
end

local function openRecordingsMenu()
    Citizen.CreateThread(function()
        TriggerServerEvent('videoRecordingCameras:getVideoCacheFile')
    end)
    SendNUIMessage({action = "open"})
    SetNuiFocus(true, true)
    menuOpen = true
end

RegisterNetEvent('videoRecordingCameras:OpenCamerasMenu')
AddEventHandler('videoRecordingCameras:OpenCamerasMenu', function()
    openCamerasMenu()
end)

RegisterNetEvent('videoRecordingCameras:OpenRecordingsMenu')
AddEventHandler('videoRecordingCameras:OpenRecordingsMenu', function()
    openRecordingsMenu()
end)

function OpenCamerasMenu()
    openCamerasMenu()
end

function OpenRecordingsMenu()
    openRecordingsMenu()
end

RegisterCommand('camsmenu', function()
    OpenCamerasMenu()
end)

RegisterCommand('recordingsmenu', function()
    OpenRecordingsMenu()
end)

RegisterNetEvent('videoRecordingCameras:getVideoCacheFile')
AddEventHandler('videoRecordingCameras:getVideoCacheFile', function(files)
  files = files
  Citizen.Wait(500)
  SendNUIMessage({cameras = Config.Cams, videos = files, locales = {Locales.MenuHeader, Locales.MenuDescription}})
end)

RegisterNetEvent('videoRecordingCameras:requestCamerasPermission')
AddEventHandler('videoRecordingCameras:requestCamerasPermission', function(cameras)
    for k,v in pairs(cameras) do
        cameras[k].cameras.location = GetStreetNameFromHashKey(GetStreetNameAtCoord(cameras[k].cameras.coords.x, cameras[k].cameras.coords.y, cameras[k].cameras.coords.z))
    end
    Citizen.Wait(500)
    SendNUIMessage({cameras = cameras, locales = {Locales.MenuHeader, Locales.MenuDescription}})
    if openRecordingsForCamId then
        SendNUIMessage({action = "openRecordings", cameraId = openRecordingsForCamId})
        openRecordingsForCamId = nil
    end
end)

RegisterNetEvent('videoRecordingCameras:deleteVideo:done')
AddEventHandler('videoRecordingCameras:deleteVideo:done', function(success)
    Citizen.CreateThread(function()
        TriggerServerEvent('videoRecordingCameras:requestCamerasPermission')
    end)
end)

RegisterNetEvent('videoRecordingCameras:OpenRecordingsForCamera')
AddEventHandler('videoRecordingCameras:OpenRecordingsForCamera', function(id)
    pendingRecordingRequests[id] = true
    TriggerServerEvent('videoRecordingCameras:authorizeCameraAccess', id)
end)

RegisterNetEvent('videoRecordingCameras:OpenRecordingsForNearestCamera')
AddEventHandler('videoRecordingCameras:OpenRecordingsForNearestCamera', function(pos)
    local ped = PlayerPedId()
    local targetPos
    if type(pos) == 'table' and pos.x and pos.y and pos.z then
        targetPos = vector3(pos.x, pos.y, pos.z)
    else
        targetPos = GetEntityCoords(ped)
    end

    local closestId = nil
    local closestDist = 999999.0
    for _, cam in ipairs(Config.Cams or {}) do
        local dist = #(targetPos - cam.camCoords)
        if dist < closestDist then
            closestDist = dist
            closestId = cam.id
        end
    end

    if closestId then
        pendingRecordingRequests[closestId] = true
        TriggerServerEvent('videoRecordingCameras:authorizeCameraAccess', closestId)
    else
        Citizen.CreateThread(function()
            TriggerServerEvent('videoRecordingCameras:getVideoCacheFile')
        end)
        SendNUIMessage({action = "open"})
        SetNuiFocus(true, true)
        menuOpen = true
    end
end)