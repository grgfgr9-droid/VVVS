--[[
    Configuration Script
    Author: GunWare
]]

-- Configuration de base
config = {}

-- Définir le framework utilisé: "esx" ou "qbus"
config.framework = "esx"
-- Initialiser le framework choisi
if config.framework == "esx" then
    ESX = exports['es_extended']:getSharedObject()
elseif config.framework == "qbus" then
    QBCore = exports['qb-core']:GetCoreObject()
end

-- Configurations spécifiques au client (non serveur)
if not IsDuplicityVersion() then
    -- Configurations des animations par défaut
    config.client = {
        defaultAnimation = {
            dict = "timetable@tracy@sleep@",
            anim = "base",
        },
        animationSpawn = false,
        waitTimeForAnimation = 10000,  -- Temps d'attente pour l'animation ( animationSpawn = true ) 7000 (default)
        canCarryPed = true,  -- Activer ou désactiver la possibilité de porter un PNJ
        maxDistance = 500.0,  -- 500 mètres ou tu peux deplacer un joueur 
        RenderDistance = 10.0,  -- 100 mètres ou tu peux voir les joueurs
    }
    
    
    
    -- Fonction de notification d'aide (ESX)
    config.helpNotification = function(message)
        ESX.ShowHelpNotification(message)
    end

    -- Enregistrement d'un événement pour les notifications
    RegisterNetEvent("off:notif")
    AddEventHandler("off:notif", function(message)
        exports.ox_notify:addNotify(message)
    end)

    -- Fonction pour ajouter une cible locale (interagir avec un PNJ)
    function newTarget(entity)
        if config.client.canCarryPed then
            Citizen.CreateThread(function()
                while true do
                    Waitting = 1000
                    local playerPed = PlayerPedId()
                    local playerCoords = GetEntityCoords(playerPed)
                    local targetCoords = GetEntityCoords(entity)
                    local distance = #(playerCoords - targetCoords)
                    if distance < 2 and not carry and GetEntityAlpha(entity) == 255 then
                        Waitting = 0
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour porter l'individu ou ~INPUT_DETONATE~ pour retirer l'individu (staff)")
                    end
                    if distance < 2.0 and not carry and GetEntityAlpha(entity) == 255 then
                        if IsControlJustReleased(0, 38) then
                            local identifier = GetOfflinePlayerIdentifier(entity)
                            TriggerServerEvent('off:sync.carryPed', identifier) -- Synchronise l'événement avec le serveur
                        end
                        if IsControlJustReleased(0, 47) then
                            local identifier = GetOfflinePlayerIdentifier(entity)
                            TriggerServerEvent('off:sync.stopDraw', identifier,true) -- Synchronise l'événement avec le serveur
                        end
                    end
                    Citizen.Wait(Waitting)
                end
            end)
        end
    end
end
