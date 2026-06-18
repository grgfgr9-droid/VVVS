local modeDeVoix = {}
local TempsZone = Config.RadiusTime
local zoneState = false
TriggerEvent("pma-voice:settingsCallback", function(voiceSettings)
modeDeVoix = voiceSettings.voiceModes
end)

AddEventHandler('pma-voice:setTalkingMode', function(mode)
    if Config.Notify then
        Config.notify("Votre type de voix a été changé en: " .. modeDeVoix[mode][2] .. ".")
    end
    if Config.Radius then
        zoneState = false
        Citizen.Wait(10)
        TempsZone = Config.RadiusTime
        zoneState = true
        Citizen.CreateThread(function()
            while TempsZone > 0 and zoneState do
                Citizen.Wait(0)
                TempsZone = TempsZone - 1
                Config.CreateZone(modeDeVoix[mode][1])
            end
            zoneState = false
        end)
    end
end)