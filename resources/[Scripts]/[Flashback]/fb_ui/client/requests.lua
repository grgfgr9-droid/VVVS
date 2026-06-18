exports('displayRequest', function(title, message, onAccept, onDecline)
    assert(type(onAccept) == 'table' or onAccept == nil, 'invalid onAccept type ' .. type(onAccept) .. ' / ' .. tostring(onAccept))
    assert(type(onDecline) == 'table' or onDecline == nil, 'invalid _onDecline type ' .. type(onDecline) .. ' / ' .. tostring(onDecline))

    exports[GetCurrentResourceName()]:displayPrompt(title, message, false, {
        {
            text = "Refuser",
            style = { color = "red", active = true, icon = "cancel" },
            cb = onDecline,
        },
        {
            text = "Accepter",
            style = { color = "green", active = true, icon = "confirm" },
            cb = onAccept,
        }
    })
end)

local callbacks = nil

exports('displayPrompt', function(title, message, displayAsColumn, buttons)
    assert(type(title) == 'string' or title == nil, 'invalid title type')
    assert(type(message) == 'string' or message == nil, 'invalid message type')
    assert(type(displayAsColumn) == 'boolean' or displayAsColumn == nil, 'invalid displayAsColumn type ' .. type(displayAsColumn) .. ' / ' .. tostring(displayAsColumn))
    assert(type(buttons) == 'table', 'invalid buttons type')

    TriggerEvent('fb:disableControlActions', 'fb_ui', true)
    AddNuiFocus('prompt')
    AddNuiFocusKeepInput('prompt')

    local nuiButtons = {}
    callbacks = {}

    for index, data in pairs(buttons) do
        callbacks[index] = data.cb
        nuiButtons[index] = {
            text = data.text,
            style = data.style,
        }
    end

    -- Thread pour désactiver les contrôles
    CreateThread(function()
        while callbacks do
            -- Désactiver les contrôles de mouvement et d'action
            DisableControlAction(0, 1, true)  -- Disable camera controls
            DisableControlAction(0, 2, true)  -- Disable camera controls
            DisableControlAction(0, 30, true) -- Disable movement controls
            DisableControlAction(0, 31, true) -- Disable movement controls
            DisableControlAction(0, 32, true) -- Disable movement controls
            DisableControlAction(0, 33, true) -- Disable movement controls
            DisableControlAction(0, 34, true) -- Disable movement controls
            DisableControlAction(0, 35, true) -- Disable movement controls
            DisableControlAction(0, 44, true) -- Disable cover
            DisableControlAction(0, 24, true) -- Disable attack
            DisableControlAction(0, 25, true) -- Disable aim
            DisableControlAction(0, 68, true) -- Disable vehicle aim
            DisableControlAction(0, 69, true) -- Disable vehicle attack
            DisableControlAction(0, 70, true) -- Disable vehicle attack
            DisableControlAction(0, 92, true) -- Disable vehicle passenger attack
            DisableControlAction(0, 75, true) -- Disable exit vehicle
            DisableControlAction(0, 200, true) -- Disable pause menu
            DisableControlAction(0, 245, true) -- Disable chat
            DisableControlAction(0, 257, true) -- Disable melee attack
            DisableControlAction(0, 263, true) -- Disable melee attack
            DisableControlAction(0, 264, true) -- Disable melee attack
            DisableControlAction(0, 140, true) -- Disable melee attack
            DisableControlAction(0, 141, true) -- Disable melee attack
            DisableControlAction(0, 142, true) -- Disable melee attack
            DisableControlAction(0, 143, true) -- Disable melee attack

            Wait(0)
        end
    end)

    SendReactMessage('setPrompt', {
        title = title,
        description = message,
        displayAsColumn = displayAsColumn or false,
        buttons = nuiButtons,
    })
end)

exports('closeRequest', function()
    RemoveNuiFocus('prompt')
    RemoveNuiFocusKeepInput('prompt')
    SendReactMessage('setPrompt', nil)
    callbacks = nil
end)

RegisterNUICallback("answer", function(data, cb)
    SendReactMessage('setPrompt', nil)
    RemoveNuiFocus('prompt')
    RemoveNuiFocusKeepInput('prompt')

    -- Appeler la fonction de rappel correspondante au bouton pressé
    if callbacks[data.index + 1] then -- +1 à cause de la conversion Lua <-> JS
        callbacks[data.index + 1]()
    end
    callbacks = nil
    TriggerEvent('fb:disableControlActions', 'fb_ui', false)

    cb('ok')
end)
