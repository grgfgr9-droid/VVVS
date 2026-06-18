local camera = false
local photo = false
local fov = (Config.fov_max + Config.fov_min) * 0.5
local cameraprop = nil
local photoprop = nil
local doFlash = false
local takingPhoto = false
local playersdcard = {}
local selectedSDCardIndex = 1

RegisterNetEvent('nz:cam:client:GetPlayerItem', function(item)
    playersdcard = {} 
    
    for slot, itemData in pairs(item) do 
        if itemData.name == 'sdcard' then 
            table.insert(playersdcard, {slot = slot, item = itemData})
        end
    end 
    table.sort(playersdcard, function(a, b) 
        local slotA = tonumber(a.slot) or 0
        local slotB = tonumber(b.slot) or 0
        return slotA < slotB 
    end)
    
    if #playersdcard > 0 then
        selectedSDCardIndex = 1
    else
        selectedSDCardIndex = 1
    end
end)

local function LoadModel(model)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Citizen.Wait(10)
    end
    return hash
end

local function LoadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(10)
    end
end

local function GetStreetNames()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local streetName, crossingRoad = GetStreetNameAtCoord(playerCoords.x, playerCoords.y, playerCoords.z)
    local streetNameText = GetStreetNameFromHashKey(streetName)
    local crossingRoadText = ""

    if crossingRoad ~= 0 then
        crossingRoadText = GetStreetNameFromHashKey(crossingRoad)
    end

    if crossingRoadText ~= "" then
        return streetNameText .. " & " .. crossingRoadText
    else
        return streetNameText
    end
end

local function ChangeSDCard(direction)
    if #playersdcard == 0 then
        return
    end
    
    if direction == "left" then
        selectedSDCardIndex = selectedSDCardIndex - 1
        if selectedSDCardIndex < 1 then
            selectedSDCardIndex = #playersdcard
        end
    elseif direction == "right" then
        selectedSDCardIndex = selectedSDCardIndex + 1
        if selectedSDCardIndex > #playersdcard then
            selectedSDCardIndex = 1
        end
    end
end

local CameraScale = -1
local ScaleformLoaded = false

local function InitializeCameraScaleform()
    CameraScale = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    while not HasScaleformMovieLoaded(CameraScale) do
        Citizen.Wait(0)
    end
    ScaleformLoaded = true

    BeginScaleformMovieMethod(CameraScale, "CLEAR_ALL")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(2)
    PushScaleformMovieMethodParameterString("~INPUT_AIM~")
    PushScaleformMovieMethodParameterString("Ranger l'appareil")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(0)
    PushScaleformMovieMethodParameterString("~INPUT_ATTACK~")
    PushScaleformMovieMethodParameterString("Prendre une photo")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(1)
    PushScaleformMovieMethodParameterString("~INPUT_VEH_HEADLIGHT~")
    if doFlash then
        PushScaleformMovieMethodParameterString("Flash: ON")
    else
        PushScaleformMovieMethodParameterString("Flash: OFF")
    end
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(3)
    PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_PREV~")
    PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_NEXT~")
    PushScaleformMovieMethodParameterString("Zoom (x"..current_zoom..")")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(4)
    PushScaleformMovieMethodParameterString("~INPUT_MOVE_LEFT_ONLY~")
    PushScaleformMovieMethodParameterString("~INPUT_MOVE_RIGHT_ONLY~")
    if #playersdcard > 0 and selectedSDCardIndex <= #playersdcard then
        PushScaleformMovieMethodParameterString("Carte SD (Slot: " .. tostring(playersdcard[selectedSDCardIndex].slot) .. ")")
    else
        PushScaleformMovieMethodParameterString("Aucune carte SD")
    end
    EndScaleformMovieMethod()

    if takingPhoto then
        BeginScaleformMovieMethod(CameraScale, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(5)
        PushScaleformMovieMethodParameterString("")
        PushScaleformMovieMethodParameterString("📸 TRAITEMENT...")
        EndScaleformMovieMethod()
    end

    BeginScaleformMovieMethod(CameraScale, "DRAW_INSTRUCTIONAL_BUTTONS")
    ScaleformMovieMethodAddParamInt(0)
    EndScaleformMovieMethod()
end

local function RemoveCameraScaleform()
    if ScaleformLoaded then
        SetScaleformMovieAsNoLongerNeeded(CameraScale)
        CameraScale = -1
        ScaleformLoaded = false
    end
end

local function DrawInstructions()
    if not ScaleformLoaded then
        InitializeCameraScaleform()
    end
    DrawScaleformMovieFullscreen(CameraScale, 255, 255, 255, 255, 0)
end

local function HideHUDThisFrame()
    HideHelpTextThisFrame()
    HideHudAndRadarThisFrame()
    HideHudComponentThisFrame(1)
    HideHudComponentThisFrame(2)
    HideHudComponentThisFrame(3)
    HideHudComponentThisFrame(4)
    HideHudComponentThisFrame(6)
    HideHudComponentThisFrame(7)
    HideHudComponentThisFrame(8)
    HideHudComponentThisFrame(9)
    HideHudComponentThisFrame(13)
    HideHudComponentThisFrame(11)
    HideHudComponentThisFrame(12)
    HideHudComponentThisFrame(15)
    HideHudComponentThisFrame(18)
    HideHudComponentThisFrame(19)
end

local function CheckInputRotation(cam, zoomvalue)
    local rightAxisX = GetDisabledControlNormal(0, 220)
    local rightAxisY = GetDisabledControlNormal(0, 221)
    local rotation = GetCamRot(cam, 2)
    
    if rightAxisX ~= 0.0 or rightAxisY ~= 0.0 then
        local new_z = rotation.z + rightAxisX * -1.0 * (Config.speed_ud) * (zoomvalue + 0.1)
        local new_x = math.max(math.min(20.0, rotation.x + rightAxisY * -1.0 * (Config.speed_lr) * (zoomvalue + 0.1)), -89.5)
        SetCamRot(cam, new_x, 0.0, new_z, 2)
        
        if not IsPedSittingInAnyVehicle(PlayerPedId()) then
            SetEntityHeading(PlayerPedId(), new_z)
        end
    end
end

local function HandleZoom(cam)
    local lPed = PlayerPedId()
    
    if not IsPedSittingInAnyVehicle(lPed) then
        if IsControlJustPressed(0, 241) then  
            fov = math.max(fov - Config.zoomspeed, Config.fov_min)
        end
        if IsControlJustPressed(0, 242) then
            fov = math.min(fov + Config.zoomspeed, Config.fov_max)
        end
    else
        if IsControlJustPressed(0, 17) then 
            fov = math.max(fov - Config.zoomspeed, Config.fov_min)
        end
        if IsControlJustPressed(0, 16) then 
            fov = math.min(fov + Config.zoomspeed, Config.fov_max)
        end
    end
    
    local current_fov = GetCamFov(cam)
    if math.abs(fov - current_fov) < 0.1 then
        fov = current_fov
    end
    SetCamFov(cam, current_fov + (fov - current_fov) * 0.05)

    local zoom_range = Config.fov_max - Config.fov_min
    local current_zoom_percent = ((Config.fov_max - current_fov) / zoom_range) * 20
    current_zoom = math.floor(current_zoom_percent + 0.5)
    
    InitializeCameraScaleform()
end

local function FlashEffect()
    CreateThread(function()
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        
        PlaySoundFrontend(-1, "Camera_Shoot", "Phone_Soundset_Franklin", false)
        
        local lightEndTime = GetGameTimer() + 200
        while lightEndTime > GetGameTimer() do
            DrawLightWithRange(coords.x, coords.y, coords.z + 1.0, 255, 255, 255, 20.0, 8.0)
            Citizen.Wait(0)
        end
        
        local flashEndTime = GetGameTimer() + 120
        while flashEndTime > GetGameTimer() do
            DrawRect(0.5, 0.5, 1.0, 1.0, 255, 255, 255, 180)
            Citizen.Wait(0)
        end
    end)
end

local function TakeScreenshot(callback)
    takingPhoto = true
    
    exports['screenshot-basic']:requestScreenshotUpload(
        'https://api.fivemanage.com/api/image?apiKey='..Config.key, 
        'image', 
        function(data)
            takingPhoto = false 
            TriggerServerEvent('nz:cam:saveScreen', data, tostring(playersdcard[selectedSDCardIndex].slot), playersdcard[selectedSDCardIndex].metadata)
        end
    )
    
    PlaySoundFrontend(-1, "Camera_Shoot", "Phone_Soundset_Franklin", false)
end

function CameraLoop()
    local ped = PlayerPedId()
    
    LoadAnimDict("amb@world_human_paparazzi@male@base")
    TaskPlayAnim(ped, "amb@world_human_paparazzi@male@base", "base", 2.0, 2.0, -1, 1, 0, false, false, false)
    
    local coords = GetEntityCoords(ped)
    local cameraHash = LoadModel(Config.cameraModel)
    cameraprop = CreateObject(cameraHash, coords.x, coords.y, coords.z + 0.2, true, true, true)
    AttachEntityToEntity(cameraprop, ped, GetPedBoneIndex(ped, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(cameraHash)
    
    CreateThread(function()
        local lPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(lPed)
        
        Citizen.Wait(500)
        
        SetTimecycleModifier("default")
        SetTimecycleModifierStrength(0.3)
        
        local cam = CreateCam("DEFAULT_SCRIPTED_FLY_CAMERA", true)
        AttachCamToEntity(cam, lPed, 0.0, 1.0, 0.8, true)
        SetCamRot(cam, 0.0, 0.0, GetEntityHeading(lPed), 2)
        SetCamFov(cam, fov)
        RenderScriptCams(true, false, 0, true, false)
        
        local controlsToDisable = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 199, 200}
        
        while camera and not IsEntityDead(lPed) and (GetVehiclePedIsIn(lPed) == vehicle) do
            for _, control in ipairs(controlsToDisable) do
                DisableControlAction(0, control, true)
            end
            
            if IsControlJustPressed(0, 25) and not takingPhoto then
                camera = false
                PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                break
                
            elseif IsControlJustPressed(0, 24) and not takingPhoto then 
                if #playersdcard == 0 then
                    goto continue
                end
                
                if doFlash then
                    FlashEffect()
                    Citizen.Wait(150) 
                end
                
                TriggerServerEvent('nz:cam:camScreen', tostring(playersdcard[selectedSDCardIndex].slot)) 
                
            elseif IsControlJustPressed(0, 74) and not takingPhoto then 
                doFlash = not doFlash
                PlaySoundFrontend(-1, "TOGGLE_ON", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                InitializeCameraScaleform() 
                
            elseif IsControlJustPressed(0, 177) and not takingPhoto then 
                camera = false
                PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
                break
                
            elseif IsControlJustPressed(0, 174) and not takingPhoto then 
                ChangeSDCard("left")
                InitializeCameraScaleform() 
                
            elseif IsControlJustPressed(0, 175) and not takingPhoto then
                ChangeSDCard("right")
                InitializeCameraScaleform() 
            end
            
            ::continue::
            
            if not takingPhoto then
                local zoomvalue = (1.0 / (Config.fov_max - Config.fov_min)) * (fov - Config.fov_min)
                CheckInputRotation(cam, zoomvalue)
                HandleZoom(cam)
            end
            
            HideHUDThisFrame()
            DrawInstructions()
            
            Citizen.Wait(0)
        end
        
        camera = false
        takingPhoto = false
        doFlash = false
        RemoveCameraScaleform()
        ClearTimecycleModifier()
        fov = (Config.fov_max + Config.fov_min) * 0.5
        RenderScriptCams(false, false, 0, true, false)
        DestroyCam(cam, false)
        SetNightvision(false)
        SetSeethrough(false)
        ClearPedTasks(lPed)
        if cameraprop then 
            DeleteEntity(cameraprop) 
            cameraprop = nil
        end
    end)
end

RegisterNetEvent('camera:useCamera', function()
    if not camera and not takingPhoto then
        camera = true
        CameraLoop()
    else
        camera = false
        takingPhoto = false
        doFlash = false
        RemoveCameraScaleform()
        local playerPed = PlayerPedId()
        ClearPedTasks(playerPed)
        if cameraprop then 
            DeleteEntity(cameraprop) 
            cameraprop = nil
        end
    end

    TriggerServerEvent('nz:cam:server:GetPlayerItem')
end)

RegisterNetEvent('nz:cam:screen', function()
    TakeScreenshot(function(imageUrl) 
    end)
end)

exports('camera', function()
    TriggerEvent('camera:useCamera')
end)