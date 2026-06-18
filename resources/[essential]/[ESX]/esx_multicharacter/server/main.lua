-------------------------------------
-- ESX Multi-Character (Serveur)
-- Version nettoyée et commentée
-------------------------------------

-- 🔧 Initialisation du framework
local ESX = exports[Config.Framework]:getSharedObject()

-- 📋 Liste des personnages connectés
ConnectedCharacters = ConnectedCharacters or {}

-------------------------------------
-- 📦 Récupération des personnages du joueur
-------------------------------------
-- Initialise l'UI de sélection côté client
RegisterServerEvent('esx_multicharacter:SetupCharacters')
AddEventHandler('esx_multicharacter:SetupCharacters', function()
    local src = source
    if Multicharacter and Multicharacter.SetupCharacters then
        Multicharacter:SetupCharacters(src)
    else
        -- Fallback: si module absent, envoyer une UI vide
        TriggerClientEvent('esx_multicharacter:SetupUI', src, {}, Config.Slots or 3)
    end
end)

-------------------------------------
-- 📦 Récupération des personnages du joueur
-------------------------------------
RegisterServerEvent("esx_multicharacter:requestCharacters")
AddEventHandler("esx_multicharacter:requestCharacters", function()
    local src = source
    -- Use ESX helper to reliably fetch player identifier (license/steam/fivem)
    local identifier = ESX.GetIdentifier(src)

    -- Si aucun identifiant → renvoyer une liste vide
    if not identifier then
        TriggerClientEvent("esx_multicharacter:sendCharacters", src, {})
        return
    end

    -- 🔍 Recherche des personnages liés à l’identifiant (oxmysql)
    MySQL.query(
        'SELECT * FROM users WHERE identifier LIKE ?',
        { '%' .. identifier .. '%' },
        function(result)
            local characters = {}
            if result then
                for _, data in ipairs(result) do
                    table.insert(characters, {
                        identifier  = data.identifier,
                        firstname   = data.firstname,
                        lastname    = data.lastname,
                        dateofbirth = data.dateofbirth,
                        sex         = data.sex,
                        height      = data.height,
                        job         = data.job,
                        job_grade   = data.job_grade,
                        money       = data.money,
                        bank        = data.bank,
                        position    = data.position
                    })
                end
            end
            TriggerClientEvent('esx_multicharacter:sendCharacters', src, characters)
        end
    )
end)

-------------------------------------
-- 🧪 Callback de test (vérification)
-------------------------------------
ESX.RegisterServerCallback("esx_multicharacter:test", function(source, cb)
    cb("ok")
end)

-------------------------------------
-- ➕ Vérification de la création d’un nouveau personnage
-------------------------------------
ESX.RegisterServerCallback("esx_multicharacter:canCreateCharacter", function(source, cb)
    -- Use ESX helper; guard against nil
    local identifier = ESX.GetIdentifier(source)
    if not identifier or identifier == "" then
        cb(false)
        return
    end

    MySQL.query(
        'SELECT * FROM users WHERE identifier LIKE ?',
        { '%' .. identifier .. '%' },
        function(result)
            local maxSlots = Config.MaxSlots or 3
            local count = result and #result or 0
            local canCreate = (count) < maxSlots
            cb(canCreate)
        end
    )
end)

-------------------------------------
-- 🚪 Gestion du départ d’un joueur
-------------------------------------
AddEventHandler("playerDropped", function()
    local src = source

    for charId, playerId in pairs(ConnectedCharacters) do
        if playerId == src then
            ConnectedCharacters[charId] = nil
            break
        end
    end
end)

RegisterNetEvent('esx_multicharacter:adminTakeControl')
AddEventHandler('esx_multicharacter:adminTakeControl', function(targetIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        print(('[esx_multicharacter] %s attempted to take control without permission.'):format(GetPlayerName(src)))
        return
    end

    if not targetIdentifier then return end

    -- Check if target is online
    local targetXPlayer = ESX.GetPlayerFromIdentifier(targetIdentifier)
    if targetXPlayer then
        TriggerClientEvent('esx:showNotification', src, '~r~Le joueur est actuellement en ligne avec ce personnage.')
        return
    end

    -- Perform the switch
    ESX.SavePlayer(xPlayer, function()
        -- Unload current player from ESX tracking
        if ESX.Players[xPlayer.identifier] then
            ESX.Players[xPlayer.identifier] = nil
        end
        
        -- Trigger loading of the new character
        -- We assume esx_multicharacter or es_extended can handle the full identifier
        TriggerEvent('esx:onPlayerJoined', src, targetIdentifier)
        
        TriggerClientEvent('esx:showNotification', src, '~g~Chargement du personnage...')
    end)
end)
