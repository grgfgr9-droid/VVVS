ESX, QBCore = nil

if Config.Framework == "ESX" then
    ESX = exports["es_extended"]:getSharedObject()
elseif Config.Framework == "QBCore" then
    QBCore = exports["qb-core"]:GetCoreObject()
end

function showHelpNotification(text)
    -- appeler l'export ou déclencher l'événement pour afficher une notification
    if Config.Framework == "ESX" then
        ESX.ShowHelpNotification(text)
    elseif Config.Framework == "QBCore" then
        QBCore.Functions.Notify(text, "primary")
    end
end

function hideHelpNotification()
    -- appeler l'export ou déclencher l'événement pour cacher une notification
end

-- @param duration: Durée en secondes pour la barre de progression
-- @param text: Texte à afficher sur la barre de progression
function startProgress(duration, text)
    -- appeler l'export ou déclencher l'événement pour démarrer une barre de progression

    showProgress(text, duration)
end

function notify(text, type)
    -- appeler l'export ou déclencher l'événement pour afficher une notification

    if Config.Framework == "ESX" then
        ESX.ShowNotification(text)
    elseif Config.Framework == "QBCore" then
        QBCore.Functions.Notify(text, type)
    end
end

function addTarget(entity, name, mode)
    exports["ox_target"]:addLocalEntity(entity, {
        name = name,
        label = "Commencer le travail de train",
        distance = 2.5,
        onSelect = function(data)
            TriggerEvent("saltytrains:startJob", mode)
        end,
    })
end

function DrawMissionText(msg, time)
    ClearPrints()
    BeginTextCommandPrint('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandPrint(time, true)
end

function showProgress(text, duration)
    if not text or not duration then return end

    Citizen.CreateThread(function()
        for i = 0, duration do
            Citizen.Wait(1000)
            DrawMissionText(text .. " ~r~(" .. (duration - i) .. "s)~s~", 1000)
        end
    end)
end
