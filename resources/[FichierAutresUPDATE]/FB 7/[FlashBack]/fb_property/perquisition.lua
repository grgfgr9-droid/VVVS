-- Module: KSPerquisition
-- But: extraire la logique de perquisition pour réutilisation ailleurs dans le client

local ESX = exports["es_extended"]:getSharedObject()

KSPerquisition = KSPerquisition or {}
kenshibutton("🚔 Perquisitionner", {}, {
    onSelected = function()
        KSPerquisition.Execute(property, {
            onEnterProperty = function(prop)
                entrerDansPropriete(prop)
            end,
            onCloseMenu = function()
                TriggerEvent("ks_menuf1:destroy")
                menuIsOpen = false
            end
        })
    end
})
     
-- Joue l'animation de perquisition (bélier) pendant une durée donnée
-- Retour: nil (bloquant le temps de l'animation)
function KSPerquisition.PlayAnimation(durationMs)
    local playerPed = PlayerPedId()
    local dict = "missheistfbi3b_ig7"
    local anim = "lift_fibagent_loop"

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(10)
    end

    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
    Citizen.Wait(durationMs or 5000)
    ClearPedTasks(playerPed)
end

-- Exécute une perquisition pour une propriété
-- params:
--   property (table)  : doit contenir au minimum property.id
--   opts (table|nil)  : { onEnterProperty = function(property) end, onCloseMenu = function() end }
function KSPerquisition.Execute(property, opts)
    if not property or not property.id then
        print("[KSPerquisition] property invalide pour Execute")
        return
    end

    -- Jouer l'animation
    KSPerquisition.PlayAnimation(5000)

    -- Entrer dans la propriété si callback fourni
    if opts and type(opts.onEnterProperty) == "function" then
        opts.onEnterProperty(property)
    end

    -- Marquer la propriété comme perquisitionnée côté serveur
    TriggerServerEvent('ks:immo:markPropertyRaided', property.id)

    -- Notification au joueur
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Vous avez utilisé un bélier pour perquisitionner la propriété.")
    end

    -- Fermer le menu si callback fourni
    if opts and type(opts.onCloseMenu) == "function" then
        opts.onCloseMenu()
    end
end

-- Helper optionnel: déterminer si un joueur peut perquisitionner (en fonction du job & item)
-- Laisse la logique d'inventaire à l'appelant pour rester générique
function KSPerquisition.CanExecuteForPlayer(jobName, hasBelier)
    return (jobName == (Config and Config.PoliceJob or 'police')) and hasBelier == true
end


-- Exécuter une ouverture par explosion (C4)
-- params:
--   property (table): doit contenir property.id et property.coords {x,y,z}
--   opts (table|nil): { onStart = fn, onEnd = fn }
function KSPerquisition.ExecuteWithExplosion(property, opts)
    if not property or not property.id or not property.coords then
        print("[KSPerquisition] property invalide pour ExecuteWithExplosion")
        return
    end

    if opts and type(opts.onStart) == "function" then
        opts.onStart()
    end

    -- Animation de pose de charge
    local playerPed = PlayerPedId()
    local dict = "anim@heists@ornate_bank@thermal_charge"
    local anim = "thermal_charge"

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end

    TaskPlayAnim(playerPed, dict, anim, 8.0, -8.0, 3000, 49, 0, false, false, false)
    Wait(3000)

    -- Retirer l'item côté serveur
    TriggerServerEvent('ox_inventory:removeItem', 'bombepropriete', 1)

    -- Compte à rebours + explosion asynchrone
    Citizen.CreateThread(function()
        local countdown = 10
        while countdown > 0 do
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification("Explosion dans ~r~" .. countdown .. "~s~ secondes...")
            end
            Wait(1000)
            countdown = countdown - 1
        end

        AddExplosion(property.coords.x, property.coords.y, property.coords.z, 2, 1.0, true, false, 1.0)
        property.open = true
        TriggerServerEvent('ks:immo:updatePropertyState', property.id, true)

        if ESX and ESX.ShowNotification then
            ESX.ShowNotification("~g~La propriété a été ouverte après l'explosion.")
        end

        if opts and type(opts.onEnd) == "function" then
            opts.onEnd()
        end
    end)
end