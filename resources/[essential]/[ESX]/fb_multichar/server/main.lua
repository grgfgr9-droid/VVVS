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
RegisterServerEvent("esx_multicharacter:requestCharacters")
AddEventHandler("esx_multicharacter:requestCharacters", function()
    local src = source
    local identifier = GetPlayerIdentifier(src, 0)

    -- Si aucun identifiant → renvoyer une liste vide
    if not identifier then
        TriggerClientEvent("esx_multicharacter:sendCharacters", src, {})
        return
    end

    -- Supprimer le préfixe "license:"
    local cleanIdentifier = identifier:gsub("license:", "")

    -- Si la ressource MySQL n’est pas dispo → fallback vide
    if not MySQL then
        TriggerClientEvent("esx_multicharacter:sendCharacters", src, {})
        return
    end

    -- 🔍 Recherche des personnages liés à l’identifiant
    MySQL.Async.fetchAll(
        "SELECT * FROM users WHERE identifier LIKE @identifier",
        {["@identifier"] = "%" .. cleanIdentifier .. "%"},
        function(result)
            local characters = {}

            if result then
                for _, data in ipairs(result) do
                    local slotId = nil
                    if type(data.identifier) == 'string' then
                        local m = data.identifier:match('^char(%d+):')
                        if m then slotId = tonumber(m) end
                    end
                    local skin = nil
                    if data.skin and type(data.skin) == 'string' and #data.skin > 0 then
                        local ok, decoded = pcall(json.decode, data.skin)
                        if ok then skin = decoded end
                    end
                    table.insert(characters, {
                        id          = slotId,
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
                        position    = data.position,
                        disabled    = data.disabled,
                        skin        = skin,
                    })
                end
            end

            -- 🔄 Envoi de la liste des personnages au client
            TriggerClientEvent("esx_multicharacter:sendCharacters", src, characters)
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
    local identifier = GetPlayerIdentifier(source, 0)
    local cleanIdentifier = identifier:gsub("license:", "")

    MySQL.Async.fetchAll(
        "SELECT * FROM users WHERE identifier LIKE @identifier",
        {["@identifier"] = "%" .. cleanIdentifier .. "%"},
        function(result)
            local maxSlots = Config.MaxSlots or 3
            local canCreate = #result < maxSlots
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
