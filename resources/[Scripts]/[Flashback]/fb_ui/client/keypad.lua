ESX = exports["es_extended"]:getSharedObject()
local callback = nil

RegisterNUICallback('Keypad:Close', function(_, cb)
    callback = nil  -- Assurez-vous que le callback est réinitialisé
    cb('ok')  -- Réponse simple pour vérifier que l'appel fonctionne
    RemoveNuiFocus('keypad')
    SendReactMessage('Keypad:Visibility', {
        state = false,
        title = nil
    })
end)

RegisterNUICallback('Keypad:Response', function(data, cb)
    print("Keypad:Response event triggered with pin:", data.pin)  -- Débogage
    if callback then
        local tempCallback = callback  -- Sauvegarder la fonction callback actuelle
        callback = nil  -- Réinitialiser le callback immédiatement pour éviter les appels multiples
        tempCallback(data.pin)  -- Appeler la fonction callback avec le PIN reçu
    end
    cb('ok')  -- Réponse au NUI pour indiquer que l'événement est traité
end)


function OpenKeypad(cb, title)
    if callback then
        callback(nil)  -- Annulez le précédent callback s'il existe, avec un PIN nul
    end

    callback = cb
    AddNuiFocus('keypad')
    SendReactMessage('Keypad:Visibility', {
        state = true,
        title = title
    })
end

function CloseKeypad()
    callback = nil
    RemoveNuiFocus('keypad')
    SendReactMessage('Keypad:Visibility', {
        state = false,
        title = nil
    })
end

exports('OpenKeypad', OpenKeypad)

exports('CloseKeypad', CloseKeypad)

RegisterNetEvent('zUI:OpenKeypad')
AddEventHandler('zUI:OpenKeypad', function(title)
    OpenKeypad(function(pin)
        TriggerServerEvent('zUI:ValidatePin', GetPlayerServerId(PlayerId()), pin)
    end, title)
end)


-- Enregistrement de l'événement pour fermer le clavier (si nécessaire)
RegisterNetEvent('zUI:CloseKeypad')
AddEventHandler('zUI:CloseKeypad', function()
    CloseKeypad()
end)

RegisterNetEvent('fb_ui:keypad:close')
AddEventHandler('fb_ui:keypad:close', function()
    CloseKeypad()
end)

RegisterNetEvent('zUI:ValidationResult')
AddEventHandler('zUI:ValidationResult', function(isCorrect)
    if isCorrect then
        SendReactMessage('Keypad:Response', { result = 'correct' }) -- Envoi que le PIN est correct
    else
        SendReactMessage('Keypad:Response', { result = 'incorrect' }) -- Envoi que le PIN est incorrect
    end
end)


RegisterCommand('openKeypad', function ()
    TriggerEvent('zUI:OpenKeypad')
end, false)

RegisterCommand('closeKeypad', function ()
    TriggerEvent('zUI:CloseKeypad')
end, false)
