local displayVoice = false
local displayRadio = false

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        local voiceVolume = NetworkGetPlayerLoudness(PlayerId())
        local isTalking = voiceVolume > 0
        local isUsingRadio = LocalPlayer.state.radioActive or false
        local shouldShowVoice = isTalking and not isUsingRadio
        
        if displayVoice ~= shouldShowVoice then
            displayVoice = shouldShowVoice
            SendNUIMessage({
                showVoice = displayVoice
            })
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        
        local isUsingRadio = LocalPlayer.state.radioActive == true
        
        if displayRadio ~= isUsingRadio then
            displayRadio = isUsingRadio
            SendNUIMessage({
                showRadio = displayRadio
            })
        end
    end
end)

RegisterNUICallback("hideVoice", function()
    displayVoice = false
end)

RegisterNUICallback("hideRadio", function()
    displayRadio = false
end)