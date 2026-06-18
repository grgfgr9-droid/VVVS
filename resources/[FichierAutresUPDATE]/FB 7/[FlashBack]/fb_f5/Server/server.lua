ESX = ESX or exports['es_extended']:getSharedObject()
RegisterNetEvent("admin:getOfflineCharacterFull")
AddEventHandler("admin:getOfflineCharacterFull", function(identifier)
    local src = source

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.fetchAll("SELECT identifier, firstname, lastname, sex, job, job_grade, position, skin FROM users WHERE identifier = @identifier", {
        ["@identifier"] = identifier
    }, function(result)
        if result and result[1] then
            TriggerClientEvent("admin:receiveOfflineCharacterFull", src, result[1])
        else
            TriggerClientEvent("esx:showNotification", src, "~r~Erreur : joueur introuvable.")
        end
    end)
end)


RegisterNetEvent('MannyAdmin:getPlayerVehicles')
AddEventHandler('MannyAdmin:getPlayerVehicles', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end
    
    local targetXPlayer = ESX.GetPlayerFromId(targetId)
    if not targetXPlayer then 
        TriggerClientEvent('esx:showNotification', src, "~r~Joueur introuvable.")
        return 
    end

    local identifier = targetXPlayer.identifier

    MySQL.Async.fetchAll('SELECT * FROM owned_vehicles WHERE owner = @owner', {
        ['@owner'] = identifier
    }, function(result)
        TriggerClientEvent('MannyAdmin:receivePlayerVehicles', src, result)
    end)
end)

RegisterNetEvent('MannyAdmin:deleteVehicleDB')
AddEventHandler('MannyAdmin:deleteVehicleDB', function(plate)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    MySQL.Async.execute('DELETE FROM owned_vehicles WHERE plate = @plate', {
        ['@plate'] = plate
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "~g~Véhicule supprimé de la base de données.")
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Erreur lors de la suppression.")
        end
    end)
end)

ESX.RegisterServerCallback('fb_f5menu:getIAAllOutfits', function(source, cb)
    MySQL.Async.fetchAll([[ 
        SELECT id, identifier, name, gender, ped, appearance, outfit, created_at 
        FROM player_outfits 
        ORDER BY COALESCE(created_at, CURRENT_TIMESTAMP) DESC
    ]], {}, function(rows)
        local results = {}
        for _, r in ipairs(rows or {}) do
            local appearance = r.appearance or r.outfit
            local apptype = type(appearance)
            local appearanceJson
            if apptype == 'table' then
                appearanceJson = json.encode(appearance)
            elseif apptype == 'string' then
                appearanceJson = appearance
            else
                appearanceJson = nil
            end

            results[#results+1] = {
                id = r.id,
                identifier = r.identifier,
                player_name = r.identifier, -- affichage brut; le client peut résoudre selon besoin
                outfit_label = r.name or 'Tenue',
                appearance = appearanceJson,
                format = 'illenium',
                price = nil,
                created_at = r.created_at,
                sourceTable = 'player_outfits',
            }
        end
        cb(results)
    end)
end)

ESX.RegisterServerCallback('fb_f5menu:getIAPlayerOutfits', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb({}); return end

    local identifier = xPlayer.identifier
    if identifier then
        local extracted = identifier:match("char%d+:(.+)")
        identifier = extracted or identifier
    end
    if (not identifier) or (not tostring(identifier):find('license:')) then
        local ids = GetPlayerIdentifiers(source)
        for _, id in ipairs(ids) do
            if id:find('license:') == 1 then
                identifier = id
                break
            end
        end
    end

    if not identifier then cb({}); return end

    MySQL.Async.fetchAll([[ 
        SELECT id, identifier, name, gender, ped, appearance, outfit, created_at 
        FROM player_outfits 
        WHERE identifier = @identifier OR REPLACE(identifier, 'license:', '') = REPLACE(@identifier, 'license:', '')
        ORDER BY COALESCE(created_at, CURRENT_TIMESTAMP) DESC
    ]], { ['@identifier'] = identifier }, function(rows)
        local results = {}
        for _, r in ipairs(rows or {}) do
            local appearance = r.appearance or r.outfit
            local apptype = type(appearance)
            local appearanceJson
            if apptype == 'table' then
                appearanceJson = json.encode(appearance)
            elseif apptype == 'string' then
                appearanceJson = appearance
            else
                appearanceJson = nil
            end

            results[#results+1] = {
                id = r.id,
                identifier = r.identifier,
                player_name = GetPlayerName(source) or (xPlayer.getName and xPlayer.getName()) or 'Moi',
                outfit_label = r.name or 'Tenue',
                appearance = appearanceJson,
                format = 'illenium',
                price = nil,
                created_at = r.created_at,
            }
        end
        cb(results)
    end)
end)


ESX.RegisterServerCallback('fb_f5menu:getIAAllOutfits', function(source, cb)
    MySQL.Async.fetchAll([[ 
        SELECT id, identifier, name, gender, ped, appearance, outfit, created_at 
        FROM player_outfits 
        ORDER BY COALESCE(created_at, CURRENT_TIMESTAMP) DESC
    ]], {}, function(rows)
        local results = {}
        for _, r in ipairs(rows or {}) do
            local appearance = r.appearance or r.outfit
            local apptype = type(appearance)
            local appearanceJson
            if apptype == 'table' then
                appearanceJson = json.encode(appearance)
            elseif apptype == 'string' then
                appearanceJson = appearance
            else
                appearanceJson = nil
            end

            results[#results+1] = {
                id = r.id,
                identifier = r.identifier,
                player_name = r.identifier, 
                outfit_label = r.name or 'Tenue',
                appearance = appearanceJson,
                format = 'illenium',
                price = nil,
                created_at = r.created_at,
                sourceTable = 'player_outfits',
            }
        end
        cb(results)
    end)
end)

ESX.RegisterServerCallback('fb_f5:getAllPhoneNumbers', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        cb({})
        return
    end

    MySQL.Async.fetchAll([[
        SELECT p.phone_number, p.name as phone_name, p.pin, u.firstname, u.lastname, u.identifier
        FROM phone_phones p
        LEFT JOIN users u ON p.owner_id = u.identifier COLLATE utf8mb4_unicode_ci
    ]], {}, function(result)
        cb(result)
    end)
end)

RegisterNetEvent('fb_f5menu:givePhone')
AddEventHandler('fb_f5menu:givePhone', function(phoneNumber)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then
        return
    end

    local metadata = {
        lbPhoneNumber = phoneNumber,
        lbFormattedNumber = phoneNumber 
    }

    if exports.ox_inventory:AddItem(source, 'phone', 1, metadata) then
        TriggerClientEvent('esx:showNotification', source, "Téléphone ~g~" .. phoneNumber .. "~s~ reçu.")
    else
        TriggerClientEvent('esx:showNotification', source, "~r~Impossible de donner le téléphone (inventaire plein ?).")
    end
end)

ESX.RegisterServerCallback('fb_f5menu:getIAPlayerOutfits', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then cb({}); return end

    local identifier = xPlayer.identifier
    if identifier then
        local extracted = identifier:match("char%d+:(.+)")
        identifier = extracted or identifier
    end
    if (not identifier) or (not tostring(identifier):find('license:')) then
        local ids = GetPlayerIdentifiers(source)
        for _, id in ipairs(ids) do
            if id:find('license:') == 1 then
                identifier = id
                break
            end
        end
    end

    if not identifier then cb({}); return end

    MySQL.Async.fetchAll([[ 
        SELECT id, identifier, name, gender, ped, appearance, outfit, created_at 
        FROM player_outfits 
        WHERE identifier = @identifier OR REPLACE(identifier, 'license:', '') = REPLACE(@identifier, 'license:', '')
        ORDER BY COALESCE(created_at, CURRENT_TIMESTAMP) DESC
    ]], { ['@identifier'] = identifier }, function(rows)
        local results = {}
        for _, r in ipairs(rows or {}) do
            local appearance = r.appearance or r.outfit
            local apptype = type(appearance)
            local appearanceJson
            if apptype == 'table' then
                appearanceJson = json.encode(appearance)
            elseif apptype == 'string' then
                appearanceJson = appearance
            else
                appearanceJson = nil
            end

            results[#results+1] = {
                id = r.id,
                identifier = r.identifier,
                player_name = GetPlayerName(source) or (xPlayer.getName and xPlayer.getName()) or 'Moi',
                outfit_label = r.name or 'Tenue',
                appearance = appearanceJson,
                format = 'illenium',
                price = nil,
                created_at = r.created_at,
            }
        end
        cb(results)
    end)
end)

RegisterNetEvent('admin:getOfflinePosition')
AddEventHandler('admin:getOfflinePosition', function(identifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    
    local group = xPlayer.getGroup()
    if group ~= 'admin' and group ~= 'superadmin' and group ~= 'mod' and group ~= 'moderator' then
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas la permission.")
        return
    end

    if not identifier then return end

    MySQL.Async.fetchAll('SELECT position FROM users WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(result)
        if result[1] and result[1].position then
            local pos = json.decode(result[1].position)
            if pos and pos.x and pos.y and pos.z then
                local ped = GetPlayerPed(src)
                SetEntityCoords(ped, pos.x, pos.y, pos.z, false, false, false, false)
                TriggerClientEvent('esx:showNotification', src, "~g~Téléporté sur la dernière position connue.")
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Position invalide.")
            end
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Aucune position trouvée pour ce joueur.")
        end
    end)
end)


local ImpersonationBackup = {}

RegisterNetEvent("admin:applyOfflineCharacterState")
AddEventHandler("admin:applyOfflineCharacterState", function(identifier)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    if not ImpersonationBackup[src] then
        local backup = {
            identifier = xPlayer.identifier,
            job = xPlayer.getJob() and xPlayer.getJob().name or 'unemployed',
            job_grade = xPlayer.getJob() and xPlayer.getJob().grade or 0,
            money = 0,
            bank = 0,
            black_money = 0,
            firstName = nil,
            lastName = nil,
            sex = nil,
            dateofbirth = nil,
            height = nil,
            group = xPlayer.getGroup and xPlayer.getGroup() or nil
        }
        local ok1, money = pcall(function()
            local acc = xPlayer.getAccount and xPlayer.getAccount('money')
            return acc and acc.money or (xPlayer.getMoney and xPlayer.getMoney() or 0)
        end)
        local ok2, bank = pcall(function()
            local acc = xPlayer.getAccount and xPlayer.getAccount('bank')
            return acc and acc.money or 0
        end)
        local ok3, black = pcall(function()
            local acc = xPlayer.getAccount and xPlayer.getAccount('black_money')
            return acc and acc.money or 0
        end)
        backup.money = ok1 and money or 0
        backup.bank = ok2 and bank or 0
        backup.black_money = ok3 and black or 0

        local okFN, fn = pcall(function() return xPlayer.get and xPlayer.get('firstName') or nil end)
        local okLN, ln = pcall(function() return xPlayer.get and xPlayer.get('lastName') or nil end)
        local okSX, sx = pcall(function() return xPlayer.get and xPlayer.get('sex') or nil end)
        local okDOB, dob = pcall(function() return xPlayer.get and xPlayer.get('dateofbirth') or nil end)
        local okH, h = pcall(function() return xPlayer.get and xPlayer.get('height') or nil end)
        backup.firstName = okFN and fn or nil
        backup.lastName = okLN and ln or nil
        backup.sex = okSX and sx or nil
        backup.dateofbirth = okDOB and dob or nil
        backup.height = okH and h or nil

        ImpersonationBackup[src] = backup
    end

    MySQL.Async.fetchAll("SELECT job, job_grade, accounts, inventory, loadout, firstname, lastname, sex, dateofbirth, height, `group`, position FROM users WHERE identifier = @identifier", {
        ['@identifier'] = identifier
    }, function(result)
        local row = result and result[1]
        if not row then
            TriggerClientEvent('esx:showNotification', src, "~r~Joueur offline introuvable pour l’imitation complète.")
            return
        end

        if row.job and xPlayer.setJob then
            pcall(function() xPlayer.setJob(row.job, tonumber(row.job_grade) or 0) end)
        end


        pcall(function() if row.firstname ~= nil and xPlayer.set then xPlayer.set('firstName', row.firstname) end end)
        pcall(function() if row.lastname ~= nil and xPlayer.set then xPlayer.set('lastName', row.lastname) end end)
        pcall(function() if row.sex ~= nil and xPlayer.set then xPlayer.set('sex', row.sex) end end)
        pcall(function() if row.dateofbirth ~= nil and xPlayer.set then xPlayer.set('dateofbirth', row.dateofbirth) end end)
        pcall(function() if row.height ~= nil and xPlayer.set then xPlayer.set('height', tonumber(row.height) or row.height) end end)
        
        pcall(function() if row.group ~= nil and xPlayer.setGroup then xPlayer.setGroup(row.group) end end)
        

        xPlayer.identifier = identifier

        local name = (GetPlayerName and GetPlayerName(src)) or (xPlayer.getName and xPlayer.getName()) or ('Staff_'..tostring(src))
        local dataItems = nil
        do
            local inv = row.inventory
            local okDec, decoded = pcall(function()
                if inv and type(inv) == 'string' and inv ~= '' then return json.decode(inv) end
                return inv
            end)

            if okDec and decoded and type(decoded) == 'table' then
                local traditional = {}
                if #decoded > 0 then
                    for _, it in ipairs(decoded) do
                        local n = it.name or it.item or it.itemName
                        local c = it.count or it.quantity or it.amount or it.qty
                        c = tonumber(c)
                        if n and c and c > 0 then
                            traditional[n] = (traditional[n] or 0) + c
                        end
                    end
                else
                    for k, v in pairs(decoded) do
                        if type(v) == 'number' and v > 0 then
                            traditional[k] = v
                        end
                    end
                end

                if next(traditional) ~= nil then
                    local okConv, converted = pcall(function()
                        return exports.ox_inventory:ConvertItems(src, traditional)
                    end)
                    if okConv and converted then
                        dataItems = converted
                    end
                end
            end
        end

        do
            local load = row.loadout
            local okL, decodedLoad = pcall(function()
                if load and type(load) == 'string' and load ~= '' then return json.decode(load) end
                return nil
            end)

            if okL and decodedLoad and type(decodedLoad) == 'table' and #decodedLoad > 0 then
                local itemsArray = dataItems or {}
                local base = #itemsArray

                local function normWeapon(n)
                    if not n then return nil end
                    n = tostring(n):lower()
                    if not n:find('weapon_') then
                        n = 'weapon_' .. n
                    end
                    return n
                end

                for _, w in ipairs(decodedLoad) do
                    local wname = normWeapon(w.name or w.weapon or w.label)
                    if wname then
                        local meta = {}
                        local ammo = tonumber(w.ammo or w.bullets or w.ammunation)
                        if ammo and ammo > 0 then meta.ammo = ammo end
                        if type(w.components) == 'table' and next(w.components) ~= nil then meta.components = w.components end

                        itemsArray[#itemsArray+1] = {
                            slot = base + (#itemsArray - base) + 1,
                            name = wname,
                            count = 1,
                            metadata = meta
                        }
                    end
                end

                dataItems = itemsArray
            end
        end

        pcall(function()
            if dataItems then
                exports.ox_inventory:setPlayerInventory({
                    source = src,
                    identifier = identifier,
                    name = name
                }, { items = dataItems })
            else
                exports.ox_inventory:setPlayerInventory({
                    source = src,
                    identifier = identifier,
                    name = name
                })
            end
        end)

        TriggerClientEvent('esx:showNotification', src, "~g~Imitation appliquée: apparence, position, job, groupe, comptes et inventaire chargés.")
    end)
end)


RegisterNetEvent('custom:giveItemWithMetadata', function(itemName, itemCount, itemMeta)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        exports.ox_inventory:AddItem(xPlayer.source, itemName, itemCount, itemMeta)
    end
end)

local props = {}

RegisterNetEvent('stash:createInventory')
AddEventHandler('stash:createInventory', function(markerId, StashSlot, StashWeight)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        local stashName = 'stash_' .. markerId  -- Utilisation du markerId directement
        
        MySQL.Async.insert('INSERT INTO ox_inventory (owner, name, data, lastupdated) VALUES (@owner, @name, @data, NOW())', {
            ['@owner'] = xPlayer.identifier,
            ['@name'] = stashName,
            ['@data'] = json.encode({})
        }, function(insertId)
            if insertId then
                TriggerClientEvent('esx:showNotification', source, '~g~Coffre créé avec le marker ID : ' .. markerId)
            else
                TriggerClientEvent('esx:showNotification', source, '~r~Erreur lors de la création du coffre')
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', source, '~r~Permission refusée')
    end
end)


RegisterNetEvent('stash:createInventory')
AddEventHandler('stash:createInventory', function(markerId, stashSlots, stashWeight)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        local stashName = 'stash_' .. markerId
        print('Création du stash avec ID : ' .. stashName .. ' | Slots : ' .. stashSlots .. ' | Poids : ' .. stashWeight)
        
        exports.ox_inventory:RegisterStash(stashName, 'Coffre ' .. markerId, stashSlots, stashWeight, false)

        MySQL.Async.insert('INSERT INTO ox_inventory (owner, name, data, lastupdated) VALUES (@owner, @name, @data, NOW())', {
            ['@owner'] = 'system',  -- Pas d'owner nécessaire
            ['@name'] = stashName,
            ['@data'] = json.encode({})
        }, function(insertId)
            if insertId then
                print('Stash enregistré en base avec succès : ' .. stashName)
                TriggerClientEvent('esx:showNotification', source, '~g~Coffre créé avec succès!')
            else
                print('Erreur lors de la création du stash : ' .. stashName)
                TriggerClientEvent('esx:showNotification', source, '~r~Erreur lors de la création du coffre.')
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', source, '~r~Permission refusée')
    end
end)

RegisterNetEvent('dev:createStash')
AddEventHandler('dev:createStash', function()
    exports.ox_inventory:RegisterStash('coffre-dev', 'Coffre Dev', 300, 999999)
end)


RegisterNetEvent('crafting:addRecipeToDB')
AddEventHandler('crafting:addRecipeToDB', function(recipe)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.getGroup() == 'admin' then
        MySQL.Async.execute('INSERT INTO fb_CraftingRecipes (recipe_name, output_item, output_quantity, time, ingredients) VALUES (@recipe_name, @output_item, @output_quantity, @output_time, @ingredients)', {
            ['@recipe_name'] = recipe.recipe_name,
            ['@output_item'] = recipe.output_item,
            ['@output_quantity'] = recipe.output_quantity,
            ['@output_time'] = recipe.output_time,
            ['@ingredients'] = recipe.ingredients
        }, function(rowsChanged)
            if rowsChanged > 0 then
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas la permission.")
    end
end)

ESX.RegisterServerCallback('crafting:getCraftList', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_CraftingRecipes', {}, function(result)
        if result and #result > 0 then
            cb(result)
        else
            cb({})
        end
    end)
end)

RegisterNetEvent('crafting:deleteCraft')
AddEventHandler('crafting:deleteCraft', function(craftId)
    local _source = source  -- S'assurer que source est bien récupéré
    local xPlayer = ESX.GetPlayerFromId(_source)


    if xPlayer and xPlayer.getGroup() == 'admin' then
        MySQL.Async.execute('DELETE FROM fb_CraftingRecipes WHERE id = @id', {
            ['@id'] = craftId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('esx:showNotification', _source, "~g~Recette supprimée avec succès !")
            else
                TriggerClientEvent('esx:showNotification', _source, "~r~Erreur lors de la suppression.")
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', _source, "~r~Vous n'avez pas les permissions nécessaires.")
    end
end)




ESX.RegisterServerCallback('crafting:getCraftMarkers', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_Markers WHERE useType = @useType', {
        ['@useType'] = 'Craftingtable'
    }, function(markers)
        cb(markers)
    end)
end)

ESX.RegisterServerCallback('crafting:getShopMarkers', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_Markers WHERE useType = @useType', {
        ['@useType'] = 'Shop'
    }, function(markers)
        cb(markers)
    end)
end)

ESX.RegisterServerCallback('crafting:getMarkerCrafts', function(source, cb, markerId)
    MySQL.Async.fetchAll([[
        SELECT cr.id, cr.recipe_name, cr.output_item, cr.output_quantity, cr.time, cr.ingredients
        FROM fb_CraftingRecipes cr
        JOIN fb_MarkerCrafts mc ON cr.id = mc.craft_id
        WHERE mc.marker_id = @marker_id
    ]], {
        ['@marker_id'] = markerId
    }, function(result)
        cb(result)
    end)
end)




ESX.RegisterServerCallback('crafting:getAllCrafts', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_CraftingRecipes', {}, function(result)
        cb(result)
    end)
end)


RegisterNetEvent('crafting:addCraftToMarker')
AddEventHandler('crafting:addCraftToMarker', function(markerId, craftId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'admin' then
        MySQL.Async.execute('INSERT INTO fb_MarkerCrafts (marker_id, craft_id) VALUES (@marker_id, @craft_id)', {
            ['@marker_id'] = markerId,
            ['@craft_id'] = craftId
        })
        TriggerClientEvent('esx:showNotification', source, "~g~Craft ajouté au marker avec succès.")
    end
end)

RegisterNetEvent('crafting:removeCraftFromMarker')
AddEventHandler('crafting:removeCraftFromMarker', function(markerId, craftId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() == 'admin' then
        MySQL.Async.execute('DELETE FROM fb_MarkerCrafts WHERE marker_id = @marker_id AND craft_id = @craft_id', {
            ['@marker_id'] = markerId,
            ['@craft_id'] = craftId
        })
        TriggerClientEvent('esx:showNotification', source, "~r~Craft retiré du marker.")
    end
end)


RegisterNetEvent('crafting:interactWithMarker')
AddEventHandler('crafting:interactWithMarker', function(markerId)
    ESX.TriggerServerCallback('crafting:getMarkerCraftsDetails', function(crafts)
        if #crafts > 0 then
            for _, craft in ipairs(crafts) do
            end
        else
        end
    end, markerId)
end)



RegisterNetEvent('MannyAdmin:updatePlayerInfo')
AddEventHandler('MannyAdmin:updatePlayerInfo', function(targetId, field, newValue)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        return
    end

    local targetXPlayer = ESX.GetPlayerFromId(targetId)
    if not targetXPlayer then
        TriggerClientEvent('esx:showNotification', src, "~r~Joueur introuvable.")
        return
    end

    local identifier = targetXPlayer.identifier
    
    local allowedFields = {
        firstname = true,
        lastname = true,
        dateofbirth = true,
        sex = true
    }

    if not allowedFields[field] then
        TriggerClientEvent('esx:showNotification', src, "~r~Champ non autorisé.")
        return
    end

    local query = string.format("UPDATE users SET %s = @newValue WHERE identifier = @identifier", field)
    MySQL.Async.execute(query, {
        ['@newValue'] = newValue,
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "~g~Information mise à jour avec succès.")
            
            if field == 'firstname' then
                targetXPlayer.set('firstName', newValue)
            elseif field == 'lastname' then
                targetXPlayer.set('lastName', newValue)
            elseif field == 'dateofbirth' then
                targetXPlayer.set('dateofbirth', newValue)
            elseif field == 'sex' then
                targetXPlayer.set('sex', newValue)
            end
            
        else
            TriggerClientEvent('esx:showNotification', src, "~r~Erreur lors de la mise à jour.")
        end
    end)
end)

ESX.RegisterServerCallback('markers:getMarkersList', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_Markers', {}, function(result)
        cb(result or {})
    end)
end)

RegisterNetEvent('markers:updateColor')
AddEventHandler('markers:updateColor', function(markerId, r, g, b, a)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        MySQL.Async.execute('UPDATE fb_Markers SET colorR = @r, colorG = @g, colorB = @b, colorA = @a WHERE id = @id', {
            ['@id'] = markerId,
            ['@r'] = r,
            ['@g'] = g,
            ['@b'] = b,
            ['@a'] = a
        })
        TriggerClientEvent('esx:showNotification', source, 'Couleur du marker mise à jour.')
    end
end)

RegisterNetEvent('markers:updatePosition')
AddEventHandler('markers:updatePosition', function(markerId, x, y, z)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        MySQL.Async.execute('UPDATE fb_Markers SET x = @x, y = @y, z = @z WHERE id = @id', {
            ['@id'] = markerId,
            ['@x'] = x,
            ['@y'] = y,
            ['@z'] = z
        })
        TriggerClientEvent('esx:showNotification', source, 'Marker déplacé à votre position.')
    end
end)

RegisterNetEvent('markers:deleteMarker')
AddEventHandler('markers:deleteMarker', function(markerId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        MySQL.Async.execute('DELETE FROM fb_MarkerCrafts WHERE marker_id = @id', {
            ['@id'] = markerId
        }, function()
            MySQL.Async.execute('DELETE FROM fb_Markers WHERE id = @id', {
                ['@id'] = markerId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', source, 'Marker supprimé avec succès.')
                else
                    TriggerClientEvent('esx:showNotification', source, 'Marker introuvable.')
                end
            end)
        end)
    end
end)

RegisterNetEvent('MannyAdmin:RequestOnlinePlayers')
AddEventHandler('MannyAdmin:RequestOnlinePlayers', function()
    local _source = source
    local players = {}
    for _, playerId in ipairs(GetPlayers()) do
        local numericId = tonumber(playerId)
        local xPlayer = ESX.GetPlayerFromId(numericId)
        local group = nil
        if xPlayer and xPlayer.getGroup then
            group = xPlayer.getGroup()
        end
        table.insert(players, {
            id = numericId,
            name = GetPlayerName(playerId) or ("ID " .. tostring(playerId)),
            group = group -- Peut être 'owner', 'superadmin', 'admin', ou nil/'user'
        })
    end
    TriggerClientEvent('MannyAdmin:ReceiveOnlinePlayers', _source, players)
end)













function downloadImage(url, fileName)
    local basePath = "resources/[OX]/ox_inventory/web/images/"
    
    if not fileName then
        return
    end

    local savePath = basePath .. fileName .. ".png"

    local file = io.open(savePath, "r")
    if file then
        file:close() 
        return  
    end

    PerformHttpRequest(url, function(statusCode, responseBody, headers)
        if statusCode == 200 then
            local file = io.open(savePath, "wb")
            if file then
                file:write(responseBody)
                file:close()
            end
        end
    end, "GET", "", {["Content-Type"] = "application/octet-stream"})
end


RegisterNetEvent("ox_inventory:createItem")
AddEventHandler("ox_inventory:createItem", function(CreateItemName, CreateItemLabel, CreateItemWeight, CreateItemImage)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if not xPlayer or (xPlayer.getGroup() ~= "admin" and xPlayer.getGroup() ~= "superadmin") then
        print(("[SECURITY] %s attempted to create item without permission."):format(GetPlayerName(_source)))
        return
    end

    local name = CreateItemName
    local label = CreateItemLabel
    local weight = CreateItemWeight
    local image = CreateItemImage

    downloadImage(image, name)

    MySQL.Async.execute("INSERT INTO items (name, label, weight, rare, can_remove) VALUES (@name, @label, @weight, @rare, @can_remove)", {
        ['@name'] = name,
        ['@label'] = label,
        ['@weight'] = weight,
        ['@rare'] = 0, 
        ['@can_remove'] = 1 
    }, function(affectedRows)
        if affectedRows > 0 then
        else
        end
    end)
end)

ESX.RegisterServerCallback('crafting:getMarkerCraftsDetails', function(source, cb, markerId)
    MySQL.Async.fetchAll([[
        SELECT c.id, c.recipe_name, c.output_item, c.output_quantity, c.ingredients, c.time
        FROM fb_MarkerCrafts mc
        INNER JOIN fb_CraftingRecipes c ON mc.craft_id = c.id
        WHERE mc.marker_id = @marker_id
    ]], {
        ['@marker_id'] = markerId
    }, function(result)
        cb(result)
    end)
end)


RegisterNetEvent('manny:playRprogress')
AddEventHandler('manny:playRprogress', function(duration)
    print('oui oui')
    exports.rprogress:Start(' ', duration)
end)






















RegisterNetEvent('MannyAdmin:spawnVehicleForPlayer')
AddEventHandler('MannyAdmin:spawnVehicleForPlayer', function(targetPlayerId, vehicleModel)
    local xPlayer = ESX.GetPlayerFromId(targetPlayerId)
    if xPlayer then
        TriggerClientEvent('spawnVehicleClient', targetPlayerId, vehicleModel)
    else
    end
end)

RegisterNetEvent('checkPlayerVehicleStatus')
AddEventHandler('checkPlayerVehicleStatus', function(targetPlayerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(targetPlayerId)

    if xPlayer then
        TriggerClientEvent('checkPlayerVehicleStatusClient', targetPlayerId, src)
    else
        TriggerClientEvent('esx:showNotification', src, "Joueur non trouvé.")
    end
end)


RegisterNetEvent('returnPlayerVehicleStatus')
AddEventHandler('returnPlayerVehicleStatus', function(adminId, isInVehicle, vehicle)
    if isInVehicle then
        local sourcePlayer = source -- ID du joueur qui a déclenché l'événement
        TriggerClientEvent('MannyAdmin:OpenVehicleMenu', adminId, vehicle)
    else
        TriggerClientEvent('esx:showNotification', adminId, "Le joueur n'est pas dans un véhicule.")
    end
end)







RegisterNetEvent('MannyAdmin:AdminVehicleMenu')
AddEventHandler('MannyAdmin:AdminVehicleMenu', function(vehicle)
    local sourcePlayer = source -- ID du joueur qui a déclenché l'événement
    TriggerClientEvent('MannyAdmin:OpenVehicleMenu', sourcePlayer, vehicle)
end)


RegisterNetEvent('MannyAdmin:BringAll')
AddEventHandler('MannyAdmin:BringAll', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
        local adminCoords = GetEntityCoords(GetPlayerPed(source))
        
        for _, playerId in ipairs(GetPlayers()) do
            local targetPlayer = ESX.GetPlayerFromId(playerId)
            if targetPlayer then
                TriggerClientEvent('MannyAdmin:TeleportPlayer', playerId, adminCoords)
            end
        end
end)




RegisterCommand("jumpscareon", function(source, args)
    if source == 0 then
        local target = tonumber(args[1])
        TriggerClientEvent("jumpscare:toggleNUI", target, true)
    else
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer and xPlayer.getGroup() == 'admin' then
            local target = tonumber(args[1])
            TriggerClientEvent("jumpscare:toggleNUI", target, true)
        end
    end
end)


RegisterCommand("jumpscareoff", function(source, args)
    if source == 0 then
        local target = tonumber(args[1])
        TriggerClientEvent("jumpscare:toggleNUI", target, false)
    else
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer and xPlayer.getGroup() == 'admin' then
            local target = tonumber(args[1])
            TriggerClientEvent("jumpscare:toggleNUI", target, false)
        end
    end
end)

RegisterNetEvent("jumpscare:toggleNUI")
AddEventHandler("jumpscare:toggleNUI", function(target, toggle)
    TriggerClientEvent("jumpscare:toggleNUI", target, toggle)
end)





RegisterNetEvent('MannyAdmin:CheckSlots')
AddEventHandler('MannyAdmin:CheckSlots', function(playerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId) or -1)
    if xPlayer then
        local identifier = xPlayer.identifier
        if identifier then
            local extracted = identifier:match("char%d+:(.+)")
            identifier = extracted or identifier
        end
        if (not identifier) or (not tostring(identifier):find('license:')) then
            local ids = GetPlayerIdentifiers(xPlayer.source)
            for _, id in ipairs(ids) do
                if id:find('license:') == 1 then
                    identifier = id
                    break
                end
            end
        end

        if identifier then
            MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
                ['@identifier'] = identifier
            }, function(result)
                if result[1] then
                    local slots = result[1].slots
                    TriggerClientEvent('esx:showNotification', src, "Le joueur a " .. slots .. " slots.")
                else
                    TriggerClientEvent('esx:showNotification', src, "Aucun slot trouvé pour ce joueur.")
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Identifiant invalide.")
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Joueur non trouvé.")
    end
end)




RegisterNetEvent('MannyAdmin:AddSlot')
AddEventHandler('MannyAdmin:AddSlot', function(playerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId) or -1)
    if xPlayer then
        local identifier = xPlayer.identifier
        if identifier then
            local extracted = identifier:match("char%d+:(.+)")
            identifier = extracted or identifier
        end
        if (not identifier) or (not tostring(identifier):find('license:')) then
            local ids = GetPlayerIdentifiers(xPlayer.source)
            for _, id in ipairs(ids) do
                if id:find('license:') == 1 then
                    identifier = id
                    break
                end
            end
        end

        if identifier then
            MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
                ['@identifier'] = identifier
            }, function(result)
                if result[1] then
                    MySQL.Async.execute('UPDATE multicharacter_slots SET slots = slots + 1 WHERE identifier = @identifier', {
                        ['@identifier'] = identifier
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            TriggerClientEvent('esx:showNotification', src, "Slot ajouté avec succès.")
                            if xPlayer and xPlayer.source then
                                local previous = tonumber(result[1].slots or 1) -- slots avant UPDATE
                                local newTotal = (previous or 1) + 1
                                TriggerClientEvent('esx:showNotification', xPlayer.source, ("~g~Votre nombre de slots a été mis à jour: ~w~%d"):format(newTotal))
                            end
                        else
                            TriggerClientEvent('esx:showNotification', src, "Erreur lors de l'ajout du slot.")
                        end
                    end)
                else
                    MySQL.Async.execute('INSERT INTO multicharacter_slots (identifier, slots) VALUES (@identifier, 2)', {
                        ['@identifier'] = identifier
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            TriggerClientEvent('esx:showNotification', src, "Slot ajouté avec succès.")
                            if xPlayer and xPlayer.source then
                                TriggerClientEvent('esx:showNotification', xPlayer.source, "~g~Votre nombre de slots a été mis à jour: ~w~2")
                            end
                        else
                            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la création de la ligne.")
                        end
                    end)
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Identifiant invalide.")
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Joueur non trouvé.")
    end
end)


RegisterNetEvent('MannyAdmin:RemoveSlot')
AddEventHandler('MannyAdmin:RemoveSlot', function(playerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId) or -1)
    if xPlayer then
        local identifier = xPlayer.identifier
        if identifier then
            local extracted = identifier:match("char%d+:(.+)")
            identifier = extracted or identifier
        end
        if (not identifier) or (not tostring(identifier):find('license:')) then
            local ids = GetPlayerIdentifiers(xPlayer.source)
            for _, id in ipairs(ids) do
                if id:find('license:') == 1 then
                    identifier = id
                    break
                end
            end
        end

        if identifier then
            MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
                ['@identifier'] = identifier
            }, function(result)
                if result[1] then
                    MySQL.Async.execute('UPDATE multicharacter_slots SET slots = CASE WHEN slots > 1 THEN slots - 1 ELSE 1 END WHERE identifier = @identifier', {
                        ['@identifier'] = identifier
                    }, function(rowsChanged)
                        if rowsChanged > 0 then
                            TriggerClientEvent('esx:showNotification', src, "Slot retiré avec succès (minimum 1).")
                            if xPlayer and xPlayer.source then
                                local previous = tonumber(result[1].slots or 1)
                                local newTotal = math.max((previous or 1) - 1, 1)
                                TriggerClientEvent('esx:showNotification', xPlayer.source, ("~y~Vos slots ont été ajustés: ~w~%d"):format(newTotal))
                            end
                        else
                            TriggerClientEvent('esx:showNotification', src, "Erreur lors du retrait du slot.")
                        end
                    end)
                else
                    TriggerClientEvent('esx:showNotification', src, "Aucun slot trouvé pour ce joueur.")
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Identifiant invalide.")
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Joueur non trouvé.")
    end
end)



RegisterNetEvent('MannyAdmin:AddSlotByLicense')
AddEventHandler('MannyAdmin:AddSlotByLicense', function(playerLicense)
    local src = source

    local raw = tostring(playerLicense or '')
    raw = raw:gsub('%s+', ''):lower()
    if raw == '' then
        TriggerClientEvent('esx:showNotification', src, "Licence invalide.")
        return
    end
    if raw:find('^license:') then
        playerLicense = raw
    elseif raw:find('^license') then
        playerLicense = 'license:' .. raw:sub(8)
    elseif raw:find(':') then
        playerLicense = raw
    else
        playerLicense = 'license:' .. raw
    end

    MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
        ['@identifier'] = playerLicense
    }, function(result)
        if result[1] then
            MySQL.Async.execute('UPDATE multicharacter_slots SET slots = slots + 1 WHERE identifier = @identifier', {
                ['@identifier'] = playerLicense
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, "Slot ajouté avec succès.")
                    local players = ESX.GetPlayers()
                    for _, id in ipairs(players) do
                        local ids = GetPlayerIdentifiers(id)
                        for _, pid in ipairs(ids) do
                            if pid == playerLicense then
                                local previous = tonumber(result[1].slots or 1)
                                local newTotal = (previous or 1) + 1
                                TriggerClientEvent('esx:showNotification', id, ("~g~Votre nombre de slots a été mis à jour: ~w~%d"):format(newTotal))
                            end
                        end
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, "Erreur lors de l'ajout du slot.")
                end
            end)
        else
            MySQL.Async.execute('INSERT INTO multicharacter_slots (identifier, slots) VALUES (@identifier, 2)', {
                ['@identifier'] = playerLicense
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, "Slot ajouté avec succès.")
                    local players = ESX.GetPlayers()
                    for _, id in ipairs(players) do
                        local ids = GetPlayerIdentifiers(id)
                        for _, pid in ipairs(ids) do
                            if pid == playerLicense then
                                TriggerClientEvent('esx:showNotification', id, "~g~Votre nombre de slots a été mis à jour: ~w~2")
                            end
                        end
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, "Erreur lors de la création de la ligne.")
                end
            end)
        end
    end)
end)



RegisterNetEvent('MannyAdmin:RemoveSlotByLicense')
AddEventHandler('MannyAdmin:RemoveSlotByLicense', function(playerLicense)
    local src = source

    playerLicense = tostring(playerLicense or '')
    if playerLicense ~= '' and not playerLicense:find(':') then
        playerLicense = 'license:' .. playerLicense
    end

    MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
        ['@identifier'] = playerLicense
    }, function(result)
        if result[1] then
            MySQL.Async.execute('UPDATE multicharacter_slots SET slots = CASE WHEN slots > 1 THEN slots - 1 ELSE 1 END WHERE identifier = @identifier', {
                ['@identifier'] = playerLicense
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, "Slot retiré avec succès (minimum 1).")
                    local players = ESX.GetPlayers()
                    for _, id in ipairs(players) do
                        local ids = GetPlayerIdentifiers(id)
                        for _, pid in ipairs(ids) do
                            if pid == playerLicense then
                                local previous = tonumber(result[1].slots or 1)
                                local newTotal = math.max(1, (previous or 1) - 1)
                                TriggerClientEvent('esx:showNotification', id, ("~o~Votre nombre de slots a été mis à jour: ~w~%d"):format(newTotal))
                            end
                        end
                    end
                else
                    TriggerClientEvent('esx:showNotification', src, "Erreur lors du retrait du slot.")
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Aucun slot trouvé pour ce joueur.")
        end
    end)
end)



RegisterNetEvent('MannyAdmin:CheckSlotsByLicense')
AddEventHandler('MannyAdmin:CheckSlotsByLicense', function(playerLicense)
    local src = source

    playerLicense = tostring(playerLicense or '')
    if playerLicense ~= '' and not playerLicense:find(':') then
        playerLicense = 'license:' .. playerLicense
    end

    MySQL.Async.fetchAll('SELECT * FROM multicharacter_slots WHERE identifier = @identifier', {
        ['@identifier'] = playerLicense
    }, function(result)
        if result[1] then
            local slots = result[1].slots
            TriggerClientEvent('esx:showNotification', src, "Le joueur a " .. slots .. " slots.")
        else
            TriggerClientEvent('esx:showNotification', src, "Aucun slot trouvé pour ce joueur.")
        end
    end)
end)



RegisterNetEvent('MannyAdmin:GetCharactersByID')
AddEventHandler('MannyAdmin:GetCharactersByID', function(playerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId))
    if xPlayer then
        local identifier = xPlayer.identifier
        identifier = identifier:match("char%d+:(.+)")  -- Extraire la partie après charX:

        if identifier then
            MySQL.Async.fetchAll('SELECT firstname, lastname, `group`, job, job_grade, dateofbirth, last_seen, sex, created_at, height, identifier, disabled FROM users WHERE identifier LIKE @identifier', {
                ['@identifier'] = 'char%:'..identifier..'%'
            }, function(result)
                local characters = {}
                for _, row in ipairs(result) do
                    local lastSeenTimestamp = tonumber(row.last_seen or 0)
                    local lastSeenDate = os.date('%Y-%m-%d %H:%M:%S', (lastSeenTimestamp or 0) / 1000)

                    local xP = ESX.GetPlayerFromIdentifier(row.identifier)
                    local isOnline = false
                    if xP then
                        isOnline = true
                        if xP.job then
                            if xP.job.name then row.job = xP.job.name end
                            if xP.job.grade ~= nil then row.job_grade = xP.job.grade end
                        end
                    end

                    table.insert(characters, {
                        firstname = row.firstname,
                        lastname = row.lastname,
                        group = row.group,
                        job = row.job,
                        job_grade = row.job_grade,
                        dateofbirth = row.dateofbirth,
                        last_seen = lastSeenDate,
                        created_at = row.created_at,
                        sex = row.sex,
                        height = row.height,
                        slot = tonumber((row.identifier or ''):match('char(%d+):')),
                        identifier = row.identifier,
                        disabled = row.disabled,
                        is_online = isOnline
                    })
                end
                TriggerClientEvent('MannyAdmin:ReceiveCharacters', src, characters)
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Identifiant invalide.")
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Joueur non trouvé.")
    end
end)

RegisterNetEvent('MannyAdmin:GetCharactersByLicense')
AddEventHandler('MannyAdmin:GetCharactersByLicense', function(playerLicense)
    local src = source

    local raw = tostring(playerLicense or '')
    raw = raw:gsub('%s+', ''):lower()
    if raw == '' then
        TriggerClientEvent('esx:showNotification', src, "Licence invalide.")
        return
    end
    if raw:find('^license:') then
        playerLicense = raw
    elseif raw:find('^license') then
        playerLicense = 'license:' .. raw:sub(8)
    elseif raw:find(':') then
        playerLicense = raw
    else
        playerLicense = 'license:' .. raw
    end

    local params = { ['@id1'] = '%'..playerLicense..'%' }
    local query = 'SELECT firstname, lastname, `group`, job, job_grade, dateofbirth, last_seen, sex, created_at, height, identifier, disabled FROM users WHERE identifier LIKE @id1'
    if not raw:find(':') then
        params['@id2'] = '%'..raw..'%'
        query = query .. ' OR identifier LIKE @id2'
    end
    MySQL.Async.fetchAll(query, params, function(result)
        local characters = {}
        for _, row in ipairs(result) do
            local lastSeenTimestamp = tonumber(row.last_seen)
            local lastSeenDate = os.date('%Y-%m-%d %H:%M:%S', (lastSeenTimestamp or 0) / 1000)

            local xP = ESX.GetPlayerFromIdentifier(row.identifier)
            local isOnline = false
            if xP then
                isOnline = true
                if xP.job then
                    if xP.job.name then row.job = xP.job.name end
                    if xP.job.grade ~= nil then row.job_grade = xP.job.grade end
                end
            end

            table.insert(characters, {
                firstname = row.firstname,
                lastname = row.lastname,
                group = row.group,
                job = row.job,
                job_grade = row.job_grade,
                dateofbirth = row.dateofbirth,
                last_seen = lastSeenDate,
                created_at = row.created_at,
                sex = row.sex,
                height = row.height,
                slot = tonumber((row.identifier or ''):match('char(%d+):')),
                identifier = row.identifier,
                disabled = row.disabled,
                is_online = isOnline
            })
        end
        TriggerClientEvent('MannyAdmin:ReceiveCharacters', src, characters)
    end)
end)


RegisterNetEvent('MannyAdmin:GetAllCharacters')
AddEventHandler('MannyAdmin:GetAllCharacters', function()
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not xAdmin or (xAdmin.getGroup() ~= 'admin' and xAdmin.getGroup() ~= 'superadmin') then
        TriggerClientEvent('esx:showNotification', src, "~r~Accès refusé.")
        return
    end

    MySQL.Async.fetchAll('SELECT firstname, lastname, `group`, job, job_grade, dateofbirth, last_seen, sex, height, identifier, disabled FROM users', {}, function(result)
        local characters = {}
        for _, row in ipairs(result) do
            local lastSeenTimestamp = tonumber(row.last_seen or 0)
            local lastSeenDate = os.date('%Y-%m-%d %H:%M:%S', (lastSeenTimestamp or 0) / 1000)

            local xP = ESX.GetPlayerFromIdentifier(row.identifier)
            if xP and xP.job then
                if xP.job.name then row.job = xP.job.name end
                if xP.job.grade ~= nil then row.job_grade = xP.job.grade end
            end

            table.insert(characters, {
                firstname = row.firstname,
                lastname = row.lastname,
                group = row.group,
                job = row.job,
                job_grade = row.job_grade,
                dateofbirth = row.dateofbirth,
                last_seen = lastSeenDate,
                sex = row.sex,
                height = row.height,
                slot = tonumber((row.identifier or ''):match('char(%d+):')),
                identifier = row.identifier,
                disabled = row.disabled
            })
        end
        TriggerClientEvent('MannyAdmin:ReceiveCharacters', src, characters)
    end)
end)

RegisterNetEvent('MannyAdmin:EnableCharacter')
AddEventHandler('MannyAdmin:EnableCharacter', function(license, charSlot)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not xAdmin or (xAdmin.getGroup() ~= 'admin' and xAdmin.getGroup() ~= 'superadmin') then
        TriggerClientEvent('esx:showNotification', src, "~r~Accès refusé.")
        return
    end
    if not license or not charSlot then
        TriggerClientEvent('esx:showNotification', src, "Paramètres invalides.")
        return
    end
    local identifier = ('char%s:%s'):format(tostring(charSlot), tostring(license))
    MySQL.Async.execute('UPDATE users SET disabled = 0 WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, ('Personnage %s activé.'):format(identifier))
        else
            TriggerClientEvent('esx:showNotification', src, ('Aucun personnage trouvé pour %s.'):format(identifier))
        end
    end)
end)
 
RegisterNetEvent('MannyAdmin:DisableCharacter')
AddEventHandler('MannyAdmin:DisableCharacter', function(license, charSlot)
    local src = source
    local xAdmin = ESX.GetPlayerFromId(src)
    if not xAdmin or (xAdmin.getGroup() ~= 'admin' and xAdmin.getGroup() ~= 'superadmin') then
        TriggerClientEvent('esx:showNotification', src, '~r~Accès refusé.')
        return
    end
    if not license or not charSlot then
        TriggerClientEvent('esx:showNotification', src, "Paramètres invalides.")
        return
    end
    local identifier = ('char%s:%s'):format(tostring(charSlot), tostring(license))
    MySQL.Async.execute('UPDATE users SET disabled = 1 WHERE identifier = @identifier', {
        ['@identifier'] = identifier
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, ('Personnage %s désactivé.'):format(identifier))
        else
            TriggerClientEvent('esx:showNotification', src, ('Aucun personnage trouvé pour %s.'):format(identifier))
        end
    end)
end)









CreateThread(function()
    MySQL.Async.fetchAll("SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'fb_Markers'", {}, function(cols)
        local hasJob, hasLabel = false, false
        for _, c in ipairs(cols or {}) do
            if c.COLUMN_NAME == 'job' then hasJob = true end
            if c.COLUMN_NAME == 'label' then hasLabel = true end
        end
        if not hasJob then
            MySQL.Async.execute("ALTER TABLE fb_Markers ADD COLUMN job VARCHAR(50) NULL")
        end
        if not hasLabel then
            MySQL.Async.execute("ALTER TABLE fb_Markers ADD COLUMN label VARCHAR(100) NULL")
        end
    end)
end)

function ReloadStashes()
    MySQL.Async.fetchAll('SELECT id, slots, weight, job, label FROM fb_Markers WHERE useType = "Stash"', {}, function(stashes)
        for _, stash in pairs(stashes or {}) do
            local stashName = 'stash_' .. stash.id
            local groups = stash.job and {[stash.job] = 0} or nil
            local label = stash.label or ('Coffre ' .. stash.id)
            print('Rechargement du stash : ' .. stashName .. ' | Slots : ' .. (stash.slots or 50) .. ' | Poids : ' .. (stash.weight or 100000) .. (stash.job and (' | Job: ' .. stash.job) or ''))
            exports.ox_inventory:RegisterStash(stashName, label, stash.slots or 50, stash.weight or 100000, false, groups)
        end
    end)
end


RegisterNetEvent('stash:reloadStashes')
AddEventHandler('stash:reloadStashes', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.getGroup() == 'admin' then
        ReloadStashes()
        TriggerClientEvent('esx:showNotification', source, '~g~Tous les stashes ont été rechargés.')
    else
        TriggerClientEvent('esx:showNotification', source, '~r~Accès refusé.')
    end
end)

ESX.RegisterServerCallback('server:getAllChests', function(source, cb)
    MySQL.Async.fetchAll('SELECT id, x, y, z, slots, weight, job, label FROM fb_Markers WHERE useType = "Stash"', {}, function(result)
        local list = {}
        for _, row in ipairs(result or {}) do
            table.insert(list, {
                id = row.id,
                name = row.label or ('Coffre ' .. row.id),
                job = row.job,
                coords = {x = row.x, y = row.y, z = row.z},
                slots = row.slots or 50,
                weight = row.weight or 100000
            })
        end
        cb(list)
    end)
end)

RegisterNetEvent('server:updateChestName')
AddEventHandler('server:updateChestName', function(chestId, newName)
    local src = source
    if not chestId or not newName or newName == '' then return end
    MySQL.Async.execute('UPDATE fb_Markers SET label = @label WHERE id = @id', { ['@label'] = newName, ['@id'] = chestId }, function(rows)
        if rows and rows > 0 then
            MySQL.Async.fetchAll('SELECT slots, weight, job FROM fb_Markers WHERE id = @id', { ['@id'] = chestId }, function(r)
                local slots = (r and r[1] and r[1].slots) or 50
                local weight = (r and r[1] and r[1].weight) or 100000
                local job = r and r[1] and r[1].job or nil
                local groups = job and {[job] = 0} or nil
                exports.ox_inventory:RegisterStash('stash_' .. chestId, newName, slots, weight, false, groups)
                TriggerClientEvent('esx:showNotification', src, '~g~Nom du coffre mis à jour.')
            end)
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Échec de mise à jour du nom.')
        end
    end)
end)

RegisterNetEvent('server:updateChestJob')
AddEventHandler('server:updateChestJob', function(chestId, newJob)
    local src = source
    if not chestId then return end
    local job = (newJob and newJob ~= '') and newJob or nil
    MySQL.Async.execute('UPDATE fb_Markers SET job = @job WHERE id = @id', { ['@job'] = job, ['@id'] = chestId }, function(rows)
        MySQL.Async.fetchAll('SELECT slots, weight, label FROM fb_Markers WHERE id = @id', { ['@id'] = chestId }, function(r)
            local slots = (r and r[1] and r[1].slots) or 50
            local weight = (r and r[1] and r[1].weight) or 100000
            local label = (r and r[1] and r[1].label) or ('Coffre ' .. chestId)
            local groups = job and {[job] = 0} or nil
            exports.ox_inventory:RegisterStash('stash_' .. chestId, label, slots, weight, false, groups)
            TriggerClientEvent('esx:showNotification', src, job and ('~g~Job requis: ~b~'..job) or '~g~Coffre public.')
        end)
    end)
end)

RegisterNetEvent('server:updateChestSize')
AddEventHandler('server:updateChestSize', function(chestId, newSlots, newWeight)
    local src = source
    if not chestId then return end
    MySQL.Async.fetchAll('SELECT slots, weight, job, label FROM fb_Markers WHERE id = @id', { ['@id'] = chestId }, function(r)
        local slots = tonumber(newSlots) or (r and r[1] and r[1].slots) or 50
        local weight = tonumber(newWeight) or (r and r[1] and r[1].weight) or 100000
        local job = r and r[1] and r[1].job or nil
        local label = (r and r[1] and r[1].label) or ('Coffre ' .. chestId)
        MySQL.Async.execute('UPDATE fb_Markers SET slots = @slots, weight = @weight WHERE id = @id', { ['@slots'] = slots, ['@weight'] = weight, ['@id'] = chestId }, function(rows)
            local groups = job and {[job] = 0} or nil
            exports.ox_inventory:RegisterStash('stash_' .. chestId, label, slots, weight, false, groups)
            TriggerClientEvent('esx:showNotification', src, '~g~Taille mise à jour (slots/poids).')
        end)
    end)
end)

RegisterNetEvent('server:viewChestContents')
AddEventHandler('server:viewChestContents', function(chestId)
    local src = source
    if not chestId then return end
    local stashName = 'stash_' .. chestId
    TriggerClientEvent('ox_inventory:openInventory', src, 'stash', stashName)
end)

RegisterNetEvent('server:deleteChest')
AddEventHandler('server:deleteChest', function(chestId)
    local src = source
    if not chestId then return end
    MySQL.Async.execute('DELETE FROM fb_Markers WHERE id = @id', { ['@id'] = chestId }, function(rows)
        MySQL.Async.execute('DELETE FROM ox_inventory WHERE name = @name', { ['@name'] = 'stash_' .. chestId })
        ReloadStashes()
        TriggerClientEvent('esx:showNotification', src, '~g~Coffre supprimé.')
    end)
end)

RegisterNetEvent('manny:CreateTrunk')
AddEventHandler('manny:CreateTrunk', function(plate)
    plate = tostring(plate or '')
    if plate == '' then
        return
    end
    local stashName = 'vehicle-' .. plate
    local ok, err = pcall(function()
        exports.ox_inventory:RegisterStash(stashName, 'Coffre véhicule ' .. plate, 50, 100000, false)
    end)
    if not ok then
        print(('[manny:CreateTrunk] Échec RegisterStash pour %s: %s'):format(stashName, tostring(err)))
    end
end)

RegisterNetEvent('manny:CreateGlovebox')
AddEventHandler('manny:CreateGlovebox', function(plate)
    plate = tostring(plate or '')
    if plate == '' then return end
    local stashName = 'glovebox-' .. plate
    local ok, err = pcall(function()
        exports.ox_inventory:RegisterStash(stashName, 'Boîte à gants ' .. plate, 10, 25000, false)
    end)
    if not ok then
        print(('[manny:CreateGlovebox] Échec RegisterStash pour %s: %s'):format(stashName, tostring(err)))
    end
end)




RegisterNetEvent("marker:createMarker")
AddEventHandler("marker:createMarker", function(markerType, coords, color, markerUseType, stashSlots, stashWeight, markerJobRestricted)
    local src = source
    local x, y, z = coords.x, coords.y, coords.z
    local r, g, b, a = table.unpack(color)
    local useType = markerUseType
    local job = (markerJobRestricted and markerJobRestricted ~= '') and markerJobRestricted or nil

    MySQL.Async.insert("INSERT INTO fb_Markers (type, colorR, colorG, colorB, colorA, x, y, z, useType, slots, weight, job) VALUES (@type, @colorR, @colorG, @colorB, @colorA, @x, @y, @z, @useType, @slots, @weight, @job)", {
        ['@type'] = markerType,
        ['@colorR'] = r,
        ['@colorG'] = g,
        ['@colorB'] = b,
        ['@colorA'] = a,
        ['@x'] = x,
        ['@y'] = y,
        ['@z'] = z,
        ['@useType'] = useType,
        ['@slots'] = stashSlots or 50,
        ['@weight'] = stashWeight or 100000,
        ['@job'] = job
    }, function(insertId)
        if insertId then
            MySQL.Async.execute('UPDATE fb_Markers SET label = @label WHERE id = @id', { ['@label'] = 'Coffre ' .. insertId, ['@id'] = insertId })
            print('Marker créé avec l\'ID : ' .. insertId)
            TriggerClientEvent('esx:showNotification', src, '~g~Marker créé avec succès (ID : ' .. insertId .. ').')

            if useType == 'Stash' then
                local stashName = 'stash_' .. insertId
                local groups = job and {[job] = 0} or nil
                ReloadStashes()
                print('Création du stash avec ID : ' .. stashName .. ' | Slots : ' .. (stashSlots or 50) .. ' | Poids : ' .. (stashWeight or 100000) .. (job and (' | Job: ' .. job) or ''))

                exports.ox_inventory:RegisterStash(stashName, 'Coffre ' .. insertId, stashSlots or 50, stashWeight or 100000, false, groups)
                
                TriggerClientEvent('esx:showNotification', src, '~g~Coffre créé avec ' .. (stashSlots or 50) .. ' slots et ' .. (stashWeight or 100000) .. ' de poids.')
            end
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Erreur lors de la création du marker.')
        end
    end)
end)



local markers = {}
local previousMarkers = {}

function LoadMarkers()
    local result = MySQL.query.await("SELECT * FROM fb_Markers")
    if result then
        markers = {}
        for _, row in ipairs(result) do
            table.insert(markers, {
                id = row.id,
                type = row.type,
                color = {r = row.colorR, g = row.colorG, b = row.colorB, a = row.colorA},
                position = {x = row.x, y = row.y, z = row.z},
                useType = row.useType
            })
        end
        TriggerClientEvent("markers:updateMarkers", -1, markers)
    else
    end
end

CreateThread(function()
    while true do
        LoadMarkers() -- Charger les markers depuis la base de données
        Wait(2000) -- Pause de 500 ms
    end
end)

function table.deepcompare(t1, t2)
    if t1 == t2 then return true end
    if type(t1) ~= "table" or type(t2) ~= "table" then return false end
    for k, v in pairs(t1) do
        if not table.deepcompare(v, t2[k]) then return false end
    end
    for k, v in pairs(t2) do
        if not table.deepcompare(v, t1[k]) then return false end
    end
    return true
end





RegisterServerEvent('MannyAdmin:CreateGroup')
AddEventHandler('MannyAdmin:CreateGroup', function(group)
    local src = source  -- Obtenir l'ID du joueur
    MySQL.Async.execute('INSERT INTO MannyAdmin_Groups (label, name, description, color, type) VALUES (@label, @name, @description, @color, @type)', {
        ['@label'] = group.label,
        ['@name'] = group.name,
        ['@description'] = group.description,
        ['@color'] = group.color,
        ['@type'] = group.type
    }, function(rowsChanged)
    end)
end)


ESX.RegisterServerCallback('MannyAdmin:GetGroups', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM MannyAdmin_Groups', {}, function(result)
        cb(result)
    end)
end)

RegisterServerEvent('MannyAdmin:DeleteGroup')
AddEventHandler('MannyAdmin:DeleteGroup', function(groupId)
    if groupId then
        MySQL.Async.execute('DELETE FROM MannyAdmin_Groups WHERE id = @id', {
            ['@id'] = groupId
        }, function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('esx:showNotification', source, "Groupe supprimé !")
            else
                TriggerClientEvent('esx:showNotification', source, "Groupe non trouvé.")
            end
        end)
    else
    end
end)

RegisterServerEvent('MannyAdmin:GetPlayerLicense')
AddEventHandler('MannyAdmin:GetPlayerLicense', function(playerId)
    local src = source
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId) or ESX.GetPlayerFromId(src)

    local identifier
    if xPlayer and xPlayer.identifier then
        identifier = xPlayer.identifier
    else
        local pid = playerId or src
        if pid then
            for _, id in ipairs(GetPlayerIdentifiers(pid)) do
                if id and (id:sub(1,8) == "license:" or id:sub(1,9) == "license2:") then
                    identifier = id
                    break
                end
            end
        end
    end

    if identifier then
        TriggerClientEvent('MannyAdmin:ReceivePlayerLicense', src, identifier)
    else
        TriggerClientEvent('MannyAdmin:ReceivePlayerLicense', src, "Licence non trouvée")
    end
end)

RegisterServerEvent('MannyAdmin:GetPlayerLicense2')
AddEventHandler('MannyAdmin:GetPlayerLicense2', function(playerId)
    local src = source
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId) or ESX.GetPlayerFromId(src)

    local identifier
    if xPlayer and xPlayer.identifier then
        identifier = xPlayer.identifier
    else
        local pid = playerId or src
        if pid then
            for _, id in ipairs(GetPlayerIdentifiers(pid)) do
                if id and (id:sub(1,8) == "license:" or id:sub(1,9) == "license2:") then
                    identifier = id
                    break
                end
            end
        end
    end

    if identifier then
        TriggerClientEvent('MannyAdmin:ReceivePlayerLicense2', src, identifier)
    else
        TriggerClientEvent('MannyAdmin:ReceivePlayerLicense2', src, "Licence non trouvée")
    end
end)


RegisterServerEvent('MannyAdmin:GiveGroupToPlayer')
AddEventHandler('MannyAdmin:GiveGroupToPlayer', function(playerLicense, groupId)
    local src = source
    local xPlayer = ESX.GetPlayerFromIdentifier(playerLicense)

    local license = playerLicense
    local groupId = groupId

    MySQL.Async.fetchAll('SELECT * FROM MannyAdmin_PlayersGroups WHERE license = @license AND groups = @groupId', {
        ['@license'] = license,
        ['@groupId'] = groupId
    }, function(result)
        if #result > 0 then
            TriggerClientEvent('esx:showNotification', src, "~r~Le joueur possède déjà ce groupe.")
        else
            MySQL.Async.execute('INSERT INTO MannyAdmin_PlayersGroups (license, groups, groups_rank) VALUES (@license, @groupId, @rank)', {
                ['@license'] = license,
                ['@groupId'] = groupId,
                ['@rank'] = '1'  
            }, function(affectedRows)
                if affectedRows > 0 then
                    TriggerClientEvent('esx:showNotification', src, "~w~Le groupe [ID :" .. groupId .. "] a été ~g~attribué ~w~au joueur")
                else
                    TriggerClientEvent('esx:showNotification', src, "~r~Erreur, ~o~va ~b~sucer ~g~Exost ~p~pour ~y~la ~q~solution !")
                end
            end)
        end
    end)
end) 



RegisterServerEvent('MannyAdmin:GetGroupsForPlayer')
AddEventHandler('MannyAdmin:GetGroupsForPlayer', function(playerLicense)
    local src = source

    MySQL.Async.fetchAll('SELECT groups FROM MannyAdmin_PlayersGroups WHERE license = @license', {
        ['@license'] = playerLicense
    }, function(result)
        local groupsInfo = {}

        if result[1] then
            for _, row in ipairs(result) do
                local groupId = row.groups
                MySQL.Async.fetchAll('SELECT name FROM MannyAdmin_Groups WHERE id = @group_id', {
                    ['@group_id'] = groupId
                }, function(groupResult)
                    if groupResult[1] then
                        table.insert(groupsInfo, {id = groupId, name = groupResult[1].name})
                    end
                    if #groupsInfo == #result then
                        TriggerClientEvent('MannyAdmin:SendGroupsToClient', src, groupsInfo)
                    end
                end)
            end
        else
            TriggerClientEvent('MannyAdmin:SendGroupsToClient', src, groupsInfo)
        end
    end)
end)


RegisterServerEvent('MannyAdmin:QuitGroup')
AddEventHandler('MannyAdmin:QuitGroup', function(playerLicense, groupId)
    local src = source

    MySQL.Async.execute('DELETE FROM MannyAdmin_PlayersGroups WHERE license = @license AND groups = @group_id', {
        ['@license'] = playerLicense,
        ['@group_id'] = groupId
    }, function(affectedRows)
        if affectedRows > 0 then
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la tentative de quitter le groupe.")
        end
    end)
end)

RegisterServerEvent('MannyAdmin:CheckPlayerGroupByLicense')
AddEventHandler('MannyAdmin:CheckPlayerGroupByLicense', function(playerLicense, groupId)
    local src = source

    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM MannyAdmin_PlayersGroups WHERE license = @license AND groups = @group_id', {
        ['@license'] = playerLicense,
        ['@group_id'] = groupId
    }, function(count)
        local isInGroup = (count > 0)
        TriggerClientEvent('MannyAdmin:CheckPlayerGroupResponse', src, isInGroup)
    end)
end)


RegisterServerEvent('admin:deleteVehicle')
AddEventHandler('admin:deleteVehicle', function(vehicleNetId)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        DeleteEntity(vehicle)
        TriggerClientEvent('esx:showNotification', source, '~w~Véhicule ~g~supprimé ~w~!')
    end
end)

RegisterServerEvent('admin:repairVehicle')
AddEventHandler('admin:repairVehicle', function(vehicleNetId)
    local source = source
    TriggerClientEvent('admin:repairVehicleClient', -1, vehicleNetId, source)
    TriggerClientEvent('esx:showNotification', source, '~w~Véhicule ~g~réparé ~w~!')
end)

RegisterServerEvent('admin:cleanVehicle')
AddEventHandler('admin:cleanVehicle', function(vehicleNetId)
    local source = source
    TriggerClientEvent('admin:cleanVehicleClient', -1, vehicleNetId, source)
    TriggerClientEvent('esx:showNotification', source, '~w~Véhicule ~g~nettoyé ~w~!')
end)


RegisterServerEvent('MannyAdmin:ChangeVehiclePlate')
AddEventHandler('MannyAdmin:ChangeVehiclePlate', function(vehicleNetId, newPlate)
    TriggerClientEvent('MannyAdmin:ChangeVehiclePlateClient', -1, vehicleNetId, newPlate)
end)

RegisterServerEvent('MannyAdmin:TeleportVehicle')
AddEventHandler('MannyAdmin:TeleportVehicle', function(vehicleNetId, coords)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        SetEntityCoords(vehicle, coords.x+3, coords.y+3, coords.z+3, false, false, false, true)
        TriggerClientEvent('MannyAdmin:TeleportVehicle', -1, vehicleNetId, coords)
    end
end)

RegisterServerEvent('admin:createRank')
AddEventHandler('admin:createRank', function(rank)
    local src = source  
    MySQL.Async.execute('INSERT INTO MannyAdmin_Ranks (name, label, color) VALUES (@name, @label, @color)', {
        ['@name'] = rank.name,
        ['@label'] = rank.label,
        ['@color'] = rank.color
    }, function(rowsChanged)
        TriggerClientEvent('admin:refreshRanks', src)
    end)
end)

RegisterServerEvent('admin:updateRank')
AddEventHandler('admin:updateRank', function(rank)
    local src = source 
    MySQL.Async.execute('UPDATE MannyAdmin_Ranks SET name = @name, label = @label, color = @color WHERE id = @id', {
        ['@id'] = rank.id,
        ['@name'] = rank.name,
        ['@label'] = rank.label,
        ['@color'] = rank.color
    }, function(rowsChanged)
        TriggerClientEvent('admin:refreshRanks', src)
    end)
end)

RegisterServerEvent('admin:deleteRank')
AddEventHandler('admin:deleteRank', function(id)
    local src = source  
    MySQL.Async.execute('DELETE FROM MannyAdmin_Ranks WHERE id = @id', {
        ['@id'] = id
    }, function(rowsChanged)
        TriggerClientEvent('admin:refreshRanks', src) 
    end)
end)

ESX.RegisterServerCallback('admin:getRanks', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM MannyAdmin_Ranks', {}, function(ranks)
        cb(ranks)
    end)
end)

ESX.RegisterServerCallback('admin:getRanksWithColors', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM MannyAdmin_Ranks', {}, function(ranks)
        cb(ranks)
    end)
end)

RegisterServerEvent('admin:setPlayerRank')
AddEventHandler('admin:setPlayerRank', function(playerId, rank)
    local src = source  
    local xPlayer = ESX.GetPlayerFromId(playerId)

    if xPlayer then
        local license = xPlayer.identifier
        MySQL.Async.fetchAll('SELECT * FROM MannyAdmin_playersrank WHERE license = @license', {
            ['@license'] = license
        }, function(result)
            if result[1] then
                MySQL.Async.execute('UPDATE MannyAdmin_playersrank SET rank = @rank WHERE license = @license', {
                    ['@license'] = license,
                    ['@rank'] = rank
                }, function(rowsChanged)
                    TriggerClientEvent('esx:showNotification', src, '~w~Rank ~g~mis à jour ~w~pour le joueur!')
                    TriggerClientEvent('esx:showNotification', tostring(playerId), '~w~Votre rank ~g~a été mis à jour ~w~sur : ' .. rank)
                end)
            else
                MySQL.Async.execute('INSERT INTO MannyAdmin_playersrank (license, rank) VALUES (@license, @rank)', {
                    ['@license'] = license,
                    ['@rank'] = rank
                }, function(rowsChanged)
                    TriggerClientEvent('esx:showNotification', src, '~w~Rank ~g~attribué ~w~au joueur!')
                    TriggerClientEvent('esx:showNotification', tostring(playerId), '~w~Votre rank ~g~a été mis à jour ~w~sur : ' .. rank)
                end)
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', src, 'Erreur : Joueur non trouvé.')
    end
end)


ESX.RegisterServerCallback('admin:getPlayerRank', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local license = xPlayer.identifier
        MySQL.Async.fetchAll('SELECT rank FROM MannyAdmin_playersrank WHERE license = @license', {
            ['@license'] = license
        }, function(result)
            if result[1] then
                cb(result[1].rank)
            else
                local group = xPlayer.getGroup()
                if group == 'superadmin' or group == 'admin' or group == 'mod' then
                    cb(group)
                else
                    cb('user')
                end
            end
        end)
    else
        cb('user')
    end
end)

ESX.RegisterServerCallback('MannyAdmin:isAdminGroup', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local group = xPlayer.getGroup()
        if group == 'admin' or group == 'superadmin' then
            cb(true)
        else
            cb(false)
        end
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('admin:getPlayerRankAndColor', function(source, cb, playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        local license = xPlayer.identifier
        MySQL.Async.fetchAll('SELECT rank FROM MannyAdmin_playersrank WHERE license = @license', {
            ['@license'] = license
        }, function(result)
            if result[1] then
                local rank = result[1].rank
                MySQL.Async.fetchAll('SELECT color FROM MannyAdmin_Ranks WHERE name = @rank', {
                    ['@rank'] = rank
                }, function(rankResult)
                    if rankResult[1] then
                        cb(rank, rankResult[1].color)
                    else
                        cb(nil, "#FFFFFF")
                    end
                end)
            else
                cb(nil, "#FFFFFF")
            end
        end)
    else
        cb(nil, "#FFFFFF")
    end
end)


local playerRPInfo = {}

RegisterNetEvent('MannyAdmin:RequestPlayerInfo')
AddEventHandler('MannyAdmin:RequestPlayerInfo', function(playerId)
    local _source = source

    if playerRPInfo[playerId] then
        local info = playerRPInfo[playerId]
        TriggerClientEvent('MannyAdmin:ReceivePlayerInfo', _source, playerId, info.firstName, info.lastName, info.dateofbirth, info.sex, info.last_seen, info.created_at)
        return
    end

    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return end

    local firstName = xPlayer.get("firstName") or "Prénom"
    local lastName = xPlayer.get("lastName") or "Nom"
    local identifier = xPlayer.identifier

    MySQL.Async.fetchAll('SELECT dateofbirth, last_seen, sex, created_at FROM users WHERE identifier = @identifier LIMIT 1', {
        ['@identifier'] = identifier
    }, function(result)
        local row = result and result[1] or nil
        local dateofbirth = (row and row.dateofbirth) or "Inconnu"
        local sex = (row and row.sex) or "Inconnu"
        local function fmtDateJJMMYYYY(val)
            if val == nil then return "Inconnue" end
            if type(val) == "number" then
                local seconds = (val > 1000000000000) and math.floor(val / 1000) or math.floor(val)
                return os.date("%d/%m/%Y", seconds)
            end
            if type(val) == "string" then
                local y, m, d = string.match(val, "^(%d%d%d%d)%-(%d%d)%-(%d%d)")
                if y then
                    local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 0, min = 0, sec = 0 })
                    return os.date("%d/%m/%Y", t)
                end
                local d2, m2, y2 = string.match(val, "^(%d%d)/(%d%d)/(%d%d%d%d)")
                if d2 then
                    return string.format("%02d/%02d/%04d", tonumber(d2), tonumber(m2), tonumber(y2))
                end
                local n = tonumber(val)
                if n then
                    local seconds = (n > 1000000000000) and math.floor(n / 1000) or math.floor(n)
                    return os.date("%d/%m/%Y", seconds)
                end
            end
            return "Inconnue"
        end

        local lastSeenFormatted = fmtDateJJMMYYYY(row and row.last_seen or nil)
        local createdAtFormatted = fmtDateJJMMYYYY(row and row.created_at or nil)

        playerRPInfo[playerId] = {
            firstName = firstName,
            lastName = lastName,
            dateofbirth = dateofbirth,
            sex = sex,
            last_seen = lastSeenFormatted,
            created_at = createdAtFormatted
        }

        TriggerClientEvent('MannyAdmin:ReceivePlayerInfo', _source, playerId, firstName, lastName, dateofbirth, sex, lastSeenFormatted, createdAtFormatted)
    end)
end)

RegisterNetEvent('MannyAdmin:RequestOfflinePlayers')
AddEventHandler('MannyAdmin:RequestOfflinePlayers', function()
    local _source = source
    local offlinePlayers = {}

    MySQL.Async.fetchAll('SELECT identifier, COALESCE(firstname, "Prénom") AS firstname, COALESCE(lastname, "Nom") AS lastname FROM users', {}, function(result)

        for _, player in ipairs(result) do
            table.insert(offlinePlayers, {
                id = player.identifier,
                firstName = player.firstname,
                lastName = player.lastname,
                steamName = "Inconnu"
            })
        end

        TriggerClientEvent('MannyAdmin:ReceiveOfflinePlayers', _source, offlinePlayers)
    end)
end)

RegisterNetEvent('admin:setWeather')
AddEventHandler('admin:setWeather', function(weatherType)
    TriggerClientEvent('admin:updateWeather', -1, weatherType)
end)

RegisterNetEvent('admin:setTime')
AddEventHandler('admin:setTime', function(hours, minutes)
    TriggerClientEvent('admin:updateTime', -1, hours, minutes, 0)
end)

RegisterNetEvent('admin:announce')
AddEventHandler('admin:announce', function(message)
    TriggerClientEvent('chat:addMessage', -1, {
        args = { '^6^*[Annonce Serveur] - ', message}
    })
end)

RegisterNetEvent('admin:announceClear')
AddEventHandler('admin:announceClear', function()
    TriggerClientEvent('chat:addMessage', -1, {
        args = { '^8^*[Staff] - ^7^*Le chat à été clear par le Staff ! Veuillez refaire vos reports !'}
    })
end)


RegisterCommand("meAdmin", function(source, args, rawCommand)
    if source == 0 then
        local targetId = tonumber(args[1])
        local message = table.concat(args, " ", 2)
        if targetId and message and message ~= "" then
            TriggerClientEvent('3dme:shareDisplay', -1, 'la personne ' .. message, targetId)
        else
        end
    else
        TriggerClientEvent('chat:addMessage', source, {args = {'^1Erreur', 'Vous n\'avez pas la permission pour faire ça !'}})
    end
end)


RegisterNetEvent('MannyAdmin:FlipVehicle')
AddEventHandler('MannyAdmin:FlipVehicle', function(vehicleNetId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    TriggerClientEvent('MannyAdmin:FlipVehicle', -1, vehicleNetId)
end)


RegisterServerEvent('MannyAdmin:GiveArmor')
AddEventHandler('MannyAdmin:GiveArmor', function(playerId)
    TriggerClientEvent('MannyAdmin:GiveArmorClient', playerId)
end)

RegisterServerEvent('MannyAdmin:RemoveArmor')
AddEventHandler('MannyAdmin:RemoveArmor', function(playerId)
    TriggerClientEvent('MannyAdmin:RemoveArmorClient', playerId)
end)

RegisterServerEvent('MannyAdmin:ExplodePlayer')
AddEventHandler('MannyAdmin:ExplodePlayer', function(playerId)
    TriggerClientEvent('MannyAdmin:ExplodePlayerClient', playerId)
end)

RegisterServerEvent('MannyAdmin:SetPlayerOnFire')
AddEventHandler('MannyAdmin:SetPlayerOnFire', function(playerId)
    TriggerClientEvent('MannyAdmin:SetPlayerOnFireClient', playerId)
end)

RegisterServerEvent('MannyAdmin:StopPlayerFire')
AddEventHandler('MannyAdmin:StopPlayerFire', function(playerId)
    TriggerClientEvent('MannyAdmin:StopPlayerFireClient', playerId)
end)

RegisterServerEvent('MannyAdmin:LaunchPlayer')
AddEventHandler('MannyAdmin:LaunchPlayer', function(playerId)
    TriggerClientEvent('MannyAdmin:LaunchPlayerClient', playerId)
end)

RegisterServerEvent('MannyAdmin:BarrelRollVehicle')
AddEventHandler('MannyAdmin:BarrelRollVehicle', function(vehicleNetId)
    TriggerClientEvent('MannyAdmin:BarrelRollVehicleClient', -1, vehicleNetId)
end)

RegisterNetEvent('MannyAdmin:FreezePlayer')
AddEventHandler('MannyAdmin:FreezePlayer', function(playerId)
    local _source = source
    local targetPed = GetPlayerPed(playerId)  
    if DoesEntityExist(targetPed) then
        FreezeEntityPosition(targetPed, true)
        SetPlayerInvincible(playerId, true)  
    end
end)

RegisterNetEvent('MannyAdmin:UnFreezePlayer')
AddEventHandler('MannyAdmin:UnFreezePlayer', function(playerId)
    local _source = source
    local targetPed = GetPlayerPed(playerId)  
    if DoesEntityExist(targetPed) then
        FreezeEntityPosition(targetPed, false)
        SetPlayerInvincible(playerId, false)  
    end
end)

RegisterNetEvent('MannyAdmin:teleportToPlayer')
AddEventHandler('MannyAdmin:teleportToPlayer', function(playerId)
    local _source = source 
    
    local targetPed = GetPlayerPed(playerId)  
    if targetPed and DoesEntityExist(targetPed) then
        local targetCoords = GetEntityCoords(targetPed)  
        
        local sourcePed = GetPlayerPed(_source) 
        SetEntityCoords(sourcePed, targetCoords.x, targetCoords.y, targetCoords.z, false, false, false, false)
    end
end)

local previousPositions = {}

RegisterNetEvent('MannyAdmin:teleportToMe')
AddEventHandler('MannyAdmin:teleportToMe', function(playerId)
    local _source = source
    local authorCoords = GetEntityCoords(GetPlayerPed(_source))
    local targetPed = GetPlayerPed(playerId) 

    if DoesEntityExist(targetPed) then
        local prevCoords = GetEntityCoords(targetPed)
        previousPositions[playerId] = { x = prevCoords.x, y = prevCoords.y, z = prevCoords.z }
        
        SetEntityCoords(targetPed, authorCoords.x, authorCoords.y, authorCoords.z, false, false, false, false)
    end
end)

RegisterNetEvent('MannyAdmin:returnToLastPosition')
AddEventHandler('MannyAdmin:returnToLastPosition', function(playerId)
    local _source = source
    local coords = previousPositions[playerId]
    if coords then
        local targetPed = GetPlayerPed(playerId)
        if DoesEntityExist(targetPed) then
            SetEntityCoords(targetPed, coords.x, coords.y, coords.z, false, false, false, false)
            previousPositions[playerId] = nil
            TriggerClientEvent('esx:showNotification', _source, "~g~Le joueur a été renvoyé à sa dernière position.")
            TriggerClientEvent('esx:showNotification', playerId, "~g~Vous avez été renvoyé à votre dernière position.")
        end
    else
        TriggerClientEvent('esx:showNotification', _source, "~r~Aucune position sauvegardée pour ce joueur.")
    end
end)

RegisterNetEvent('MannyAdmin:requestPlayerCoords')
AddEventHandler('MannyAdmin:requestPlayerCoords', function(playerId)
    local _source = source
    local targetPed = GetPlayerPed(playerId)
    if DoesEntityExist(targetPed) then
        local c = GetEntityCoords(targetPed)
        TriggerClientEvent('MannyAdmin:setWaypointToCoords', _source, { x = c.x, y = c.y, z = c.z })
    else
        TriggerClientEvent('esx:showNotification', _source, "~r~Impossible de récupérer la position du joueur.")
    end
end)

RegisterNetEvent('MannyAdmin:openAppearanceMenuForPlayer')
AddEventHandler('MannyAdmin:openAppearanceMenuForPlayer', function(playerId)
    TriggerClientEvent('illenium-appearance:client:openClothingShopMenu', playerId)
end)


RegisterNetEvent('MannyAdmin:sendDMToPlayer')
AddEventHandler('MannyAdmin:sendDMToPlayer', function(playerId, message)
    TriggerClientEvent('MannyAdmin:sendDMToPlayerClient', playerId, 'https://image.noelshack.com/fichiers/2025/44/3/1761751222-logo-png.png', 'https://image.noelshack.com/fichiers/2025/44/3/1761751275-nouveau-projet-1.png', 'Message Staff', 'Administration LosPark', message)
end)

RegisterNetEvent('exAnnounces:CheckJobAndOpenMenu')
AddEventHandler('exAnnounces:CheckJobAndOpenMenu', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        local playerJob = xPlayer.getJob().name
        if playerJob == "unemployed" then
            TriggerClientEvent('esx:showNotification', _source, "~r~❌ Vous n'avez pas de job !")
        else
            TriggerClientEvent('exAnnounces:OpenMenu', _source) -- Autoriser l'ouverture
        end
    end
end)

RegisterNetEvent('ExecuteServerCommand')
AddEventHandler('ExecuteServerCommand', function(command)
    ExecuteCommand(command)
end)

RegisterNetEvent('MannyAdmin:Send3DMeToPlayer')
AddEventHandler('MannyAdmin:Send3DMeToPlayer', function(targetId, message)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local group = xPlayer.getGroup()
    if group ~= 'admin' and group ~= 'superadmin' then
        TriggerClientEvent('esx:showNotification', src, "~r~Vous n'avez pas la permission pour faire ça !")
        return
    end

    if type(targetId) ~= 'number' or not message or message == '' then
        TriggerClientEvent('esx:showNotification', src, "~r~/me invalide.")
        return
    end

    TriggerClientEvent('3dme:shareDisplay', -1, message, targetId)
end)

RegisterNetEvent('emotes:requestShared')
AddEventHandler('emotes:requestShared', function(targetServerId, entry)
    local src = source
    if type(targetServerId) ~= 'number' then return end

    if not GetPlayerName(targetServerId) then
        TriggerClientEvent('esx:showNotification', src, '~r~Le joueur ciblé est introuvable.')
        return
    end

    TriggerClientEvent('emotes:sharedRequest', targetServerId, src, entry)
    TriggerClientEvent('esx:showNotification', src, '~g~Invitation envoyée.')
end)

RegisterNetEvent('emotes:acceptShared')
AddEventHandler('emotes:acceptShared', function(fromServerId, entry)
    local src = source
    if type(fromServerId) ~= 'number' then return end
    if not GetPlayerName(fromServerId) then
        TriggerClientEvent('esx:showNotification', src, "~r~L'autre joueur n'est plus connecté.")
        return
    end

    TriggerClientEvent('emotes:startShared', fromServerId, entry)
    TriggerClientEvent('emotes:startShared', src, entry)
end)

RegisterServerEvent('admin:getOnlinePlayers')
AddEventHandler('admin:getOnlinePlayers', function()
    local players = {}
    for _, playerId in ipairs(GetPlayers()) do
        local playerName = GetPlayerName(playerId)
        table.insert(players, {id = playerId, name = playerName})
    end
    TriggerClientEvent('admin:sendOnlinePlayers', source, players)
end)


RegisterNetEvent('admin:requestPlayerCoords')
AddEventHandler('admin:requestPlayerCoords', function()
    local _source = source
    local players = GetPlayers()

    for _, playerId in ipairs(players) do
        local ped = GetPlayerPed(playerId)
        if ped and DoesEntityExist(ped) then
            local coords = GetEntityCoords(ped)
            local playerName = GetPlayerName(playerId)

            local xPlayer = ESX.GetPlayerFromId(playerId)
            local characterName = xPlayer and xPlayer.getName() or "Inconnu"

            TriggerClientEvent('admin:updatePlayerBlip', -1, playerId, coords, playerName, characterName)
        end
    end
end)


RegisterNetEvent('admin:requestCharacterNames')
AddEventHandler('admin:requestCharacterNames', function()
    local xPlayers = ESX.GetExtendedPlayers()

    for _, xPlayer in pairs(xPlayers) do
        local playerId = xPlayer.source
        local characterName = xPlayer.getName()  -- Nom du personnage
        local playerName = GetPlayerName(playerId)  -- Pseudo du joueur

        TriggerClientEvent('admin:updateCharacterName', -1, playerId, characterName, playerName)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)  -- Mise à jour toutes les 5 secondes
        TriggerEvent('admin:requestCharacterNames')
    end
end)


RegisterCommand('feed', function(source, args)
    local targetId = tonumber(args[1])
    if targetId then
        local xPlayer = ESX.GetPlayerFromId(targetId)
        if xPlayer then
            TriggerClientEvent('custom:restoreHungerThirst', targetId)
            TriggerClientEvent('esx:showNotification', source, 'Vous avez nourri et désaltéré ' .. xPlayer.getName())
            TriggerClientEvent('esx:showNotification', targetId, 'Vous avez été nourri et désaltéré.')
        else
            TriggerClientEvent('esx:showNotification', source, 'Joueur introuvable.')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'ID du joueur invalide.')
    end
end, true)

RegisterCommand('heal', function(source, args)
    local targetId = tonumber(args[1])
    local healType = args[2] and tostring(args[2]) or 'big' -- par défaut un gros heal
    if healType ~= 'small' and healType ~= 'big' then healType = 'big' end

    if targetId then
        local xTarget = ESX.GetPlayerFromId(targetId)
        if xTarget then
            TriggerEvent('eAmbulance:heal', targetId, healType)
            TriggerClientEvent('esx:showNotification', source, 'Vous avez heal ' .. xTarget.getName())
            local msg = (healType == 'small') and 'Vous avez reçu un soin léger.' or 'Vous avez été soigné.'
            TriggerClientEvent('esx:showNotification', targetId, msg)
        else
            TriggerClientEvent('esx:showNotification', source, 'Joueur introuvable.')
        end
    else
        TriggerClientEvent('esx:showNotification', source, 'ID du joueur invalide.')
    end
end, true)



RegisterServerEvent('sendWebhookEmbed')
AddEventHandler('sendWebhookEmbed', function(title, description, color, footerText)
    local webhookURL = "https://discord.com/api/webhooks/1313622244441849866/0Qv0D2reGVa_nUIcfL8SgijClc_hrJ0yfRrUcCjXv3VN7QUyXtt4tf8D9UZwnTLQCcC1"  -- Remplacez par votre URL de webhook

    local embed = {
        {
            ["title"] = title, 
            ["description"] = description, 
            ["color"] = color,
            ["footer"] = {
                ["text"] = footerText,
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S") 
        }
    }

    local content = {
        ["embeds"] = embed
    }

    PerformHttpRequest(webhookURL, function(err, text, headers)
        if err == 204 then
        elseif err ~= 200 then
        else
        end
    end, 'POST', json.encode(content), { ['Content-Type'] = 'application/json' })
end)

RegisterServerEvent('sendWebhookEmbedAdmin')
AddEventHandler('sendWebhookEmbedAdmin', function(title, description, color, footerText)
    local webhookURL = "https://discord.com/api/webhooks/1314350110825779260/tEzpnGyB6CbIqtopV38Ld1qe3eSzhPbXyTPTti1dFaYPld3cmc_8r5W74wOargewKY0f"  -- Remplacez par votre URL de webhook

    local embed = {
        {
            ["title"] = title, 
            ["description"] = description, 
            ["color"] = color,
            ["footer"] = {
                ["text"] = footerText,
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S") 
        }
    }

    local content = {
        ["embeds"] = embed
    }

    PerformHttpRequest(webhookURL, function(err, text, headers)
        if err == 204 then
        elseif err ~= 200 then
        else
        end
    end, 'POST', json.encode(content), { ['Content-Type'] = 'application/json' })
end)


RegisterNetEvent("inventory:searchItems", function(pattern)
    local source = source
    local ox_inventory = exports.ox_inventory
    local allitems = ox_inventory:Items()
    local table = {}
    local maxWeight = 0

    if not pattern or pattern:len() == 0 then
        TriggerClientEvent("esx:showNotification", source, "~r~Le pattern est invalide.")
        return
    end

    for name, item in pairs(allitems) do
        if name and item and (
            pattern:lower() == 'item' and 
            (not string.find(name:lower(), ('weapon_'):lower()) and 
            not string.find(name:lower(), ('ammo-'):lower()) and 
            not string.find(name:lower(), ('at_'):lower()))
            ) or 
            string.find(name:lower(), pattern:lower()) or 
            string.find(item.label:lower(), pattern:lower()) 
        then
            table[#table+1] = {name, 500000}
            maxWeight = maxWeight + (item.weight * 500000)
        end
    end

    local stash = ox_inventory:CreateTemporaryStash({
        label = 'Recherche: ' .. pattern,
        slots = #table,
        maxWeight = maxWeight,
        items = table
    })

    TriggerClientEvent('ox_inventory:openInventory', source, 'stash', stash)
end)

RegisterNetEvent('MannyAdmin:ClearPoubelles', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer and xPlayer.getGroup() == 'admin' then
        MySQL.Async.execute("DELETE FROM ox_inventory WHERE name LIKE 'PropBin-%'", {}, function(rowsChanged)
            if rowsChanged > 0 then
                TriggerClientEvent('esx:showNotification', src, "Vous avez ~r~supprimé ~w~" .. rowsChanged .. ' inventaire(s) de poubelle !')
            else
                TriggerClientEvent('esx:showNotification', src, "Aucun inventaire n'a été ~r~supprimé. ~w~(var:" .. rowsChanged .. ')')
            end
        end)
    end
end)

ESX.RegisterServerCallback('getAdminLogsCount', function(source, cb)
    MySQL.Async.fetchScalar('SELECT COUNT(*) FROM fb_AdminLogs', {}, function(count)
        cb(count)
    end)
end)


ESX.RegisterServerCallback('Hdev:getPlayerGroup', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local group = nil
    if xPlayer and xPlayer.getGroup then
        group = xPlayer.getGroup()
    end
    cb(group)
end)


RegisterServerEvent('shop:addItem')
AddEventHandler('shop:addItem', function(markerID, category, name, label, price)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.getGroup() == 'admin' then
        MySQL.Async.fetchAll('SELECT * FROM fb_AdminShops WHERE markerID = @markerID', {
            ['@markerID'] = markerID
        }, function(result)
            if result[1] then
                local items = json.decode(result[1][category]) or {}
                table.insert(items, {name = name, label = label, price = price})
                MySQL.Async.execute('UPDATE fb_AdminShops SET ' .. category .. ' = @items WHERE markerID = @markerID', {
                    ['@items'] = json.encode(items),
                    ['@markerID'] = markerID
                })
            else
                local items = json.encode({{name = name, label = label, price = price}})
                MySQL.Async.execute('INSERT INTO fb_AdminShops (markerID, ' .. category .. ') VALUES (@markerID, @items)', {
                    ['@markerID'] = markerID,
                    ['@items'] = items
                })
            end
        end)
    else
        print(('shop:addItem: %s attempted to add an item without permission!'):format(xPlayer.identifier))
    end
end)


ESX.RegisterServerCallback('shop:getShopItems', function(source, cb, markerID)
    MySQL.Async.fetchAll('SELECT * FROM fb_AdminShops WHERE markerID = @markerID', {
        ['@markerID'] = markerID
    }, function(result)
        if result[1] then
            local items = {
                achat = json.decode(result[1].achat) or {},
                vente = json.decode(result[1].vente) or {}
            }
            cb(items)
        else
            cb({achat = {}, vente = {}})
        end
    end)
end)


RegisterNetEvent('shop:removeItem')
AddEventHandler('shop:removeItem', function(markerID, category, itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.getGroup() == 'admin' then
        MySQL.Async.fetchAll('SELECT * FROM fb_AdminShops WHERE markerID = @markerID', {
            ['@markerID'] = markerID
        }, function(result)
            if result[1] then
                local items = json.decode(result[1][category]) or {}
                for i, item in ipairs(items) do
                    if item.name == itemName then
                        table.remove(items, i)
                        break
                    end
                end
                MySQL.Async.execute('UPDATE fb_AdminShops SET ' .. category .. ' = @items WHERE markerID = @markerID', {
                    ['@items'] = json.encode(items),
                    ['@markerID'] = markerID
                })
            end
        end)
    else
        print(('shop:removeItem: %s attempted to remove an item without permission!'):format(xPlayer.identifier))
    end
end)

local function findReportIndexById(id)
    -- Deprecated with SQL implementation
    return nil
end

RegisterCommand('report', function(source, args, raw)
    local xPlayer = ESX.GetPlayerFromId(source)
    local reason = table.concat(args or {}, ' ')
    if reason == nil or reason == '' then
        TriggerClientEvent('chat:addMessage', source, { args = { '^1Report', 'Utilisation: /report <raison>' } })
        return
    end

    local playerName = GetPlayerName(source)
    if not playerName and xPlayer and xPlayer.getName then
        playerName = xPlayer.getName()
    end
    if not playerName then
        playerName = 'ID ' .. tostring(source)
    end

    local date = os.date('%Y-%m-%d %H:%M:%S')

    MySQL.Async.insert('INSERT INTO fb_reports (playerName, playerId, reason, taken, date) VALUES (@playerName, @playerId, @reason, @taken, @date)', {
        ['@playerName'] = playerName,
        ['@playerId'] = source,
        ['@reason'] = reason,
        ['@taken'] = false,
        ['@date'] = date
    }, function(insertId)
        TriggerClientEvent('chat:addMessage', source, { args = { '^2Report', 'Votre report a été envoyé au staff.' } })
    end)

end, false)

ESX.RegisterServerCallback('reports:getList', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM fb_reports ORDER BY id DESC', {}, function(result)
        local reports = result or {}
        for _, v in pairs(reports) do
            v.taken = (v.taken == 1 or v.taken == true)
        end
        cb(reports)
    end)
end)

RegisterNetEvent('server:getReports')
AddEventHandler('server:getReports', function(_targetClientEvent)
    local src = source
    MySQL.Async.fetchAll('SELECT * FROM fb_reports ORDER BY id DESC', {}, function(result)
        local reports = result or {}
        for _, v in pairs(reports) do
            v.taken = (v.taken == 1 or v.taken == true)
        end
        TriggerClientEvent('client:displayReportsMenu', src, reports)
    end)
end)

RegisterNetEvent('server:updateReportStatus')
AddEventHandler('server:updateReportStatus', function(id, taken)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then return end
    
    local val = taken and 1 or 0
    MySQL.Async.execute('UPDATE fb_reports SET taken = @taken WHERE id = @id', {
        ['@taken'] = val,
        ['@id'] = id
    })
end)

RegisterNetEvent('server:deleteReport')
AddEventHandler('server:deleteReport', function(id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or (xPlayer.getGroup() ~= 'admin' and xPlayer.getGroup() ~= 'superadmin') then return end

    MySQL.Async.execute('DELETE FROM fb_reports WHERE id = @id', {
        ['@id'] = id
    })
end)


RegisterNetEvent("admin:givePPA", function(targetServerId)
    local src = source
    local target = tonumber(targetServerId)

    if not target then
        TriggerClientEvent('esx:showNotification', src, "~r~Cible invalide.")
        return
    end

    TriggerClientEvent('esx:showNotification', src, "~g~PPA attribué. La photo est en cours chez le citoyen.")
    TriggerClientEvent('esx:showNotification', target, "~b~Un agent vous délivre un PPA. Préparez-vous pour la photo.")

    TriggerClientEvent('admin:ppaStartPhoto', target)
end)


RegisterNetEvent("admin:giveID", function(targetServerId)
    local src = source
    local target = tonumber(targetServerId)

    if not target then
        TriggerClientEvent('esx:showNotification', src, "~r~Cible invalide.")
        return
    end

    TriggerClientEvent('esx:showNotification', src, "~g~IDCARD attribué. La photo est en cours chez le citoyen.")
    TriggerClientEvent('esx:showNotification', target, "~b~Un admin vous délivre un PPA. Préparez-vous pour la photo.")

    TriggerClientEvent('admin:IDCardStartPhoto', target)
end)


RegisterNetEvent("admin:givePermis", function(targetServerId)
    local src = source
    local target = tonumber(targetServerId)

    if not target then
        TriggerClientEvent('esx:showNotification', src, "~r~Cible invalide.")
        return
    end
    TriggerClientEvent('esx:showNotification', src, "~g~Permis attribué. La photo est en cours chez le citoyen.")
    TriggerClientEvent('esx:showNotification', target, "~b~Un staff vous délivre un permis. Préparez-vous pour la photo.")

    TriggerClientEvent('admin:DriverStartPhoto', target)
end)

local function isStaff(xPlayer)
    if not xPlayer or not xPlayer.getGroup then return false end
    local g = xPlayer.getGroup()
    return g == 'admin' or g == 'superadmin' or g == 'mod' or g == 'moderator'
end

RegisterNetEvent('Manny:getJobs')
AddEventHandler('Manny:getJobs', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    MySQL.Async.fetchAll('SELECT name, label FROM jobs', {}, function(rows)
        local jobs = {}
        for _, r in ipairs(rows or {}) do
            table.insert(jobs, { name = r.name, label = r.label })
        end
        TriggerClientEvent('client:receiveJobs', src, jobs)
    end)
end)

RegisterNetEvent('Manny:getJobGrades')
AddEventHandler('Manny:getJobGrades', function(jobName)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    if not jobName or jobName == '' then return end
    MySQL.Async.fetchAll('SELECT id, job_name, grade, label, salary FROM job_grades WHERE job_name = @job', {
        ['@job'] = jobName
    }, function(rows)
        local grades = {}
        for _, r in ipairs(rows or {}) do
            table.insert(grades, { id = r.id, job_name = r.job_name, grade = r.grade, label = r.label, salary = r.salary })
        end
        TriggerClientEvent('client:receiveJobGrades', src, jobName, grades)
    end)
end)

RegisterNetEvent('Manny:updateGradeSalary')
AddEventHandler('Manny:updateGradeSalary', function(gradeId, newSalary)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    local id = tonumber(gradeId)
    local salary = tonumber(newSalary)
    if not id or not salary then return end
    MySQL.Async.execute('UPDATE job_grades SET salary = @salary WHERE id = @id', { ['@salary'] = salary, ['@id'] = id }, function(rows)
        if rows and rows > 0 then
            TriggerClientEvent('esx:showNotification', src, ('~g~Salaire mis à jour: %s$'):format(salary))
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Échec de mise à jour du salaire.')
        end
    end)
end)

RegisterNetEvent('Manny:renameJobGrade')
AddEventHandler('Manny:renameJobGrade', function(gradeId, newLabel)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    local id = tonumber(gradeId)
    local label = tostring(newLabel or '')
    if not id or label == '' then return end
    MySQL.Async.execute('UPDATE job_grades SET label = @label WHERE id = @id', { ['@label'] = label, ['@id'] = id }, function(rows)
        if rows and rows > 0 then
            TriggerClientEvent('esx:showNotification', src, ('~g~Grade renommé: ~w~%s'):format(label))
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Échec de renommage du grade.')
        end
    end)
end)

RegisterNetEvent('Manny:deleteJobGrade')
AddEventHandler('Manny:deleteJobGrade', function(gradeId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    local id = tonumber(gradeId)
    if not id then return end
    MySQL.Async.execute('DELETE FROM job_grades WHERE id = @id', { ['@id'] = id }, function(rows)
        if rows and rows > 0 then
            TriggerClientEvent('esx:showNotification', src, '~g~Grade supprimé.')
        else
            TriggerClientEvent('esx:showNotification', src, '~r~Échec de suppression du grade.')
        end
    end)
end)
RegisterNetEvent('Manny:setPlayerJob')
AddEventHandler('Manny:setPlayerJob', function(targetId, jobName, grade)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not isStaff(xPlayer) then return end
    local tId = tonumber(targetId)
    local g = tonumber(grade) or 0
    if not tId or not jobName or jobName == '' then return end
    local xTarget = ESX.GetPlayerFromId(tId)
    if not xTarget then
        TriggerClientEvent('esx:showNotification', src, '~r~Joueur hors ligne ou introuvable.')
        return
    end
    pcall(function()
        xTarget.setJob(jobName, g)
    end)
    TriggerClientEvent('esx:showNotification', src, ('~g~Job assigné: ~b~%s ~w~(grade %d)'):format(jobName, g))
    TriggerClientEvent('esx:showNotification', tId, ('~g~Votre job a été changé en ~b~%s ~w~(grade %d)'):format(jobName, g))
end)


RegisterNetEvent("client:triggerEarthquake")
AddEventHandler("client:triggerEarthquake", function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local duration = 10
    local intensity = 1.0

    Citizen.CreateThread(function()
        local endTime = GetGameTimer() + (duration * 1000)
        while GetGameTimer() < endTime do
            local offsetX = math.random(-100, 100) / 100.0 * intensity
            local offsetY = math.random(-100, 100) / 100.0 * intensity
            local offsetZ = math.random(-50, 50) / 100.0 * intensity

            SetEntityCoords(playerPed, playerCoords.x + offsetX, playerCoords.y + offsetY, playerCoords.z + offsetZ)
            ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", intensity)
            Citizen.Wait(50)
        end
        ClearPedTasksImmediately(playerPed)
    end)

    notify("~r~Séisme déclenché !")
end)


local function StartEarthquake(force, frequency, direction, seed)
	GlobalState.earthquake = { 
		force		or 1000.0, 
		frequency	or 3.0, 
		direction	or math.random(), 
		seed		or os.time() 
	}
end
exports("StartEarthquake", StartEarthquake)

local function StopEarthquake()
	GlobalState.earthquake = nil
end
exports("StopEarthquake", StopEarthquake)



RegisterCommand("eq", function(src, args, raw)
	if (GlobalState.earthquake) then
		StopEarthquake()
	else
		local force		= tonumber(args[1])
		local frequency	= tonumber(args[2])

		StartEarthquake(force, frequency, nil, nil)
	end
end, true)
