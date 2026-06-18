local chests = {}

MySQL.ready(function()
    local result = MySQL.Sync.fetchAll('SELECT * FROM chests')
    for _, chest in ipairs(result) do
        local decodedCoords = json.decode(chest.coords)
        local stashCoords = vector3(decodedCoords.x, decodedCoords.y, decodedCoords.z)
        chests[chest.id] = {
            id = chest.id,
            name = chest.name,
            job = chest.job,
            coords = stashCoords,
            slots = chest.slots,
            weight = chest.weight
        }

        exports.ox_inventory:RegisterStash(
            tostring(chest.id),
            chest.name,
            chest.slots,
            chest.weight,
            false,
            chest.job and { [chest.job] = 0 } or nil,
            stashCoords
        )
    end
end)

RegisterNetEvent('server:createChest', function(name, job, coords, weight)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local slots = 50
    weight = weight or 30000
    local coordsJson = json.encode({ x = coords.x, y = coords.y, z = coords.z })

    MySQL.Async.insert('INSERT INTO chests (name, job, coords, slots, weight) VALUES (?, ?, ?, ?, ?)', {
        name,
        job or nil,
        coordsJson,
        slots,
        weight
    }, function(id)
        local stashCoords = vector3(coords.x, coords.y, coords.z)

        local newChest = {
            id = id,
            name = name,
            job = job,
            coords = stashCoords,
            slots = slots,
            weight = weight
        }

        chests[id] = newChest

        exports.ox_inventory:RegisterStash(
            tostring(id),
            name,
            slots,
            weight,
            false,
            job and { [job] = 0 } or nil,
            stashCoords
        )

        TriggerClientEvent('client:addChest', -1, newChest)
        TriggerClientEvent('client:addChestMarker', -1, id, name, coords)
        TriggerClientEvent('esx:showNotification', source, '~g~Coffre créé avec succès.')
    end)
end)

ESX.RegisterServerCallback('server:getAllChests', function(source, cb)
    local chestList = {}
    for _, chest in pairs(chests) do
        table.insert(chestList, chest)
    end
    cb(chestList)
end)


RegisterNetEvent('server:updateChestName', function(id, newName)
    if not chests[id] then return end

    chests[id].name = newName
    MySQL.Async.execute('UPDATE chests SET name = ? WHERE id = ?', { newName, id })

    exports.ox_inventory:RegisterStash(
        tostring(id),
        newName,
        chests[id].slots,
        chests[id].weight,
        false,
        chests[id].job and { [chests[id].job] = 0 } or nil,
        chests[id].coords
    )

    TriggerClientEvent('client:updateChestMarker', -1, id, newName)
end)

RegisterNetEvent('server:updateChestJob', function(id, newJob)
    if not chests[id] then return end

    chests[id].job = newJob
    MySQL.Async.execute('UPDATE chests SET job = ? WHERE id = ?', { newJob, id })

    exports.ox_inventory:RegisterStash(
        tostring(id),
        chests[id].name,
        chests[id].slots,
        chests[id].weight,
        false,
        newJob and { [newJob] = 0 } or nil,
        chests[id].coords
    )
end)

RegisterNetEvent('server:updateChestSize', function(id, newSlots, newWeight)
    if not chests[id] then return end

    chests[id].slots = newSlots
    chests[id].weight = newWeight
    MySQL.Async.execute('UPDATE chests SET slots = ?, weight = ? WHERE id = ?', { newSlots, newWeight, id })

    exports.ox_inventory:RegisterStash(
        tostring(id),
        chests[id].name,
        newSlots,
        newWeight,
        false,
        chests[id].job and { [chests[id].job] = 0 } or nil,
        chests[id].coords
    )

    TriggerClientEvent('esx:showNotification', source, '~g~Taille du coffre mise à jour.')
end)

RegisterNetEvent('server:deleteChest', function(id)
    if not chests[id] then return end

    chests[id] = nil
    MySQL.Async.execute('DELETE FROM chests WHERE id = ?', { id })

    TriggerClientEvent('client:removeChestMarker', -1, id)
end)

RegisterNetEvent("server:viewChestContents", function(chestId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not chests[chestId] then
        TriggerClientEvent("esx:showNotification", source, "~r~Coffre introuvable.")
        return
    end

    local stashId = tostring(chestId)

    exports.ox_inventory:forceOpenInventory(source, "stash", stashId)
end)