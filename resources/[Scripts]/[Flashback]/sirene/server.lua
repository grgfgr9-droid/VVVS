local SirenState = {}

RegisterNetEvent("Sirene:Server:StopAllSound", function(vehicle)
    SirenState[vehicle] = nil --Empêche la surcharge de la table SireneState
    TriggerClientEvent("Sirene:StopAllSound", -1, vehicle)
end)

RegisterNetEvent('Sirene:changeSiren', function(vehicle, sirenSound)
    -- Ajouter une protection pour vérifier si le son demandé est parmis la liste dans le Config.SirensSound
    SirenState[vehicle] = sirenSound

    TriggerClientEvent("Sirene:PlaySirenSound", -1, vehicle, sirenSound)
end)

RegisterNetEvent("Sirene:ServerSyncSiren", function()
    local src = source

    TriggerClientEvent("Sirene:ClientSyncSiren", src, SirenState)
end)

--Supprimer tout les data du véhicle lors de sa suppression pour éviter tout desync/charges
AddEventHandler('entityRemoved', function(entity)
    local netId = NetworkGetNetworkIdFromEntity(entity)
    if SirenState[netId] then
        SirenState[netId] = nil
    end
end)