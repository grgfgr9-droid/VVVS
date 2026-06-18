RegisterNetEvent("xBilling:requestfacture")
AddEventHandler("xBilling:requestfacture", function(factureId, montant)
    local payments2 = {}
    local amount = tonumber(montant) or 0

    local cb1 = function()
        ESX.TriggerServerCallback("bank:getBankAccounts", function(accounts)
            -- Bouton Annuler
            table.insert(payments2, {
                text = "Annuler",
                style = { color = "red", active = true, icon = "cancel" },
                cb = function()
                    ESX.ShowNotification('~r~Vous avez refusé la facture.')
                end
            })

            -- Paiement en espèces si inférieur à 15000
            if amount > 0 and amount < 15000 then
                table.insert(payments2, {
                    text = "En espèce ($" .. amount .. ")",
                    style = { color = "black", active = true, icon = "wallet" },
                    cb = function()
                        TriggerServerEvent("xBilling:payere", amount, factureId)
                    end
                })
            end

            -- Paiement par compte bancaire fb_bankv2
            table.insert(payments2, {
                text = "Payer par carte bancaire",
                style = { color = "blue", active = true, icon = "credit_card" },
                cb = function()
                    exports['fb_ui']:OpenKeypad(function(pin)
                        if not pin or type(pin) ~= 'string' then return end
                        TriggerServerEvent('fb:facture:payWithCb', amount, factureId, pin)
                    end, 'Entrez le code de la carte')
                end
            })

            -- Fallback si aucun moyen de paiement (seulement "Annuler" présent)
            if #payments2 == 1 then
                table.insert(payments2, {
                    text = "Aucun moyen de paiement",
                    style = { color = "black", active = true, icon = "confirm" },
                    cb = function()
                        ESX.ShowNotification("~r~Aucun moyen de paiement disponible")
                    end,
                })
            end

            -- IMPORTANT: le 3e paramètre passé à false pour autoriser les callbacks côté client
            exports["fb_ui"]:displayPrompt("Choisir le compte pour payer", nil, false, payments2)
        end)
    end

    local cb2 = function()
        ESX.ShowNotification("~r~Vous avez annulé la facture")
    end

    local title = "Facture N°" .. tostring(factureId)
    local message = "Vous recevez une facture de $" .. tostring(amount)
    exports["fb_ui"]:displayRequest(title, message, cb1, cb2)
end)

local paymentTerminalObj = nil

RegisterNetEvent('xBilling:showPaymentTerminal')
AddEventHandler('xBilling:showPaymentTerminal', function()
    local ped = PlayerPedId()
    local modelHash = GetHashKey('bzzz_prop_payment_terminal')
    if paymentTerminalObj and DoesEntityExist(paymentTerminalObj) then
        DetachEntity(paymentTerminalObj, true, true)
        DeleteObject(paymentTerminalObj)
        paymentTerminalObj = nil
    end
    RequestModel(modelHash)
    local tries = 0
    while not HasModelLoaded(modelHash) and tries < 200 do
        Citizen.Wait(10)
        tries = tries + 1
    end
    if not HasModelLoaded(modelHash) then
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification("~r~Impossible de charger le terminal de paiement")
        end
        return
    end
    local coords = GetEntityCoords(ped)
    local obj = CreateObject(modelHash, coords.x, coords.y, coords.z, true, true, false)
    SetModelAsNoLongerNeeded(modelHash)
    if not DoesEntityExist(obj) then return end
    local boneIndex = GetPedBoneIndex(ped, 57005)
    AttachEntityToEntity(
        obj,
        ped,
        boneIndex,
        0.12, 0.02, -0.02,
        10.0, 160.0, 20.0,
        true, true, false, true, 1, true
    )
    local dict = 'cellphone@'
    RequestAnimDict(dict)
    local atries = 0
    while not HasAnimDictLoaded(dict) and atries < 200 do
        Citizen.Wait(10)
        atries = atries + 1
    end
    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(ped, dict, 'cellphone_text_in', 8.0, 1.0, 1200, 0, 0.0, false, false, false)
        Citizen.CreateThread(function()
            Citizen.Wait(1200)
            TaskPlayAnim(ped, dict, 'cellphone_text_read_base', 8.0, 1.0, -1, 49, 0.0, false, false, false)
        end)
    end
    paymentTerminalObj = obj
end)

RegisterNetEvent('xBilling:hidePaymentTerminal')
AddEventHandler('xBilling:hidePaymentTerminal', function()
    local ped = PlayerPedId()
    if paymentTerminalObj and DoesEntityExist(paymentTerminalObj) then
        DetachEntity(paymentTerminalObj, true, true)
        DeleteObject(paymentTerminalObj)
    end
    ClearPedTasks(ped)
    paymentTerminalObj = nil
end)
