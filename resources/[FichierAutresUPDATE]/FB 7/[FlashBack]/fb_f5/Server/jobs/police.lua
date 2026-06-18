local trackedPlayers = {}

local bracelets = {}


RegisterServerEvent("police:addElectronicBracelet")
AddEventHandler("police:addElectronicBracelet", function(targetServerId)
    local xPlayer = ESX.GetPlayerFromId(targetServerId)
    if xPlayer then
        MySQL.Async.execute("UPDATE users SET has_bracelet = 1 WHERE identifier = @identifier", {
            ["@identifier"] = xPlayer.identifier
        }, function(affectedRows)
            if affectedRows > 0 then
                TriggerClientEvent("police:notifyBraceletPing", targetServerId, "~g~Un bracelet électronique vous a été posé.")
                TriggerClientEvent("esx:showNotification", source, "~g~Bracelet électronique ajouté avec succès.")
            else
                TriggerClientEvent("esx:showNotification", source, "~r~Impossible d'ajouter un bracelet à ce joueur.")
            end
        end)
    else
        TriggerClientEvent("esx:showNotification", source, "~r~Joueur introuvable.")
    end
end)


RegisterServerEvent("police:removeElectronicBracelet")
AddEventHandler("police:removeElectronicBracelet", function(targetServerId)
    local xPlayer = ESX.GetPlayerFromId(targetServerId)
    if xPlayer then
        MySQL.Async.execute("UPDATE users SET has_bracelet = 0 WHERE identifier = @identifier", {
            ["@identifier"] = xPlayer.identifier
        }, function(affectedRows)
            if affectedRows > 0 then
                TriggerClientEvent("esx:showNotification", source, "~g~Bracelet électronique retiré avec succès.")
                TriggerClientEvent("police:notifyBraceletPing", targetServerId, "~r~Votre bracelet électronique a été retiré.")
            else
                TriggerClientEvent("esx:showNotification", source, "~r~Impossible de retirer le bracelet.")
            end
        end)
    else
        TriggerClientEvent("esx:showNotification", source, "~r~Joueur introuvable.")
    end
end)


local braceletCooldowns = {}

RegisterServerEvent("police:pingBracelet")
AddEventHandler("police:pingBracelet", function(targetServerId)
    local sourceServerId = source
    local xPlayer = ESX.GetPlayerFromId(sourceServerId)
    local targetPlayer = ESX.GetPlayerFromId(targetServerId)

    if not targetPlayer then
        xPlayer.showNotification("~r~Le joueur n'existe pas.")
        return
    end

    local currentTime = os.time()
    local cooldownTime = 15 * 60

    if braceletCooldowns[targetServerId] and (currentTime - braceletCooldowns[targetServerId]) < cooldownTime then
        local remainingTime = math.ceil((cooldownTime - (currentTime - braceletCooldowns[targetServerId])) / 60)
        xPlayer.showNotification("~r~Vous devez attendre encore " .. remainingTime .. " minute(s) avant de refaire sonner ce bracelet.")
        return
    end

    braceletCooldowns[targetServerId] = currentTime

    local targetCoords = GetEntityCoords(GetPlayerPed(targetServerId))
    TriggerClientEvent("police:createPoliceBlip", -1, targetServerId, targetCoords)
    xPlayer.showNotification("~g~Le bracelet a été fait sonner.")

    TriggerClientEvent("police:notifyBraceletPing", targetServerId, "~r~Votre bracelet électronique vient de sonner!")

    TriggerClientEvent("police:playBraceletSound", -1, targetCoords)
end)


RegisterServerEvent("police:shockBracelet")
AddEventHandler("police:shockBracelet", function(playerServerId)
    local sourceServerId = source
    local xPlayer = ESX.GetPlayerFromId(sourceServerId)
    local targetPlayer = ESX.GetPlayerFromId(playerServerId)

    if not targetPlayer then
        if xPlayer then
            xPlayer.showNotification("~r~Le joueur avec cet identifiant n'existe pas ou n'est pas en ligne.")
        end
        print("[police:shockBracelet] Joueur cible introuvable : " .. tostring(playerServerId))
        return
    end

    print("[police:shockBracelet] Application du choc au joueur ID : " .. tostring(playerServerId))

    TriggerClientEvent("police:applyShock", playerServerId)

    if xPlayer then
        xPlayer.showNotification("~g~Bracelet vibré avec succès.")
    end
end)

ESX.RegisterServerCallback("police:getElectronicBracelets", function(source, cb)
    local bracelets = {}

    MySQL.Async.fetchAll("SELECT identifier, firstname, lastname FROM users WHERE has_bracelet = 1", {}, function(results)
        for _, user in ipairs(results) do
            local serverId = nil
            for _, playerId in ipairs(ESX.GetPlayers()) do
                local xPlayer = ESX.GetPlayerFromId(playerId)
                if xPlayer and xPlayer.identifier == user.identifier then
                    serverId = playerId
                    break
                end
            end

            table.insert(bracelets, {
                serverId = serverId,
                firstName = user.firstname,
                lastName = user.lastname
            })
        end

        cb(bracelets)
    end)
end)

RegisterNetEvent("police:checkID", function(target)
    local sourcePlayer = source
    local targetPlayer = ESX.GetPlayerFromId(target)

    if targetPlayer then
        local identifier = targetPlayer.getIdentifier()
        MySQL.Async.fetchAll('SELECT firstname, lastname, dateofbirth FROM users WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(result)
            if result[1] then
                TriggerClientEvent('police:showIDMenu', sourcePlayer, {
                    firstname = result[1].firstname,
                    lastname = result[1].lastname,
                    dateofbirth = result[1].dateofbirth
                })
            else
                TriggerClientEvent('esx:showNotification', sourcePlayer, "~r~Impossible de récupérer les informations.")
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', sourcePlayer, "~r~Joueur cible introuvable.")
    end
end)


RegisterNetEvent("police:handleCheckID", function(target)
    local sourcePlayer = source
    local targetPlayer = ESX.GetPlayerFromId(target)

    if targetPlayer then
        local identifier = targetPlayer.getIdentifier()
        MySQL.Async.fetchAll('SELECT firstname, lastname, dateofbirth FROM users WHERE identifier = @identifier', {
            ['@identifier'] = identifier
        }, function(result)
            if result[1] then
                print("[DEBUG] Données récupérées : " .. json.encode(result[1]))
                TriggerClientEvent('police:showIDMenu', sourcePlayer, {
                    firstname = result[1].firstname,
                    lastname = result[1].lastname,
                    dateofbirth = result[1].dateofbirth
                })
            else
                print("[DEBUG] Aucun résultat trouvé pour : " .. identifier)
                TriggerClientEvent('esx:showNotification', sourcePlayer, "~r~Impossible de récupérer les informations.")
            end
        end)
    else
        print("[DEBUG] Joueur cible introuvable.")
        TriggerClientEvent('esx:showNotification', sourcePlayer, "~r~Joueur non trouvé.")
    end
end)

RegisterNetEvent("police:escortPlayer", function()
    local sourcePlayer = source

    TriggerClientEvent('police:getClosestPlayer', sourcePlayer, "escort")
end)

RegisterNetEvent("police:handleEscort", function(target)
    local sourcePlayer = source
    TriggerClientEvent("police:startEscort", target, sourcePlayer)
end)

RegisterNetEvent("police:sendToJail", function(time)
    local sourcePlayer = source

    TriggerClientEvent('police:getClosestPlayer', sourcePlayer, "sendToJail", time or 10)
end)

RegisterNetEvent("police:handleSendToJail", function(target, jailTime)
    local sourcePlayer = source
    local targetPlayer = ESX.GetPlayerFromId(target)

    if targetPlayer then
        TriggerClientEvent('police:jailPlayer', target, jailTime)
        TriggerClientEvent('esx:showNotification', sourcePlayer,
            "Joueur ~b~" .. targetPlayer.getName() .. "~s~ envoyé en prison pour ~y~" .. jailTime .. " minutes.")
    else
        TriggerClientEvent('esx:showNotification', sourcePlayer, "~r~Joueur non trouvé.")
    end
end)

RegisterNetEvent("police:searchPlayer", function(targetServerId)
    TriggerClientEvent("police:toggleInventoryAccess", targetServerId, true)
end)

RegisterNetEvent("police:endSearch", function(targetServerId)
    TriggerClientEvent("police:toggleInventoryAccess", targetServerId, false)
end)

local stopZones = {}

MySQL.ready(function()
    MySQL.Async.fetchAll("SELECT * FROM stop_zones", {}, function(results)
        for _, zone in ipairs(results) do
            table.insert(stopZones, {
                coords = json.decode(zone.coords),
                radius = zone.radius
            })
        end
        TriggerClientEvent("stopZone:load", -1, stopZones)
    end)
end)

RegisterServerEvent("stopZone:save")
AddEventHandler("stopZone:save", function(coords, radius)
    local src = source
    local zone = { coords = coords, radius = radius }

    MySQL.Async.execute("INSERT INTO stop_zones (coords, radius) VALUES (@coords, @radius)", {
        ["@coords"] = json.encode(coords),
        ["@radius"] = radius
    }, function()
        table.insert(stopZones, zone)

        TriggerClientEvent("stopZone:new", -1, zone)
    end)
end)

-- Ancienne suppression par coords/rayon qui entrait en conflit avec la suppression par ID: neutralisée
-- RegisterServerEvent("stopZone:delete")
-- AddEventHandler("stopZone:delete", function(coords, radius)
--     for i, zone in ipairs(stopZones) do
--         if zone.coords == coords and zone.radius == radius then
--             table.remove(stopZones, i)
--             break
--         end
--     end
--
--     MySQL.Async.execute("DELETE FROM stop_zones WHERE coords = @coords AND radius = @radius", {
--         ["@coords"] = json.encode(coords),
--         ["@radius"] = radius
--     }, function()
--         TriggerClientEvent("stopZone:load", -1, stopZones)
--     end)
-- end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    MySQL.Async.fetchAll('SELECT * FROM stop_zones', {}, function(result)
        stopZonesDB = result
    end)
end)

RegisterNetEvent('stopZone:getAll')
AddEventHandler('stopZone:getAll', function()
    local src = source
    TriggerClientEvent('stopZone:receiveAll', src, stopZonesDB)
end)

RegisterNetEvent('stopZone:delete')
AddEventHandler('stopZone:delete', function(zoneId)
    local src = source
    MySQL.Async.execute('DELETE FROM stop_zones WHERE id = @id', { ['@id'] = zoneId }, function(affectedRows)
        if affectedRows > 0 then
            for i, zone in ipairs(stopZonesDB) do
                if zone.id == zoneId then
                    table.remove(stopZonesDB, i)
                    break
                end
            end
            -- Recharge les zones runtime (coords/rayon) et notifie tous les clients
            MySQL.Async.fetchAll('SELECT coords, radius FROM stop_zones', {}, function(rows)
                local runtimeZones = {}
                for _, row in ipairs(rows) do
                    local coords = json.decode(row.coords)
                    table.insert(runtimeZones, { coords = coords, radius = row.radius })
                end
                TriggerClientEvent('stopZone:load', -1, runtimeZones)
            end)
            TriggerClientEvent('stopZone:deleted', src, zoneId)
        else
            TriggerClientEvent('stopZone:deleteFailed', src, zoneId)
        end
    end)
end)

ESX.RegisterServerCallback("police:getVehicleByPlate", function(source, cb, plate)
    MySQL.Async.fetchAll(
        [[
            SELECT v.plate, v.vehicle, COALESCE(v.creation_date, '1970-01-01 00:00:00') AS creation_date, 
                   u.firstname, u.lastname 
            FROM owned_vehicles v 
            LEFT JOIN users u ON v.owner = u.identifier
            WHERE v.plate = @plate
        ]],
        { ['@plate'] = plate },
        function(result)
            if result and #result > 0 then
                local vehicle = result[1]
                cb({
                    found = true,
                    owner_name = (vehicle.firstname and vehicle.lastname) and (vehicle.firstname .. " " .. vehicle.lastname) or "Inconnu",
                    plate = vehicle.plate,
                    vehicle = vehicle.vehicle,
                    creation_date = vehicle.creation_date
                })
            else
                cb({ found = false })
            end
        end
    )
end)


RegisterNetEvent("police:givePPA", function(targetServerId)
    local src = source
    local target = tonumber(targetServerId)

    if not target then
        TriggerClientEvent('esx:showNotification', src, "~r~Cible invalide.")
        return
    end

    -- Tenter d'ajouter le PPA au joueur cible
    local ok, err = pcall(function()
        exports.ox_inventory:AddItem(target, "ppa", 1)
    end)

    if not ok then
        TriggerClientEvent('esx:showNotification', src, "~r~Impossible d'attribuer le PPA: " .. tostring(err))
        return
    end

    -- Notifications
    TriggerClientEvent('esx:showNotification', src, "~g~PPA attribué. La photo est en cours chez le citoyen.")
    TriggerClientEvent('esx:showNotification', target, "~b~Un agent vous délivre un PPA. Préparez-vous pour la photo.")

    -- Déclenche la prise de photo côté client cible
    TriggerClientEvent('police:ppaStartPhoto', target)
end)
