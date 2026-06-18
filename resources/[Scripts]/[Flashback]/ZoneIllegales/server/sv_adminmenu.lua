ESX = exports['es_extended']:getSharedObject()

-- ############################################
-- ##                                        ##
-- ##            Création Groupe             ##
-- ##                                        ##
-- ############################################

RegisterNetEvent('Exost:server:CreateGroup')
AddEventHandler('Exost:server:CreateGroup', function(NameRightLabel, GroupRanks, GroupType)
    local src = source
    local RanksJSON = json.encode(GroupRanks) -- Conversion des grades en JSON
    
    MySQL.Async.execute('INSERT INTO ex_Groups (name, ranks, group_type) VALUES (@name, @ranks, @type)', {
        ['@name'] = NameRightLabel,
        ['@ranks'] = RanksJSON,
        ['@type'] = GroupType
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Groupe créé avec succès')
        else 
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la création du groupe')
        end
    end)
end)

RegisterNetEvent('Exost:server:UpdateGroupType')
AddEventHandler('Exost:server:UpdateGroupType', function(groupId, newType)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        return
    end
    if not tonumber(groupId) or type(newType) ~= 'string' then return end
    MySQL.Async.execute('UPDATE ex_Groups SET group_type = @type WHERE id = @id', {
        ['@type'] = newType,
        ['@id'] = tonumber(groupId)
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Type de groupe mis à jour.')
        else
            TriggerClientEvent('esx:showNotification', src, 'Échec de la mise à jour du type.')
        end
    end)
end)
--supprime groupe
RegisterNetEvent("Exost:server:DeleteGroup", function(groupId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.fetchAll('SELECT name FROM ex_Groups WHERE id = @id', {
        ['@id'] = groupId
    }, function(g)
        if not g[1] then
            TriggerClientEvent('esx:showNotification', src, 'Groupe introuvable')
            return
        end
        local groupName = g[1].name
        MySQL.Async.execute("DELETE FROM ex_Groups WHERE id = @id", {
            ['@id'] = groupId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                MySQL.Async.execute("DELETE FROM ex_GroupsPlayer WHERE group_id = @id", { ['@id'] = groupId })
                MySQL.Async.execute("UPDATE ex_Zones SET owned = NULL WHERE owned = @name", { ['@name'] = groupName })
                MySQL.Async.execute("UPDATE ex_Zones SET owned = REPLACE(owned, @name, '') WHERE owned IS NOT NULL", { ['@name'] = groupName })
                MySQL.Async.execute("UPDATE ex_Zones SET owned = REPLACE(owned, ',,', ',') WHERE owned IS NOT NULL")
                MySQL.Async.execute("UPDATE ex_Zones SET owned = TRIM(BOTH ',' FROM owned) WHERE owned IS NOT NULL")
                MySQL.Async.execute("UPDATE ex_Zones SET owned = NULL WHERE owned = ''")
                TriggerClientEvent('esx:showNotification', src, ('Groupe %s supprimé'):format(groupName))
                TriggerEvent('ex:log', 'Suppression Groupe', ('%s a supprimé le groupe %s (ID %s)'):format(GetPlayerName(src), groupName, groupId))
            else
                TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la suppression du groupe')
            end
        end)
    end)
end)

--wipe tout les joueurs 
RegisterNetEvent("Exost:server:WipeAllPlayers", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    -- 🔒 Vérification que la personne qui exécute est admin
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        print(("[ANTI-CHEAT] %s a tenté de wipe tous les joueurs !"):format(src))
        return
    end

    -- Suppression de TOUS les joueurs de la DB (selon ta structure SQL)
    MySQL.Async.execute("DELETE FROM users", {}, function(rowsChanged)
        print(("[WIPE] %s a effacé TOUS les joueurs (%s lignes supprimées)"):format(src, rowsChanged))
    end)

    -- Déconnexion de tous les joueurs
    for _, id in ipairs(GetPlayers()) do
        DropPlayer(id, "Votre compte a été supprimé (wipe global).")
    end
end)
-- ############################################
-- ##                                        ##
-- ##            Attribution Groupe          ##
-- ##                                        ##
-- ############################################

RegisterNetEvent('Exost:server:AssignPlayerToGroupLicense')
AddEventHandler('Exost:server:AssignPlayerToGroupLicense', function(playerIdentifier, groupId, rankId)
    local src = source
    MySQL.Async.fetchAll('SELECT * FROM ex_GroupsPlayer WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    }, function(result)
        local function checkAndSetJob()
            MySQL.Async.fetchAll('SELECT name, group_type FROM ex_Groups WHERE id = @id', {['@id'] = groupId}, function(gInfo)
                if gInfo and gInfo[1] then
                    local gName = gInfo[1].name
                    local gType = gInfo[1].group_type
                    if gType == 'Service public' or gType == 'Entreprise privée' then
                        local jobName = Config.GroupJobs[gName]
                        if not jobName then
                            for k, v in pairs(Config.GroupJobs) do
                                if string.lower(k) == string.lower(gName) then
                                    jobName = v
                                    break
                                end
                            end
                        end

                        if jobName then
                            local xTarget = ESX.GetPlayerFromIdentifier(playerIdentifier)
                            if xTarget then
                                xTarget.setJob(jobName, 0)
                                TriggerClientEvent('esx:showNotification', src, 'Métier mis à jour pour le joueur.')
                            end
                        end
                    end
                end
            end)
        end

        if result[1] then
            MySQL.Async.execute('UPDATE ex_GroupsPlayer SET group_id = @group_id, rank_id = @rank_id WHERE identifier = @identifier', {
                ['@identifier'] = playerIdentifier,
                ['@group_id'] = groupId,
                ['@rank_id'] = rankId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Joueur mis à jour dans le groupe avec succès !')
                    checkAndSetJob()
                    local xTarget = ESX.GetPlayerFromIdentifier(playerIdentifier)
                    if xTarget then
                        TriggerClientEvent('Exost:client:UpdateGroupInfo', xTarget.source)
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la mise à jour du joueur dans le groupe')
                end
            end)
        else
            MySQL.Async.execute('INSERT INTO ex_GroupsPlayer (identifier, group_id, rank_id) VALUES (@identifier, @group_id, @rank_id)', {
                ['@identifier'] = playerIdentifier,
                ['@group_id'] = groupId,
                ['@rank_id'] = rankId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Joueur assigné au groupe avec succès !')
                    checkAndSetJob()
                    local xTarget = ESX.GetPlayerFromIdentifier(playerIdentifier)
                    if xTarget then
                        TriggerClientEvent('Exost:client:UpdateGroupInfo', xTarget.source)
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de l\'assignation du joueur au groupe')
                end
            end)
        end
    end)
end)

RegisterNetEvent('Exost:server:AssignPlayerToGroupID')
AddEventHandler('Exost:server:AssignPlayerToGroupID', function(playerId, groupId, rankId)
    local src = source
    local xTarget = ESX.GetPlayerFromId(playerId)
    if not xTarget then 
        TriggerClientEvent('esx:showNotification', src, "Joueur introuvable.")
        return 
    end
    local playerIdentifier = xTarget.identifier
    
    MySQL.Async.fetchAll('SELECT * FROM ex_GroupsPlayer WHERE identifier = @identifier', {
        ['@identifier'] = playerIdentifier
    }, function(result)
        local function checkAndSetJob()
            MySQL.Async.fetchAll('SELECT name, group_type FROM ex_Groups WHERE id = @id', {['@id'] = groupId}, function(gInfo)
                if gInfo and gInfo[1] then
                    local gName = gInfo[1].name
                    local gType = gInfo[1].group_type
                    if gType == 'Service public' or gType == 'Entreprise privée' then
                        local jobName = Config.GroupJobs[gName]
                        if not jobName then
                            for k, v in pairs(Config.GroupJobs) do
                                if string.lower(k) == string.lower(gName) then
                                    jobName = v
                                    break
                                end
                            end
                        end
                        
                        if jobName then
                            xTarget.setJob(jobName, 0)
                            TriggerClientEvent('esx:showNotification', src, 'Métier mis à jour pour le joueur.')
                        end
                    end
                end
            end)
        end

        if result[1] then
            MySQL.Async.execute('UPDATE ex_GroupsPlayer SET group_id = @group_id, rank_id = @rank_id WHERE identifier = @identifier', {
                ['@identifier'] = playerIdentifier,
                ['@group_id'] = groupId,
                ['@rank_id'] = rankId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Joueur mis à jour dans le groupe avec succès !')
                    checkAndSetJob()
                    local xTarget = ESX.GetPlayerFromIdentifier(playerIdentifier)
                    if xTarget then
                        TriggerClientEvent('Exost:client:UpdateGroupInfo', xTarget.source)
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la mise à jour du joueur dans le groupe')
                end
            end)
        else
            MySQL.Async.execute('INSERT INTO ex_GroupsPlayer (identifier, group_id, rank_id) VALUES (@identifier, @group_id, @rank_id)', {
                ['@identifier'] = playerIdentifier,
                ['@group_id'] = groupId,
                ['@rank_id'] = rankId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Joueur assigné au groupe avec succès !')
                    checkAndSetJob()
                    local xTarget = ESX.GetPlayerFromIdentifier(playerIdentifier)
                    if xTarget then
                        TriggerClientEvent('Exost:client:UpdateGroupInfo', xTarget.source)
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de l\'assignation du joueur au groupe')
                end
            end)
        end
    end)
end)

-- ############################################
-- ##                                        ##
-- ##           Récupération Groupe          ##
-- ##                                        ##
-- ############################################

ESX.RegisterServerCallback('Exost:server:GetGroups', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM ex_Groups', {}, function(result)
        if result then
            for i=1, #result do
                local g = result[i]
                local v = g.created_at or g.createdAt or g.creation or g.created or g.created_on or g.createdOn or g.date or g.createdDate
                local formatted = 'Inconnue'
                if type(v) == 'number' then
                    local sec = v > 10000000000 and math.floor(v / 1000) or v
                    formatted = os.date('%d/%m/%Y', sec)
                elseif type(v) == 'string' then
                    local n = tonumber(v)
                    if n then
                        local sec = n > 10000000000 and math.floor(n / 1000) or n
                        formatted = os.date('%d/%m/%Y', sec)
                    else
                        local y, m, d = v:match('(%d%d%d%d)%-(%d%d)%-(%d%d)')
                        if y then
                            formatted = string.format('%02d/%02d/%04d', tonumber(d) or 0, tonumber(m) or 0, tonumber(y) or 0)
                        end
                    end
                end
                result[i].created_formatted = formatted
            end
        end
        cb(result)
    end)
end)

ESX.RegisterServerCallback('Exost:server:GetZones', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM ex_Zones', {}, function(result)
        cb(result)
    end)
end)


RegisterNetEvent('Exost:server:UpdateGroupName')
AddEventHandler('Exost:server:UpdateGroupName', function(groupId, newName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.fetchAll('SELECT name FROM ex_Groups WHERE id = @id', {
        ['@id'] = groupId
    }, function(g)
        if not g[1] then
            TriggerClientEvent('esx:showNotification', src, 'Groupe introuvable')
            return
        end
        local oldName = g[1].name
        MySQL.Async.execute('UPDATE ex_Groups SET name = @newName WHERE id = @id', {
            ['@newName'] = newName,
            ['@id'] = groupId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                MySQL.Async.execute('UPDATE ex_Zones SET owned = REPLACE(owned, @oldName, @newName)', {
                    ['@oldName'] = oldName,
                    ['@newName'] = newName
                })
                TriggerClientEvent('esx:showNotification', src, 'Nom du groupe mis à jour')
                TriggerEvent('ex:log', 'Renommage Groupe', ('%s a renommé %s en %s'):format(GetPlayerName(src), oldName, newName))
            else
                TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la mise à jour du nom')
            end
        end)
    end)
end)

RegisterNetEvent('Exost:server:AddGroupRank')
AddEventHandler('Exost:server:AddGroupRank', function(groupId, rankName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.fetchAll('SELECT ranks FROM ex_Groups WHERE id = @id', {
        ['@id'] = groupId
    }, function(g)
        if not g[1] then
            TriggerClientEvent('esx:showNotification', src, 'Groupe introuvable')
            return
        end
        local ranks = {}
        local raw = g[1].ranks
        if type(raw) == 'string' and raw ~= '' then
            local ok, decoded = pcall(json.decode, raw)
            if ok and type(decoded) == 'table' then ranks = decoded end
        elseif type(raw) == 'table' then
            ranks = raw
        end
        local maxId = 0
        for _, r in ipairs(ranks) do
            if type(r.id) == 'number' and r.id > maxId then maxId = r.id end
        end
        table.insert(ranks, { id = maxId + 1, name = rankName })
        MySQL.Async.execute('UPDATE ex_Groups SET ranks = @ranks WHERE id = @id', {
            ['@ranks'] = json.encode(ranks),
            ['@id'] = groupId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('esx:showNotification', src, 'Grade ajouté')
                TriggerEvent('ex:log', 'Ajout Grade', ('%s a ajouté le grade "%s" au groupe %s'):format(GetPlayerName(src), rankName, groupId))
            else
                TriggerClientEvent('esx:showNotification', src, 'Erreur lors de l\'ajout du grade')
            end
        end)
    end)
end)

RegisterNetEvent('Exost:server:RemoveGroupRank')
AddEventHandler('Exost:server:RemoveGroupRank', function(groupId, rankId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.fetchAll('SELECT ranks FROM ex_Groups WHERE id = @id', {
        ['@id'] = groupId
    }, function(g)
        if not g[1] then
            TriggerClientEvent('esx:showNotification', src, 'Groupe introuvable')
            return
        end
        local ranks = {}
        local raw = g[1].ranks
        if type(raw) == 'string' and raw ~= '' then
            local ok, decoded = pcall(json.decode, raw)
            if ok and type(decoded) == 'table' then ranks = decoded end
        elseif type(raw) == 'table' then
            ranks = raw
        end
        if #ranks <= 1 then
            TriggerClientEvent('esx:showNotification', src, 'Impossible de supprimer le dernier grade')
            return
        end
        local exists = false
        local minId = nil
        for _, r in ipairs(ranks) do
            if type(r.id) == 'number' then
                if not minId or r.id < minId then minId = r.id end
                if r.id == tonumber(rankId) then exists = true end
            end
        end
        if not exists then
            TriggerClientEvent('esx:showNotification', src, 'Grade introuvable')
            return
        end
        table.sort(ranks, function(a,b) return (a.id or 0) < (b.id or 0) end)
        local fallback = minId
        for i = #ranks, 1, -1 do
            if ranks[i].id == tonumber(rankId) then
                local targetIndex = i - 1
                if targetIndex >= 1 then
                    fallback = ranks[targetIndex].id
                end
                table.remove(ranks, i)
                break
            end
        end
        MySQL.Async.execute('UPDATE ex_Groups SET ranks = @ranks WHERE id = @id', {
            ['@ranks'] = json.encode(ranks),
            ['@id'] = groupId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                MySQL.Async.execute('UPDATE ex_GroupsPlayer SET rank_id = @fallback WHERE group_id = @groupId AND rank_id = @removed', {
                    ['@fallback'] = fallback,
                    ['@groupId'] = groupId,
                    ['@removed'] = rankId
                })
                TriggerClientEvent('esx:showNotification', src, 'Grade supprimé')
                TriggerEvent('ex:log', 'Suppression Grade', ('%s a supprimé le grade %s du groupe %s'):format(GetPlayerName(src), rankId, groupId))
            else
                TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la suppression du grade')
            end
        end)
    end)
end)

-- ############################################
-- ##                                        ##
-- ##              Création Zones            ##
-- ##                                        ##
-- ############################################

RegisterNetEvent('Exost:server:SaveZone')
AddEventHandler('Exost:server:SaveZone', function(pos, radius, name, pedCoords)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    MySQL.Async.execute('INSERT INTO ex_Zones (name, x, y, z, radius, owned, pedCoords) VALUES (@name, @x, @y, @z, @radius, NULL, @pedCoords)', {
        ['@name'] = name,
        ['@x'] = pos.x,
        ['@y'] = pos.y,
        ['@z'] = pos.z,
        ['@radius'] = radius,
        ['pedCoords'] = json.encode(pedCoords)
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Zone créée avec succès !')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la création de la zone')
        end
    end)
end)

-- ############################################

RegisterNetEvent('Exost:server:ChangeZoneGroup')
AddEventHandler('Exost:server:ChangeZoneGroup', function(zoneId, groupId)
    local src = source
    MySQL.Async.fetchAll('SELECT name FROM ex_Groups WHERE id = @id', {
        ['@id'] = groupId
    }, function(result)
        if result[1] then
            local groupName = result[1].name
            MySQL.Async.execute('UPDATE ex_Zones SET `owned` = @group_name WHERE `id` = @id', {
                ['@group_name'] = groupName,
                ['@id'] = zoneId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Zone assignée au groupe ' .. groupName .. ' avec succès !')
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de l\'assignation de la zone au groupe')
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, 'Groupe non trouvé')
        end
    end)
end)

-- ############################################

RegisterNetEvent('Exost:server:ResetZone')
AddEventHandler('Exost:server:ResetZone', function(zoneId)
    print(zoneId)
    local src = source
    MySQL.Async.execute('UPDATE ex_Zones SET `owned` = NULL WHERE `id` = @id', {
        ['@id'] = zoneId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Zone réinitialisée avec succès !')
            TriggerClientEvent('Exost:client:ResetZone')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la réinitialisation de la zone')
        end
    end)
end)

-- ############################################

RegisterNetEvent('Exost:server:DeleteZone')
AddEventHandler('Exost:server:DeleteZone', function(zoneId)
    local src = source
    MySQL.Async.execute('DELETE FROM ex_Zones WHERE `id` = @id', {
        ['@id'] = zoneId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Zone supprimée avec succès !')
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la suppression de la zone')
        end
    end)
end)

RegisterNetEvent('Exost:server:AdminPromoteMember')
AddEventHandler('Exost:server:AdminPromoteMember', function(groupId, memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        return
    end
    local gid = tonumber(groupId)
    if not gid or not memberIdentifier then return end
    MySQL.Async.fetchAll('SELECT ranks FROM ex_Groups WHERE id = @id', { ['@id'] = gid }, function(g)
        if not g or not g[1] then return end
        local ranks = {}
        local raw = g[1].ranks
        if type(raw) == 'string' and raw ~= '' then
            local ok, decoded = pcall(json.decode, raw)
            if ok and type(decoded) == 'table' then ranks = decoded end
        elseif type(raw) == 'table' then
            ranks = raw
        end
        local maxDefined = 1
        for _, r in ipairs(ranks) do
            if type(r.id) == 'number' and r.id > maxDefined then maxDefined = r.id end
        end
        MySQL.Async.fetchAll('SELECT group_id, rank_id FROM ex_GroupsPlayer WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(t)
            if not t or not t[1] or tonumber(t[1].group_id) ~= gid then return end
            local currentRank = tonumber(t[1].rank_id) or 1
            if currentRank >= maxDefined then
                TriggerClientEvent('esx:showNotification', src, 'Ce membre est déjà au rang maximum.')
                return
            end
            MySQL.Async.execute('UPDATE ex_GroupsPlayer SET rank_id = rank_id + 1 WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(rows)
                if rows and rows > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Membre promu.')
                    local target = ESX.GetPlayerFromIdentifier(memberIdentifier)
                    if target then TriggerClientEvent('esx:showNotification', target.source, 'Vous avez été promu.') end
                    TriggerEvent('ex:log', 'Admin Promotion', ('%s a promu %s (groupe %s)'):format(GetPlayerName(src), memberIdentifier, gid))
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la promotion.')
                end
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:AdminDemoteMember')
AddEventHandler('Exost:server:AdminDemoteMember', function(groupId, memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        return
    end
    local gid = tonumber(groupId)
    if not gid or not memberIdentifier then return end
    MySQL.Async.fetchAll('SELECT ranks FROM ex_Groups WHERE id = @id', { ['@id'] = gid }, function(g)
        if not g or not g[1] then return end
        local ranks = {}
        local raw = g[1].ranks
        if type(raw) == 'string' and raw ~= '' then
            local ok, decoded = pcall(json.decode, raw)
            if ok and type(decoded) == 'table' then ranks = decoded end
        elseif type(raw) == 'table' then
            ranks = raw
        end
        local minDefined = nil
        for _, r in ipairs(ranks) do
            if type(r.id) == 'number' then
                if not minDefined or r.id < minDefined then minDefined = r.id end
            end
        end
        minDefined = minDefined or 1
        MySQL.Async.fetchAll('SELECT group_id, rank_id FROM ex_GroupsPlayer WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(t)
            if not t or not t[1] or tonumber(t[1].group_id) ~= gid then return end
            local currentRank = tonumber(t[1].rank_id) or minDefined
            if currentRank <= minDefined then
                TriggerClientEvent('esx:showNotification', src, 'Ce membre est déjà au rang minimum.')
                return
            end
            MySQL.Async.execute('UPDATE ex_GroupsPlayer SET rank_id = rank_id - 1 WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(rows)
                if rows and rows > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Membre rétrogradé.')
                    local target = ESX.GetPlayerFromIdentifier(memberIdentifier)
                    if target then TriggerClientEvent('esx:showNotification', target.source, 'Vous avez été rétrogradé.') end
                    TriggerEvent('ex:log', 'Admin Rétrogradation', ('%s a rétrogradé %s (groupe %s)'):format(GetPlayerName(src), memberIdentifier, gid))
                else
                    TriggerClientEvent('esx:showNotification', src, 'Erreur lors de la rétrogradation.')
                end
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:AdminKickMember')
AddEventHandler('Exost:server:AdminKickMember', function(groupId, memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.getGroup or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        return
    end
    local gid = tonumber(groupId)
    if not gid or not memberIdentifier then return end
    MySQL.Async.fetchAll('SELECT group_id FROM ex_GroupsPlayer WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(t)
        if not t or not t[1] or tonumber(t[1].group_id) ~= gid then return end
        MySQL.Async.execute('DELETE FROM ex_GroupsPlayer WHERE identifier = @identifier', { ['@identifier'] = memberIdentifier }, function(rows)
            if rows and rows > 0 then
                TriggerClientEvent('esx:showNotification', src, 'Membre viré du groupe.')
                local target = ESX.GetPlayerFromIdentifier(memberIdentifier)
                if target then TriggerClientEvent('esx:showNotification', target.source, 'Vous avez été viré du groupe.') end
                TriggerEvent('ex:log', 'Admin Renvoi', ('%s a viré %s (groupe %s)'):format(GetPlayerName(src), memberIdentifier, gid))
            else
                TriggerClientEvent('esx:showNotification', src, 'Erreur lors du renvoi.')
            end
        end)
    end)
end)