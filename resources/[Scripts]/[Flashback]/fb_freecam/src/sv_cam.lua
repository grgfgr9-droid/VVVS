ESX = exports['es_extended']:getSharedObject()

if FreeCam.Command.active then
    RegisterCommand(FreeCam.Command.name, function(source, args, rawCommand)
            TriggerClientEvent('freecam:toggleCamera', source, true)
    end, false)
end

RegisterServerEvent('getPlayerGroup')
AddEventHandler('getPlayerGroup', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    local playerGroup = xPlayer.getGroup()
    TriggerClientEvent('CheckPlayerGroup', _source, playerGroup)
end)