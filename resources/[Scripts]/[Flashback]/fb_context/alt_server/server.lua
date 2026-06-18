ESX = exports["es_extended"]:getSharedObject()


local function GeneratePlate()
    local charset = {}
    for i = 48, 57 do table.insert(charset, string.char(i)) end -- 0-9
    for i = 65, 90 do table.insert(charset, string.char(i)) end -- A-Z

    math.randomseed(GetGameTimer())

    return string.upper(string.format("%s%s%s%d%d%d", 
        charset[math.random(#charset)], 
        charset[math.random(#charset)], 
        charset[math.random(#charset)], 
        math.random(0,9), 
        math.random(0,9), 
        math.random(0,9)
    ))
end

RegisterNetEvent("admin:toggleBlipsForAll", function(state)
    TriggerClientEvent("admin:setBlips", -1, state)
end)




RegisterNetEvent('ContextMenu:Player:Notify', function(target, soustitre, msg)
    TriggerClientEvent('ContextMenu:Player:Notify', target, soustitre, msg)
end)

RegisterNetEvent('ContextMenu:Misc:CreatePed', function(modelHash, worldPosition, heading)
    CreatePed(nil, modelHash, worldPosition, heading, true)
end)

RegisterNetEvent('ContextMenu:Player:Command', function(target, command)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if xPlayer and xPlayer.group ~= 'user' then
        TriggerClientEvent('ContextMenu:Player:Command', target, command)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Delete')
AddEventHandler('ContextMenu:Vehicle:Delete', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        DeleteEntity(vehicle)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Repair')
AddEventHandler('ContextMenu:Vehicle:Repair', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        TriggerClientEvent('ContextMenu:Vehicle:Repair', NetworkGetEntityOwner(vehicle), netId)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Wash')
AddEventHandler('ContextMenu:Vehicle:Wash', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 0.0)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Salir')
AddEventHandler('ContextMenu:Vehicle:Salir', function(netId, Chiffre)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 15.0)
    end
end)

-- ====== Mécanicien: réparation avec kit / lavage / fourrière ======
local function officerIsMechanic(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.job and xPlayer.job.name == 'mechanic'
end

RegisterNetEvent('context:mechanic:repairWithKit', function(netId)
    local src = source
    if not officerIsMechanic(src) then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(vehicle) then return end

    local hasKit = false
    local inv = exports.ox_inventory:GetInventoryItems(src)
    if inv then
        for _, item in pairs(inv) do
            if item and item.name == 'fixkit' and (item.count or 0) > 0 then
                hasKit = true
                break
            end
        end
    end

    if not hasKit then
        TriggerClientEvent("fb_context:notify", src, "~g~ Vous n'avez pas de fixkit.")
--        TriggerClientEvent('ox_lib:notify', src, { description = "Vous n'avez pas de fixkit.", type = 'error' })
        return
    end

    exports.ox_inventory:RemoveItem(src, 'fixkit', 1)
    TriggerClientEvent('ContextMenu:Vehicle:Repair', NetworkGetEntityOwner(vehicle), netId)
    TriggerClientEvent("fb_context:notify", src, "~g~ Véhicule réparé avec un kit.")
--    TriggerClientEvent('ox_lib:notify', src, { description = 'Véhicule réparé avec un kit.', type = 'success' })
end)

RegisterNetEvent('context:mechanic:wash', function(netId)
    local src = source
    if not officerIsMechanic(src) then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 0.0)
        TriggerClientEvent("fb_context:notify", src, "~g~ Véhicule nettoyé.")
    end
end)

RegisterNetEvent('context:mechanic:impound', function(netId)
    local src = source
    if not officerIsMechanic(src) then return end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not DoesEntityExist(vehicle) then return end

    -- Option simple: suppression côté serveur
    DeleteEntity(vehicle)
    TriggerClientEvent("fb_context:notify", src, "~g~ Véhicule envoyé en fourrière.")
    --TriggerClientEvent('ox_lib:notify', src, { description = 'Véhicule envoyé en fourrière.', type = 'success' })
end)
RegisterServerEvent('ContextMenu:Vehicle:Freeze')
AddEventHandler('ContextMenu:Vehicle:Freeze', function(netId, freeze)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        FreezeEntityPosition(vehicle, freeze)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Gizmo')
AddEventHandler('ContextMenu:Vehicle:Gizmo', function(netId, gizmo)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        local entityCoords = vector3(gizmo.position.x, gizmo.position.y, gizmo.position.z)
        local entityRotation = vector3(gizmo.rotation.x, gizmo.rotation.y, gizmo.rotation.z)
        SetEntityCoords(vehicle, entityCoords)
        SetEntityRotation(vehicle, entityRotation)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Return')
AddEventHandler('ContextMenu:Vehicle:Return', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        TriggerClientEvent('ContextMenu:Vehicle:Return', NetworkGetEntityOwner(vehicle), netId)
    end
end)

RegisterNetEvent('towing:attachVehicles', function(netVeh1, netVeh2)
    local src = source
    if not netVeh1 or not netVeh2 then return end
    if NetworkDoesEntityExistWithNetworkId(netVeh1) and NetworkDoesEntityExistWithNetworkId(netVeh2) then
        local v1 = NetworkGetEntityFromNetworkId(netVeh1)
        local v2 = NetworkGetEntityFromNetworkId(netVeh2)
        if DoesEntityExist(v1) and DoesEntityExist(v2) then
            local c1 = GetEntityCoords(v1)
            local c2 = GetEntityCoords(v2)
            if #(c1 - c2) <= 30.0 then
                TriggerClientEvent('towing:makeRope', -1, netVeh1, netVeh2)
            else
                TriggerClientEvent('fb_context:notify', src, "~r~ Véhicules trop éloignés.")
            end
        else
            TriggerClientEvent('fb_context:notify', src, "~r~ Véhicule(s) introuvable(s).")
        end
    else
        TriggerClientEvent('fb_context:notify', src, "~r~ Véhicule(s) introuvable(s).")
    end
end)

RegisterNetEvent('towing:detachVehicles')
AddEventHandler('towing:detachVehicles', function()
    TriggerClientEvent('towing:removeRope', -1)
end)

RegisterServerEvent('ContextMenu:Vehicle:TpAir500')
AddEventHandler('ContextMenu:Vehicle:TpAir500', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 500.0)
end)
RegisterServerEvent('ContextMenu:Vehicle:TpAir1000')
AddEventHandler('ContextMenu:Vehicle:TpAir1000', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 1000.0)
end)
RegisterServerEvent('ContextMenu:Vehicle:TpAir1500')
AddEventHandler('ContextMenu:Vehicle:TpAir1500', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 1500.0)
end)

RegisterNetEvent('fb_context:askGivePermission', function(targetId)
    local src = source
    TriggerClientEvent('fb_context:receiveGiveRequest', targetId, src)
end)

RegisterNetEvent('fb_context:acceptGiveRequest', function(giverId)
    local targetId = source
    TriggerClientEvent('fb_context:startGive', giverId, targetId)
end)