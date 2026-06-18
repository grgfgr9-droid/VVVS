lib.locale()

local ox_inventory = exports.ox_inventory

-- Event test "peut porter la clé"
RegisterServerEvent('sy_carkeys:KeyOnBuy', function(plate, model)
    local src = source
    if ox_inventory:CanCarryItem(src, Keys.ItemName, 1) then
        print(('[sy_carkeys] %s peut porter une clé pour %s (%s)'):format(src, plate, model))
    else
        print(('[sy_carkeys] %s ne peut PAS porter plus de clés.'):format(src))
    end
end)

RegisterServerEvent('sy_carkeys:RemoveKey')
AddEventHandler('sy_carkeys:RemoveKey', function(plate)
    local src = source

    local function norm(s)
        if not s then return nil end
        s = s:match('^%s*(.-)%s*$')
        return s and s:upper() or nil
    end

    local pNorm = norm(plate)
    print(('[sy_carkeys] RemoveKey: src=%s, raw=%s, norm=%s'):format(src, tostring(plate), tostring(pNorm)))

    -- 1) tentative directe avec metadata normalisée puis brute
    local ok = exports.ox_inventory:RemoveItem(src, 'carkeys', 1, { plate = pNorm })
    if not ok then
        ok = exports.ox_inventory:RemoveItem(src, 'carkeys', 1, { plate = plate })
    end

    -- 2) fallback: suppression par slot si la tentative directe échoue
    if not ok then
        local items = exports.ox_inventory:Search(src, 'slots', 'carkeys')
        if items then
            for _, item in pairs(items) do
                local meta = item.metadata or {}
                local mPlate = meta.plate or meta.Plate or meta.matricula or meta.Matricula
                if mPlate and norm(mPlate) == pNorm then
                    exports.ox_inventory:RemoveItem(src, 'carkeys', 1, item.metadata, item.slot)
                    ok = true
                    print(('[sy_carkeys] Removed by slot %s'):format(item.slot))
                    break
                end
            end
        end
    end

    print('[sy_carkeys] Remove result:', ok)
end)

-- Achat de clé
RegisterServerEvent('sy_carkeys:BuyKeys', function(plate, model)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not plate or not model then
        print(('[sy_carkeys] ERREUR: données manquantes lors de la tentative d’achat de clé. Src: %s'):format(src))
        return
    end

    if xPlayer.getMoney() >= Keys.CopyPrice then
        if ox_inventory:CanCarryItem(src, Keys.ItemName, 1) then
            -- Retirer l'argent
            ox_inventory:RemoveItem(src, 'money', Keys.CopyPrice)

            -- Ajouter la clé avec metadata sécurisé
            ox_inventory:AddItem(src, Keys.ItemName, 1, {
                label = "N°" .. plate,
                plate = plate,
                model = model,
                description = locale('key_description', plate, model)
            })

            TriggerClientEvent('sy_carkeys:Notification', src,
                locale('title'),
                locale('llavecomprada', model, Keys.CopyPrice),
                'success'
            )
        else
            TriggerClientEvent('sy_carkeys:Notification', src,
                locale('title'),
                locale('no_space_inventory'),
                'error'
            )
        end
    else
        TriggerClientEvent('sy_carkeys:Notification', src,
            locale('title'),
            locale('NoDinero'),
            'error'
        )
    end
end)


RegisterServerEvent('sy_carkeys:BuyKeys2', function(plate, model)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not plate or not model then
        print(('[sy_carkeys] ERREUR: données manquantes lors de la tentative d’achat de clé. Src: %s'):format(src))
        return
    end

        if ox_inventory:CanCarryItem(src, Keys.ItemName, 1) then
            -- Ajouter la clé avec metadata sécurisé
            ox_inventory:AddItem(src, Keys.ItemName, 1, {
                label = "N°" .. plate,
                plate = plate,
                model = model,
                description = locale('key_description', plate, model)
            })

            TriggerClientEvent('sy_carkeys:Notification', src,
                locale('title'),
                locale('llavecomprada', model),
                'success'
            )
        else
            TriggerClientEvent('sy_carkeys:Notification', src,
                locale('title'),
                locale('no_space_inventory'),
                'error'
            )
        end
        TriggerClientEvent('sy_carkeys:Notification', src,
            locale('title'),
            locale('NoDinero'),
            'error'
        )
end)
-- Récupération des véhicules du joueur
lib.callback.register('sy_carkeys:getVehicles', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.getIdentifier()
    local vehicles = {}

    local results = MySQL.Sync.fetchAll([[
        SELECT plate, vehicle FROM owned_vehicles WHERE owner = @identifier
    ]], {
        ['@identifier'] = identifier,
    })

    if results and #results > 0 then
        for _, result in ipairs(results) do
            local veh = json.decode(result.vehicle or "{}")
            vehicles[#vehicles + 1] = {
                plate = result.plate,
                vehicle = veh
            }
        end
    end

    return vehicles
end)

lib.callback.register('sy_carkeys:isOwnedPlate', function(source, plate)
    if not plate or plate == '' then return false end
    local results = MySQL.Sync.fetchAll([[SELECT plate FROM owned_vehicles WHERE REPLACE(UPPER(plate), ' ', '') = @plate LIMIT 1]], { ['@plate'] = plate })
    if results and #results > 0 then
        return true
    end
    return false
end)

RegisterServerEvent('sy_carkeys:EngineLock', function(netId)
    if not netId then return end
    TriggerClientEvent('sy_carkeys:EngineLock', -1, netId)
end)

RegisterServerEvent('sy_carkeys:EngineUnlock', function(netId)
    if not netId then return end
    TriggerClientEvent('sy_carkeys:EngineUnlock', -1, netId)
end)