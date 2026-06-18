instructionalButtonsHandle = nil

function ButtonMessage(text)
    BeginTextCommandScaleformString("STRING")
    AddTextComponentScaleform(text)
    EndTextCommandScaleformString()
end

function Button(ControlButton)
    N_0xe83a3e3557a56640(ControlButton)
end

function setupScaleform(scaleform, instructionButtons)
    local scaleformHandle = RequestScaleformMovie(scaleform)
    while not HasScaleformMovieLoaded(scaleformHandle) do
        Citizen.Wait(0)
    end
    
    DrawScaleformMovieFullscreen(scaleformHandle, 255, 255, 255, 0, 0)
    
    PushScaleformMovieFunction(scaleformHandle, "CLEAR_ALL")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(scaleformHandle, "SET_CLEAR_SPACE")
    PushScaleformMovieFunctionParameterInt(200)
    PopScaleformMovieFunctionVoid()
    
    local slotIndex = 0
    
    for i, buttonData in ipairs(instructionButtons) do
        PushScaleformMovieFunction(scaleformHandle, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(slotIndex)
        
        Button(GetControlInstructionalButton(2, buttonData.controls[1], true))
        
        if #buttonData.controls > 1 then
            for j = #buttonData.controls, 2, -1 do
                local controlButton = GetControlInstructionalButton(2, buttonData.controls[j], true)
                N_0xe83a3e3557a56640(controlButton)
            end
        end
        
        ButtonMessage(buttonData.message)
        PopScaleformMovieFunctionVoid()
        
        slotIndex = slotIndex + 1
    end
    
    PushScaleformMovieFunction(scaleformHandle, "DRAW_INSTRUCTIONAL_BUTTONS")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(scaleformHandle, "SET_BACKGROUND_COLOUR")
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieFunctionParameterInt(80)
    PopScaleformMovieFunctionVoid()
    
    return scaleformHandle
end

function IsScaleformMovieLoaded(handle)
    return HasScaleformMovieLoaded(handle)
end

function ShowCameraInstructions()
    if not Config.Utils.Scaleforms.UseScaleForm then
        return
    end

    instructionalButtonsHandle = setupScaleform("instructional_buttons", Config.Utils.Scaleforms.scaleforms)

    if not IsScaleformMovieLoaded(instructionalButtonsHandle) then
        print("Erreur : Le scaleform n'a pas pu être chargé.")
        instructionalButtonsHandle = nil
        return
    end
end

function HideCameraInstructions()
    if instructionalButtonsHandle then
        SetScaleformMovieAsNoLongerNeeded(instructionalButtonsHandle)
        instructionalButtonsHandle = nil
    end
end

CreateThread(function()
    while true do
        if visible and Config.Utils.Scaleforms.UseScaleForm and instructionalButtonsHandle then
            if IsScaleformMovieLoaded(instructionalButtonsHandle) then
                DrawScaleformMovieFullscreen(instructionalButtonsHandle, 255, 255, 255, 255, 0)
            else
                print("Erreur : Le scaleform n'est pas chargé.")
                instructionalButtonsHandle = nil
            end
            Wait(0)
        else
            Wait(500)
        end
    end
end)