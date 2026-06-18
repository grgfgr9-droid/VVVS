ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('ex_racing:getUserGroup', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        cb(xPlayer.getGroup())
    else
        cb('user')
    end
end)

ESX.RegisterServerCallback('ex_racing:getBestTime', function(source, cb, raceId)
    MySQL.Async.fetchScalar('SELECT MIN(time) FROM manny_race_times WHERE race_id = @raceId', {['@raceId'] = raceId}, function(bestTime)
        cb(bestTime)
    end)
end)

ESX.RegisterServerCallback('ex_racing:getPersonalBestTime', function(source, cb, raceId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb(nil) return end
    
    MySQL.Async.fetchScalar('SELECT MIN(time) FROM manny_race_times WHERE race_id = @raceId AND identifier = @identifier', {
        ['@raceId'] = raceId,
        ['@identifier'] = xPlayer.identifier
    }, function(bestTime)
        cb(bestTime)
    end)
end)

ESX.RegisterServerCallback('ex_racing:getRaceLeaderboard', function(source, cb, raceId)
    MySQL.Async.fetchAll('SELECT player_name, time, vehicle, date FROM manny_race_times WHERE race_id = @raceId ORDER BY time ASC LIMIT 20', {
        ['@raceId'] = raceId
    }, function(results)
        cb(results)
    end)
end)

RegisterNetEvent('ex_racing:saveRace')
AddEventHandler('ex_racing:saveRace', function(name, checkpoints, type, laps)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer.getGroup() ~= Config.MenuRank then return end

    MySQL.Async.execute('INSERT INTO manny_races (name, checkpoints, created_by, type, laps) VALUES (@name, @checkpoints, @created_by, @type, @laps)', {
        ['@name'] = name,
        ['@checkpoints'] = json.encode(checkpoints),
        ['@created_by'] = xPlayer.getName(),
        ['@type'] = type or 'sprint',
        ['@laps'] = laps or 1
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Course sauvegardée !')
            TriggerEvent('ex_racing:loadRaces') -- Reload for everyone
        end
    end)
end)

RegisterNetEvent('ex_racing:loadRaces')
AddEventHandler('ex_racing:loadRaces', function()
    local src = source
    MySQL.Async.fetchAll('SELECT * FROM manny_races', {}, function(result)
        local races = {}
        for i=1, #result do
            result[i].checkpoints = json.decode(result[i].checkpoints)
            table.insert(races, result[i])
        end
        TriggerClientEvent('ex_racing:updateRaces', -1, races)
    end)
end)

RegisterNetEvent('ex_racing:finishRace')
AddEventHandler('ex_racing:finishRace', function(raceId, time, vehicleName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    MySQL.Async.execute('INSERT INTO manny_race_times (race_id, identifier, player_name, time, vehicle) VALUES (@raceId, @identifier, @name, @time, @vehicle)', {
        ['@raceId'] = raceId,
        ['@identifier'] = xPlayer.identifier,
        ['@name'] = xPlayer.getName(),
        ['@time'] = time,
        ['@vehicle'] = vehicleName or 'Unknown'
    })
    
    -- Check if record broken
    MySQL.Async.fetchScalar('SELECT MIN(time) FROM manny_race_times WHERE race_id = @raceId', {['@raceId'] = raceId}, function(bestTime)
        if bestTime and time <= bestTime then
            TriggerClientEvent('esx:showNotification', -1, '~y~Nouveau record sur le circuit par ' .. xPlayer.getName() .. ' !')
        end
    end)
end)