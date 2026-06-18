-- BY LEE TA CHANG & IMPOSTEUR DISCORD.GG/CHINALEAK

local lastHeading = -1
local lastStreetName = ""
local compassEnabled = true
local streetNameEnabled = true

-- Toggle command: /boussole
RegisterCommand("boussole", function()
    compassEnabled = not compassEnabled
    if compassEnabled then
        SendNUIMessage({type = "showCompass"})
    else
        SendNUIMessage({type = "hideCompass"})
    end
end, false)

-- Toggle command: /rue
RegisterCommand("rue", function()
    streetNameEnabled = not streetNameEnabled
    if streetNameEnabled then
        SendNUIMessage({type = "showStreetName"})
    else
        SendNUIMessage({type = "hideStreetName"})
    end
end, false)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if compassEnabled then
            local camRot = GetGameplayCamRot(2)
            local heading = math.floor(360.0 - ((camRot.z + 360.0) % 360.0))
            
            if heading ~= lastHeading then
                SendNUIMessage({
                    type = "updateCompass",
                    heading = heading
                })
                lastHeading = heading
            end
        else
            Citizen.Wait(1000)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if streetNameEnabled then
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)
            
            local streetName = GetStreetNameFromHashKey(GetStreetNameAtCoord(pos.x, pos.y, pos.z))
            
            if streetName ~= lastStreetName then
                SendNUIMessage({
                    type = "updateStreetName",
                    streetName = streetName
                })
                lastStreetName = streetName
            end
        else
            Citizen.Wait(1000)
        end
    end
end)