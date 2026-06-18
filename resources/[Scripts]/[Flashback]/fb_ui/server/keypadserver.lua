ESX = exports["es_extended"]:getSharedObject()

-- Enregistre l'événement 'OpenKeypad' côté serveur pour recevoir le code PIN
RegisterNetEvent('zUI:OpenKeypad')
AddEventHandler('zUI:OpenKeypad', function(title, callbackEvent)
    local _source = source
    TriggerClientEvent('zUI:OpenKeypad', _source, title)

    -- Attendre la réponse du client
    local receivedPin = nil
    local callback = function(pin)
        receivedPin = pin
    end

    local timeout = 5000 -- Temps d'attente maximum pour la saisie du code PIN (en millisecondes)
    local start = GetGameTimer()

    while receivedPin == nil and GetGameTimer() - start < timeout do
        Citizen.Wait(100)
    end

    if receivedPin then
        TriggerEvent(callbackEvent, _source, receivedPin)
    else
        -- Gérer le cas où l'utilisateur n'a pas entré de code PIN
        print('Temps écoulé sans réponse du joueur.')
    end
end)

