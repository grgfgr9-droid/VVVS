ESX = exports['es_extended']:getSharedObject()

if Config.Marker then
    Citizen.CreateThread(function()
        local inZone = false -- variable pour savoir si le joueur est dans la zone

        while true do
            Citizen.Wait(0)
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local distance = #(playerCoords - Config.MarkerPos)

            if distance < 1.5 then
                if not inZone then
                    -- le joueur vient d'entrer dans la zone
                    ESX.ShowHelpNotification(Config.MarkerTextUI)
                    inZone = true
                end

                if IsControlJustReleased(0, 38) then 
                    local playerJob = ESX.GetPlayerData().job.name
                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                    local closestPlayerServerId = GetPlayerServerId(closestPlayer)

                    if Config.RestrictionPolice and playerJob ~= Config.PoliceJobName then
                        ESX.ShowNotification("Votre numéro de badge est ~r~invalide !")
                    elseif closestPlayer ~= -1 and closestDistance < 3.0 then
                        TriggerServerEvent('ex_digitalID:getRPInfo', closestPlayerServerId)
                    else
                        ESX.ShowNotification("Aucune personne à ~r~proximité.")
                    end
                end
            else
                inZone = false -- le joueur sort de la zone, la notification pourra de nouveau s'afficher
            end

            DrawMarker(
                Config.MarkerType, 
                Config.MarkerPos.x, Config.MarkerPos.y, Config.MarkerPos.z-1, 
                0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                Config.MarkerScale.x, Config.MarkerScale.y, Config.MarkerScale.z, 
                Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, Config.MarkerColor.a, 
                false, true, 2, false, nil, nil, false
            )
        end
    end)
end

if Config.Item then

    exports('digitalID', function(item)


        if Config.RestrictionPolice then
            if ESX.GetPlayerData().job.name == Config.PoliceJobName then
                local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                local closestPlayerServerId = GetPlayerServerId(closestPlayer)
                if closestPlayer ~= -1 and closestDistance < 3.0 then
                 TriggerServerEvent('ex_digitalID:getRPInfo', closestPlayerServerId)
                else
                    ESX.ShowNotification("Aucune personne à ~r~proximité.")
                end
            else
                ESX.ShowNotification("Votre numéro de badge est ~r~invalide !")
            end
        else 
            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
            local closestPlayerServerId = GetPlayerServerId(closestPlayer)
            if closestPlayer ~= -1 and closestDistance < 3.0 then
             TriggerServerEvent('ex_digitalID:getRPInfo', closestPlayerServerId)
            else
                ESX.ShowNotification("Aucune personne à ~r~proximité.")
            end
        end


    end)
    

end