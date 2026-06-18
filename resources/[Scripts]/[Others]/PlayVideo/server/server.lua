ESX = exports["es_extended"]:getSharedObject()

RegisterServerEvent('youtube:syncVideo')
AddEventHandler('youtube:syncVideo', function(url, mode, volume, coords)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    local playerGroup = xPlayer.getGroup()
    if playerGroup == 'admin' or playerGroup == 'superadmin' or playerGroup == '_dev' then
        TriggerClientEvent('youtube:playVideo', -1, url, mode, volume, coords)
    else
        print(('[^1WARNING^7] Player %s attempted to use youtube:syncVideo without permissions!'):format(xPlayer.getName()))
    end
end)

ESX.RegisterServerCallback('youtube:checkPerms', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return cb(false) end
    
    local group = xPlayer.getGroup()
    print(('[DEBUG] CheckPerms for %s: Group=%s'):format(xPlayer.getName(), tostring(group)))
    
    if group == 'admin' or group == 'superadmin' or group == '_dev' then
        cb(true)
    else
        cb(false)
    end
end)
