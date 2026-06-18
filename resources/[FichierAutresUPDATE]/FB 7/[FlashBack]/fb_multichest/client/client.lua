ESX = exports['es_extended']:getSharedObject()
local isUIOpen = false
local currentMode = 'auto'

RegisterNetEvent('multichest:openUI')
AddEventHandler('multichest:openUI', function(data, markerId, mode)
    isUIOpen = true
    currentMode = mode or 'auto'
    local hasMasterKey = exports.ox_inventory:GetItemCount('clef_multichest', markerId) > 0
    SendNUIMessage({
        action = 'open',
        lockers = data,
        markerId = markerId,
        mode = currentMode,
        hasMasterKey = hasMasterKey
    })
    SetNuiFocus(true, true)
end)

RegisterNetEvent('multichest:refreshUI')
AddEventHandler('multichest:refreshUI', function(markerId)
    ESX.TriggerServerCallback('multichest:getOrCreate', function(data)
        if isUIOpen then -- We need to track if UI is open or send it anyway and let JS handle it? 
             -- Ideally we check if the player has this menu open. 
             -- For now, simple approach: send update.
            SendNUIMessage({
                action = 'updateLockers',
                lockers = data,
                markerId = markerId
            })
        end
    end, markerId, currentMode)
end)

RegisterNUICallback("close", function(data, cb)
    closeUI()
    cb("ok")
end)

RegisterNUICallback("addLocker", function(data, cb)
    TriggerServerEvent('multichest:addLocker', data)
    cb("ok")
end)

RegisterNUICallback("claimLocker", function(data, cb)
    TriggerServerEvent('multichest:claimLocker', data)
    cb("ok")
end)

RegisterNUICallback("renameLocker", function(data, cb)
    TriggerServerEvent('multichest:renameLocker', data)
    cb("ok")
end)

RegisterNUICallback("openLocker", function(data, cb)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local lockerCode = data.lockerCode
    local hasMasterKey = exports.ox_inventory:GetItemCount('clef_multichest', markerId)
    local hasLockersKey = exports.ox_inventory:GetItemCount('clef_casier', markerId .. '-' .. lockerId)
    
    if hasMasterKey > 0 or hasLockersKey > 0 then
        closeUI()
        SetNuiFocus(false, false) 
        local PremiereOuverte = exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        if not PremiereOuverte then
            TriggerServerEvent('multichest:CreateInventory', markerId, lockerId)
            exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        end
    elseif lockerCode == nil or lockerCode == "" then
        -- Pas de code = Accès libre (si pas de clé)
        closeUI()
        SetNuiFocus(false, false) 
        local PremiereOuverte = exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        if not PremiereOuverte then
            TriggerServerEvent('multichest:CreateInventory', markerId, lockerId)
            exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        end
    else
        if Config.KeyPad == 'fb_ui' then
            closeUI()
            SetNuiFocus(false, false)
            exports['fb_ui']:OpenKeypad(function(pin)
                local KeyPadCode = pin
                if KeyPadCode == lockerCode then
                    local PremiereOuverte = exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
                    if not PremiereOuverte then
                        TriggerServerEvent('multichest:CreateInventory', markerId, lockerId)
                        exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
                    end
                else
                    ESX.ShowNotification("Code ~r~incorrect.")
                end
                exports['fb_ui']:CloseKeypad()
            end, 'Ouverture Casier')
            cb("ok")
            return
        elseif Config.KeyPad == 'input' then
            KeyPadCode = exports["input"]:ShowSync("Entrez le code.", true, 4, "small_text")
        elseif Config.KeyPad == 'ox_lib' then
            local input = lib.inputDialog('Ouverture Casier', {
                {type = 'input', label = 'Code du Casier', placeholder = 'Code', min = 1, max = 4}
            })
            KeyPadCode = input and input[1] or nil
        end        

        print(json.encode(KeyPadCode))

        if KeyPadCode == lockerCode then
            closeUI()
            SetNuiFocus(false, false) 
            local PremiereOuverte = exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
            if not PremiereOuverte then
                TriggerServerEvent('multichest:CreateInventory', markerId, lockerId)
                exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
            end
        else
            ESX.ShowNotification("Code ~r~incorrect.")
        end
    end


    cb("ok")
end)

RegisterNUICallback("updateLocker", function(data, cb)
    TriggerServerEvent('multichest:updateLockerServer', data)
    cb("ok")
end)

RegisterNUICallback("submitKeyPad", function(data, cb)
    local enteredCode = data.enteredCode
    local lockerCode = data.lockerCode
    local markerId = data.markerId
    local lockerId = data.lockerId

    if enteredCode == lockerCode then
        local PremiereOuverte = exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        if not PremiereOuverte then
            TriggerServerEvent('multichest:CreateInventory', markerId, lockerId)
            exports.ox_inventory:openInventory('stash', 'multichest-' .. markerId .. '-' .. lockerId)
        end
        SetNuiFocus(false, false) 
        cb({ success = true })
    else
        SendNUIMessage({action = "incorrectCode"})
        cb({ success = false })
    end
end)

RegisterNUICallback("WrongCode", function(data, cb)
    ESX.ShowNotification("Code ~r~incorrect.")
    isUIOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
    cb("ok")
end)

RegisterNUICallback("NotHasKey", function(data, cb)
    ESX.ShowNotification("Vous n'avez ~r~pas ~w~la clef pour gérer ce casier.")
    cb("ok")
end)

RegisterNUICallback("hasKeyForMarker", function(data, cb)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local hasKey = false

    local hasMasterKey = exports.ox_inventory:GetItemCount('clef_multichest', markerId)
    local hasLockersKey = exports.ox_inventory:GetItemCount('clef_casier', markerId .. '-' .. lockerId)
    
    if hasMasterKey > 0 or hasLockersKey > 0 then
        hasKey = true
    end
    
    cb({ hasKey = hasKey })
end)

RegisterNUICallback("createKey", function(data, cb)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local hasMasterKey = exports.ox_inventory:GetItemCount('clef_multichest', markerId)
    
    if hasMasterKey > 0 then
        TriggerServerEvent('multichest:createKey', markerId, lockerId)
        ESX.ShowNotification("Clé créée avec succès !")
    else
        ESX.ShowNotification("Vous devez avoir la clé maître pour créer une clé.")
    end
    cb("ok")
end)

RegisterNUICallback("editLocker", function(data, cb)
    local markerId = data.markerId
    local lockerId = data.lockerId
    local name = data.name
    local code = data.code
    local note = data.note
    local hasMasterKey = exports.ox_inventory:GetItemCount('clef_multichest', markerId)

    if hasMasterKey > 0 then
        TriggerServerEvent('multichest:updateLockerServer', {
            markerId = markerId,
            locker = {
                id = lockerId,
                name = name,
                code = code,
                note = note
            }
        })
        ESX.ShowNotification("Casier modifié avec succès !")
        cb("ok")
    else
        -- Also check if user has the specific locker key if we want to allow that?
        -- User asked "when one has a master key one can modify".
        -- If user has just the code, they can't modify? 
        -- Usually modification requires ownership or master key.
        ESX.ShowNotification("Vous n'avez pas la permission de modifier ce casier.")
        cb("error")
    end
end)

function closeUI()
    isUIOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
end

RegisterNetEvent('ox_inventory:closeInventory')
AddEventHandler('ox_inventory:closeInventory', function()
    closeUI()
end)

RegisterNUICallback("closeKeyPad", function(data, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({action = "closeKeyPad"})
    cb("ok")
end)
