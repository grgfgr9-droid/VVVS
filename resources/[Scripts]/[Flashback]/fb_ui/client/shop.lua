ESX = exports["es_extended"]:getSharedObject()

-- Désactivation des contrôles au besoin
TriggerEvent('fb:disableControlActions', 'shop', false)

-- Achat d’items
RegisterNUICallback('Shop:Buy', function(data, cb)
    local items = {}
    for _, basketItem in pairs(data.basketItems) do
        table.insert(items, basketItem.item)
    end
    cb(items)

    local allSell = true
    local allBuy = true
    for _, basketItem in pairs(data.basketItems) do
        if basketItem.tradeType ~= 'sell' then allSell = false end
        if basketItem.tradeType ~= 'buy' then allBuy = false end
    end

    SetNuiFocus(false, false)
    TriggerEvent('fb:disableControlActions', 'shop', false)

    if allSell and not allBuy then
        exports['fb_ui']:displayPrompt('Vente', 'Choisissez votre méthode de paiement', false, {
            {
                text = 'Recevoir en espèces',
                style = { color = 'green', active = true, icon = 'money' },
                cb = function()
                    for _, basketItem in pairs(data.basketItems) do
                        TriggerServerEvent('fb:shop:sell', basketItem.item, basketItem.count, false)
                    end
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            },
            {
                text = 'Recevoir sur compte bancaire',
                style = { color = 'blue', active = true, icon = 'credit_card' },
                cb = function()
                    TriggerServerEvent('fb:shop:requestCardsForSell', data.basketItems)
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function()
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            }
        })
    else
        exports['fb_ui']:displayPrompt('Achat', 'Choisissez votre moyen de paiement', false, {
            {
                text = 'Payer en espèces',
                style = { color = 'green', active = true, icon = 'money' },
                cb = function()
                    for _, basketItem in pairs(data.basketItems) do
                        TriggerServerEvent('fb:shop:buy', basketItem.item, basketItem.count, false)
                    end
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            },
            {
                text = 'Payer par carte bancaire',
                style = { color = 'blue', active = true, icon = 'credit_card' },
                cb = function()
                    exports['fb_ui']:OpenKeypad(function(pin)
                        if not pin or type(pin) ~= 'string' then return end
                        TriggerServerEvent('fb:shop:requestCardsForShop', data.basketItems, pin)
                    end, 'Entrez le code de la carte')
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function()
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            }
        })
    end
end)

RegisterNetEvent('fb_ui:shop:pinbad')
AddEventHandler('fb_ui:shop:pinbad', function(remaining, payload)
    if remaining and remaining <= 0 then return end
    local basketItems = (payload and (payload.basketItems or payload.basket)) or nil
    if not basketItems then return end
    exports['fb_ui']:OpenKeypad(function(pin)
        if not pin or type(pin) ~= 'string' then return end
        TriggerServerEvent('fb:shop:requestCardsForShop', basketItems, pin)
    end, 'Entrez le code de la carte')
end)

-- Vente d’items
RegisterNUICallback('Shop:Sell', function(data, cb)
    local items = {}
    for _, basketItem in pairs(data.basketItems) do
        table.insert(items, basketItem.item)
    end
    cb(items)

    SetNuiFocus(false, false)
    TriggerEvent('fb:disableControlActions', 'shop', false)

    exports['fb_ui']:displayPrompt('Vente', 'Choisissez votre méthode de paiement', false, {
        {
            text = 'Recevoir en espèces',
            style = { color = 'green', active = true, icon = 'money' },
            cb = function()
                for _, basketItem in pairs(data.basketItems) do
                    TriggerServerEvent('fb:shop:sell', basketItem.item, basketItem.count, false)
                end
                SetNuiFocus(true, true)
                TriggerEvent('fb:disableControlActions', 'shop', true)
            end
        },
        {
            text = 'Recevoir sur compte bancaire',
            style = { color = 'blue', active = true, icon = 'credit_card' },
            cb = function()
                TriggerServerEvent('fb:shop:requestCardsForSell', data.basketItems)
                SetNuiFocus(true, true)
                TriggerEvent('fb:disableControlActions', 'shop', true)
            end
        },
        {
            text = 'Annuler',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function()
                SetNuiFocus(true, true)
                TriggerEvent('fb:disableControlActions', 'shop', true)
            end
        }
    })
end)

RegisterNetEvent('fb:shop:promptCardsBuy', function(cards, basketItems)
    local options = {}
    for _, c in ipairs(cards or {}) do
        table.insert(options, {
            text = 'CB ' .. (c.label or c.iban),
            style = { color = 'blue', active = true, icon = 'credit_card' },
            cb = function()
                TriggerServerEvent('fb:shop:buyBasketWithCb', basketItems, c.iban)
                SetNuiFocus(true, true)
                TriggerEvent('fb:disableControlActions', 'shop', true)
            end
        })
    end
    table.insert(options, {
        text = 'Annuler',
        style = { color = 'red', active = true, icon = 'cancel' },
        cb = function()
            SetNuiFocus(true, true)
            TriggerEvent('fb:disableControlActions', 'shop', true)
        end
    })
    exports['fb_ui']:displayPrompt('Choix du compte', 'Sélectionnez la carte pour payer', false, options)
end)

RegisterNetEvent('fb:shop:promptCardsSell', function(cards, basketItems)
    local options = {}
    for _, c in ipairs(cards or {}) do
        table.insert(options, {
            text = 'CB ' .. (c.label or c.iban),
            style = { color = 'blue', active = true, icon = 'credit_card' },
            cb = function()
                TriggerServerEvent('fb:shop:sellBasketWithCb', basketItems, c.iban)
                SetNuiFocus(true, true)
                TriggerEvent('fb:disableControlActions', 'shop', true)
            end
        })
    end
    table.insert(options, {
        text = 'Annuler',
        style = { color = 'red', active = true, icon = 'cancel' },
        cb = function()
            SetNuiFocus(true, true)
            TriggerEvent('fb:disableControlActions', 'shop', true)
        end
    })
    exports['fb_ui']:displayPrompt('Choix du compte', 'Sélectionnez la carte pour recevoir', false, options)
end)

-- Fermeture du shop via NUI
RegisterNUICallback('Shop:Close', function(_, cb)
    TriggerEvent('fb:disableControlActions', 'shop', false)
    SetNuiFocus(false, false)
    TriggerServerEvent('fb:shop:closeMenu')
    cb('ok')
end)

-- Ouverture shop (depuis marker ou commande)
RegisterNetEvent('fb:shop:open', function(shopId)
    SetNuiFocus(true, true)
    TriggerEvent('fb:disableControlActions', 'shop', true)
    TriggerServerEvent('fb:shop:getItems', shopId)
end)

-- Réception des données serveur et ouverture UI
RegisterNetEvent('fb:shop:openData', function(shopName, items)
    SendReactMessage('Shop:Open', {
        shopName = shopName,
        shopItems = items,
    })
end)

-- Compatibilité : ouverture directe
RegisterNetEvent('fb:shop:openDirect', function(shopName, items)
    SetNuiFocus(true, true)
    TriggerEvent('fb:disableControlActions', 'shop', true)
    SendReactMessage('Shop:Open', {
        shopName = shopName,
        shopItems = items,
    })
end)

-- Export pour ouverture depuis d’autres scripts
exports('shop', function(shopName, shopItems)
    TriggerEvent('fb:shop:open', shopName, shopItems)
end)

-- Fermeture shop forcée (via serveur)
RegisterNetEvent('fb:shop:close', function()
    SendReactMessage('Shop:Close', nil)
    TriggerEvent('fb:disableControlActions', 'shop', false)
    SetNuiFocus(false, false)
    TriggerServerEvent('fb:shop:closeMenu')
end)

-- ===============================
-- Markers + aide contextuelle
-- ===============================
local helpShown = false
Citizen.CreateThread(function()
    while true do
        local wait = 500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local anyNear = false

        for k, v in pairs(shop.Shops or {}) do
            local pos = v.position
            local distance = #(playerCoords - pos)

            if distance <= 2.0 then
                anyNear = true
                wait = 0
                DrawMarker(
                    Config.Marker, pos.x, pos.y, pos.z - 0.9,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    Config.LargeurX, Config.LargeurY, Config.LargeurZ,
                    Config.colorR, Config.colorG, Config.colorB,
                    Config.Opacity, false, false, 2, false, nil, nil, false
                )

                if not helpShown then
                    ESX.ShowHelpNotification("Appuie sur ~INPUT_CONTEXT~ pour faire des achats")
                    helpShown = true
                end

                if IsControlJustPressed(1, 51) then
                    TriggerEvent('fb:shop:open', k)
                end
            elseif distance < 10.0 then
                wait = 0
            end
        end

        if not anyNear then
            helpShown = false
        end

        Citizen.Wait(wait)
    end
end)

-- ===============================
-- Blips dynamiques
-- ===============================
local shopBlips = {}

local function ClearShopBlips()
    for _, b in ipairs(shopBlips) do
        if DoesBlipExist(b) then RemoveBlip(b) end
    end
    shopBlips = {}
end

local function RebuildShopBlips()
    ClearShopBlips()
    local playerData = ESX.GetPlayerData()
    local playerJob = playerData.job and playerData.job.name

    for _, shopData in pairs(shop.Shops or {}) do
        if shopData.showBlip then
            -- Si allowedJob est défini, on vérifie que le joueur a le job requis
            local show = true
            if shopData.allowedJob and shopData.allowedJob ~= '' then
                if shopData.allowedJob ~= playerJob then
                    show = false
                end
            end

            if show then
                local blip = AddBlipForCoord(shopData.position.x, shopData.position.y, shopData.position.z)
                SetBlipSprite(blip, shopData.blipSprite or 59)
                SetBlipDisplay(blip, 4)
                SetBlipScale(blip, 0.7)
                SetBlipColour(blip, (shopData.shopType == "superette") and 2 or 3)
                SetBlipAsShortRange(blip, shopData.blipShortRange ~= false)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString((shopData.shopType == "superette") and "Supérettes" or (shopData.name or "Shop"))
                EndTextCommandSetBlipName(blip)
                table.insert(shopBlips, blip)
            end
        end
    end
end

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    RebuildShopBlips()
end)

-- Sync depuis le shopbuilder
RegisterNetEvent('fb:shopbuilder:updateAll')
AddEventHandler('fb:shopbuilder:updateAll', function(payload)
    if type(payload) ~= 'table' then return end
    shop = shop or {}
    shop.Shops = {}

    for id, data in pairs(payload) do
        local s = {}
        for k, v in pairs(data) do s[k] = v end
        if s.position and s.position.x then
            s.position = vector3(s.position.x + 0.0, s.position.y + 0.0, s.position.z + 0.0)
        end
        s.items = s.items or {}
        shop.Shops[id] = s
    end

    RebuildShopBlips()
end)

-- Initialisation blips
CreateThread(function()
    Wait(1000)
    TriggerServerEvent('fb:shopbuilder:requestAll')
end)
