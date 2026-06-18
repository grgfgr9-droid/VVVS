ESX = exports['es_extended']:getSharedObject()

local DoorbellCooldown = {}
local InteriorVehicles = {}
local PropertyOccupants = {}
local PlayerCurrentProperty = {}

RegisterNetEvent('sn_Property:createProperty')
AddEventHandler('sn_Property:createProperty', function(name, type, price, posX, posY, posZ, exitX, exitY, exitZ, isGarage, garageSlots, garageEntryX, garageEntryY, garageEntryZ, garageEntryH, garageInteriorX, garageInteriorY, garageInteriorZ, garageInteriorH)
    local src = source
    -- Valeurs par défaut si non fournis
    isGarage = (isGarage and 1 or 0)
    garageSlots = (garageSlots and tonumber(garageSlots) or 0)
    garageEntryX = garageEntryX or posX
    garageEntryY = garageEntryY or posY
    garageEntryZ = garageEntryZ or posZ
    garageEntryH = garageEntryH or 0.0

    MySQL.Async.execute('INSERT INTO ex_Properties (name, type, price, posX, posY, posZ, owned, owner, sellerName, exitX, exitY, exitZ, state, isGarage, garageSlots, garageEntryX, garageEntryY, garageEntryZ, garageEntryH, garageInteriorX, garageInteriorY, garageInteriorZ, garageInteriorH) VALUES (@name, @type, @price, @posX, @posY, @posZ, 0, NULL, NULL, @exitX, @exitY, @exitZ, 0, @isGarage, @garageSlots, @gex, @gey, @gez, @geh, @gix, @giy, @giz, @gih)', {
        ['@name'] = name,
        ['@type'] = type,
        ['@price'] = price,
        ['@posX'] = posX,
        ['@posY'] = posY,
        ['@posZ'] = posZ,
        ['@exitX'] = exitX,
        ['@exitY'] = exitY,
        ['@exitZ'] = exitZ,
        ['@isGarage'] = isGarage,
        ['@garageSlots'] = garageSlots,
        ['@gex'] = garageEntryX,
        ['@gey'] = garageEntryY,
        ['@gez'] = garageEntryZ,
        ['@geh'] = garageEntryH,
        ['@gix'] = garageInteriorX,
        ['@giy'] = garageInteriorY,
        ['@giz'] = garageInteriorZ,
        ['@gih'] = garageInteriorH
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "Propriété ajoutée avec succès")
            SyncProperties()
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de l'ajout de la propriété")
        end
    end)
end)



---perquissuioner
RegisterNetEvent('ks:immo:markPropertyRaided')
AddEventHandler('ks:immo:markPropertyRaided', function(propertyId)
    for _, property in ipairs(properties) do
        if property.id == propertyId then
            property.raided = true

            TriggerClientEvent('ks:immo:updatePropertyState', -1, property.id, true)
            break
        end
    end
end)

RegisterNetEvent('sn_Property:enterProperty')
AddEventHandler('sn_Property:enterProperty', function(propertyId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    MySQL.Async.fetchAll('SELECT exitX, exitY, exitZ, state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(result)
        if result[1] then
            SetPlayerRoutingBucket(src, propertyId)
            TriggerClientEvent('sn_Property:setRoutingBucket', src, {x = result[1].exitX, y = result[1].exitY, z = result[1].exitZ})
        end
    end)
    if xPlayer then
        MySQL.Async.execute('UPDATE users SET current_property_id = @propertyId WHERE identifier = @identifier', {
            ['@propertyId'] = propertyId,
            ['@identifier'] = xPlayer.identifier
        })
    end
    
end)

RegisterNetEvent('sn_Property:enterGarage')
AddEventHandler('sn_Property:enterGarage', function(propertyId, coords)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(result)
        SetPlayerRoutingBucket(src, propertyId)
        if coords then
            TriggerClientEvent('sn_Property:setRoutingBucket', src, {x = coords.x, y = coords.y, z = coords.z})
        end
    end)
    if xPlayer then
        MySQL.Async.execute('UPDATE users SET current_property_id = @propertyId WHERE identifier = @identifier', {
            ['@propertyId'] = propertyId,
            ['@identifier'] = xPlayer.identifier
        })
    end
end)


RegisterNetEvent('sn_Property:assignProperty')
AddEventHandler('sn_Property:assignProperty', function(propertyId, value)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local owner

    if type(value) == "string" then
        owner = value
    elseif type(value) == "number" then
        local targetPlayer = ESX.GetPlayerFromId(value)
        if targetPlayer then
            owner = targetPlayer.identifier
        else
            TriggerClientEvent('esx:showNotification', src, "ID de joueur invalide")
            return
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Valeur invalide")
        return
    end

    MySQL.Async.execute('UPDATE ex_Properties SET owned = @owned, owner = @owner, sellerName = @sellerName WHERE id = @id', {
        ['@owned'] = 1,
        ['@owner'] = owner,
        ['@sellerName'] = xPlayer.identifier,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "Propriété vendue avec succès.")
            SyncProperties()
            MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
                ['@id'] = propertyId
            }, function(result)
                if result[1] then
                    local ResultOwner = result[1].owner
                    if string.sub(ResultOwner, 1, 4) == "char" then 
                        local xPlayerOwner = ESX.GetPlayerFromIdentifier(ResultOwner) 
                        result[1].owner = xPlayerOwner.getName()
                    end
                    TriggerClientEvent('sn_Property:updateProperty', -1, result[1])
                    SyncProperties()
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la mise à jour du propriétaire de la propriété")
        end
    end)
end)

RegisterNetEvent('sn_Property:deleteProperty')
AddEventHandler('sn_Property:deleteProperty', function(propertyId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    if xPlayer.getGroup() ~= Config.AdminGroup then
        TriggerClientEvent('esx:showNotification', src, "Accès refusé")
        return
    end
    MySQL.Async.execute('DELETE FROM ex_PropertyVehicles WHERE property_id = @id', {
        ['@id'] = propertyId
    }, function()
        MySQL.Async.execute('UPDATE users SET current_property_id = NULL WHERE current_property_id = @id', {
            ['@id'] = propertyId
        }, function()
            MySQL.Async.execute('DELETE FROM ex_Properties WHERE id = @id', {
                ['@id'] = propertyId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    TriggerClientEvent('esx:showNotification', src, 'Propriété supprimée')
                    SyncProperties()
                else
                    TriggerClientEvent('esx:showNotification', src, 'Suppression échouée')
                end
            end)
        end)
    end)
end)

RegisterNetEvent('sn_Property:LocateProperty')
AddEventHandler('sn_Property:LocateProperty', function(propertyId, value)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local owner

    if type(value) == "string" then
        owner = value
    elseif type(value) == "number" then
        local targetPlayer = ESX.GetPlayerFromId(value)
        if targetPlayer then
            owner = targetPlayer.identifier
        else
            TriggerClientEvent('esx:showNotification', src, "ID de joueur invalide")
            return
        end
    else
        TriggerClientEvent('esx:showNotification', src, "Valeur invalide")
        return
    end

    MySQL.Async.execute('UPDATE ex_Properties SET owned = @owned, owner = @owner, sellerName = @sellerName WHERE id = @id', {
        ['@owned'] = 0,
        ['@owner'] = owner,
        ['@sellerName'] = xPlayer.identifier,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "Location entammée avec succès.")
            SyncProperties()
            MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
                ['@id'] = propertyId
            }, function(result)
                if result[1] then
                    local ResultOwner = result[1].owner
                    if string.sub(ResultOwner, 1, 4) == "char" then 
                        local xPlayerOwner = ESX.GetPlayerFromIdentifier(ResultOwner) 
                        result[1].owner = xPlayerOwner.getName()
                    end
                    TriggerClientEvent('sn_Property:updateProperty', -1, result[1])
                    SyncProperties()
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la mise à jour du propriétaire de la propriété")
        end
    end)
end)

RegisterNetEvent('sn_Property:exitProperty')
AddEventHandler('sn_Property:exitProperty', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer then
        MySQL.Async.execute('UPDATE users SET current_property_id = NULL WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        })
    end
    SetPlayerRoutingBucket(src, 0)
    TriggerClientEvent('sn_Property:setRoutingBucket', src, nil)
    local pid = PlayerCurrentProperty[src]
    PlayerCurrentProperty[src] = nil
    if pid and PropertyOccupants[pid] then
        PropertyOccupants[pid][src] = nil
        local hasAny = false
        for _ in pairs(PropertyOccupants[pid]) do hasAny = true break end
        if not hasAny then
            PropertyOccupants[pid] = nil
            if InteriorVehicles[pid] then
                for plate, netId in pairs(InteriorVehicles[pid]) do
                    if netId and netId ~= 0 then
                        local ent = NetworkGetEntityFromNetworkId(netId)
                        if ent and ent ~= 0 and DoesEntityExist(ent) then
                            DeleteEntity(ent)
                        end
                    end
                end
                InteriorVehicles[pid] = {}
            end
            local allVeh = GetAllVehicles()
            if type(allVeh) == 'table' then
                for _, veh in ipairs(allVeh) do
                    if veh and DoesEntityExist(veh) then
                        if GetEntityRoutingBucket(veh) == pid then
                            DeleteEntity(veh)
                        end
                    end
                end
            end
        end
    end
end)

RegisterNetEvent('sn_Property:ToggleProperty')
AddEventHandler('sn_Property:ToggleProperty', function(propertyId)
    local src = source
    MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(result)
        if result[1] then
            local newState = result[1].state == "0" and "1" or "0"
            MySQL.Async.execute('UPDATE ex_Properties SET state = @state WHERE id = @id', {
                ['@state'] = newState,
                ['@id'] = propertyId
            }, function(rowsChanged)
                if rowsChanged > 0 then
                    local message = newState == "1" and "Propriété ouverte" or "Propriété fermée"
                    SyncProperties()
                    TriggerClientEvent('sn_Property:updateCurrentProperty', -1, {id = propertyId, state = newState})
                else
                    TriggerClientEvent('esx:showNotification', src, "Erreur lors de la mise à jour de la propriété")
                end
            end)
        else
            TriggerClientEvent('esx:showNotification', src, "Propriété non trouvée")
        end
    end)
end)

RegisterNetEvent('sn_Property:UpdateCoords')
AddEventHandler('sn_Property:UpdateCoords', function(propertyId, posX, posY, posZ)
    local src = source
    MySQL.Async.execute('UPDATE ex_Properties SET posX = @posX, posY = @posY, posZ = @posZ WHERE id = @id', {
        ['@posX'] = posX,
        ['@posY'] = posY,
        ['@posZ'] = posZ,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "Coordonnées de la propriété mises à jour")
            SyncProperties()
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la mise à jour des coordonnées de la propriété")
        end
    end)
end)

RegisterNetEvent('sn_Property:givePropertyKey')
AddEventHandler('sn_Property:givePropertyKey', function(propertyid)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    exports.ox_inventory:AddItem(source, 'clef_maison', 1, 'property-' .. propertyid)
end)

RegisterNetEvent('sn_Property:createStash')
AddEventHandler('sn_Property:createStash', function(propertyid)
    exports.ox_inventory:RegisterStash('property-' .. propertyid, 'Coffre de propriété (ID: ' .. propertyid .. ')', Config.SlotsValue, Config.WeightValue, false)
end)

RegisterNetEvent('sn_Property:SetPropertyState')
AddEventHandler('sn_Property:SetPropertyState', function(propertyId, state)
    local src = source
    local newState = tostring(state) == "1" and "1" or "0"
    MySQL.Async.execute('UPDATE ex_Properties SET state = @state WHERE id = @id', {
        ['@state'] = newState,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            SyncProperties()
            TriggerClientEvent('sn_Property:updateCurrentProperty', -1, {id = propertyId, state = newState})
        else
            TriggerClientEvent('esx:showNotification', src, "Erreur lors de la mise à jour de la propriété")
        end
    end)
end)

RegisterNetEvent('sn_Property:requestProperties')
AddEventHandler('sn_Property:requestProperties', function()
    local src = source
    MySQL.Async.fetchAll('SELECT * FROM ex_Properties', {}, function(properties)
        if properties then
            TriggerClientEvent('sn_Property:refreshProperties', src, properties)
        else
            TriggerClientEvent('esx:showNotification', src, "Aucune propriété trouvée")
        end
    end)
end)

RegisterNetEvent('sn_Property:requestMyProperties')
AddEventHandler('sn_Property:requestMyProperties', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    MySQL.Async.fetchAll('SELECT id, name, posX, posY, posZ FROM ex_Properties WHERE owner = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(rows)
        TriggerClientEvent('sn_Property:myProperties', src, rows or {})
    end)
end)

function SyncProperties()
    MySQL.Async.fetchAll('SELECT * FROM ex_Properties', {}, function(properties)
        local propertiesCount = #properties
        local processedCount = 0

        for i, property in ipairs(properties) do
            if property.owner and string.sub(property.owner, 1, 4) == "char" then
                MySQL.Async.fetchAll('SELECT firstname, lastname FROM users WHERE identifier = @identifier', {
                    ['@identifier'] = property.owner
                }, function(userResult)
                    if userResult[1] then
                        property.owner = userResult[1].firstname .. " " .. userResult[1].lastname
                    end
                    processedCount = processedCount + 1
                    if processedCount == propertiesCount then
                        TriggerClientEvent('sn_Property:syncProperties', -1, properties)
                    end
                end)
            else
                processedCount = processedCount + 1
                if processedCount == propertiesCount then
                    TriggerClientEvent('sn_Property:syncProperties', -1, properties)
                end
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        SyncProperties()
    end
end)

RegisterCommand('checkbucket', function(source, args, rawCommand)
    TriggerClientEvent('esx:showNotification', source, "Vous êtes dans le bucket: " .. GetPlayerRoutingBucket(source))
end, false)

RegisterCommand('resetbucket', function(source, args, rawCommand)
    SetPlayerRoutingBucket(source, 0)
    TriggerClientEvent('esx:showNotification', source, "Vous êtes dans le bucket: " .. GetPlayerRoutingBucket(source))

end, false)

RegisterCommand('bypassImmo', function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getGroup() ~= Config.AdminGroup then
        return
    end
    TriggerClientEvent('sn_Property:toggleBypass', source)
end, false)

 
local function RotateOffset(h, dx, dy)
    local r = math.rad(h or 0.0)
    local cx = math.cos(r)
    local sx = math.sin(r)
    return dx * cx - dy * sx, dx * sx + dy * cx
end
local function ComputePositionsFromLayout(base, layout, count)
    local positions = {}
    for i=1, count do
        local g = layout[i]
        if g then
            if g.abs then
                positions[i] = { x = g.x, y = g.y, z = g.z, h = g.h or (base.h or 0.0) }
            else
                local dx = g.dx ~= nil and g.dx or (g.x or 0.0)
                local dy = g.dy ~= nil and g.dy or (g.y or 0.0)
                local dz = g.dz ~= nil and g.dz or (g.z or 0.0)
                local rx, ry = RotateOffset(base.h or 0.0, dx, dy)
                positions[i] = { x = base.x + rx, y = base.y + ry, z = base.z + dz, h = (base.h or 0.0) + (g.h or 0.0) }
            end
        end
    end
    return positions
end

RegisterNetEvent('sn_Property:ringDoor')
AddEventHandler('sn_Property:ringDoor', function(propertyId)
    local src = source
    local now = os.time()
    DoorbellCooldown[src] = DoorbellCooldown[src] or 0
    if now - DoorbellCooldown[src] < 8 then
        TriggerClientEvent('esx:showNotification', src, '~y~Veuillez patienter avant de sonner à nouveau')
        return
    end
    DoorbellCooldown[src] = now

    MySQL.Async.fetchAll('SELECT id, name, exitX, exitY, exitZ, state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(prop)
        if not prop or #prop == 0 then
            TriggerClientEvent('esx:showNotification', src, '~r~Propriété introuvable')
            return
        end
        local p = prop[1]
        local occupants = {}
        for _, playerId in ipairs(ESX.GetPlayers()) do
            if GetPlayerRoutingBucket(playerId) == propertyId then
                local hasKey = (exports.ox_inventory and exports.ox_inventory.Search) and (exports.ox_inventory:Search(playerId, 'count', 'clef_maison', 'property-' .. propertyId) or 0) > 0
                if hasKey or ESX.GetPlayerFromId(playerId).getGroup() == Config.AdminGroup then
                    table.insert(occupants, playerId)
                end
            end
        end
        if #occupants == 0 then
            TriggerClientEvent('esx:showNotification', src, '~r~Personne pour vous répondre')
            return
        end
        for _, occ in ipairs(occupants) do
            TriggerClientEvent('sn_Property:doorbellPrompt', occ, propertyId, src, p.name)
        end
    end)
end)

RegisterNetEvent('sn_Property:doorbellResponse')
AddEventHandler('sn_Property:doorbellResponse', function(propertyId, ringerId, accepted)
    local src = source
    if accepted then
        MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
            ['@id'] = propertyId
        }, function(prop)
            if not prop or #prop == 0 then return end
            local pr = prop[1]
            local coords = { x = pr.exitX or 0.0, y = pr.exitY or 0.0, z = pr.exitZ or 0.0 }
            SetPlayerRoutingBucket(ringerId, propertyId)
            TriggerClientEvent('sn_Property:setRoutingBucket', ringerId, coords)
            TriggerClientEvent('sn_Property:updateCurrentPropertyRelog', ringerId, pr)
            local xPlayer = ESX.GetPlayerFromId(ringerId)
            if xPlayer then
                MySQL.Async.execute('UPDATE users SET current_property_id = @propertyId WHERE identifier = @identifier', {
                    ['@propertyId'] = propertyId,
                    ['@identifier'] = xPlayer.identifier
                })
            end
            TriggerClientEvent('esx:showNotification', ringerId, '~g~On vous a fait entrer')
            TriggerClientEvent('esx:showNotification', src, '~g~Vous avez fait entrer un visiteur')
        end)
    else
        TriggerClientEvent('esx:showNotification', ringerId, '~r~Personne pour vous répondre')
        TriggerClientEvent('esx:showNotification', src, '~y~Vous avez refusé la demande')
    end
end)

RegisterNetEvent('sn_Property:spawnInteriorVehicles')
AddEventHandler('sn_Property:spawnInteriorVehicles', function(propertyId, base)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    if InteriorVehicles[propertyId] then
        for plate, netId in pairs(InteriorVehicles[propertyId]) do
            if netId and netId ~= 0 then
                local ent = NetworkGetEntityFromNetworkId(netId)
                if ent and ent ~= 0 and DoesEntityExist(ent) then
                    DeleteEntity(ent)
                end
            end
        end
        InteriorVehicles[propertyId] = {}
    end
    MySQL.Async.fetchAll('SELECT garageSlots, garageGrid6 FROM ex_Properties WHERE id = @id', { ['@id'] = propertyId }, function(propRows)
        local garageSlots = tonumber(propRows and propRows[1] and propRows[1].garageSlots or 0) or 0
        MySQL.Async.fetchAll('SELECT plate, vehicle FROM ex_PropertyVehicles WHERE property_id = @pid AND stored = 1', { ['@pid'] = propertyId }, function(rows)
            if not rows or #rows == 0 then return end
            InteriorVehicles[propertyId] = InteriorVehicles[propertyId] or {}
            local positions = nil
            if Config and Config.GarageLayouts and Config.GarageLayouts[garageSlots] then
                positions = ComputePositionsFromLayout(base, Config.GarageLayouts[garageSlots], #rows)
            elseif garageSlots == 6 and propRows and propRows[1] and propRows[1].garageGrid6 then
                local ok, grid = pcall(function() return json.decode(propRows[1].garageGrid6) end)
                if ok and type(grid) == 'table' then
                    positions = {}
                    for i=1, #rows do
                        local g = grid[i]
                        if g and g.x and g.y and g.z then
                            positions[i] = { x = g.x, y = g.y, z = g.z, h = g.h or (base.h or 0.0) }
                        end
                    end
                end
            end
            if not positions then
                positions = ComputePositionsFromLayout(base, Config.GarageLayouts[6] or {}, #rows)
            end
            for i=1, #rows do
                local v = rows[i]
                local pos = positions[i]
                if pos then
                    local props = nil
                    local ok, parsed = pcall(function() return json.decode(v.vehicle) end)
                    if ok then props = parsed end
                    local modelHash = props and props.model or nil
                    if type(modelHash) == 'string' then modelHash = GetHashKey(modelHash) end
                    if modelHash then
                        local ent = CreateVehicle(modelHash, pos.x, pos.y, pos.z, pos.h or 0.0, true, true)
                        if ent ~= 0 and DoesEntityExist(ent) then
                            SetEntityRoutingBucket(ent, propertyId)
                            FreezeEntityPosition(ent, true)
                            SetVehicleDoorsLocked(ent, 0)
                            SetVehicleOnGroundProperly(ent)
                            local netId = NetworkGetNetworkIdFromEntity(ent)
                            if netId and netId ~= 0 then
                                InteriorVehicles[propertyId][v.plate] = netId
                                TriggerClientEvent('sn_Property:setInteriorVehicleProps', src, netId, v.vehicle, v.plate)
                            end
                        end
                    end
                end
            end
        end)
    end)
end)


AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    Citizen.Wait(1000) -- Petit délai pour éviter les conflits au chargement
    local players = ESX.GetPlayers() -- Récupère tous les joueurs connectés
    for _, playerId in ipairs(players) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer then
            MySQL.Async.fetchAll('SELECT current_property_id FROM users WHERE identifier = @identifier', {
                ['@identifier'] = xPlayer.identifier
            }, function(result)
                if result and #result > 0 and result[1].current_property_id then
                    local propertyId = result[1].current_property_id
                    MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
                        ['@id'] = propertyId
                    }, function(property)
                        if property and #property > 0 then
                            TriggerClientEvent('sn_Property:updateCurrentPropertyRelog', playerId, property[1])
                            SetPlayerRoutingBucket(playerId, propertyId)
                        end
                    end)
                end
            end)
        end
    end
end)


AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        Citizen.Wait(1000) 

        -- Migration automatique des colonnes garage si elles n'existent pas
        -- Utilise IF NOT EXISTS (MySQL 8) pour éviter les erreurs si déjà présentes
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS isGarage TINYINT(1) NOT NULL DEFAULT 0]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageSlots INT NOT NULL DEFAULT 0]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageEntryX DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageEntryY DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageEntryZ DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageEntryH DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorX DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorY DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorZ DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorH DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorExitX DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorExitY DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorExitZ DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageInteriorExitH DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageVehicleSpawnX DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageVehicleSpawnY DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageVehicleSpawnZ DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageVehicleSpawnH DOUBLE NULL]], {}, function() end)
        MySQL.Async.execute([[ALTER TABLE ex_Properties ADD COLUMN IF NOT EXISTS garageGrid6 TEXT NULL]], {}, function() end)

        MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS ex_PropertyVehicles (
            id INT AUTO_INCREMENT PRIMARY KEY,
            property_id INT NOT NULL,
            owner VARCHAR(64) NOT NULL,
            plate VARCHAR(32) NOT NULL,
            vehicle LONGTEXT NOT NULL,
            slot INT DEFAULT 0,
            stored TINYINT(1) NOT NULL DEFAULT 1,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            INDEX idx_property_owner (property_id, owner),
            UNIQUE KEY uniq_plate_property (plate, property_id)
        )]], {}, function() end)

        local players = ESX.GetPlayers()
        for _, playerId in ipairs(players) do
            local xPlayer = ESX.GetPlayerFromId(playerId)
            if xPlayer then
                MySQL.Async.fetchAll('SELECT current_property_id FROM users WHERE identifier = @identifier', {
                    ['@identifier'] = xPlayer.identifier
                }, function(result)
                    if result and #result > 0 and result[1].current_property_id then
                        local propertyId = result[1].current_property_id
                        MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
                            ['@id'] = propertyId
                        }, function(property)
                            if property and #property > 0 then
                                TriggerClientEvent('sn_Property:updateCurrentPropertyRelog', playerId, property[1])
                            end
                        end)
                    end
                end)
            end
        end
    end
end)

RegisterNetEvent('sn_Property:updateGarageGrid6')
AddEventHandler('sn_Property:updateGarageGrid6', function(propertyId, gridJson)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    MySQL.Async.execute('UPDATE ex_Properties SET garageGrid6 = @grid WHERE id = @id', {
        ['@grid'] = gridJson,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Positions du garage mises à jour')
            SyncProperties()
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur mise à jour des positions')
        end
    end)
end)

RegisterNetEvent('sn_Property:storeVehicleInGarage')
AddEventHandler('sn_Property:storeVehicleInGarage', function(propertyId, vehicleProps, plate, base, occupants)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT garageSlots, isGarage, garageEntryX, garageInteriorX FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(prop)
        if not prop or #prop == 0 then
            TriggerClientEvent('esx:showNotification', src, 'Propriété introuvable')
            TriggerClientEvent('sn_Property:garageStoreFailed', src, 'not_found')
            return
        end

        local slots = tonumber(prop[1].garageSlots) or 0
        local isGarage = tostring(prop[1].isGarage) == '1'
        if (not isGarage or slots <= 0) then
            local hasCoords = (prop[1].garageEntryX ~= nil) or (prop[1].garageInteriorX ~= nil)
            if hasCoords then
                isGarage = true
                if slots <= 0 then slots = 2 end
                MySQL.Async.execute('UPDATE ex_Properties SET isGarage = @isGarage, garageSlots = @slots WHERE id = @id', {
                    ['@isGarage'] = 1,
                    ['@slots'] = slots,
                    ['@id'] = propertyId
                })
            else
                TriggerClientEvent('esx:showNotification', src, 'Cette propriété n’a pas de garage')
                TriggerClientEvent('sn_Property:garageStoreFailed', src, 'no_garage')
                return
            end
        end

        MySQL.Async.fetchAll('SELECT COUNT(*) as cnt FROM ex_PropertyVehicles WHERE property_id = @pid AND stored = 1', {
            ['@pid'] = propertyId
        }, function(countRes)
            local cnt = (countRes and countRes[1] and tonumber(countRes[1].cnt)) or 0
            if cnt >= slots then
                TriggerClientEvent('esx:showNotification', src, 'Garage plein')
                TriggerClientEvent('sn_Property:garageStoreFailed', src, 'full')
                return
            end

            local vehicleJson = json.encode(vehicleProps)
            MySQL.Async.execute('INSERT INTO ex_PropertyVehicles (property_id, owner, plate, vehicle, slot, stored) VALUES (@pid, @owner, @plate, @veh, 0, 1) ON DUPLICATE KEY UPDATE owner = @owner, vehicle = @veh, stored = 1', {
                ['@pid'] = propertyId,
                ['@owner'] = xPlayer.identifier,
                ['@plate'] = plate,
                ['@veh'] = vehicleJson
            }, function(rows)
                TriggerClientEvent('sn_Property:vehicleStored', src, plate)
                if type(occupants) == 'table' and base then
                    for _, o in ipairs(occupants) do
                        if o and o.id then
                            SetPlayerRoutingBucket(o.id, propertyId)
                            local outside = { x = prop[1].garageEntryX or prop[1].posX, y = prop[1].garageEntryY or prop[1].posY, z = prop[1].garageEntryZ or prop[1].posZ }
                            TriggerClientEvent('sn_Property:syncEnterGarage', o.id, propertyId, { x = base.x, y = base.y, z = base.z, h = base.h or 0.0 }, outside)
                            MySQL.Async.execute('UPDATE users SET current_property_id = @propertyId WHERE identifier = @identifier', {
                                ['@propertyId'] = propertyId,
                                ['@identifier'] = ESX.GetPlayerFromId(o.id).identifier
                            })
                        end
                    end
                end
            end)
        end)
    end)
end)

RegisterNetEvent('sn_Property:listStoredVehicles')
AddEventHandler('sn_Property:listStoredVehicles', function(propertyId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(prop)
        local open = prop and prop[1] and tostring(prop[1].state) == '1'
        local hasKey = (exports.ox_inventory and exports.ox_inventory.Search) and (exports.ox_inventory:Search(src, 'count', 'clef_maison', 'property-' .. propertyId) or 0) > 0
        if not open and not hasKey then
            TriggerClientEvent('esx:showNotification', src, 'Accès garage refusé')
            TriggerClientEvent('sn_Property:garageStoreFailed', src, 'no_access')
            return
        end
        MySQL.Async.fetchAll('SELECT id, plate, vehicle, owner FROM ex_PropertyVehicles WHERE property_id = @pid AND stored = 1', {
            ['@pid'] = propertyId
        }, function(rows)
            TriggerClientEvent('sn_Property:storedVehicles', src, rows)
        end)
    end)
end)

RegisterNetEvent('sn_Property:takeOutVehicleById')
AddEventHandler('sn_Property:takeOutVehicleById', function(propertyId, vehicleId, spawnPoint)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(prop)
        local open = prop and prop[1] and tostring(prop[1].state) == '1'
        local hasKey = (exports.ox_inventory and exports.ox_inventory.Search) and (exports.ox_inventory:Search(src, 'count', 'clef_maison', 'property-' .. propertyId) or 0) > 0
        local insideBucket = (GetPlayerRoutingBucket(src) == propertyId)
        if not open and not hasKey and not insideBucket then
            TriggerClientEvent('esx:showNotification', src, 'Accès garage refusé')
            return
        end

        MySQL.Async.fetchAll('SELECT vehicle, plate FROM ex_PropertyVehicles WHERE id = @vid AND property_id = @pid AND stored = 1', {
            ['@vid'] = vehicleId,
            ['@pid'] = propertyId
        }, function(rows)
            if not rows or #rows == 0 then
                TriggerClientEvent('esx:showNotification', src, 'Véhicule introuvable')
                return
            end
            local veh = rows[1].vehicle
            local outside = { x = spawnPoint.x, y = spawnPoint.y, z = spawnPoint.z, h = (spawnPoint.w or 0.0) }
            TriggerClientEvent('sn_Property:spawnVehicleFromGarage', src, veh, outside, -1, {}, propertyId)
            MySQL.Async.execute('UPDATE ex_PropertyVehicles SET stored = 0 WHERE id = @vid', { ['@vid'] = vehicleId })
        end)
    end)
end)

RegisterNetEvent('sn_Property:retrieveVehicleFromGarage')
AddEventHandler('sn_Property:retrieveVehicleFromGarage', function(propertyId, plate, occupants, netId, onlyUpdate)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    local searchPlate = plate
    if netId and InteriorVehicles[propertyId] then
        for p, nid in pairs(InteriorVehicles[propertyId]) do
            if nid == netId then
                searchPlate = p
                break
            end
        end
    end

    if onlyUpdate then
        if InteriorVehicles[propertyId] then
            if searchPlate and InteriorVehicles[propertyId][searchPlate] then
                local nid = InteriorVehicles[propertyId][searchPlate]
                InteriorVehicles[propertyId][searchPlate] = nil
                if nid and nid ~= 0 then
                    local ent = NetworkGetEntityFromNetworkId(nid)
                    if ent and ent ~= 0 and DoesEntityExist(ent) then
                        DeleteEntity(ent)
                    end
                end
            elseif netId then
                for p, nid in pairs(InteriorVehicles[propertyId]) do
                    if nid == netId then
                        InteriorVehicles[propertyId][p] = nil
                        local ent = NetworkGetEntityFromNetworkId(nid)
                        if ent and ent ~= 0 and DoesEntityExist(ent) then
                            DeleteEntity(ent)
                        end
                        break
                    end
                end
            end
        end
        if searchPlate and searchPlate ~= '' then
            MySQL.Async.execute('UPDATE ex_PropertyVehicles SET stored = 0 WHERE property_id = @pid AND plate = @plate', {
                ['@pid'] = propertyId,
                ['@plate'] = searchPlate
            })
        end
        return
    end

    MySQL.Async.fetchAll('SELECT vehicle FROM ex_PropertyVehicles WHERE property_id = @pid AND TRIM(plate) = TRIM(@plate) AND stored = 1', {
        ['@pid'] = propertyId,
        ['@plate'] = searchPlate
    }, function(rows)
        if not rows or #rows == 0 then
                    MySQL.Async.fetchAll('SELECT vehicle FROM ex_PropertyVehicles WHERE property_id = @pid AND TRIM(plate) = TRIM(@plate) AND stored = 0', {
                        ['@pid'] = propertyId,
                        ['@plate'] = searchPlate
                    }, function(fallbackRows)
                        if not fallbackRows or #fallbackRows == 0 then
                            if netId then
                                local ent = NetworkGetEntityFromNetworkId(netId)
                                if ent and ent ~= 0 and DoesEntityExist(ent) then
                                    MySQL.Async.fetchAll('SELECT posX, posY, posZ, garageEntryX, garageEntryY, garageEntryZ, garageEntryH, garageVehicleSpawnX, garageVehicleSpawnY, garageVehicleSpawnZ, garageVehicleSpawnH FROM ex_Properties WHERE id = @id', {
                                        ['@id'] = propertyId
                                    }, function(prop)
                                        local outside = { x = 0.0, y = 0.0, z = 0.0, h = 0.0 }
                                        if prop and #prop > 0 then
                                            if prop[1].garageVehicleSpawnX and prop[1].garageVehicleSpawnY and prop[1].garageVehicleSpawnZ then
                                                outside.x = prop[1].garageVehicleSpawnX
                                                outside.y = prop[1].garageVehicleSpawnY
                                                outside.z = prop[1].garageVehicleSpawnZ
                                                outside.h = prop[1].garageVehicleSpawnH or 0.0
                                            elseif prop[1].garageEntryX and prop[1].garageEntryY and prop[1].garageEntryZ then
                                                outside.x = prop[1].garageEntryX
                                                outside.y = prop[1].garageEntryY
                                                outside.z = prop[1].garageEntryZ
                                                outside.h = prop[1].garageEntryH or 0.0
                                            else
                                                outside.x = prop[1].posX or 0.0
                                                outside.y = prop[1].posY or 0.0
                                                outside.z = prop[1].posZ or 0.0
                                                outside.h = 0.0
                                            end
                                        end
                                        if InteriorVehicles[propertyId] then
                                            if searchPlate and InteriorVehicles[propertyId][searchPlate] then
                                                InteriorVehicles[propertyId][searchPlate] = nil
                                            else
                                                for p, nid in pairs(InteriorVehicles[propertyId]) do
                                                    if nid == netId then
                                                        InteriorVehicles[propertyId][p] = nil
                                                        break
                                                    end
                                                end
                                            end
                                        end
                                        MySQL.Async.execute('UPDATE ex_PropertyVehicles SET stored = 0 WHERE property_id = @pid AND plate = @plate', {
                                            ['@pid'] = propertyId,
                                            ['@plate'] = searchPlate
                                        })
                                        SetEntityRoutingBucket(ent, 0)
                                        SetEntityCoords(ent, outside.x, outside.y, outside.z, false, false, false, true)
                                        TriggerClientEvent('sn_Property:warpToVehicle', src, netId, outside, -1)
                                        TriggerEvent('sn_Property:warpPassengersToVehicle', propertyId, netId, outside, occupants or {})
                                    end)
                                    return
                                end
                            end
                    TriggerClientEvent('esx:showNotification', src, 'Véhicule introuvable')
                    MySQL.Async.fetchAll('SELECT id, plate, vehicle, owner FROM ex_PropertyVehicles WHERE property_id = @pid AND stored = 1', {
                        ['@pid'] = propertyId
                    }, function(listRows)
                        TriggerClientEvent('sn_Property:storedVehicles', src, listRows or {})
                    end)
                    return
                end
                rows = fallbackRows
            end)
            if not rows or #rows == 0 then return end
        end
        MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
            ['@id'] = propertyId
        }, function(prop)
            local open = prop and prop[1] and tostring(prop[1].state) == '1'
            local hasKey = (exports.ox_inventory and exports.ox_inventory.Search) and (exports.ox_inventory:Search(src, 'count', 'clef_maison', 'property-' .. propertyId) or 0) > 0
            local insideBucket = (GetPlayerRoutingBucket(src) == propertyId)
            if not open and not hasKey and not insideBucket then
                TriggerClientEvent('esx:showNotification', src, 'Accès garage refusé')
                return
            end
            local veh = rows[1].vehicle
            local function doSpawn()
                if InteriorVehicles[propertyId] and InteriorVehicles[propertyId][searchPlate] then
                    local nid = InteriorVehicles[propertyId][searchPlate]
                if nid and nid ~= 0 then
                    local ent = NetworkGetEntityFromNetworkId(nid)
                    if ent and ent ~= 0 and DoesEntityExist(ent) then
                        DeleteEntity(ent)
                    end
                end
                    InteriorVehicles[propertyId][searchPlate] = nil
                end
                MySQL.Async.fetchAll('SELECT posX, posY, posZ, garageEntryX, garageEntryY, garageEntryZ, garageEntryH, garageVehicleSpawnX, garageVehicleSpawnY, garageVehicleSpawnZ, garageVehicleSpawnH FROM ex_Properties WHERE id = @id', {
                    ['@id'] = propertyId
                }, function(prop)
                    local outside = { x = 0.0, y = 0.0, z = 0.0, h = 0.0 }
                    if prop and #prop > 0 then
                        if prop[1].garageVehicleSpawnX and prop[1].garageVehicleSpawnY and prop[1].garageVehicleSpawnZ then
                            outside.x = prop[1].garageVehicleSpawnX
                            outside.y = prop[1].garageVehicleSpawnY
                            outside.z = prop[1].garageVehicleSpawnZ
                            outside.h = prop[1].garageVehicleSpawnH or 0.0
                        elseif prop[1].garageEntryX and prop[1].garageEntryY and prop[1].garageEntryZ then
                            outside.x = prop[1].garageEntryX
                            outside.y = prop[1].garageEntryY
                            outside.z = prop[1].garageEntryZ
                            outside.h = prop[1].garageEntryH or 0.0
                        else
                            outside.x = prop[1].posX or 0.0
                            outside.y = prop[1].posY or 0.0
                            outside.z = prop[1].posZ or 0.0
                            outside.h = 0.0
                        end
                    end
                    TriggerClientEvent('sn_Property:spawnVehicleFromGarage', src, veh, outside, -1, occupants or {}, propertyId)
                end)
            end
            MySQL.Async.execute('UPDATE ex_PropertyVehicles SET stored = 0 WHERE property_id = @pid AND plate = @plate', {
                ['@pid'] = propertyId,
                ['@plate'] = searchPlate
            }, function(_)
                doSpawn()
            end)
        end)
    end)
end)

RegisterNetEvent('sn_Property:warpPassengersToVehicle')
AddEventHandler('sn_Property:warpPassengersToVehicle', function(propertyId, netId, outside, occupants)
    local src = source
    if type(occupants) ~= 'table' then return end
    for _, o in ipairs(occupants) do
        if o and o.id and o.seat ~= nil then
            if GetPlayerRoutingBucket(o.id) == propertyId then
                TriggerClientEvent('sn_Property:warpToVehicle', o.id, netId, outside, o.seat)
            end
        end
    end
end)

RegisterNetEvent('sn_Property:deleteStoredVehicle')
AddEventHandler('sn_Property:deleteStoredVehicle', function(propertyId, plate)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end
    MySQL.Async.fetchAll('SELECT state FROM ex_Properties WHERE id = @id', {
        ['@id'] = propertyId
    }, function(prop)
        local open = prop and prop[1] and tostring(prop[1].state) == '1'
        local hasKey = (exports.ox_inventory and exports.ox_inventory.Search) and (exports.ox_inventory:Search(src, 'count', 'clef_maison', 'property-' .. propertyId) or 0) > 0
        if not open and not hasKey and xPlayer.getGroup() ~= Config.AdminGroup then
            TriggerClientEvent('esx:showNotification', src, 'Accès garage refusé')
            return
        end
        MySQL.Async.execute('DELETE FROM ex_PropertyVehicles WHERE property_id = @pid AND plate = @plate', {
            ['@pid'] = propertyId,
            ['@plate'] = plate
        }, function(rows)
            if rows and rows > 0 then
                TriggerClientEvent('esx:showNotification', src, '~g~Véhicule supprimé du garage')
            else
                TriggerClientEvent('esx:showNotification', src, '~r~Suppression impossible')
            end
        end)
    end)
end)


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        MySQL.Async.fetchAll('SELECT * FROM ex_Properties', {}, function(properties)
            if properties then
                TriggerClientEvent('sn_Property:refreshProperties', -1, properties)
            end
        end)
    end
end)


RegisterNetEvent('sn_Property:requestPlayerProperty')
AddEventHandler('sn_Property:requestPlayerProperty', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.Async.fetchAll('SELECT current_property_id FROM users WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        if result and #result > 0 and result[1].current_property_id then
            local propertyId = result[1].current_property_id
            MySQL.Async.fetchAll('SELECT * FROM ex_Properties WHERE id = @id', {
                ['@id'] = propertyId
            }, function(property)
                if property and #property > 0 then
                    TriggerClientEvent('sn_Property:updateCurrentPropertyRelog', src, property[1])
                    SetPlayerRoutingBucket(src, propertyId)
                    TriggerClientEvent('sn_Property:setRoutingBucket', src, {x = property[1].exitX, y = property[1].exitY, z = property[1].exitZ})
                end
            end)
        end
    end)
end)

RegisterNetEvent('sn_Property:updateGarageSettings')
AddEventHandler('sn_Property:updateGarageSettings', function(propertyId, isGarage, garageSlots, gex, gey, gez, geh, gix, giy, giz, gih, eix, eiy, eiz, eih, vsx, vsy, vsz, vsh)
    local src = source
    local isG = (isGarage and 1 or 0)
    local slots = tonumber(garageSlots) or 0
    MySQL.Async.execute('UPDATE ex_Properties SET isGarage = @isGarage, garageSlots = @slots, garageEntryX = @gex, garageEntryY = @gey, garageEntryZ = @gez, garageEntryH = @geh, garageInteriorX = @gix, garageInteriorY = @giy, garageInteriorZ = @giz, garageInteriorH = @gih, garageInteriorExitX = @eix, garageInteriorExitY = @eiy, garageInteriorExitZ = @eiz, garageInteriorExitH = @eih, garageVehicleSpawnX = @vsx, garageVehicleSpawnY = @vsy, garageVehicleSpawnZ = @vsz, garageVehicleSpawnH = @vsh WHERE id = @id', {
        ['@isGarage'] = isG,
        ['@slots'] = slots,
        ['@gex'] = gex,
        ['@gey'] = gey,
        ['@gez'] = gez,
        ['@geh'] = geh,
        ['@gix'] = gix,
        ['@giy'] = giy,
        ['@giz'] = giz,
        ['@gih'] = gih,
        ['@eix'] = eix,
        ['@eiy'] = eiy,
        ['@eiz'] = eiz,
        ['@eih'] = eih,
        ['@vsx'] = vsx,
        ['@vsy'] = vsy,
        ['@vsz'] = vsz,
        ['@vsh'] = vsh,
        ['@id'] = propertyId
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, 'Paramètres du garage mis à jour')
            SyncProperties()
        else
            TriggerClientEvent('esx:showNotification', src, 'Erreur mise à jour du garage')
        end
    end)
end)

RegisterNetEvent('sn_Property:enterGarage')
AddEventHandler('sn_Property:enterGarage', function(propertyId, base)
    local src = source
    PlayerCurrentProperty[src] = propertyId
    PropertyOccupants[propertyId] = PropertyOccupants[propertyId] or {}
    PropertyOccupants[propertyId][src] = true
end)

RegisterNetEvent('sn_Property:startGroupVisit')
AddEventHandler('sn_Property:startGroupVisit', function(targetPlayers, coords)
    local src = source
    for _, playerId in ipairs(targetPlayers) do
        TriggerClientEvent('sn_Property:forceVisit', playerId, coords)
    end
end)

RegisterNetEvent('sn_Property:endGroupVisit')
AddEventHandler('sn_Property:endGroupVisit', function(targetPlayers)
    local src = source
    for _, playerId in ipairs(targetPlayers) do
        TriggerClientEvent('sn_Property:returnFromVisit', playerId)
    end
end)

