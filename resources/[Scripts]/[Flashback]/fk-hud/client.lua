ESX = exports["es_extended"]:getSharedObject()

local hudVisible = true   -- contrôle du HUD (status / NUI)
local mapVisible = true   -- contrôle de la minimap
local playerLoaded = false -- bloque les effets tant que le perso n'est pas choisi

-- HUD de base
Citizen.CreateThread(function()
    TriggerEvent("esx_status:desactivar")
    while true do
        Citizen.Wait(200)
        local ped = PlayerPedId()
        local health = GetEntityHealth(ped)
        local armor = GetPedArmour(ped)
        local food, thirst = 0, 0

        TriggerEvent('esx_status:getStatus', 'hunger', function(status)
            food = status.val / 10000
        end)

        TriggerEvent('esx_status:getStatus', 'thirst', function(status)
            thirst = status.val / 10000
        end)

        if playerLoaded and (food <= Config.StatusForEffect or thirst <= Config.StatusForEffect) then
            TriggerEvent('startRedFilter', ped)
            ESX.ShowNotification('Vous avez faim/Soif')
        else
            TriggerEvent('stopRedFilter', ped)
        end

        -- ✅ NUI visible seulement si HUD actif
        if hudVisible then
            SendNUIMessage({
                stats = true,
                heal = health,
                armor = armor,
                thirst = thirst,
                food = food,
            });
        end
    end
end)

-- ✅ Commande pour activer/désactiver uniquement le HUD custom
RegisterCommand("togglehud", function()
    hudVisible = not hudVisible

    SendNUIMessage({
        update = true,
        opacity = hudVisible and 1 or 0
    })

    if hudVisible then
        ESX.ShowNotification("~g~HUD activé ✅")
    else
        ESX.ShowNotification("~r~HUD désactivé ❌")
    end
end, false)

-- ✅ Commande pour activer/désactiver uniquement la minimap
RegisterCommand("togglemap", function()
    mapVisible = not mapVisible

    if mapVisible then
        ESX.ShowNotification("~g~Minimap activée ✅")
    else
        ESX.ShowNotification("~r~Minimap désactivée ❌")
    end
end, false)

-- ✅ Gestion Radar uniquement (indépendant du HUD)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10)

        if mapVisible then
            local playerPed = PlayerPedId()
            if IsPedInAnyVehicle(playerPed, true) then
                DisplayRadar(true) -- en voiture
            else
                DisplayRadar(true) -- toujours affichée si activée
            end
        else
            DisplayRadar(false) -- map désactivée
        end
    end
end)

-- ✅ Effets écran
RegisterNetEvent('startRedFilter')
AddEventHandler('startRedFilter', function()
    StartScreenEffect(Config.ScreenEffect, 0, true)
end)

RegisterNetEvent('stopRedFilter')
AddEventHandler('stopRedFilter', function()
    StopScreenEffect(Config.ScreenEffect)
end)

-- Suivi du chargement du personnage (ESX / multicharacter)
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(_)
    playerLoaded = true
end)

RegisterNetEvent('esx:spawned')
AddEventHandler('esx:spawned', function(_)
    playerLoaded = true
end)

RegisterNetEvent('esx:onPlayerLogout')
AddEventHandler('esx:onPlayerLogout', function()
    playerLoaded = false
    TriggerEvent('stopRedFilter')
end)

local notificationsDisabled = false

-- Commande pour activer/désactiver toutes les notifications ESX
RegisterCommand("toggleNotifs", function()
    notificationsDisabled = not notificationsDisabled

    if notificationsDisabled then
        ESX.ShowNotification("~r~Toutes les notifications ESX désactivées ✅")
    else
        ESX.ShowNotification("~g~Notifications ESX réactivées ✅")
    end
end, false)

-- Intercepter les notifications classiques
RegisterNetEvent('esx:showNotification')
AddEventHandler('esx:showNotification', function(msg)
    if not notificationsDisabled then
        ESX.ShowNotification(msg)
    end
end)

-- Intercepter les notifications avancées
RegisterNetEvent('esx:showAdvancedNotification')
AddEventHandler('esx:showAdvancedNotification', function(title, subject, msg, icon, iconType)
    if not notificationsDisabled then
        ESX.ShowAdvancedNotification(title, subject, msg, icon, iconType)
    end
end)

-- Intercepter les notifications d'aide
RegisterNetEvent('esx:showHelpNotification')
AddEventHandler('esx:showHelpNotification', function(msg)
    if not notificationsDisabled then
        ESX.ShowHelpNotification(msg)
    end
end)

-- Redéfinir directement les fonctions ESX aussi (au cas où)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        if notificationsDisabled then
            ESX.ShowNotification = function(msg) end
            ESX.ShowAdvancedNotification = function(title, subject, msg, icon, iconType) end
            if ESX.ShowHelpNotification then
                ESX.ShowHelpNotification = function(msg) end
            end
        else
            ESX = exports["es_extended"]:getSharedObject()
        end
    end
end)

RegisterCommand("+toggleHudMap", function()
    hudVisible = not hudVisible
    mapVisible = not mapVisible

    -- HUD
    SendNUIMessage({
        update = true,
        opacity = hudVisible and 1 or 0
    })

    -- Minimap
    DisplayRadar(mapVisible)

    if hudVisible then
        ESX.ShowNotification("~g~HUD & Minimap activés ✅")
    else
        ESX.ShowNotification("~r~HUD & Minimap désactivés ❌")
    end
end, false)

-- Obligatoire pour RegisterKeyMapping (commande relâchée)
RegisterCommand("-toggleHudMap", function() end, false)

-- ➕ Création du vrai raccourci configuré dans les paramètres FiveM
RegisterKeyMapping(
    "+toggleHudMap",               -- doit commencer par + pour un bind
    "Afficher / Cacher HUD & Minimap", -- description dans le menu FiveM
    "keyboard",                    -- type
    "F9"                           -- touche par défaut
)
