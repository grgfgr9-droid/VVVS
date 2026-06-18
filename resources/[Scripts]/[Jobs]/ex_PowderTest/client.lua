ESX = exports['es_extended']:getSharedObject()

local notifEnvoyee = false

------------------------ Résultat

RegisterNetEvent('gunpowder:testResult')
AddEventHandler('gunpowder:testResult', function(isPositive)
    if not notifEnvoyee then
        if isPositive then
            Wait(1000)
            ESX.ShowNotification('Le test de poudre est ~r~POSITIF~s~.') 
        else
            Wait(1000)
            ESX.ShowNotification('Le test de poudre est ~g~NÉGATIF~s~.')
        end
    else 
        return
    end
end)

-------------------------- Enregistrement des tirs

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsPedShooting(PlayerPedId()) then
            TriggerServerEvent('gunpowder:recordShot')
        end
    end
end)
