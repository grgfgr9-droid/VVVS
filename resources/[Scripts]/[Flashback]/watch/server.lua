-- /watch 
local activeWatchers = {}

function takeOptimizedScreenshot(targetPlayerId, callbackPlayerId, onDone)
    exports["screenshot-basic"]:requestClientScreenshot(targetPlayerId, {
        encoding = "jpg",
        quality = 0.3
    }, function(err, data)
        if not err and data then
            TriggerClientEvent("screenwatch:newScreenshot", callbackPlayerId, data)
        else
            -- Optionnel: journaliser l'erreur pour diagnostic; éviter de spam l'UI
            -- print(("[screenwatch] Échec capture pour %s -> %s: %s"):format(targetPlayerId, callbackPlayerId, tostring(err)))
        end
        if onDone then onDone() end
    end)
end

function startWatcherThread(callbackPlayerId, targetPlayerId)
    CreateThread(function()
        local inProgress = false
        while activeWatchers[callbackPlayerId] == targetPlayerId do
            if not inProgress then
                inProgress = true
                takeOptimizedScreenshot(targetPlayerId, callbackPlayerId, function()
                    inProgress = false
                end)
            end
            Wait(10)
        end
    end)
end


RegisterCommand("watch", function(source, args)
    local currentTarget = activeWatchers[source]
    if currentTarget then
        activeWatchers[source] = nil
        TriggerClientEvent("screenwatch:stopWatching", source)
        if #args < 1 then
            return
        end
        if currentTarget == tonumber(args[1]) then
            TriggerClientEvent("esx:showNotification", source, "~r~Suivi arrêté.", "#da1919")
            return
        end
    else
        if #args < 1 then
            TriggerClientEvent("esx:showNotification", source, "~r~USAGE : /watch [ID de session]", "#da1919")
            return
        end
    end

    local targetId = tonumber(args[1])
    if not targetId then
        TriggerClientEvent("esx:showNotification", source, "~r~ID de session invalide", "#da1919")
        return
    end

    local targetName = GetPlayerName(targetId)
    if not targetName then
        TriggerClientEvent("esx:showNotification", source, "~r~Joueur introuvable", "#da1919")
        return
    end

    activeWatchers[source] = targetId
    TriggerClientEvent("screenwatch:startWatching", source, targetId, targetName)
    startWatcherThread(source, targetId)
end)


AddEventHandler("playerDropped", function()
    local src = source
    activeWatchers[src] = nil
end)
