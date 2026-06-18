ESX = exports["es_extended"]:getSharedObject()
local smallPlayer = nil
local largePlayer = nil

-- Gestion robuste des données joueur
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setGroup')
AddEventHandler('esx:setGroup', function(group, lastGroup)
	ESX.PlayerData.group = group
end)

-- Fonction pour extraire l'ID YouTube de l'URL
local function GetYoutubeID(url)
    if not url then return nil end
    local videoId = url:match("v=([%w-_]+)")
    if not videoId then
        videoId = url:match("youtu.be/([%w-_]+)")
    end
    return videoId
end

RegisterNetEvent('youtube:playVideo')
AddEventHandler('youtube:playVideo', function(url, mode, volume, coords)
    -- Logic de Zone : Si des coordonnées sont fournies, on vérifie la distance
    if coords then
        local myCoords = GetEntityCoords(PlayerPedId())
        if #(myCoords - coords) > 40.0 then -- Rayon de 40 mètres
            return
        end
    end

    if mode == 'stop' then
        if smallPlayer or largePlayer then
            SetNuiFocus(false, false)
            SendNUIMessage({
                type = "destroyAll"
            })
            smallPlayer = nil
            largePlayer = nil
            TriggerEvent("chat:addMessage", {
                color = {0, 255, 0},
                args = {"Système", "Vidéo arrêtée avec succès"}
            })
        end
        return
    end

    local videoId = GetYoutubeID(url)
    if not videoId then return end

    -- Appliquer le volume
    SendNUIMessage({
        type = "volume",
        volume = volume or 100
    })

    if mode == 'small' then
        if smallPlayer then
            SetNuiFocus(false, false)
            SendNUIMessage({ type = "destroySmall" })
        end
        SendNUIMessage({ type = "playSmall", videoId = videoId })
        smallPlayer = true

    elseif mode == 'large' then
        if largePlayer then
            SetNuiFocus(false, false)
            SendNUIMessage({ type = "destroyLarge" })
        end
        SetNuiFocus(true, true)
        SendNUIMessage({ type = "playLarge", videoId = videoId })
        largePlayer = true
    end
end)

RegisterCommand("volume", function(source, args)
    if #args < 1 then
        TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Utilisation: /volume [0-100]"} })
        return
    end

    local vol = tonumber(args[1])
    if vol and vol >= 0 and vol <= 100 then
        SendNUIMessage({ type = "volume", volume = vol })
        TriggerEvent("chat:addMessage", { color = {0, 255, 0}, args = {"Système", "Volume réglé à " .. vol .. "%"} })
    else
        TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Le volume doit être entre 0 et 100"} })
    end
end)

-- Helpers pour le Menu
local function AskScope(url, size, vol)
    exports['fb_ui']:displayPrompt("YouTube Player", "Qui peut voir la vidéo ?", false, {
        { 
            text = "Tout le monde", 
            style = { color = "red", active = true, icon = "info" }, 
            cb = function() 
                TriggerServerEvent('youtube:syncVideo', url, size, vol, nil)
            end 
        },
        { 
            text = "Zone (Proche)", 
            style = { color = "green", active = true, icon = "info" }, 
            cb = function() 
                local coords = GetEntityCoords(PlayerPedId())
                TriggerServerEvent('youtube:syncVideo', url, size, vol, coords)
            end 
        }
    })
end

local function AskVolume(url, size)
    exports['fb_ui']:displayPrompt("YouTube Player", "Choisissez le volume", false, {
        { text = "25%", style = { color = "blue", active = true }, cb = function() 
            CreateThread(function() AskScope(url, size, 25) end)
        end },
        { text = "50%", style = { color = "blue", active = true }, cb = function() 
            CreateThread(function() AskScope(url, size, 50) end)
        end },
        { text = "75%", style = { color = "blue", active = true }, cb = function() 
            CreateThread(function() AskScope(url, size, 75) end)
        end },
        { text = "100%", style = { color = "blue", active = true }, cb = function() 
            CreateThread(function() AskScope(url, size, 100) end)
        end },
    })
end

local function AskSize(url)
    exports['fb_ui']:displayPrompt("YouTube Player", "Choisissez la taille", false, {
        { 
            text = "Petit", 
            style = { color = "blue", active = true, icon = "info" }, 
            cb = function() 
                CreateThread(function() AskVolume(url, 'small') end)
            end 
        },
        { 
            text = "Grand", 
            style = { color = "blue", active = true, icon = "info" }, 
            cb = function() 
                CreateThread(function() AskVolume(url, 'large') end)
            end 
        }
    })
end

-- Configuration des Zones
local ConfigZones = {
    {
        coords = vector3(-1111.58, -829.9, 33.28), -- Exemple: Place des cubes / Parking central
        radius = 5.0,
        label = "Appuyez sur ~INPUT_CONTEXT~ pour gérer la Vidéo"
    },
    -- Ajoutez d'autres zones ici
}

-- Thread de gestion des Zones
CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for _, zone in pairs(ConfigZones) do
            local dist = #(playerCoords - zone.coords)

            if dist < zone.radius then
                wait = 0
                ESX.ShowHelpNotification(zone.label)

                if IsControlJustReleased(0, 38) then -- Touche E
                    ESX.TriggerServerCallback('youtube:checkPerms', function(hasPerms)
                        if hasPerms then
                            exports['fb_ui']:displayPrompt("YouTube Player", "Gestion Vidéo", false, {
                                {
                                    text = "Lancer une vidéo",
                                    style = { color = "green", active = true, icon = "play" },
                                    cb = function()
                                        CreateThread(function()
                                            local url = exports['fb_ui']:ShowInput("Entrez l'URL YouTube", false, 255, "text", "")
                                            if url and url ~= "" then
                                                AskSize(url)
                                            end
                                        end)
                                    end
                                },
                                {
                                    text = "Arrêter la vidéo",
                                    style = { color = "red", active = true, icon = "stop" },
                                    cb = function()
                                        TriggerServerEvent('youtube:syncVideo', nil, 'stop', nil, nil)
                                    end
                                }
                            })
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas la permission.")
                        end
                    end)
                end
            end
        end
        Wait(wait)
    end
end)

RegisterCommand("ytmenu", function(source, args)
    if #args < 1 then
        TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Utilisation: /ytmenu [url]"} })
        return
    end

    ESX.TriggerServerCallback('youtube:checkPerms', function(hasPerms)
        if hasPerms then
            local url = args[1]
            AskSize(url)
        else
            TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Permissions insuffisantes (Vérifiées par le serveur)."} })
        end
    end)
end)

-- Commandes existantes
RegisterCommand("playsmall", function(source, args)
    local group = ESX.GetPlayerData().group
    if group == 'admin' or group == 'superadmin' then
        if #args < 1 then
            TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Utilisation: /playsmall [url youtube]"} })
            return
        end
        TriggerServerEvent('youtube:syncVideo', args[1], 'small')
    else
        TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Vous n'avez pas la permission"} })
    end
end)

RegisterCommand("playlarge", function(source, args)
    local group = ESX.GetPlayerData().group
    if group == 'admin' or group == 'superadmin' then
        if #args < 1 then
            TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Utilisation: /playlarge [url youtube]"} })
            return
        end
        TriggerServerEvent('youtube:syncVideo', args[1], 'large')
    else
        TriggerEvent("chat:addMessage", { color = {255, 0, 0}, args = {"Système", "Vous n'avez pas la permission"} })
    end
end)

RegisterCommand("stopvideo", function()
    SendNUIMessage({ type = "destroyAll" })
    SetNuiFocus(false, false)
    smallPlayer = nil
    largePlayer = nil
    TriggerServerEvent('youtube:syncVideo', nil, 'stop')
end)