-- ks_perquisition.lua
-- Module KSPerquisition intégré pour perquisition (bélier) et ouverture par explosion (C4)

KSPerquisition = KSPerquisition or {}

function KSPerquisition.PlayAnimation(durationMs)
    local playerPed = PlayerPedId()
    local dict = "missheistfbi3b_ig7"
    local anim = "lift_fibagent_loop"

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(50)
    end

    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
    Citizen.Wait(durationMs or 5000)
    ClearPedTasks(playerPed)
end

-- Ouvrir de force avec bélier et entrer
function KSPerquisition.Execute(property)
    if not property or not property.id then
        print("[KSPerquisition] property invalide pour Execute")
        return
    end

    KSPerquisition.PlayAnimation(5000)

    -- Retirer le bélier côté serveur
    TriggerServerEvent('ox_inventory:removeItem', 'belier', 1)

    -- Ouvrir la propriété côté serveur (set explicite)
    TriggerServerEvent('sn_Property:SetPropertyState', property.id, "1")
    ExecuteCommand('perquisition la propriete')
    -- Mettre à jour le contexte courant et entrer
    currentProperty = property
    local storageCoords = GetStorageCoords(property.type)
    if storageCoords then
        currentProperty.storage = storageCoords
    end

    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Vous avez utilisé un bélier pour perquisitionner la propriété.")
    end

    TriggerServerEvent('sn_Property:enterProperty', property.id)
end

-- Ouvrir par explosion (C4)
function KSPerquisition.ExecuteWithExplosion(property)
    if not property or not property.id or not (property.posX and property.posY and property.posZ) then
        print("[KSPerquisition] property invalide pour ExecuteWithExplosion")
        return
    end

    -- Animation de pose de charge
    local playerPed = PlayerPedId()
    local dict = "anim@heists@ornate_bank@thermal_charge"
    local anim = "thermal_charge"

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(50)
    end

    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, 3000, 49, 0, false, false, false)
    Citizen.Wait(5000)

    -- Retirer le C4
    TriggerServerEvent('ox_inventory:removeItem', 'bombepropriete', 1)

    -- Compte à rebours + explosion
    Citizen.CreateThread(function()
        local countdown = 10
        while countdown > 0 do
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification("Explosion dans ~r~" .. countdown .. "~s~ secondes...")
            end
            Citizen.Wait(3000)
            countdown = countdown - 1
        end

        AddExplosion(property.posX, property.posY, property.posZ, 2, 1.0, true, false, 1.0)
        TriggerServerEvent('sn_Property:SetPropertyState', property.id, "1")

        if ESX and ESX.ShowNotification then
            ESX.ShowNotification("~g~La propriété a été ouverte après l'explosion.")
        end
    end)
end