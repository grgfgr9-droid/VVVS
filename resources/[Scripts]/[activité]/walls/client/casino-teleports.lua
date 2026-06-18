local insideTeleportUp = false
local insideTeleportDown = false

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

-- RageUI Menus
RMenu.Add('casino', 'elevator_up', RageUI.CreateMenu("Ascenseur", "Monter"))
RMenu.Add('casino', 'elevator_down', RageUI.CreateMenu("Ascenseur", "Descendre"))


CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- Elevator Up
        RageUI.IsVisible(RMenu:Get('casino', 'elevator_up'), function()
            RageUI.Button("Accès au Toit", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                     TriggerEvent("doj:casinoTeleports", 1)
                     RageUI.CloseAll()
                end
            })
        end, function() end)
        
        -- Elevator Down
        RageUI.IsVisible(RMenu:Get('casino', 'elevator_down'), function()
            RageUI.Button("Hall Principal", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                     TriggerEvent("doj:casinoTeleports", 2)
                     RageUI.CloseAll()
                end
            })
        end, function() end)
    end
end)


CreateThread(function()
    local TeleportUpZone = CircleZone:Create(vector3(930.251, 34.324, 81.089), 1.5, {
        name="TeleportUp",
        heading=328.0,
        debugPoly=false,
        useZ=true,
    })
    
    TeleportUpZone:onPlayerInOut(function(isPointInside)
        insideTeleportUp = isPointInside
        if not isPointInside then
            RageUI.CloseAll()
            ESX.ShowHelpNotification("")
        end
    end)
    
    local TeleportDownZone = CircleZone:Create(vector3(964.737, 58.743, 112.553), 1.5, {
        name="TeleportDown",
        heading=328.0,
        debugPoly=false,
        useZ=true,
    })
    
    TeleportDownZone:onPlayerInOut(function(isPointInside)
        insideTeleportDown = isPointInside
        if not isPointInside then
            RageUI.CloseAll()
            ESX.ShowHelpNotification("")
        end
    end)
    
    while true do
        Wait(0)
        if insideTeleportUp then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour utiliser l'Ascenseur")
            if IsControlJustReleased(0, 38) then
                 ESX.TriggerServerCallback('doj:server:HasCasinoMembership', function(HasItem)
                    if HasItem then
                        TriggerEvent("doj:casinoTeleportUp")
                    else
                        ESX.ShowNotification("Vous n'êtes pas membre ! Veuillez vous présenter à la réception.")
                    end
                 end)
            end
        elseif insideTeleportDown then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour utiliser l'Ascenseur")
            if IsControlJustReleased(0, 38) then
                TriggerEvent("doj:casinoTeleportDown")
            end
        else
            Wait(500)
        end
    end
end)

RegisterNetEvent('doj:casinoTeleports', function(args)
    local args = tonumber(args)
    local ped = PlayerPedId()
    DoScreenFadeOut(500)
    Wait(500)
    if args == 1 then 
        SetEntityCoords(ped, 965.0619, 58.51287, 112.553, false, false, false, true)
    else
        SetEntityCoords(ped, 930.0716, 33.86854, 81.09772, false, false, false, true)
    end
    Wait(500)
    DoScreenFadeIn(500)
end)

RegisterNetEvent('doj:casinoTeleportUp', function()
    RageUI.Visible(RMenu:Get('casino', 'elevator_up'), true)
end)

RegisterNetEvent('doj:casinoTeleportDown', function()
    RageUI.Visible(RMenu:Get('casino', 'elevator_down'), true)
end)
