ESX = exports['es_extended']:getSharedObject()

-- Fonction pour récupérer ou créer les données du Multichest
ESX.RegisterServerCallback('multichest:getOrCreate', function(source, cb, markerId, mode)
    local chestMode = mode or 'auto'
    
    if not markerId then
        print("[fb_multichest] ERROR: markerId is nil in getOrCreate")
        cb({})
        return
    end

    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChest WHERE id = @id', {
        ['@id'] = markerId
    }, function(result)
        if result[1] then
            local content = {}
            if result[1].content then
                local success, decoded = pcall(json.decode, result[1].content)
                if success then
                    content = decoded
                else
                    print("[fb_multichest] ERROR: Invalid JSON in chest " .. markerId)
                    content = {}
                end
            end

            -- Si c'est un tableau vide et mode auto, on initialise les casiers
            if #content == 0 and chestMode == 'auto' then
                -- Récupérer le nombre de slots depuis la table markers
                MySQL.Async.fetchAll('SELECT slots FROM fb_MultiChestMarkers WHERE id = @id', {
                    ['@id'] = markerId
                }, function(markerResult)
                    local slots = (markerResult[1] and markerResult[1].slots) or 32
                    local lockers = {}
                    for i = 1, slots do
                        table.insert(lockers, {
                            id = i,
                            claimed = false,
                            name = "Casier " .. i,
                            code = nil,
                            note = ""
                        })
                    end
                    content = lockers
                    MySQL.Async.execute('UPDATE fb_MultiChest SET content = @content WHERE id = @id', {
                        ['@id'] = markerId,
                        ['@content'] = json.encode(content)
                    })
                    cb(content)
                end)
            else
                cb(content)
            end
        else
            -- Nouveau chest
            if chestMode == 'auto' then
                -- Récupérer le nombre de slots depuis la table markers
                MySQL.Async.fetchAll('SELECT slots FROM fb_MultiChestMarkers WHERE id = @id', {
                    ['@id'] = markerId
                }, function(markerResult)
                    local slots = (markerResult[1] and markerResult[1].slots) or 32
                    local lockers = {}
                    for i = 1, slots do
                        table.insert(lockers, {
                            id = i,
                            claimed = false,
                            name = "Casier " .. i,
                            code = nil,
                            note = ""
                        })
                    end
                    
                    MySQL.Async.execute('INSERT INTO fb_MultiChest (id, content) VALUES (@id, @content)', {
                        ['@id'] = markerId,
                        ['@content'] = json.encode(lockers)
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            cb(lockers)
                        else
                            cb({})
                        end
                    end)
                end)
            else
                -- Si mode 'key', lockers reste vide []
                local lockers = {}
                MySQL.Async.execute('INSERT INTO fb_MultiChest (id, content) VALUES (@id, @content)', {
                    ['@id'] = markerId,
                    ['@content'] = json.encode(lockers)
                }, function(rowsChanged)
                    if rowsChanged > 0 then
                        cb(lockers)
                    else
                        cb({})
                    end
                end)
            end
        end
    end)
end)

RegisterServerEvent('multichest:addLocker')
AddEventHandler('multichest:addLocker', function(data)
    local markerId = data.markerId
    local newLocker = data.locker

    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChest WHERE id = @id', {
        ['@id'] = markerId
    }, function(result)
        if result[1] then
            local content = json.decode(result[1].content)
            table.insert(content, newLocker)
            MySQL.Async.execute('UPDATE fb_MultiChest SET content = @content WHERE id = @id', {
                ['@id'] = markerId,
                ['@content'] = json.encode(content)
            })
            TriggerClientEvent('multichest:refreshUI', -1, markerId)
        end
    end)
end)

RegisterServerEvent('multichest:claimLocker')
AddEventHandler('multichest:claimLocker', function(data)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local name = data.name
    local code = data.code
    local note = data.note

    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChest WHERE id = @id', {
        ['@id'] = markerId
    }, function(result)
        if result[1] then
            local content = json.decode(result[1].content)
            for i, locker in ipairs(content) do
                if locker.id == lockerId then
                    if not locker.claimed then
                        locker.claimed = true
                        locker.name = name
                        locker.code = code
                        locker.note = note
                    end
                    break
                end
            end
            MySQL.Async.execute('UPDATE fb_MultiChest SET content = @content WHERE id = @id', {
                ['@id'] = markerId,
                ['@content'] = json.encode(content)
            })
            TriggerClientEvent('multichest:refreshUI', -1, markerId) -- Refresh for everyone
        end
    end)
end)

RegisterServerEvent('multichest:renameLocker')
AddEventHandler('multichest:renameLocker', function(data)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local newName = data.newName

    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChest WHERE id = @id', {
        ['@id'] = markerId
    }, function(result)
        if result[1] then
            local content = json.decode(result[1].content)
            for i, locker in ipairs(content) do
                if locker.id == lockerId then
                    locker.name = newName
                    break
                end
            end
            MySQL.Async.execute('UPDATE fb_MultiChest SET content = @content WHERE id = @id', {
                ['@id'] = markerId,
                ['@content'] = json.encode(content)
            })
        end
    end)
end)

RegisterServerEvent('multichest:updateLockerServer')
AddEventHandler('multichest:updateLockerServer', function(data)
    local markerId = data.markerId
    local locker = data.locker

    MySQL.Async.fetchAll('SELECT * FROM fb_MultiChest WHERE id = @id', {
        ['@id'] = markerId
    }, function(result)
        if result[1] then
            local content = json.decode(result[1].content)
            for i, l in ipairs(content) do
                if l.id == locker.id then
                    l.name = locker.name
                    l.code = locker.code
                    l.note = locker.note
                    break
                end
            end
            MySQL.Async.execute('UPDATE fb_MultiChest SET content = @content WHERE id = @id', {
                ['@id'] = markerId,
                ['@content'] = json.encode(content)
            })
        end
    end)
end)

RegisterServerEvent('multichest:CreateInventory')
AddEventHandler('multichest:CreateInventory', function(markerId, lockerId)
    exports.ox_inventory:RegisterStash('multichest-' .. markerId .. '-' .. lockerId, 'Multi-Chest', 50, 20000)
end)

RegisterServerEvent('multichest:createKey')
AddEventHandler('multichest:createKey', function(markerId, lockerId)
    local src = source
    exports.ox_inventory:AddItem(src, 'clef_casier', 1, markerId .. '-' .. lockerId)
end)

RegisterServerEvent('multichest:createCard')
AddEventHandler('multichest:createCard', function(markerId)
    local src = source
    exports.ox_inventory:AddItem(src, 'clef_multichest', 1, markerId)
end)

