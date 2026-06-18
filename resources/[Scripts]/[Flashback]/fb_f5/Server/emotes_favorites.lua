-- Emotes favorites persistence (Server)
-- Dependencies: oxmysql providing MySQL.query / MySQL.execute; will fallback to MySQL.Async if available

CreateThread(function()
    local createSql = [[
        CREATE TABLE IF NOT EXISTS emote_favorites (
            id INT AUTO_INCREMENT PRIMARY KEY,
            identifier VARCHAR(64) NOT NULL,
            dict VARCHAR(128) NOT NULL,
            anim VARCHAR(128) NOT NULL,
            label VARCHAR(128) NULL,
            UNIQUE KEY uniq_fav (identifier, dict, anim)
        ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    ]]
    if MySQL and MySQL.query then
        MySQL.query(createSql)
    elseif MySQL and MySQL.Async and MySQL.Async.execute then
        MySQL.Async.execute(createSql, {}, function() end)
    else
        print('[Emotes] MySQL library not found, favorites will not persist.')
    end
end)

local function getIdentifier(src)
    local xPlayer = ESX and ESX.GetPlayerFromId and ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.identifier then return xPlayer.identifier end
    local ids = GetPlayerIdentifiers(src)
    for _, id in ipairs(ids) do
        if id:find('license:') or id:find('steam:') then return id end
    end
    return ids[1]
end

RegisterNetEvent('emotes:favorites:list')
AddEventHandler('emotes:favorites:list', function()
    local src = source
    local identifier = getIdentifier(src)
    local sql = 'SELECT dict, anim, label FROM emote_favorites WHERE identifier = @identifier'
    local params = { ['@identifier'] = identifier }
    if MySQL and MySQL.query then
        MySQL.query(sql, params, function(rows)
            TriggerClientEvent('emotes:favorites:list:resp', src, rows or {})
        end)
    elseif MySQL and MySQL.Async and MySQL.Async.fetchAll then
        MySQL.Async.fetchAll(sql, params, function(rows)
            TriggerClientEvent('emotes:favorites:list:resp', src, rows or {})
        end)
    else
        TriggerClientEvent('emotes:favorites:list:resp', src, {})
    end
end)

RegisterNetEvent('emotes:favorites:add')
AddEventHandler('emotes:favorites:add', function(dict, anim, label)
    local src = source
    local identifier = getIdentifier(src)
    if not dict or not anim then return end
    local sql = 'INSERT INTO emote_favorites (identifier, dict, anim, label) VALUES (@identifier, @dict, @anim, @label) ON DUPLICATE KEY UPDATE label = @label'
    local params = { ['@identifier'] = identifier, ['@dict'] = dict, ['@anim'] = anim, ['@label'] = label }
    if MySQL and MySQL.query then
        MySQL.query(sql, params)
    elseif MySQL and MySQL.Async and MySQL.Async.execute then
        MySQL.Async.execute(sql, params, function() end)
    end
end)

RegisterNetEvent('emotes:favorites:remove')
AddEventHandler('emotes:favorites:remove', function(dict, anim)
    local src = source
    local identifier = getIdentifier(src)
    if not dict or not anim then return end
    local sql = 'DELETE FROM emote_favorites WHERE identifier = @identifier AND dict = @dict AND anim = @anim'
    local params = { ['@identifier'] = identifier, ['@dict'] = dict, ['@anim'] = anim }
    if MySQL and MySQL.query then
        MySQL.query(sql, params)
    elseif MySQL and MySQL.Async and MySQL.Async.execute then
        MySQL.Async.execute(sql, params, function() end)
    end
end)