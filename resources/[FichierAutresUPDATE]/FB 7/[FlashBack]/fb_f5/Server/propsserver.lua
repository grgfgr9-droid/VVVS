ESX = ESX or exports["es_extended"]:getSharedObject()

-- Création de la table pour props persistants au démarrage
MySQL.ready(function()
    local createTable = [[
        CREATE TABLE IF NOT EXISTS fb_Props (
            id INT AUTO_INCREMENT PRIMARY KEY,
            owner VARCHAR(64) NOT NULL,
            model VARCHAR(60) NOT NULL,
            x DOUBLE NOT NULL,
            y DOUBLE NOT NULL,
            z DOUBLE NOT NULL,
            rx DOUBLE NOT NULL DEFAULT 0,
            ry DOUBLE NOT NULL DEFAULT 0,
            rz DOUBLE NOT NULL DEFAULT 0,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
    MySQL.query(createTable, {}, function(result)
        
        -- Correction automatique: Force l'auto-increment sur l'ID si manquant
        -- Cela corrige l'erreur "Field 'id' doesn't have a default value"
        MySQL.query("ALTER TABLE fb_Props MODIFY COLUMN id INT AUTO_INCREMENT", {}, function(res)
        end)
    end)
end)

local function getIdentifier(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.identifier or (GetPlayerIdentifiers(src)[1] or ("unknown:"..tostring(src)))
end

RegisterNetEvent('props:loadAll')
AddEventHandler('props:loadAll', function()
    local src = source
    MySQL.query('SELECT id, owner, model, x, y, z, rx, ry, rz FROM fb_Props', {}, function(rows)
        TriggerClientEvent('props:spawnAll', src, rows or {})
    end)
end)

RegisterNetEvent('props:getMyIdentifier')
AddEventHandler('props:getMyIdentifier', function()
    local src = source
    local owner = getIdentifier(src)
    TriggerClientEvent('props:setMyIdentifier', src, owner)
end)

RegisterNetEvent('props:save')
AddEventHandler('props:save', function(data)
    local src = source
    if type(data) ~= 'table' or not data.model or not data.coords or not data.rot then 
        return 
    end

    local owner = getIdentifier(src)
    
    local params = {
        ['@owner'] = owner,
        ['@model'] = tostring(data.model),
        ['@x'] = tonumber(data.coords.x),
        ['@y'] = tonumber(data.coords.y),
        ['@z'] = tonumber(data.coords.z),
        ['@rx'] = tonumber(data.rot.x) or 0,
        ['@ry'] = tonumber(data.rot.y) or 0,
        ['@rz'] = tonumber(data.rot.z) or 0,
    }

    local insertSql = 'INSERT INTO fb_Props (owner, model, x, y, z, rx, ry, rz) VALUES (@owner, @model, @x, @y, @z, @rx, @ry, @rz)'

    MySQL.insert(insertSql, params, function(insertId)
        if not insertId then
            return
        end
        
        local payload = {
            id = insertId,
            owner = owner,
            model = data.model,
            x = params['@x'], y = params['@y'], z = params['@z'],
            rx = params['@rx'], ry = params['@ry'], rz = params['@rz'],
        }
        TriggerClientEvent('props:saved', src, payload)
        TriggerClientEvent('props:spawnOne', -1, payload)
    end)
end)

RegisterNetEvent('props:delete')
AddEventHandler('props:delete', function(id)
    local src = source
    id = tonumber(id)
    if not id then return end
    local owner = getIdentifier(src)

    MySQL.query('SELECT owner FROM fb_Props WHERE id = @id', { ['@id'] = id }, function(rows)
        if rows and rows[1] then
            if rows[1].owner == owner then
                MySQL.update('DELETE FROM fb_Props WHERE id = @id', { ['@id'] = id }, function(affected)
                    if affected and affected > 0 then
                        TriggerClientEvent('props:deleted', -1, id)
                    else
                        TriggerClientEvent('chat:addMessage', src, { args = {'Props', '^1Erreur lors de la suppression.'} })
                    end
                end)
            else
                TriggerClientEvent('chat:addMessage', src, { args = {'Props', '^1Vous n\'êtes pas propriétaire de ce prop.'} })
            end
        else
            TriggerClientEvent('chat:addMessage', src, { args = {'Props', '^1Prop introuvable.'} })
        end
    end)
end)

RegisterNetEvent('props:deleteAllMine')
AddEventHandler('props:deleteAllMine', function()
    local src = source
    local owner = getIdentifier(src)
    MySQL.query('SELECT id FROM fb_Props WHERE owner = @owner', { ['@owner'] = owner }, function(rows)
        local ids = {}
        for _, r in ipairs(rows or {}) do ids[#ids+1] = r.id end
        if #ids == 0 then
            TriggerClientEvent('chat:addMessage', src, { args = { 'Props', '^3Aucun prop à supprimer.' } })
            return
        end
        MySQL.update('DELETE FROM fb_Props WHERE owner = @owner', { ['@owner'] = owner }, function(affected)
            for _, id in ipairs(ids) do
                TriggerClientEvent('props:deleted', -1, id)
            end
            TriggerClientEvent('chat:addMessage', src, { args = { 'Props', ('^2%d props supprimés.'):format(#ids) } })
        end)
    end)
end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    MySQL.query('SELECT id, owner, model, x, y, z, rx, ry, rz FROM fb_Props', {}, function(rows)
        local players = GetPlayers()
        for _, pid in ipairs(players) do
            TriggerClientEvent('props:spawnAll', tonumber(pid), rows or {})
        end
    end)
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    MySQL.query('SELECT id, owner, model, x, y, z, rx, ry, rz FROM fb_Props', {}, function(rows)
        TriggerClientEvent('props:spawnAll', playerId, rows or {})
    end)
end)

RegisterNetEvent('props:update')
AddEventHandler('props:update', function(data)
    local src = source
    if type(data) ~= 'table' or not tonumber(data.id) or not data.coords or not data.rot then return end
    local id = tonumber(data.id)
    local owner = getIdentifier(src)

    MySQL.query('SELECT owner FROM fb_Props WHERE id = @id', { ['@id'] = id }, function(rows)
        if rows and rows[1] then
            local originalOwner = rows[1].owner
            local xActor = ESX.GetPlayerFromId(src)
            local group = xActor and xActor.getGroup and xActor.getGroup() or nil
            local isPrivileged = (group == 'admin' or group == 'superadmin')

            if originalOwner == owner or isPrivileged then
                local params = {
                    ['@id'] = id,
                    ['@x'] = tonumber(data.coords.x) or 0,
                    ['@y'] = tonumber(data.coords.y) or 0,
                    ['@z'] = tonumber(data.coords.z) or 0,
                    ['@rx'] = tonumber(data.rot.x) or 0,
                    ['@ry'] = tonumber(data.rot.y) or 0,
                    ['@rz'] = tonumber(data.rot.z) or 0,
                }
                MySQL.update('UPDATE fb_Props SET x=@x, y=@y, z=@z, rx=@rx, ry=@ry, rz=@rz WHERE id=@id', params, function(affected)
                    if affected and affected > 0 then
                        local payload = { id = id, owner = originalOwner, model = nil, x = params['@x'], y = params['@y'], z = params['@z'], rx = params['@rx'], ry = params['@ry'], rz = params['@rz'] }
                        TriggerClientEvent('props:updated', -1, payload)
                    else
                        TriggerClientEvent('chat:addMessage', src, { args = {'Props', '^1Erreur lors de la mise à jour.'} })
                    end
                end)
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Vous n'êtes pas autorisé à modifier ce prop.")
            end
        else
            TriggerClientEvent('chat:addMessage', src, { args = {'Props', '^1Prop introuvable.'} })
        end
    end)
end)