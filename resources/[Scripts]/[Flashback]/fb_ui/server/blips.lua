ESX = exports['es_extended']:getSharedObject()

local function GetPlayerIdentifier(source)
    local identifiers = GetPlayerIdentifiers(source)
    return identifiers[1]
end

RegisterNetEvent('chinaleak:sqidjjsdqijsidqijsqdchinacreateskjosqdkdsq_')
AddEventHandler('chinaleak:sqidjjsdqijsidqijsqdchinacreateskjosqdkdsq_', function(data)
    local source = source
    local identifier = GetPlayerIdentifier(source)


    MySQL.Async.insert(
        'INSERT INTO blips (name, x, y, z, sprite, color, scale, opacity, creator_identifier, street_name, hidden) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        {
            data.name,
            data.x,
            data.y,
            data.z,
            data.sprite,
            data.color,
            data.scale,
            data.alpha,
            identifier,
            data.streetName,
            false
        },
        function(id)
            if id then
                print("id du id:", id)
                data.id = id
                data.creator_identifier = identifier
                data.hidden = false

                TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', source, id, data)

                TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', -1, id, data)
                TriggerClientEvent('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinashowblip', -1, id, data)

                MySQL.Async.fetchAll('SELECT * FROM blips WHERE creator_identifier = ?',
                    { identifier },
                    function(results)
                        if results then
                            for i, blip in ipairs(results) do
                                results[i].hidden = results[i].hidden == 1
                            end
                            TriggerClientEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjirloaddblipp', source, results)
                        end
                    end
                )
            end
        end
    )
end)

RegisterNetEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsupdate_')
AddEventHandler('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsupdate_', function(data)
    local source = source
    local identifier = GetPlayerIdentifier(source)

    MySQL.Async.execute(
        'UPDATE blips SET name = ?, x = ?, y = ?, z = ?, sprite = ?, color = ?, scale = ?, opacity = ?, street_name = ? WHERE id = ? AND creator_identifier = ?',
        { data.name, data.x, data.y, data.z, data.sprite, data.color, data.scale, data.opacity, data.street_name, data
            .id, identifier },
        function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', -1, data.id, data)
            end
        end
    )
end)

RegisterNetEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsdelete_')
AddEventHandler('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsdelete_', function(blipId)
    local source = source
    local identifier = GetPlayerIdentifier(source)

    MySQL.Async.execute('DELETE FROM blips WHERE id = ? AND creator_identifier = ?',
        { blipId, identifier },
        function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjiremoveblipp', -1, blipId)
            end
        end
    )
end)

RegisterNetEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsshare_')
AddEventHandler('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsshare_', function(playerId, blipId)
    local source = source
    local identifier = GetPlayerIdentifier(source)
    local targetIdentifier = GetPlayerIdentifier(playerId)

    if targetIdentifier then
        MySQL.Async.fetchAll('SELECT * FROM blips WHERE id = ?', { blipId },
            function(results)
                if results and #results > 0 then
                    MySQL.Async.insert('INSERT INTO blips_shared (blip_id, shared_type, target_id) VALUES (?, ?, ?)',
                        { blipId, 'player', targetIdentifier },
                        function(id)
                            if id then
                                TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', playerId, blipId,
                                    results[1])
                            end
                        end
                    )
                else
                    print("Blip ID does not exist in blips table")
                end
            end
        )
    end
end)

RegisterNetEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdssharetogrouppp_')
AddEventHandler('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdssharetogrouppp_', function(groupId, blipId)
    MySQL.Async.insert('INSERT INTO blips_shared (blip_id, shared_type, target_id) VALUES (?, ?, ?)',
        { blipId, 'group', groupId },
        function(id)
            if id then
                -- local groupMembers = GetGroupMembers(groupId)
                -- for _, member in ipairs(groupMembers) do
                --     TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', member.source, blipId, blipData)
                -- end
            end
        end
    )
end)

RegisterNetEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_')
AddEventHandler('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_', function()
    local source = source
    local identifier = GetPlayerIdentifier(source)

    MySQL.Async.fetchAll('SELECT * FROM blips WHERE hidden = 0',
        {},
        function(results)
            if results then
                for i, blip in ipairs(results) do
                    results[i].hidden = results[i].hidden == 1
                end
            end
            TriggerClientEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjirloaddblipp', source, results or {})
        end
    )
end)




RegisterNetEvent('Chinaleak:sqjdjsdqisdqjsqdichinahidesqjdsdiqjsd_')
AddEventHandler('Chinaleak:sqjdjsdqisdqjsqdichinahidesqjdsdiqjsd_', function(blipId)
    local source = source
    local identifier = GetPlayerIdentifier(source)

    MySQL.Async.execute('UPDATE blips SET hidden = 1 WHERE id = ? AND creator_identifier = ?',
        { blipId, identifier },
        function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinahideblip', -1, blipId)
            end
        end
    )
end)

RegisterNetEvent('Chinaleak:sqjdjsdqisdqjsqdichinahidesqjdsdiqjsd_')
AddEventHandler('Chinaleak:sqjdjsdqisdqjsqdichinahidesqjdsdiqjsd_', function(blipId)
    MySQL.Async.execute('UPDATE blips SET hidden = 1 WHERE id = ?', { blipId })
end)

RegisterNetEvent('Chinaleak:sqjdjsdqisdqjsqdichinashowwwsqjdsdiqjsd_')
AddEventHandler('Chinaleak:sqjdjsdqisdqjsqdichinashowwwsqjdsdiqjsd_', function(blipId)
    local source = source
    local identifier = GetPlayerIdentifier(source)

    MySQL.Async.execute('UPDATE blips SET hidden = 0 WHERE id = ? AND creator_identifier = ?',
        { blipId, identifier },
        function(rowsChanged)
            if rowsChanged > 0 then
                MySQL.Async.fetchAll('SELECT * FROM blips WHERE id = ?', { blipId },
                    function(results)
                        if results and #results > 0 then
                            TriggerClientEvent('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinashowblip', -1, blipId,
                                results[1])
                        end
                    end
                )
            end
        end
    )
end)


RegisterNetEvent('Chinaleak:sdplazretuzilpsflqssjgritejzaeazchinaleaksdko_')
AddEventHandler('Chinaleak:sdplazretuzilpsflqssjgritejzaeazchinaleaksdko_', function(blipId)
    TriggerClientEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjiremoveblipp', -1, blipId)
end)

RegisterNetEvent('Chinaleak:skqokdoqkghpzzapzaepazchinasppsps_')
AddEventHandler('Chinaleak:skqokdoqkghpzzapzaepazchinasppsps_', function(data)
    local source = source
    TriggerClientEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', -1, data.id, data)
end)

RegisterNetEvent('fb:blips:requestOpen')
AddEventHandler('fb:blips:requestOpen', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local group = xPlayer.getGroup()
        if group == 'admin' or group == 'superadmin' then
            TriggerClientEvent('fb:blips:authorizedOpen', source)
        else
            TriggerClientEvent('esx:showNotification', source, '~r~Vous n\'avez pas la permission.')
        end
    end
end)
