ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('Exost:server:GetPlayerGroup', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(nil)
        return
    end

    MySQL.Async.fetchAll('SELECT g.name FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        if result[1] then
            cb(result[1].name) -- Retourne le nom du groupe du joueur
        else
            cb(nil)
        end
    end)
end)


-- 
--
--

ESX.RegisterServerCallback('Exost:server:GetGroupBenefice', function(source, cb, groupName, zoneId)
    MySQL.Async.fetchScalar('SELECT Benefice FROM ex_Groups WHERE name = @name', {
        ['@name'] = groupName
    }, function(beneficeJson)
        if beneficeJson then
            local beneficeTable = json.decode(beneficeJson) or {}
            cb(beneficeTable[tostring(zoneId)] or 0) -- Retourne le bénéfice pour la zone demandée
        else
            cb(0)
        end
    end)
end)

--
--
--

ESX.RegisterServerCallback('Exost:server:GetZoneRisk', function(source, cb, zoneId, groupName)
    MySQL.Async.fetchAll('SELECT name, Benefice FROM ex_Groups', {}, function(groups)
        local playerGroupBenefice = 0
        local highestEnemyBenefice = 0

        for _, group in pairs(groups) do
            local beneficeRaw = group.Benefice
            local beneficeTable = {}

            if type(beneficeRaw) == "string" and beneficeRaw ~= "" then
                local success, decoded = pcall(json.decode, beneficeRaw)
                if success and type(decoded) == "table" then
                    beneficeTable = decoded
                else
                    beneficeTable = {}
                end
            elseif type(beneficeRaw) == "number" then
                beneficeTable = {}
            end

            local benefice = tonumber(beneficeTable[tostring(zoneId)]) or 0

            if group.name == groupName then
                playerGroupBenefice = benefice
            else
                if benefice > highestEnemyBenefice then
                    highestEnemyBenefice = benefice
                end
            end
        end

        if playerGroupBenefice > 0 and highestEnemyBenefice > 0 then
            local riskPercentage = math.floor((highestEnemyBenefice / playerGroupBenefice) * 100)
            cb(math.min(riskPercentage, 100))
        else
            cb(0)
        end
    end)
end)


-- 
--
--

RegisterNetEvent("Exost:server:StartZoneBattle")
AddEventHandler("Exost:server:StartZoneBattle", function(zoneId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.name FROM ex_Groups g JOIN ex_GroupsPlayer gp ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(playerGroup)
        if playerGroup then
            MySQL.Async.fetchAll('SELECT name, owned FROM ex_Zones WHERE id = @zoneId', {
                ['@zoneId'] = zoneId
            }, function(zoneData)
                if zoneData[1] then
                    local zoneName, oldOwner = zoneData[1].name, zoneData[1].owned
                    local alreadyOwner = false
                    for group in string.gmatch(oldOwner, '([^,]+)') do
                        if string.lower(group:match("^%s*(.-)%s*$")) == string.lower(playerGroup) then
                            alreadyOwner = true
                            break
                        end
                    end
                    if alreadyOwner then
                        TriggerClientEvent("esx:showNotification", src, "~r~Votre groupe contrôle déjà cette zone.")
                        return
                    end
                    local newOwner = playerGroup
                    MySQL.Async.execute('UPDATE ex_Zones SET owned = @newOwner WHERE id = @zoneId', {
                        ['@newOwner'] = newOwner,
                        ['@zoneId'] = zoneId
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            TriggerClientEvent('esx:showNotification', src, "~g~Zone capturée avec succès : " .. zoneName)
                            for group in string.gmatch(oldOwner, '([^,]+)') do
                                local cleanedGroup = string.lower(group:match("^%s*(.-)%s*$"))
                                MySQL.Async.fetchAll('SELECT identifier FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE LOWER(g.name) = @groupName', {
                                    ['@groupName'] = cleanedGroup
                                }, function(lostPlayers)
                                    for _, player in ipairs(lostPlayers) do
                                        local targetPlayer = ESX.GetPlayerFromIdentifier(player.identifier)
                                        if targetPlayer then
                                            TriggerClientEvent('esx:showNotification', targetPlayer.source, "~r~Votre groupe a perdu la zone : " .. zoneName)
                                        end
                                    end
                                end)
                            end
                            TriggerEvent('ex:log', 'Capture Zone', "Le groupe " .. playerGroup .. " a capturé la zone " .. zoneName .. ". Ancien propriétaire: " .. oldOwner)
                        else
                            TriggerClientEvent("esx:showNotification", src, "~r~Erreur: Impossible de capturer la zone.")
                        end
                    end)
                else
                    TriggerClientEvent("esx:showNotification", src, "~r~Erreur: Impossible de récupérer les informations de la zone.")
                end
            end)
        else
            TriggerClientEvent("esx:showNotification", src, "~r~Erreur: Impossible de récupérer ton groupe.")
        end
    end)
end)

--
--
--

RegisterServerEvent('Exost:server:BuyIllegalItem')
AddEventHandler('Exost:server:BuyIllegalItem', function(item, price)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType ~= 'Illégal' then
            TriggerClientEvent('esx:showNotification', src, "~r~Seuls les groupes illégaux peuvent acheter au shop de zone.")
            return
        end

        if exports.ox_inventory:GetItemCount(src, 'money') >= price then
            if exports.ox_inventory:CanCarryItem(src, item, 1) then
                exports.ox_inventory:RemoveItem(src, 'money', price)
                exports.ox_inventory:AddItem(src, item, 1)
                TriggerClientEvent('esx:showNotification', src, "~g~Vous avez acheté " .. item .. " pour $" .. price)

            else
                TriggerClientEvent('esx:showNotification', src, "~r~Vous ne pouvez pas porter plus d'articles / Bug d'item !")
            end
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas assez d'argent !")
        end
    end)
end)

--
--
--

RegisterNetEvent('Exost:server:RequestAlliance')
AddEventHandler('Exost:server:RequestAlliance', function(playerGroup, allianceGroup)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType ~= 'Illégal' then
            TriggerClientEvent('esx:showNotification', src, "~r~Seuls les groupes illégaux peuvent gérer les alliances de zone.")
            return
        end

        if not playerGroup or not allianceGroup or allianceGroup == "" then
            TriggerClientEvent('esx:showNotification', src, "~r~Erreur : groupe invalide.")
            return
        end

        MySQL.Async.fetchAll("SELECT id, owned FROM ex_Zones WHERE FIND_IN_SET(@playerGroup, owned) > 0", {
            ['@playerGroup'] = playerGroup
        }, function(result)
            if result and #result > 0 then
                local zoneId = result[1].id
                local currentOwned = result[1].owned

                if string.find(currentOwned, allianceGroup) then
                    TriggerClientEvent('esx:showNotification', src, "~r~Cette alliance existe déjà.")
                    return
                end

                local newOwned = currentOwned .. "," .. allianceGroup

                MySQL.Async.execute("UPDATE ex_Zones SET owned = @newOwned WHERE id = @zoneId", {
                    ['@newOwned'] = newOwned,
                    ['@zoneId'] = zoneId
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, "~g~Alliance ajoutée avec succès !")
                        TriggerEvent('ex:log', "Alliance créée", "Le groupe " .. playerGroup .. " a ajouté " .. allianceGroup .. " à la zone " .. zoneId)
                    else
                        TriggerClientEvent('esx:showNotification', src, "~r~Erreur : mise à jour échouée.")
                    end
                end)
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Erreur : ton groupe ne possède pas cette zone.")
            end
        end)
    end)
end)

--
--
--

RegisterNetEvent('Exost:server:CutAlliance')
AddEventHandler('Exost:server:CutAlliance', function(playerGroup)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType ~= 'Illégal' then
            TriggerClientEvent('esx:showNotification', src, "~r~Seuls les groupes illégaux peuvent gérer les alliances de zone.")
            return
        end

        MySQL.Async.fetchAll("SELECT id, owned FROM ex_Zones WHERE FIND_IN_SET(@playerGroup, owned) > 0", {
            ['@playerGroup'] = playerGroup
        }, function(result)
            if result and #result > 0 then
                local zoneId = result[1].id
                local newOwned = playerGroup

                MySQL.Async.execute("UPDATE ex_Zones SET owned = @newOwned WHERE id = @zoneId", {
                    ['@newOwned'] = newOwned,
                    ['@zoneId'] = zoneId
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, "~g~Alliance coupée avec succès !")
                        TriggerEvent('ex:log', "Alliance coupée", "Le groupe " .. playerGroup .. " a coupé toutes les alliances pour la zone " .. zoneId)
                    else
                        TriggerClientEvent('esx:showNotification', src, "~r~Erreur : mise à jour échouée.")
                    end
                end)
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Erreur : ton groupe ne possède pas cette zone.")
            end
        end)
    end)
end)