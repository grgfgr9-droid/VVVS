ESX = exports["es_extended"]:getSharedObject()

local sin, cos, rad = math.sin, math.cos, math.rad
local vector3 = vector3
local SetCamCoord = SetCamCoord
local SetCamRot = SetCamRot
local GetCamCoord = GetCamCoord
local IsControlPressed = IsControlPressed
local IsControlJustPressed = IsControlJustPressed
local GetControlNormal = GetControlNormal
local Wait = Wait
local DisableControlAction = DisableControlAction

local inCamera = false
local currentFov = 90.0
local speed = FreeCam.DefaultSpeed
local MaxDistance = FreeCam.DefaultMaxDistance
local showInstructions = true
local cachedScaleform = nil
local camera
local originalPedCoords
local originalPedHeading
local startPosition

local moveVectors = {
    [172] = function(sinZ, cosZ) return vector3(-sinZ * speed, cosZ * speed, 0.0) end,
    [173] = function(sinZ, cosZ) return vector3(sinZ * speed, -cosZ * speed, 0.0) end,
    [175] = function(sinZ, cosZ) return vector3(cosZ * speed, sinZ * speed, 0.0) end,
    [174] = function(sinZ, cosZ) return vector3(-cosZ * speed, -sinZ * speed, 0.0) end,
    [22] = function() return vector3(0.0, 0.0, speed) end,
    [209] = function() return vector3(0.0, 0.0, -speed) end
}

local function manageZoomInput()
    if not (IsControlJustPressed(0, 14) or IsControlJustPressed(0, 15)) then return end
    
    local zoomInput = IsControlJustPressed(0, 14) and 1 or -1
    FreeCam.Fovs.TargetFov = math.max(FreeCam.Fovs.MinFov, 
                                     math.min(FreeCam.Fovs.MaxFov, 
                                     FreeCam.Fovs.TargetFov + (zoomInput * FreeCam.Fovs.ZoomSpeed)))
    
    if math.abs(currentFov - FreeCam.Fovs.TargetFov) > 0.01 then
        currentFov = currentFov + (FreeCam.Fovs.TargetFov - currentFov) * FreeCam.Fovs.ZoomSmoothness
        SetCamFov(camera, currentFov)
    end
end

local function manageMovementInput(rotZ)
    local camCoord = GetCamCoord(camera)
    
    if IsControlPressed(0, 46) then
        local newSpeed = tonumber(exports["fb_ui"]:ShowInput('Vitesse (10 max)', false, 2, "number") or FreeCam.DefaultSpeed) / 10
        -- local newSpeed = tonumber(exports["input"]:ShowSync('Vitesse (10 max)', false, 2, "number") or FreeCam.DefaultSpeed) / 10
        speed = math.min(newSpeed, 1.0)
        return camCoord
    end

    local sinZ, cosZ = sin(rad(rotZ)), cos(rad(rotZ))
    local newPos = camCoord
    local moved = false

    for control, vectorFunc in pairs(moveVectors) do
        if IsControlPressed(0, control) then
            newPos = newPos + vectorFunc(sinZ, cosZ)
            moved = true
        end
    end

    if moved and #(newPos - startPosition) <= MaxDistance then
        return newPos
    end
    return camCoord
end

local function createInstructionalScaleform()
    local scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    while not HasScaleformMovieLoaded(scaleform) do Wait(0) end
    
    BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
    EndScaleformMovieMethod()
    
    for i, instruction in ipairs(FreeCam.InstructionsButtons) do
        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(i - 1)
        ScaleformMovieMethodAddParamPlayerNameString(instruction.button)
        ScaleformMovieMethodAddParamPlayerNameString(instruction.text)
        EndScaleformMovieMethod()
    end
    
    BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    EndScaleformMovieMethod()
    
    return scaleform
end

RegisterNetEvent('freecam:toggleCamera')
AddEventHandler('freecam:toggleCamera', function()
    if inCamera then
        inCamera = false
        DisplayRadar(true)
        if cachedScaleform then
            SetScaleformMovieAsNoLongerNeeded(cachedScaleform)
            cachedScaleform = nil
        end
        return
    end

    inCamera = true
    DisplayRadar(false)
    
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    originalPedCoords = coords
    originalPedHeading = GetEntityHeading(playerPed)
    startPosition = coords
    
    if not cachedScaleform then
        cachedScaleform = createInstructionalScaleform()
    end
    
    FreezeEntityPosition(playerPed, true)
    SetEntityCoordsNoOffset(playerPed, coords.x, coords.y, coords.z, true, true, true)
    
    camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(camera, coords.x, coords.y, coords.z + 1.0)
    SetCamRot(camera, 0.0, 0.0, originalPedHeading, 2)
    SetCamFov(camera, currentFov)
    SetCamActive(camera, true)
    RenderScriptCams(true, false, 0, true, true)
    
    local rotX, rotZ = 0.0, originalPedHeading
    local disabledControls = {30,31,32,33,34,35,36,21,44,140,141,142,24,257,263,45}

    Citizen.CreateThread(function()
        while inCamera do
            Wait(0)
            
            rotX = math.max(-89.0, math.min(89.0, rotX - (GetControlNormal(0, 2) * FreeCam.MouseSensitivity)))
            rotZ = rotZ - (GetControlNormal(0, 1) * FreeCam.MouseSensitivity)
            
            SetCamRot(camera, rotX, 0.0, rotZ, 2)
            SetCamCoord(camera, manageMovementInput(rotZ))
            manageZoomInput()

            if IsControlJustPressed(0, 177) then 
                inCamera = false
                break 
            end
        end
        
        DisplayRadar(true)
        SetCamActive(camera, false)
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(camera, true)
        EnableAllControlActions(0)
        FreezeEntityPosition(playerPed, false)
        if cachedScaleform then
            SetScaleformMovieAsNoLongerNeeded(cachedScaleform)
            cachedScaleform = nil
        end
    end)

    Citizen.CreateThread(function()
        local isScaleformVisible = showInstructions
        local wasScaleformVisible = isScaleformVisible
        
        while inCamera do
            Wait(0)
            
            if IsControlJustPressed(0, 74) then
                showInstructions = not showInstructions
            end
                
            isScaleformVisible = showInstructions
            
            if isScaleformVisible ~= wasScaleformVisible then
                if isScaleformVisible then
                    if not cachedScaleform then
                        cachedScaleform = createInstructionalScaleform()
                    end
                end
                wasScaleformVisible = isScaleformVisible
            end
            
            if isScaleformVisible and cachedScaleform then
                DrawScaleformMovieFullscreen(cachedScaleform, 255, 255, 255, 255, 0)
            end
        end
    end)

    Citizen.CreateThread(function()
        while inCamera do
            Wait(50)
            
            if showInstructions then
                ESX.ShowHelpNotification(("Vitesse: %.2f"):format(speed))
            else
                DisplayRadar(false)
                HideHudAndRadarThisFrame()
            end
            
            SetEntityCoordsNoOffset(playerPed, originalPedCoords.x, originalPedCoords.y, originalPedCoords.z, true, true, true)
            SetEntityHeading(playerPed, originalPedHeading)
            
            if FreeCam.DisableAllMovement then
                for _, control in ipairs(disabledControls) do 
                    DisableControlAction(0, control, true) 
                end
            end
        end
    end)
end)
