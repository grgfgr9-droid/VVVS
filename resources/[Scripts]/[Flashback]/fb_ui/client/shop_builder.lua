-- Shop Builder UI (RageUI)
-- Autorisé via ESX group côté serveur

local shopsCache = {}
local isOpen = false
local selectedShopId = nil
local selectedItemIndex = nil

-- Menus RageUI
RMenu.Add('shopbuilder', 'main', RageUI.CreateMenu('Shop Builder', 'Gérer les boutiques'))
RMenu.Add('shopbuilder', 'shops', RageUI.CreateSubMenu(RMenu:Get('shopbuilder', 'main'), 'Boutiques', 'Liste des shops'))
RMenu.Add('shopbuilder', 'edit', RageUI.CreateSubMenu(RMenu:Get('shopbuilder', 'shops'), 'Éditer', 'Modifier le shop'))
RMenu.Add('shopbuilder', 'items', RageUI.CreateSubMenu(RMenu:Get('shopbuilder', 'edit'), 'Articles', 'Gérer les articles'))

RMenu:Get('shopbuilder', 'main').Closable = true
RMenu:Get('shopbuilder', 'shops').Closable = true
RMenu:Get('shopbuilder', 'edit').Closable = true
RMenu:Get('shopbuilder', 'items').Closable = true

-- Utilitaires
local function promptText(title, default)
    local res = exports.fb_ui:ShowInput(title, false, 64, 'text', default or '')
    return res
end

local function promptNumber(title, default)
    local res = exports.fb_ui:ShowInput(title, false, 8, 'number', default or 0)
    if res == nil or res == '' then return nil end
    return tonumber(res)
end

local function notify(msg)
    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandThefeedPostTicker(false, true)
end

-- Sync: mettre à jour le cache côté client
RegisterNetEvent('fb:shopbuilder:updateAll')
AddEventHandler('fb:shopbuilder:updateAll', function(payload)
    shopsCache = {}
    for id, data in pairs(payload or {}) do
        local s = {}
        for k, v in pairs(data) do s[k] = v end
        if s.position and s.position.x then
            s.position = vector3(s.position.x + 0.0, s.position.y + 0.0, s.position.z + 0.0)
        end
        s.items = s.items or {}
        shopsCache[id] = s
    end
end)

RegisterNetEvent('fb:shopbuilder:open')
AddEventHandler('fb:shopbuilder:open', function()
    isOpen = true
    RageUI.Visible(RMenu:Get('shopbuilder', 'main'), true)
end)

-- Commande pour ouvrir le builder (admins ESX uniquement côté serveur)
RegisterCommand('shopbuilder', function()
    TriggerServerEvent('fb:shopbuilder:requestOpen')
end, false)

-- Affichage RageUI
CreateThread(function()
    while true do
        if isOpen then
            -- Main menu
            RageUI.IsVisible(RMenu:Get('shopbuilder', 'main'), function()
                RageUI.Button('Lister les shops', nil, { RightLabel = '→→→' }, true, {}
                , RMenu:Get('shopbuilder', 'shops'))

                RageUI.Button('Ajouter un shop', 'Crée une nouvelle boutique à ta position', { RightLabel = '+' }, true, {
                    onSelected = function()
                        local id = promptText('ID du shop (unique)', '')
                        if not id or id == '' then notify('~r~ID invalide') return end
                        local name = promptText('Nom du shop', 'Nouveau Shop')
                        local sprite = promptNumber('Blip Sprite', 59) or 59
                        local ped = PlayerPedId()
                        local pos = GetEntityCoords(ped)
                        TriggerServerEvent('fb:shopbuilder:addShop', id, {
                            name = name,
                            showBlip = true,
                            blipSprite = sprite,
                            position = { x = pos.x, y = pos.y, z = pos.z },
                            items = {},
                        })
                    end
                })

                RageUI.Button('Fermer', nil, { RightLabel = '→' }, true, {
                    onSelected = function()
                        isOpen = false
                        RageUI.Visible(RMenu:Get('shopbuilder', 'main'), false)
                    end
                })
            end)

            -- Shops list
            RageUI.IsVisible(RMenu:Get('shopbuilder', 'shops'), function()
                for id, s in pairs(shopsCache) do
                    RageUI.Button(string.format('%s (%s)', s.name or id, id), nil, { RightLabel = 'Éditer' }, true, {
                        onSelected = function()
                            selectedShopId = id
                        end
                    }, RMenu:Get('shopbuilder', 'edit'))
                end
            end)

            -- Edit shop
            RageUI.IsVisible(RMenu:Get('shopbuilder', 'edit'), function()
                local s = selectedShopId and shopsCache[selectedShopId]
                if not s then
                    RageUI.Separator('~r~Aucun shop sélectionné')
                    return
                end
                RageUI.Separator('ID: ' .. selectedShopId)
                RageUI.Separator('Nom: ' .. (s.name or ''))
                RageUI.Separator('Items: ' .. tostring(#(s.items or {})))

                RageUI.Button('Renommer', nil, { RightLabel = s.name or '' }, true, {
                    onSelected = function()
                        local newName = promptText('Nouveau nom', s.name or '')
                        if newName and newName ~= '' then
                            TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { name = newName })
                        end
                    end
                })

                RageUI.Checkbox('Afficher le Blip', nil, s.showBlip == true, {}, {
                    onChecked = function()
                        s.showBlip = true
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { showBlip = true })
                    end,
                    onUnChecked = function()
                        s.showBlip = false
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { showBlip = false })
                    end
                })

                RageUI.Button('Blip Sprite', 'Numéro du sprite', { RightLabel = tostring(s.blipSprite or 59) }, true, {
                    onSelected = function()
                        local sprite = promptNumber('Blip Sprite', s.blipSprite or 59)
                        if sprite then
                            TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { blipSprite = sprite })
                        end
                    end
                })

                RageUI.Checkbox('Blip: Courte portée', 'Si désactivé: visible partout (longue portée).', s.blipShortRange ~= false, {}, {
                    onChecked = function()
                        s.blipShortRange = true
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { blipShortRange = true })
                    end,
                    onUnChecked = function()
                        s.blipShortRange = false
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { blipShortRange = false })
                    end
                })

                RageUI.Button('Job autorisé', 'Laisser vide pour autoriser tous', { RightLabel = s.allowedJob or 'Tous' }, true, {
                    onSelected = function()
                        local job = promptText('Job autorisé (ex: police) vide = tous', s.allowedJob or '')
                        if job == '' then job = nil end
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { allowedJob = job })
                    end
                })

                RageUI.Button('Définir position sur moi', nil, { RightLabel = 'GPS' }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        TriggerServerEvent('fb:shopbuilder:updateShopMeta', selectedShopId, { position = { x = pos.x, y = pos.y, z = pos.z } })
                    end
                })

                -- Se téléporter au shop
                RageUI.Button('Se téléporter au shop', 'TP immédiat à la position de ce shop', { RightLabel = 'TP' }, true, {
                    onSelected = function()
                        if s.position and s.position.x then
                            local ped = PlayerPedId()
                            local x, y, z = s.position.x + 0.0, s.position.y + 0.0, s.position.z + 0.5
                            if IsPedInAnyVehicle(ped, false) then
                                SetPedCoordsKeepVehicle(ped, x, y, z)
                            else
                                SetEntityCoords(ped, x, y, z, false, false, false, true)
                            end
                            notify('~g~Téléporté au shop: ' .. (s.name or selectedShopId))
                        else
                            notify('~r~Position du shop inconnue')
                        end
                    end
                })

                RageUI.Button('Gérer les articles', nil, { RightLabel = '→→→' }, true, {}, RMenu:Get('shopbuilder', 'items'))

                RageUI.Button('Supprimer ce shop', '~r~Action irréversible', { RightLabel = 'Supprimer' }, true, {
                    onSelected = function()
                        TriggerServerEvent('fb:shopbuilder:deleteShop', selectedShopId)
                        selectedShopId = nil
                        RageUI.GoBack()
                    end
                })
            end)

            -- Items submenu
            RageUI.IsVisible(RMenu:Get('shopbuilder', 'items'), function()
                local s = selectedShopId and shopsCache[selectedShopId]
                if not s then
                    RageUI.Separator('~r~Aucun shop sélectionné')
                    return
                end
                for idx, it in ipairs(s.items or {}) do
                    it.listIndex = it.listIndex or 1
                    RageUI.List(string.format('%s (%s)', it.itemName or it.item or '?', it.item or '?'), { 'Éditer Prix', 'Éditer Nom', 'Éditer Item', 'Supprimer' }, it.listIndex, string.format('Prix: %s$ | Type: %s | Qté: %s | Cat: %s', tostring(it.itemPrice or 0), tostring(it.tradeType or 'buy'), tostring(it.itemAmount or 1), tostring(it.category or '')), {}, true, {
                        onListChange = function(Index)
                            it.listIndex = Index
                        end,
                        onSelected = function(index)
                            if index == 1 then
                                local price = promptNumber('Nouveau prix', it.itemPrice or 0)
                                if price then
                                    TriggerServerEvent('fb:shopbuilder:updateItem', selectedShopId, idx, { itemPrice = price })
                                end
                            elseif index == 2 then
                                local newName = promptText('Nouveau nom', it.itemName or '')
                                if newName and newName ~= '' then
                                    TriggerServerEvent('fb:shopbuilder:updateItem', selectedShopId, idx, { itemName = newName })
                                end
                            elseif index == 3 then
                                local newItem = promptText('Nouveau nom interne (item)', it.item or '')
                                if newItem and newItem ~= '' then
                                    TriggerServerEvent('fb:shopbuilder:updateItem', selectedShopId, idx, { item = newItem })
                                end
                            elseif index == 4 then
                                TriggerServerEvent('fb:shopbuilder:deleteItem', selectedShopId, idx)
                            end
                        end
                    })
                end

                RageUI.Button('Ajouter un article', nil, { RightLabel = '+' }, true, {
                    onSelected = function()
                        local item = promptText('Item (name interne)', '')
                        local itemName = promptText('Nom affiché', '')
                        local price = promptNumber('Prix', 1) or 1
                        local amount = promptNumber('Quantité', 1) or 1
                        local tradeType = promptText('Type (buy/sell)', 'buy')
                        if tradeType ~= 'buy' and tradeType ~= 'sell' then tradeType = 'buy' end
                        local category = promptText('Catégorie', 'Divers')
                        local requiredItem = promptText('Item requis (optionnel, vide si aucun)', '')
                        if requiredItem == '' then requiredItem = nil end
                        TriggerServerEvent('fb:shopbuilder:addItem', selectedShopId, {
                            item = item,
                            itemName = itemName,
                            itemPrice = price,
                            itemAmount = amount,
                            tradeType = tradeType,
                            category = category,
                            requiredItem = requiredItem,
                            moneyType = '$',
                        })
                    end
                })
            end)
        end
        Wait(0)
    end
end)