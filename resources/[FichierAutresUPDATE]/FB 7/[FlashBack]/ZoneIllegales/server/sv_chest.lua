ESX = exports['es_extended']:getSharedObject()

RegisterServerEvent("Exost:server:SaveChest")
AddEventHandler("Exost:server:SaveChest", function(pos, weight, slots, group)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    MySQL.Async.execute('INSERT INTO ex_GroupStashes (pos, weight, slots, `group`, owner) VALUES (@pos, @weight, @slots, @group, @owner)', {
        ['@pos'] = json.encode(pos),
        ['@weight'] = weight,
        ['@slots'] = slots,
        ['@group'] = group
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', _source, 'Coffre crée avec succès.')
        else
            TriggerClientEvent('esx:showNotification', _source, 'Erreur lors de la création du coffre.')
        end
    end)
end)

--
--
--

RegisterNetEvent("stash:requestStashes")
AddEventHandler("stash:requestStashes", function()
    local src = source
    local stashes = {}

    MySQL.Async.fetchAll("SELECT id, pos, weight, slots, `group` FROM ex_GroupStashes", {}, function(result)
        for _, stash in ipairs(result) do
            local pos = json.decode(stash.pos)
            table.insert(stashes, {
                id = stash.id,
                x = pos.x, 
                y = pos.y, 
                z = pos.z,
                weight = stash.weight,
                slots = stash.slots,
                group = stash.group
            })
        end
        TriggerClientEvent("stash:sendStashes", src, stashes)
    end)
end)

--
--
--

RegisterServerEvent("Exost:server:CreateStash")
AddEventHandler("Exost:server:CreateStash", function(id, weight, slots)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    exports.ox_inventory:RegisterStash('GroupStash-' .. id, 'Coffre de Groupe', slots, weight)
end)

--
--
--

ESX.RegisterServerCallback('Exost:server:GetStashes', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM ex_GroupStashes', {}, function(result)
        cb(result)
    end)
end)

--
--
-- 

ESX.RegisterServerCallback('Exost:server:CanAccessStash', function(source, cb, stashId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then 
        cb(false)
        return
    end

    local playerIdentifier = xPlayer.identifier

    MySQL.Async.fetchAll([[
        SELECT g.name AS groupName, 
               g.id AS groupId
        FROM ex_GroupsPlayer gp 
        JOIN ex_Groups g ON gp.group_id = g.id 
        WHERE gp.identifier = @identifier
    ]], {
        ['@identifier'] = playerIdentifier
    }, function(groupResult)
        if not groupResult or #groupResult == 0 then
            cb(false)
            return
        end

        local playerGroup = groupResult[1].groupName
        local playerGroupId = groupResult[1].groupId

        -- Récupérer les infos du stash
        MySQL.Async.fetchAll("SELECT `group` FROM ex_GroupStashes WHERE id = @stashId", {
            ['@stashId'] = stashId
        }, function(stashResult)
            if not stashResult or #stashResult == 0 then
                cb(false)
                return
            end

            local stashGroup = stashResult[1].group

            if stashGroup == playerGroup then
                cb(true) -- Le joueur peut ouvrir le stash
            else
                cb(false) -- Le joueur ne peut pas ouvrir ce stash
            end
        end)
    end)
end)
