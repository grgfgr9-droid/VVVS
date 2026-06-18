ESX = exports['es_extended']:getSharedObject()

-- (Unifié plus bas) Sauvegarde du skin: voir le handler ':saveCharacterData' unique.

-- Identité validée via esx_context: complète l'enregistrement multichar et ouvre le créateur
RegisterServerEvent('fb-creator:completedRegistration')
AddEventHandler('fb-creator:completedRegistration', function(identity)
    local src = source
    -- Met à jour uniquement l'identité du personnage courant
    TriggerEvent('esx_multicharacter:saveIdentity', identity)
end)

-- Charge l'apparence courante
RegisterServerEvent(GetCurrentResourceName() .. ':loadCharacter')
AddEventHandler(GetCurrentResourceName() .. ':loadCharacter', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.identifier then
        print("[fb-creator] Erreur: Joueur non trouvé pour loadCharacter")
        return
    end
    local identifier = xPlayer.identifier

    local skinJson = MySQL.scalar.await('SELECT skin FROM users WHERE identifier = ?', { identifier })
    if skinJson then
        local ok, skin = pcall(json.decode, skinJson)
        if ok and type(skin) == 'table' then
            TriggerClientEvent(GetCurrentResourceName() .. ':loadCharacter', src, skin)
        else
            TriggerClientEvent('chat:addMessage', src, { args = { '^1Système', 'Aucune apparence trouvée!' } })
        end
    else
        print("[fb-creator] Aucun skin trouvé pour " .. identifier)
    end
end)

-- Envoie le skin au client (utilisé au spawn/fermeture du créateur)
RegisterServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
AddEventHandler(GetCurrentResourceName() .. ":requestCharacterSkin", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.identifier then
        print("[fb-creator] Erreur: Joueur non trouvé pour requestCharacterSkin")
        return
    end
    local identifier = xPlayer.identifier

    local skinJson = MySQL.scalar.await('SELECT skin FROM users WHERE identifier = ?', { identifier })
    if skinJson then
        local ok, skinData = pcall(json.decode, skinJson)
        if ok and type(skinData) == 'table' then
            TriggerClientEvent(GetCurrentResourceName() .. ":loadCharacterSkin", src, skinData)
        else
            TriggerClientEvent('chat:addMessage', src, { args = { '^1Système', 'Aucune apparence trouvée!' } })
        end
    else
        TriggerClientEvent('chat:addMessage', src, {
            args = { "^1Système", "Aucune apparence trouvée!" }
        })
    end
end)

-- Récupérer les permissions du joueur pour l'UI (Admin menu)
RegisterServerEvent(GetCurrentResourceName() .. ':getPermissions')
AddEventHandler(GetCurrentResourceName() .. ':getPermissions', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local group = xPlayer and xPlayer.getGroup() or 'user'
    TriggerClientEvent(GetCurrentResourceName() .. ':setPermissions', src, group)
end)

-- Sauvegarde du skin du personnage (depuis la validation du créateur)
RegisterServerEvent(GetCurrentResourceName() .. ':saveCharacterData')
AddEventHandler(GetCurrentResourceName() .. ':saveCharacterData', function(skin)
    local src = source
    local function resolveIdentifier()
        local xp = ESX and ESX.GetPlayerFromId(src) or nil
        if xp and xp.identifier then return xp.identifier end
        local ids = GetPlayerIdentifiers(src)
        if type(ids) == 'table' then
            for _, id in ipairs(ids) do
                if type(id) == 'string' then
                    local exists = MySQL.scalar.await('SELECT 1 FROM users WHERE identifier = ? LIMIT 1', { id })
                    if exists then return id end
                end
            end
        end
        return nil
    end
    local identifier = resolveIdentifier()
    if not identifier then
        print('[fb-creator] Erreur: Aucun identifier résolu pour saveCharacterData')
        return
    end

    if type(skin) ~= 'table' then
        print('[fb-creator] Erreur: Données de skin invalides dans saveCharacterData')
        return
    end

    local ok, encoded = pcall(json.encode, skin)
    if not ok then
        print('[fb-creator] Erreur: Impossible d\'encoder le skin en JSON')
        return
    end

    local rows = MySQL.update.await('UPDATE users SET skin = ? WHERE identifier = ?', { encoded, identifier })

    if rows and rows > 0 then
        TriggerClientEvent('chat:addMessage', src, { args = { '^2Créateur', 'Apparence enregistrée.' } })
    else
        print(('[fb-creator] Avertissement: aucune ligne mise à jour (identifier=%s)'):format(identifier))
        TriggerClientEvent('chat:addMessage', src, { args = { '^1Créateur', 'Échec enregistrement apparence (identifiant introuvable ou ligne inexistante).' } })
    end
end)

RegisterServerEvent(GetCurrentResourceName() .. ':saveIdentity')
AddEventHandler(GetCurrentResourceName() .. ':saveIdentity', function(identity)
    local src = source
    local function resolveIdentifier()
        local xp = ESX and ESX.GetPlayerFromId(src) or nil
        if xp and xp.identifier then return xp.identifier end
        local ids = GetPlayerIdentifiers(src)
        if type(ids) == 'table' then
            for _, id in ipairs(ids) do
                if type(id) == 'string' then
                    local exists = MySQL.scalar.await('SELECT 1 FROM users WHERE identifier = ? LIMIT 1', { id })
                    if exists then return id end
                end
            end
        end
        return nil
    end
    if type(identity) ~= 'table' then return end
    local firstname = tostring(identity.firstname or '')
    local lastname = tostring(identity.lastname or '')
    local dateofbirth = tostring(identity.dateofbirth or '')
    local sex = tostring(identity.sex or '')
    local height = tonumber(identity.height) or 170
    local identifier = resolveIdentifier()
    print(('[fb-creator] saveIdentity reçu de %s: %s %s %s %s %s'):format(tostring(identifier or 'nil'), firstname, lastname, dateofbirth, sex, tostring(height)))
    if not identifier then
        print('[fb-creator] Erreur: Aucun identifier résolu pour saveIdentity')
        TriggerClientEvent('chat:addMessage', src, { args = { '^1Créateur', 'Identité non enregistrée: identifiant joueur introuvable.' } })
        TriggerClientEvent(GetCurrentResourceName() .. ':identitySaveFailed', src, 'identifier_introuvable')
        return
    end

    -- Tentative de mise à jour avec gestion d'erreur détaillée
    local success, rowsOrError = pcall(function()
        return MySQL.update.await('UPDATE users SET firstname = ?, lastname = ?, dateofbirth = ?, sex = ?, height = ? WHERE identifier = ?', { firstname, lastname, dateofbirth, sex, height, identifier })
    end)

    if not success then
        print('[fb-creator] ERREUR SQL CRITIQUE lors de la sauvegarde identité: ' .. tostring(rowsOrError))
        TriggerClientEvent('chat:addMessage', src, { args = { '^1Créateur', 'Erreur interne lors de la sauvegarde (SQL).' } })
        return
    end

    local rows = rowsOrError
    print('[fb-creator] Résultat update SQL: ' .. tostring(rows) .. ' lignes affectées.')
    if rows and rows > 0 then
        TriggerClientEvent('chat:addMessage', src, { args = { '^2Créateur', 'Identité enregistrée' } })
    else
        -- Ce cas peut arriver si l'update ne change rien (mêmes valeurs) ou si l'user n'existe pas.
        -- On check si l'user existe
        local exists = MySQL.scalar.await('SELECT 1 FROM users WHERE identifier = ?', { identifier })
        if not exists then
            TriggerClientEvent('chat:addMessage', src, { args = { '^1Créateur', 'Erreur: utilisateur introuvable en base.' } })
        else
            -- C'est juste que les données étaient identiques
            TriggerClientEvent('chat:addMessage', src, { args = { '^2Créateur', 'Identité enregistrée (inchangée).' } })
        end
    end
end)
