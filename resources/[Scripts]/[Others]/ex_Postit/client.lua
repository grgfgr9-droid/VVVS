ESX = exports['es_extended']:getSharedObject()

local currentSlot = nil

RegisterNUICallback('postitClose', function(data, cb)
    SetNuiFocus(false, false)

    if data.content and data.content ~= "" then
        TriggerServerEvent('ox_inventory:server:SavePostIt', data.content, currentSlot)
    end
    
    currentSlot = nil
    cb(json.encode({success = true}))
end)

local function OpenPostIt(text)
    if not text or text == "" then
        text = " "
    end

    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openPostit",
        content = text
    })
end

exports('usePostIt', function(data, slot)
    currentSlot = slot
    local text = nil
    if data and data.metadata and data.metadata.text then
        text = data.metadata.text
    end
    OpenPostIt(text)
end)

RegisterNetEvent('usePostIt')
AddEventHandler('usePostIt', function(text)
    OpenPostIt(text)
end)
