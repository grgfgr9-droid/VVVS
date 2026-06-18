ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('nui:fb_notepad:open')
AddEventHandler('nui:fb_notepad:open', function(text, blockEditing)
    SendNUIMessage({
        action = 'openNotepad',
        text = text,
        blockEditing = blockEditing
    })
    SetNuiFocus(true, true)
end)

RegisterNUICallback('escape', function(data, cb)
    SetNuiFocus(false, false)
    TriggerEvent('nui:fb_notepad:escape', data.text, data.signed)
    cb('ok')
end)

RegisterNUICallback('fermerUI', function(data, cb)
    TriggerServerEvent('ox_inventory:server:SaveNotepad', data.text)
    cb('ok')
end)

RegisterNetEvent('nui:fb_notepad:close')
AddEventHandler('nui:fb_notepad:close', function()
    SendNUIMessage({
        action = 'closeNotepad'
    })
    SetNuiFocus(false, false)
end)

RegisterNUICallback('setNuiFocus', function(data, cb)
    SetNuiFocus(data.hasFocus, data.keepInput)
    cb('ok')
end)