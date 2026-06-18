local currentSearchData = nil
local isWantedOpen = false
local Config = {
    Command = 'wanted',
}
Citizen.CreateThread(function()
    RegisterCommand(Config.Command, function()
        if isWantedOpen then
            CloseWantedInterface()
        else
            OpenWantedInterface()
        end
    end, false)
end)

RegisterCommand('wantedclose', function()
    CloseWantedInterface()
end, false)

function OpenWantedInterface()
    isWantedOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'showInterface',
    })
    Citizen.SetTimeout(150, function()
        if isWantedOpen then
            SendNUIMessage({ type = 'showInterface' })
        end
    end)
end

function CloseWantedInterface()
    isWantedOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = 'hideInterface'
    })
end

RegisterNUICallback('closeInterface', function(data, cb)
    CloseWantedInterface()
    cb({ success = true })
end)

RegisterNUICallback('validateSearch', function(data, cb)
    -- On ne valide plus localement: on envoie au serveur pour contrôle des permissions et broadcast
    CloseWantedInterface()
    TriggerServerEvent('fb_wanted:validate', data)
    if cb then cb({ success = true }) end
end)

RegisterNetEvent('fb_wanted:showPoster')
AddEventHandler('fb_wanted:showPoster', function(data)
    -- Donner le focus clavier pour capter ECHAP côté NUI (souris non capturée)
    SetNuiFocus(true, false)
    print('[fb_wanted] Client: réception showPoster, envoi vers NUI')
    SendNUIMessage({ type = 'showPoster', payload = data })
end)

-- Notification textuelle côté client
RegisterNetEvent('fb_wanted:notify')
AddEventHandler('fb_wanted:notify', function(message)
    ShowNotification(message or 'Notification')
end)

function ShowNotification(message)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(message)
    DrawNotification(false, false)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if isWantedOpen then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 18, true)
            DisableControlAction(0, 322, true)
            DisableControlAction(0, 106, true)
        end
    end
end)

exports('OpenWantedInterface', OpenWantedInterface)
exports('CloseWantedInterface', CloseWantedInterface)
exports('IsWantedOpen', function() return isWantedOpen end)