local isContractOpen = false
local hasContractVierge = false

RegisterNetEvent('fb_contract:openContract')
AddEventHandler('fb_contract:openContract', function(contractType, metadata)
    if not isContractOpen then
        isContractOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openContract',
            contractType = contractType,
            metadata = metadata
        })
    end
end)

exports('contrat_vierge', function(data, slot)
    if not isContractOpen then
        isContractOpen = true
        hasContractVierge = true
        SendNUIMessage({
            action = 'openContract',
            title = "Titre du contrat",
            content = "Contenu du contrat",
            showSign = false,
            cb = "sign",
            cbSign = GetPlayerName(PlayerId())
        })
        SetNuiFocus(true, true)
    end
end)

exports('contrat', function(data, slot)    
    if not isContractOpen then
        if slot and slot.metadata then
            isContractOpen = true
            SendNUIMessage({
                action = 'openContract',
                title = slot.metadata.title,
                content = slot.metadata.content,
                showSign = true,
                signed1 = slot.metadata.signature,
                readOnly = true,
                cb = "none",
                cbSign = slot.metadata.signature
            })
            SetNuiFocus(true, true)
        else
        end
    end
end)

RegisterNetEvent('fb_contract:showContract')
AddEventHandler('fb_contract:showContract', function(data)
    if not isContractOpen then
        isContractOpen = true
        SendNUIMessage({
            action = 'showContract',
            title = data.title,
            content = data.content,
            showSign = data.showSign,
            signed1 = data.signed1,
            signed2 = data.signed2,
            readOnly = true
        })
        SetNuiFocus(true, true)
    end
end)

RegisterNUICallback('signContract', function(data, cb)
    if hasContractVierge then
        local playerName = GetPlayerName(PlayerId())
        TriggerServerEvent('fb_contract:createSignedContract', {
            title = data.title,
            content = data.content,
            signature = playerName
        })
    else
        TriggerEvent('ox_lib:notify', {
            title = 'Erreur',
            description = 'Vous n\'avez pas de contrat vierge',
            type = 'error'
        })
    end
    isContractOpen = false
    hasContractVierge = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('close', function(data, cb)
    isContractOpen = false
    hasContractVierge = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('action', function(data, cb)
    if data.action == "close" then
        isContractOpen = false
        hasContractVierge = false
        SetNuiFocus(false, false)
        cb('ok')
    elseif data.action == "signContract" then
        if hasContractVierge then
            local playerName = GetPlayerName(PlayerId())
            TriggerServerEvent('fb_contract:createSignedContract', {
                title = data.title,
                content = data.content,
                signature = playerName
            })
        else
            TriggerEvent('ox_lib:notify', {
                title = 'Erreur',
                description = 'Vous n\'avez pas de contrat vierge',
                type = 'error'
            })
        end
        isContractOpen = false
        hasContractVierge = false
        SetNuiFocus(false, false)
        cb('ok')
    end
end)

AddEventHandler('nuiMessage', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SendNUIMessage(...)
    end
end)

AddEventHandler('nuiFocus', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SetNuiFocus(...)
    end
end)

AddEventHandler('nuiFocusKeepInput', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SetNuiFocusKeepInput(...)
    end
end)

