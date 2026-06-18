ESX = exports['es_extended']:getSharedObject()

local PublicServiceDuty = {}
local RecruitInvites = {}

RegisterNetEvent('Exost:server:PublicService:CheckDuty')
AddEventHandler('Exost:server:PublicService:CheckDuty', function()
    local src = source
    local isOnDuty = PublicServiceDuty[src] or false
    TriggerClientEvent('Exost:client:PublicService:DutyState', src, isOnDuty)
end)

-- ############################################################################################################

RegisterNetEvent('Exost:server:GetPlayerGroupInfo')
AddEventHandler('Exost:server:GetPlayerGroupInfo', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local playerIdentifier = xPlayer.identifier
    
    MySQL.Async.fetchAll([[SELECT g.name AS groupName, g.group_type AS groupType,
                                 (SELECT JSON_OBJECT('id', r.id, 'name', r.name) FROM JSON_TABLE(g.ranks, '$[*]' COLUMNS (id INT PATH '$.id', name VARCHAR(50) PATH '$.name')) r
                                  WHERE r.id = gp.rank_id LIMIT 1) AS rankInfo,
                                 g.ranks AS groupRanks
                          FROM ex_GroupsPlayer gp 
                          JOIN ex_Groups g ON gp.group_id = g.id 
                          WHERE gp.identifier = @identifier]], 
    {
        ['@identifier'] = playerIdentifier
    }, function(result)
        if result and #result > 0 then
            local groupName = result[1].groupName or "Aucun"
            local groupType = result[1].groupType or "Aucun"
            if groupType == 'Groupe illégal' then groupType = 'Illégal' end
            local rankInfo = json.decode(result[1].rankInfo) or { id = 0, name = "Aucun" }
            local groupRanks = json.decode(result[1].groupRanks) or {}
            TriggerClientEvent('Exost:client:UpdateGroupInfo', src, groupName, rankInfo, groupRanks, groupType)
        else
            TriggerClientEvent('Exost:client:UpdateGroupInfo', src, "Aucun", { id = 0, name = "Aucun" }, {}, "Aucun")
        end
    end)
end)

-- ############################################################################################################

RegisterNetEvent('Exost:server:GetZones')
AddEventHandler('Exost:server:GetZones', function()
    local src = source
    
    MySQL.Async.fetchAll('SELECT name, x, y, z, radius FROM ex_Zones', {}, function(result)
        if result and #result > 0 then
            TriggerClientEvent('Exost:client:ReceiveZones', src, result)
        else
            TriggerClientEvent('Exost:client:ReceiveZones', src, {})
        end
    end)
end)

-- ############################################################################################################

ESX.RegisterServerCallback('Exost:server:IsHighestRank', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end

    MySQL.Async.fetchAll('SELECT gp.group_id, gp.rank_id FROM ex_GroupsPlayer gp WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        if result[1] then
            local groupId = result[1].group_id
            local playerRank = result[1].rank_id

            MySQL.Async.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', {
                ['@groupId'] = groupId
            }, function(maxRank)
                if maxRank and tonumber(maxRank) == tonumber(playerRank) then
                    cb(true)
                else
                    cb(false)
                end
            end)
        else
            cb(false)
        end
    end)
end)

-- ############################################################################################################

-- Retourne le type de groupe du joueur (Service public / Entreprise privée / Illégal)
ESX.RegisterServerCallback('Exost:server:GetPlayerGroupType', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(nil) end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType == 'Groupe illégal' then groupType = 'Illégal' end
        cb(groupType)
    end)
end)

-- ############################################################################################################

-- Prendre son service (Service public)
RegisterNetEvent('Exost:server:PublicService:TakeDuty')
AddEventHandler('Exost:server:PublicService:TakeDuty', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType ~= 'Service public' then
            TriggerClientEvent('esx:showNotification', src, "~r~Réservé aux groupes de service public.")
            return
        end

        PublicServiceDuty[src] = true
        TriggerClientEvent('Exost:client:PublicService:DutyState', src, true)
        TriggerClientEvent('esx:showNotification', src, "~g~Vous avez pris votre service.")
       -- TriggerEvent('ex:log', 'Prise de service', ('%s a pris son service (Service public)'):format(GetPlayerName(src)))

        MySQL.Async.fetchAll('SELECT g.id AS groupId, g.name AS groupName FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(gres)
            if gres and gres[1] then
                local gid = gres[1].groupId
                local gname = gres[1].groupName
                
                local targetJob = Config.GroupJobs[gname]
                if not targetJob then
                    for k, v in pairs(Config.GroupJobs) do
                        if string.lower(k) == string.lower(gname) then
                            targetJob = v
                            break
                        end
                    end
                end

                local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
                local currentName = job and job.name or ''
                local currentGrade = job and tonumber(job.grade) or 0

                if targetJob then
                    if currentName == targetJob then
                        xPlayer.setJob(targetJob, currentGrade)
                    elseif currentName == 'off' .. targetJob then
                        xPlayer.setJob(targetJob, currentGrade)
                    else
                        xPlayer.setJob(targetJob, 0)
                    end
                    TriggerClientEvent('esx:showNotification', src, "~g~Votre métier a été mis à jour : " .. targetJob)
                else
                    if currentName:sub(1,3) == 'off' then
                        local base = currentName:gsub('^off','')
                        xPlayer.setJob(base, currentGrade)
                    end
                end
                MySQL.Async.fetchScalar('SELECT CONCAT(firstname, " ", lastname) FROM users WHERE identifier = @identifier', {
                    ['@identifier'] = xPlayer.identifier
                }, function(fullName)
                    local displayName = (type(fullName) == 'string' and fullName ~= '' and fullName) or GetPlayerName(src)
                    MySQL.Async.fetchAll('SELECT DISTINCT identifier FROM ex_GroupsPlayer WHERE group_id = @groupId', { ['@groupId'] = gid }, function(members)
                        local sent = {}
                        for _, m in ipairs(members or {}) do
                            if m and m.identifier and not sent[m.identifier] then
                                sent[m.identifier] = true
                                local t = ESX.GetPlayerFromIdentifier(m.identifier)
                                if t and t.source ~= src then
                                    TriggerClientEvent('esx:showNotification', t.source, ('~b~%s~s~ a pris son service (%s)'):format(displayName, gname))
                                end
                            end
                        end
                    end)
                end)
            end
        end)
    end)
end)

AddEventHandler('playerDropped', function()
    local src = source
    PublicServiceDuty[src] = nil
end)

-- Quitter son service (Service public)
RegisterNetEvent('Exost:server:PublicService:LeaveDuty')
AddEventHandler('Exost:server:PublicService:LeaveDuty', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchScalar('SELECT g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(groupType)
        if groupType ~= 'Service public' then
            TriggerClientEvent('esx:showNotification', src, "~r~Réservé aux groupes de service public.")
            return
        end

        PublicServiceDuty[src] = nil
        TriggerClientEvent('Exost:client:PublicService:DutyState', src, false)
        TriggerClientEvent('esx:showNotification', src, "~r~Vous avez quitté votre service.")
        --TriggerEvent('ex:log', 'Fin de service', ('%s a quitté son service (Service public)'):format(GetPlayerName(src)))

        MySQL.Async.fetchAll('SELECT g.id AS groupId, g.name AS groupName FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(gres)
            if gres and gres[1] then
                local gid = gres[1].groupId
                local gname = gres[1].groupName
                local job = xPlayer.getJob and xPlayer.getJob() or xPlayer.job
                if job and job.name then
                    local name = tostring(job.name)
                    local grade = tonumber(job.grade) or 0
                    if name:sub(1,3) ~= 'off' then
                        xPlayer.setJob('off' .. name, grade, false)
                    else
                        xPlayer.setJob(name, grade, false)
                    end
                end
                MySQL.Async.fetchScalar('SELECT CONCAT(firstname, " ", lastname) FROM users WHERE identifier = @identifier', {
                    ['@identifier'] = xPlayer.identifier
                }, function(fullName)
                    local displayName = (type(fullName) == 'string' and fullName ~= '' and fullName) or GetPlayerName(src)
                    MySQL.Async.fetchAll('SELECT DISTINCT identifier FROM ex_GroupsPlayer WHERE group_id = @groupId', { ['@groupId'] = gid }, function(members)
                        local sent = {}
                        for _, m in ipairs(members or {}) do
                            if m and m.identifier and not sent[m.identifier] then
                                sent[m.identifier] = true
                                local t = ESX.GetPlayerFromIdentifier(m.identifier)
                                if t and t.source ~= src then
                                    TriggerClientEvent('esx:showNotification', t.source, ('~r~%s~s~ a quitté son service (%s)'):format(displayName, gname))
                                end
                            end
                        end
                    end)
                end)
            end
        end)
    end)
end)

RegisterNetEvent('Exost:server:GetGroupPlayers')
AddEventHandler('Exost:server:GetGroupPlayers', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT gp.identifier, g.name as groupName, gp.rank_id, CONCAT(u.firstname, " ", u.lastname) as playerName FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id JOIN users u ON gp.identifier = u.identifier WHERE gp.group_id = (SELECT group_id FROM ex_GroupsPlayer WHERE identifier = @identifier)', {
        ['@identifier'] = xPlayer.identifier
    }, function(players)
        local playerList = {}

        for _, player in ipairs(players) do
            table.insert(playerList, {
                name = player.playerName,
                rank = player.rank_id,
                identifier = player.identifier
            })
        end

        TriggerClientEvent('Exost:client:ReceiveGroupPlayers', src, playerList)
    end)
end)
RegisterNetEvent('Exost:server:GetGroupPlayersByGroupId')
AddEventHandler('Exost:server:GetGroupPlayersByGroupId', function(groupId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local gid = tonumber(groupId)
    if not gid then return end

    MySQL.Async.fetchAll('SELECT gp.identifier, g.name as groupName, gp.rank_id, CONCAT(u.firstname, " ", u.lastname) as playerName FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id JOIN users u ON gp.identifier = u.identifier WHERE gp.group_id = @groupId', {
        ['@groupId'] = gid
    }, function(players)
        local playerList = {}

        for _, player in ipairs(players) do
            table.insert(playerList, {
                name = player.playerName,
                rank = player.rank_id,
                identifier = player.identifier
            })
        end

        TriggerClientEvent('Exost:client:ReceiveGroupPlayersByGroupId', src, playerList)
    end)
end)

-- ############################################################################################################

RegisterNetEvent('Exost:server:PromoteMember')
AddEventHandler('Exost:server:PromoteMember', function(memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT gp.group_id, gp.rank_id, g.ranks FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(leaderData)
        if not leaderData[1] then
            TriggerClientEvent('esx:showNotification', src, "~r~Vous devez être dans un groupe.")
            return
        end
        local groupId = leaderData[1].group_id
        local leaderRank = tonumber(leaderData[1].rank_id)
        local ranksJson = leaderData[1].ranks
        MySQL.Async.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', {
            ['@groupId'] = groupId
        }, function(maxRank)
            if not maxRank or tonumber(maxRank) ~= leaderRank then
                TriggerClientEvent('esx:showNotification', src, "~r~Permissions insuffisantes.")
                return
            end
            MySQL.Async.fetchAll('SELECT group_id, rank_id FROM ex_GroupsPlayer WHERE identifier = @identifier', {
                ['@identifier'] = memberIdentifier
            }, function(targetData)
                if not targetData[1] or tonumber(targetData[1].group_id) ~= tonumber(groupId) then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce joueur n'est pas dans votre groupe.")
                    return
                end
                local currentRank = tonumber(targetData[1].rank_id)
                local ranks = {}
                local ok, decoded = pcall(json.decode, ranksJson)
                if ok and type(decoded) == 'table' then ranks = decoded end
                local maxDefined = currentRank
                for _, r in ipairs(ranks) do
                    if type(r.id) == 'number' then
                        if not maxDefined or r.id > maxDefined then maxDefined = r.id end
                    end
                end
                if currentRank >= (maxDefined or currentRank) then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce membre est déjà au rang maximum.")
                    return
                end
                MySQL.Async.execute('UPDATE ex_GroupsPlayer SET rank_id = rank_id + 1 WHERE identifier = @identifier', {
                    ['@identifier'] = memberIdentifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, "~g~Le membre a été promu.")
                        TriggerEvent('ex:log', 'Promotion', ('%s a promu %s'):format(GetPlayerName(src), memberIdentifier))
                    else
                        TriggerClientEvent('esx:showNotification', src, "~r~Impossible de promouvoir le membre.")
                    end
                end)
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:DemoteMember')
AddEventHandler('Exost:server:DemoteMember', function(memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT gp.group_id, gp.rank_id, g.ranks FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(leaderData)
        if not leaderData[1] then
            TriggerClientEvent('esx:showNotification', src, "~r~Vous devez être dans un groupe.")
            return
        end
        local groupId = leaderData[1].group_id
        local leaderRank = tonumber(leaderData[1].rank_id)
        local ranksJson = leaderData[1].ranks
        MySQL.Async.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', {
            ['@groupId'] = groupId
        }, function(maxRank)
            if not maxRank or tonumber(maxRank) ~= leaderRank then
                TriggerClientEvent('esx:showNotification', src, "~r~Permissions insuffisantes.")
                return
            end
            MySQL.Async.fetchAll('SELECT group_id, rank_id FROM ex_GroupsPlayer WHERE identifier = @identifier', {
                ['@identifier'] = memberIdentifier
            }, function(targetData)
                if not targetData[1] or tonumber(targetData[1].group_id) ~= tonumber(groupId) then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce joueur n'est pas dans votre groupe.")
                    return
                end
                local currentRank = tonumber(targetData[1].rank_id)
                local ranks = {}
                local ok, decoded = pcall(json.decode, ranksJson)
                if ok and type(decoded) == 'table' then ranks = decoded end
                local minDefined = nil
                for _, r in ipairs(ranks) do
                    if type(r.id) == 'number' then
                        if not minDefined or r.id < minDefined then minDefined = r.id end
                    end
                end
                minDefined = minDefined or 1
                if currentRank <= minDefined then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce membre est déjà au rang minimum.")
                    return
                end
                MySQL.Async.execute('UPDATE ex_GroupsPlayer SET rank_id = rank_id - 1 WHERE identifier = @identifier', {
                    ['@identifier'] = memberIdentifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, "~g~Le membre a été rétrogradé.")
                        TriggerEvent('ex:log', 'Rétrogradation', ('%s a rétrogradé %s'):format(GetPlayerName(src), memberIdentifier))
                    else
                        TriggerClientEvent('esx:showNotification', src, "~r~Impossible de rétrograder le membre.")
                    end
                end)
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:KickMember')
AddEventHandler('Exost:server:KickMember', function(memberIdentifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT gp.group_id, gp.rank_id FROM ex_GroupsPlayer gp WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(leaderData)
        if not leaderData[1] then
            TriggerClientEvent('esx:showNotification', src, "~r~Vous devez être dans un groupe.")
            return
        end
        local groupId = leaderData[1].group_id
        local leaderRank = tonumber(leaderData[1].rank_id)
        MySQL.Async.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', {
            ['@groupId'] = groupId
        }, function(maxRank)
            if not maxRank or tonumber(maxRank) ~= leaderRank then
                TriggerClientEvent('esx:showNotification', src, "~r~Permissions insuffisantes.")
                return
            end
            MySQL.Async.fetchAll('SELECT group_id, rank_id FROM ex_GroupsPlayer WHERE identifier = @identifier', {
                ['@identifier'] = memberIdentifier
            }, function(targetData)
                if not targetData[1] or tonumber(targetData[1].group_id) ~= tonumber(groupId) then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce joueur n'est pas dans votre groupe.")
                    return
                end
                local targetRank = tonumber(targetData[1].rank_id)
                if targetRank >= leaderRank then
                    TriggerClientEvent('esx:showNotification', src, "~r~Vous ne pouvez pas virer un membre de rang égal ou supérieur.")
                    return
                end
                MySQL.Async.execute('DELETE FROM ex_GroupsPlayer WHERE identifier = @identifier', {
                    ['@identifier'] = memberIdentifier
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        TriggerClientEvent('esx:showNotification', src, "~g~Le membre a été viré.")
                        TriggerEvent('ex:log', 'Renvoi', ('%s a viré %s'):format(GetPlayerName(src), memberIdentifier))
                    else
                        TriggerClientEvent('esx:showNotification', src, "~r~Impossible de virer le membre.")
                    end
                end)
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:RecruitMember')
AddEventHandler('Exost:server:RecruitMember', function(targetServerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT gp.group_id, gp.rank_id, g.ranks, g.name FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(leaderData)
        if not leaderData[1] then
            TriggerClientEvent('esx:showNotification', src, "~r~Vous devez être dans un groupe.")
            return
        end
        local groupId = leaderData[1].group_id
        local leaderRank = tonumber(leaderData[1].rank_id)
        local ranksJson = leaderData[1].ranks
        local groupName = leaderData[1].name
        MySQL.Async.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', {
            ['@groupId'] = groupId
        }, function(maxRank)
            if not maxRank or tonumber(maxRank) ~= leaderRank then
                TriggerClientEvent('esx:showNotification', src, "~r~Permissions insuffisantes.")
                return
            end
            local target = ESX.GetPlayerFromId(targetServerId)
            if not target then
                TriggerClientEvent('esx:showNotification', src, "~r~Joueur introuvable.")
                return
            end
            local targetIdentifier = target.identifier
            MySQL.Async.fetchAll('SELECT group_id FROM ex_GroupsPlayer WHERE identifier = @identifier', {
                ['@identifier'] = targetIdentifier
            }, function(tRes)
                if tRes[1] and tRes[1].group_id then
                    TriggerClientEvent('esx:showNotification', src, "~r~Ce joueur appartient déjà à un groupe.")
                    return
                end
                RecruitInvites[targetIdentifier] = { groupId = groupId, inviter = src }
                TriggerClientEvent('Exost:client:RecruitInvite', target.source, groupName, GetPlayerName(src))
                TriggerClientEvent('esx:showNotification', src, "Invitation envoyée.")
            end)
        end)
    end)
end)

RegisterNetEvent('Exost:server:RecruitMemberRespond')
AddEventHandler('Exost:server:RecruitMemberRespond', function(accepted)
    local src = source
    local target = ESX.GetPlayerFromId(src)
    if not target then return end
    local targetIdentifier = target.identifier
    local invite = RecruitInvites[targetIdentifier]
    if not invite then return end
    local inviterSrc = invite.inviter
    local inviter = ESX.GetPlayerFromId(inviterSrc)
    if not inviter then
        RecruitInvites[targetIdentifier] = nil
        TriggerClientEvent('esx:showNotification', src, "~r~Invitation expirée.")
        return
    end
    if not accepted then
        RecruitInvites[targetIdentifier] = nil
        TriggerClientEvent('esx:showNotification', inviter.source, "Invitation refusée.")
        TriggerClientEvent('esx:showNotification', src, "~r~Recrutement refusé.")
        return
    end
    local groupId = invite.groupId
    MySQL.Async.fetchAll('SELECT gp.rank_id, g.ranks, g.name, g.group_type FROM ex_GroupsPlayer gp JOIN ex_Groups g ON gp.group_id = g.id WHERE gp.identifier = @identifier', {
        ['@identifier'] = inviter.identifier
    }, function(leaderData)
        if not leaderData[1] or tonumber(leaderData[1].rank_id) ~= tonumber(MySQL.Sync.fetchScalar('SELECT MAX(rank_id) FROM ex_GroupsPlayer WHERE group_id = @groupId', { ['@groupId'] = groupId })) then
            RecruitInvites[targetIdentifier] = nil
            TriggerClientEvent('esx:showNotification', src, "~r~Invitation invalide.")
            return
        end
        MySQL.Async.fetchAll('SELECT group_id FROM ex_GroupsPlayer WHERE identifier = @identifier', { ['@identifier'] = targetIdentifier }, function(tRes)
            if tRes[1] and tRes[1].group_id then
                RecruitInvites[targetIdentifier] = nil
                TriggerClientEvent('esx:showNotification', src, "~r~Vous êtes déjà dans un groupe.")
                return
            end
            local ranksJson = leaderData[1].ranks
            local ranks = {}
            local ok, decoded = pcall(json.decode, ranksJson)
            if ok and type(decoded) == 'table' then ranks = decoded end
            local minRank = nil
            for _, r in ipairs(ranks) do
                if type(r.id) == 'number' then
                    if not minRank or r.id < minRank then minRank = r.id end
                end
            end
            minRank = minRank or 1
            MySQL.Async.execute('INSERT INTO ex_GroupsPlayer (identifier, group_id, rank_id) VALUES (@identifier, @group_id, @rank_id)', {
                ['@identifier'] = targetIdentifier,
                ['@group_id'] = groupId,
                ['@rank_id'] = minRank
            }, function(rowsChanged)
                RecruitInvites[targetIdentifier] = nil
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', inviter.source, "~g~Joueur recruté dans le groupe.")
                    TriggerClientEvent('esx:showNotification', src, "~g~Vous avez rejoint le groupe.")
                    TriggerEvent('ex:log', 'Recrutement', ('%s a recruté %s dans le groupe %s'):format(GetPlayerName(inviter.source), GetPlayerName(src), groupId))

                    if leaderData[1].group_type == 'Service public' or leaderData[1].group_type == 'Entreprise privée' then
                        local jobName = Config.GroupJobs[leaderData[1].name]
                        if not jobName then
                            for k, v in pairs(Config.GroupJobs) do
                                if string.lower(k) == string.lower(leaderData[1].name) then
                                    jobName = v
                                    break
                                end
                            end
                        end

                        if jobName then
                            local xTarget = ESX.GetPlayerFromId(src)
                            if xTarget then
                                xTarget.setJob(jobName, 0)
                                TriggerClientEvent('esx:showNotification', src, "~g~Votre métier a été mis à jour.")
                            end
                        end
                    end
                else
                    TriggerClientEvent('esx:showNotification', inviter.source, "~r~Erreur lors du recrutement.")
                end
            end)
        end)
    end)
end)