---@diagnostic disable: duplicate-set-field

Multicharacter = {}
Multicharacter._index = Multicharacter
Multicharacter.awaitingRegistration = {}
Multicharacter.selectedSlots = {}

function Multicharacter:SetupCharacters(source)
    SetPlayerRoutingBucket(source, source)
    local waited = 0
    while not Database.connected and waited < 5000 do
        Wait(100)
        waited = waited + 100
    end

    local identifier = ESX.GetIdentifier(source)
    ESX.Players[identifier] = source

    local slots = (Database.connected and Database.GetPlayerSlots and Database:GetPlayerSlots(identifier)) or (Server and Server.slots) or 3
    identifier = Server.prefix .. "%:" .. identifier

    if Database.connected and Database.NormalizeCharacterIdentifiers then
        local base = (ESX.GetIdentifier(source) or ''):gsub('license:','')
        pcall(function() Database:NormalizeCharacterIdentifiers(base) end)
    end

    local rawCharacters = (Database.connected and Database.GetPlayerInfo and Database:GetPlayerInfo(identifier, slots)) or nil
    local characters

    if rawCharacters then
        local characterCount = #rawCharacters
        characters = table.create(0, characterCount)

        for i = 1, characterCount, 1 do
            local v = rawCharacters[i]
            local job, grade = v.job or "unemployed", tostring(v.job_grade)

            if ESX.Jobs[job] and ESX.Jobs[job].grades[grade] then
                if job ~= "unemployed" then
                    grade = ESX.Jobs[job].grades[grade].label
                else
                    grade = ""
                end
                job = ESX.Jobs[job].label
            end

            local accounts = json.decode(v.accounts)
            local idString = string.sub(v.identifier, #Server.prefix + 1, string.find(v.identifier, ":") - 1)
            local id = tonumber(idString)
            print(id)
            if id then
                characters[id] = {
                    id = id,
                    bank = accounts.bank,
                    money = accounts.money,
                    job = job,
                    job_grade = grade,
                    firstname = v.firstname,
                    lastname = v.lastname,
                    dateofbirth = v.dateofbirth,
                    skin = v.skin and json.decode(v.skin) or {},
                    disabled = v.disabled,
                    sex = v.sex == "m" and TranslateCap("male") or TranslateCap("female"),
                }
            end
        end
    end

    TriggerClientEvent("esx_multicharacter:SetupUI", source, characters or {}, slots)
end

function Multicharacter:CharacterChosen(source, charid, isNew)
    if type(charid) ~= "number" then
        charid = tonumber(charid)
    end
    if not charid or charid < 1 or charid > 99 then
        print("[esx_multicharacter] CharacterChosen: invalid charid " .. tostring(charid))
        return
    end
    isNew = (isNew == true)

    if isNew then
        self.awaitingRegistration[source] = charid
    else
        SetPlayerRoutingBucket(source, 0)
        local baseIdentifier = ESX.GetIdentifier(source)
        local targetFull = ("%s%s:%s"):format(Server.prefix, charid, baseIdentifier)
        print(("[esx_multicharacter] Switch request: %s -> char%s"):format(baseIdentifier, charid))

        local rows = MySQL.query.await('SELECT identifier FROM users WHERE identifier LIKE ?', { '%' .. baseIdentifier:gsub('license:','') .. '%' }) or {}
        local haveChar1 = false
        local dupChar2 = {}
        for i=1,#rows do
            local idf = rows[i].identifier
            local slot = tonumber((idf:match('^char(%d+):') or '0'))
            if slot == 1 then haveChar1 = true end
            if slot == 2 then dupChar2[#dupChar2+1] = idf end
        end
        if not haveChar1 and #dupChar2 > 1 then
            local oldIdentifier = dupChar2[1]
            local suffix = oldIdentifier:gsub('^char%d+:','')
            local newIdentifier = 'char1:' .. suffix
            MySQL.update.await('UPDATE users SET identifier = ? WHERE identifier = ? LIMIT 1', { newIdentifier, oldIdentifier })
        end

        if not ESX.GetConfig().EnableDebug then
            local existing = ESX.GetPlayerFromIdentifier(targetFull)
            if existing and existing.source and GetPlayerPing(existing.source) > 0 then
                DropPlayer(source, "[ESX Multicharacter] Your identifier " .. targetFull .. " is already on the server!")
                return
            end
        end

        local currentRef = ESX.Players[baseIdentifier]
        if type(currentRef) == 'string' then
            local currentFull = ("%s:%s"):format(currentRef, baseIdentifier)
            local xCurrent = ESX.GetPlayerFromIdentifier(currentFull)
            if xCurrent and xCurrent.source then
                TriggerEvent("esx:onPlayerDropped", xCurrent.source, "esx_swap_character", function()
                    ESX.Players[baseIdentifier] = ("%s%s"):format(Server.prefix, charid)
                    Multicharacter.selectedSlots[source] = charid
                    TriggerEvent("esx:onPlayerJoined", source, ("%s%s"):format(Server.prefix, charid))
                end)
                return
            end
        end

        ESX.Players[baseIdentifier] = ("%s%s"):format(Server.prefix, charid)
        Multicharacter.selectedSlots[source] = charid
        print(("[esx_multicharacter] Switch applied: ESX.Players[%s] = char%s"):format(baseIdentifier, charid))
        TriggerEvent("esx:onPlayerJoined", source, ("%s%s"):format(Server.prefix, charid))
    end
end

function Multicharacter:RegistrationComplete(source, data)
    local charId = self.awaitingRegistration[source]
    if type(charId) ~= "number" then
        charId = tonumber(charId)
    end
    if not charId then
        charId = 1
    end
    local charIdentifier = ("%s%s"):format(Server.prefix, charId)
    self.awaitingRegistration[source] = nil
    local baseIdentifier = ESX.GetIdentifier(source)
    local retryCount = (type(data) == "table" and tonumber(data._retry)) or 0

    if not baseIdentifier then
        if retryCount < 10 then
            if type(data) ~= "table" then data = {} end
            data._retry = retryCount + 1
            SetTimeout(300, function()
                Multicharacter:RegistrationComplete(source, data)
            end)
            return
        else
            print("[esx_multicharacter] RegistrationComplete: base identifier still nil after retries; aborting join.")
            return
        end
    end

    ESX.Players[baseIdentifier] = charIdentifier

    SetPlayerRoutingBucket(source, 0)
    TriggerEvent("esx:onPlayerJoined", source, charIdentifier, data)
    -- Après que ESX ait créé/chargé xPlayer, enregistrer l'identité si fournie
    if type(data) == "table" then
        -- Attendre que xPlayer soit disponible
        local xPlayer
        local tries = 0
        while tries < 30 do -- ~3 secondes max
            xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer and xPlayer.identifier then break end
            Wait(100)
            tries = tries + 1
        end

        if xPlayer and xPlayer.identifier then
            local firstname = tostring(data.firstname or "")
            local lastname = tostring(data.lastname or "")
            local dateofbirth = tostring(data.dateofbirth or "")
            local sexRaw = data.sex

            local sex = "m"
            if type(sexRaw) == "number" then
                sex = (sexRaw == 0) and "m" or "f"
            elseif type(sexRaw) == "string" then
                local s = sexRaw:lower()
                if s == "m" or s == "male" or s == "homme" then
                    sex = "m"
                else
                    sex = "f"
                end
            end

            if MySQL.update then
                MySQL.update('UPDATE users SET firstname = ?, lastname = ?, dateofbirth = ?, sex = ? WHERE identifier = ?',
                    { firstname, lastname, dateofbirth, sex, xPlayer.identifier })
            elseif MySQL.Async and MySQL.Async.execute then
                MySQL.Async.execute('UPDATE users SET firstname = @firstname, lastname = @lastname, dateofbirth = @dob, sex = @sex WHERE identifier = @identifier', {
                    ['@firstname'] = firstname,
                    ['@lastname'] = lastname,
                    ['@dob'] = dateofbirth,
                    ['@sex'] = sex,
                    ['@identifier'] = xPlayer.identifier
                })
            else
                print('[esx_multicharacter] Aucun driver MySQL compatible pour mettre à jour l\'identité')
            end
        else
            print('[esx_multicharacter] Impossible d\'enregistrer l\'identité: xPlayer introuvable')
        end
    end
    -- Ouvrir le créateur uniquement après que ESX ait chargé xPlayer
    if type(data) == "table" then
        TriggerClientEvent('fb-creator:openCreator', source)
    end
end

function Multicharacter:PlayerDropped(player)
    self.awaitingRegistration[player] = nil
    local baseIdentifier = ESX.GetIdentifier(player)
    if baseIdentifier then
        ESX.Players[baseIdentifier] = nil
    end
end

-- Glue event to complete registration from external identity creators (fb-creator)
RegisterServerEvent("esx_multicharacter:RegistrationComplete")
AddEventHandler("esx_multicharacter:RegistrationComplete", function(data)
    local src = source
    Multicharacter:RegistrationComplete(src, data)
end)

-- Server event: save only identity fields for the current character
RegisterServerEvent("esx_multicharacter:saveIdentity")
AddEventHandler("esx_multicharacter:saveIdentity", function(identity)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.identifier then
        print('[esx_multicharacter] saveIdentity: xPlayer introuvable pour le joueur ' .. tostring(src))
        return
    end

    local firstname = tostring(identity and identity.firstname or '')
    local lastname = tostring(identity and identity.lastname or '')
    local dateofbirth = tostring(identity and identity.dateofbirth or '')
    local sexRaw = identity and identity.sex

    local sex = 'm'
    if type(sexRaw) == 'number' then
        sex = (sexRaw == 0) and 'm' or 'f'
    elseif type(sexRaw) == 'string' then
        local s = sexRaw:lower()
        if s == 'm' or s == 'male' or s == 'homme' then
            sex = 'm'
        else
            sex = 'f'
        end
    end

    if MySQL.update then
        MySQL.update('UPDATE users SET firstname = ?, lastname = ?, dateofbirth = ?, sex = ? WHERE identifier = ?',
            { firstname, lastname, dateofbirth, sex, xPlayer.identifier })
    elseif MySQL.Async and MySQL.Async.execute then
        MySQL.Async.execute('UPDATE users SET firstname = @firstname, lastname = @lastname, dateofbirth = @dob, sex = @sex WHERE identifier = @identifier', {
            ['@firstname'] = firstname,
            ['@lastname'] = lastname,
            ['@dob'] = dateofbirth,
            ['@sex'] = sex,
            ['@identifier'] = xPlayer.identifier
        })
    else
        print('[esx_multicharacter] Aucun driver MySQL compatible pour saveIdentity')
    end
end)

RegisterServerEvent("esx_multicharacter:CharacterChosen")
AddEventHandler("esx_multicharacter:CharacterChosen", function(charId, isNew)
    local src = source

    -- 🔥 Nettoyer toutes les anciennes entrées pour ce joueur
    for k,v in pairs(ConnectedCharacters) do
        if v == src then
            ConnectedCharacters[k] = nil
        end
    end

    if not charId then return end
    if type(charId) == "string" then charId = tonumber(charId) end

    -- 🔥 IMPORTANT : Enregistrer le NOUVEAU personnage
    ConnectedCharacters[charId] = src

    -- Appel ESX d'origine
    Multicharacter:CharacterChosen(src, charId, isNew == true)
end)

-- Server event: delete character slot
RegisterServerEvent("esx_multicharacter:DeleteCharacter")
AddEventHandler("esx_multicharacter:DeleteCharacter", function(slot)
    local src = source
    if type(slot) == "string" then slot = tonumber(slot) end
    if Database and Database.DeleteCharacter then
        Database:DeleteCharacter(src, slot)
    end
end)

-- Server event: relog to multichar menu
RegisterServerEvent("esx_multicharacter:relog")
AddEventHandler("esx_multicharacter:relog", function(lastCoords)
    local src = source

    if type(lastCoords) == 'table' then
        local x = tonumber(lastCoords.x)
        local y = tonumber(lastCoords.y)
        local z = tonumber(lastCoords.z)
        local heading = tonumber(lastCoords.heading) or 0.0

        if x and y and z then
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer and xPlayer.identifier then
                -- Update xPlayer coords to ensure ESX.SavePlayer uses the correct position
                if xPlayer.setCoords then
                    xPlayer.setCoords({x = x, y = y, z = z})
                else
                    xPlayer.coords = vector3(x, y, z)
                end

                MySQL.update.await('UPDATE users SET position = ? WHERE identifier = ?', {
                    json.encode({ x = x, y = y, z = z, heading = heading }),
                    xPlayer.identifier,
                })
            end
        end
    end

    TriggerEvent("esx:playerLogout", src)
end)
ESX.RegisterServerCallback('esx_multicharacter:getSelectedSkin', function(source, cb)
    local slot = Multicharacter.selectedSlots[source]
    local baseIdentifier = ESX.GetIdentifier(source)
    if not slot or not baseIdentifier then return cb(nil) end
    local identifier = ("%s%s:%s"):format(Server.prefix, slot, baseIdentifier)
    local row = MySQL.single.await('SELECT skin FROM users WHERE identifier = ?', { identifier })
    if row and row.skin and type(row.skin) == 'string' and #row.skin > 0 then
        local ok, decoded = pcall(json.decode, row.skin)
        if ok and type(decoded) == 'table' then
            return cb(decoded)
        end
    end
    cb(nil)
end)
