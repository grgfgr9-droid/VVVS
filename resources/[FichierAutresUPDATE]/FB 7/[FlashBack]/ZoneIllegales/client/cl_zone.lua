local zones, lastZone, captureTimer, capturing, capturePlayer = {}, nil, 0, false, nil
local playerGroupType = nil

function ReloadZonesClient()
    ESX.TriggerServerCallback('Exost:server:GetZones', function(result)
        zones = result
    end)
    ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end

Citizen.CreateThread(function()
    ReloadZonesClient()
    while true do
        Citizen.Wait(1000)
        local playerPed, playerCoords = PlayerPedId(), GetEntityCoords(PlayerPedId())
        local inZone = nil
        
        for _, zone in ipairs(zones) do
            if #(playerCoords - vector3(zone.x, zone.y, zone.z)) <= zone.radius then
                inZone = zone
                break
            end
        end
        
        if inZone and lastZone ~= inZone.name then
            if inZone.owned then
                ESX.ShowNotification("Vous êtes entré dans la zone: " .. inZone.name .. "\nAppartient à : " .. inZone.owned)
            elseif playerGroupType == 'Illégal' then
                ESX.ShowNotification("Vous êtes entré dans la zone: " .. inZone.name .. "\nAppartient à personne")
            end

            TriggerServerEvent('ex:log', 'Entrée dans la zone', 'Le joueur ' .. GetPlayerName(PlayerId()) .. ' est entré dans la zone: ' .. inZone.name .. '. Appartient à: ' .. (inZone.owned or 'personne'))
            lastZone = inZone.name
            if not inZone.owned and playerGroupType == 'Illégal' then
                captureTimer, capturing, capturePlayer = Config.CaptureTime, true, PlayerPedId()
            end
        elseif not inZone and lastZone then
            local leftZoneOwned = false
            for _, z in ipairs(zones) do
                if z.name == lastZone then
                    if z.owned then leftZoneOwned = true end
                    break
                end
            end

            if leftZoneOwned or playerGroupType == 'Illégal' then
                ESX.ShowNotification("Vous avez quitté la zone: " .. lastZone)
            end
            
            TriggerServerEvent('ex:log', 'Sortie de la zone', 'Le joueur ' .. GetPlayerName(PlayerId()) .. ' a quitté la zone: ' .. lastZone)
            lastZone, capturing = nil, false
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if capturing and captureTimer > 0 then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local inCaptureZone = false
            
            for _, zone in ipairs(zones) do
                if #(playerCoords - vector3(zone.x, zone.y, zone.z)) <= zone.radius then
                    inCaptureZone = true
                    break
                end
            end
            
            if inCaptureZone then
                captureTimer = captureTimer - 1
            else
                capturing = false
            end
        end
    end
end)



Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        if capturing and captureTimer > 0 and not IsEntityDead(playerPed) then
            sleep = 0
            DrawText3D(0.5, 0.95, "Capture en cours... Temps restant : ~b~" .. captureTimer .. "s", 0.7)
        elseif capturing and (captureTimer <= 0 or IsEntityDead(playerPed)) then
            sleep = 0
            capturing = false
            if captureTimer <= 0 then
                TriggerServerEvent('Exost:server:SaveCapturedZone', lastZone)
                TriggerServerEvent('ex:log', 'Zone capturée', 'Le joueur ' .. GetPlayerName(PlayerId()) .. ' a capturé la zone: ' .. lastZone)
            end
        end
        Citizen.Wait(sleep)
    end
end)

function DrawText3D(x, y, text, scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(1)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(300000)
        ReloadZonesClient()
    end
end)

RegisterNetEvent('Exost:client:ResetZone')
AddEventHandler('Exost:client:ResetZone', function()
    lastZone, captureTimer, capturing, capturePlayer = nil, 0, false, nil
    ReloadZonesClient()
end)

RegisterNetEvent('Exost:client:UpdateGroupInfo')
AddEventHandler('Exost:client:UpdateGroupInfo', function()
    ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end)
