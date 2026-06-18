local ESX = exports["es_extended"]:getSharedObject()

local Orders = {}
local OrderSeq = 0

local function FindItemPrice(name)
    local n = tostring(name or '')
    for _, it in ipairs(Config.Items or {}) do
        if tostring(it.name or '') == n then return tonumber(it.price) or 0 end
    end
    for _, cat in ipairs(Config.Menu or {}) do
        for _, it in ipairs(cat.items or {}) do
            if tostring(it.name or '') == n then return tonumber(it.price) or 0 end
        end
    end
    return 0
end

local function BuildList()
    local list = {}
    for _, order in pairs(Orders) do
        list[#list + 1] = order
    end
    table.sort(list, function(a,b) return a.id > b.id end)
    if #list > 50 then
        local trimmed = {}
        for i = 1, 50 do trimmed[i] = list[i] end
        list = trimmed
    end
    return list
end

local function BroadcastOrders()
    local list = BuildList()
    local players = ESX.GetPlayers()
    for i = 1, #players do
        local id = players[i]
        local xPlayer = ESX.GetPlayerFromId(id)
        if xPlayer and xPlayer.job and xPlayer.job.name == Config.JobName then
            TriggerClientEvent("burgershot_kiosk:ordersUpdated", id, list)
        end
    end
end

local function GiveTicket(src, id, method, items, total)
    if not Config.TicketItem then return end
    
    local date = os.date("%d/%m/%Y %H:%M")
    
    -- Metadata à plat pour éviter les soucis d'imbrication
    local info = {
        label = "Ticket #" .. id,
        description = "Ticket de caisse BurgerShot\nCommande #" .. id .. "\nDate: " .. date .. "\nUtilisez l'item pour voir le détail.",
        
        -- Données directes
        ticketId = id,
        paymentMethod = method,
        orderDate = date,
        orderItems = items,
        orderTotal = total
    }

    if exports.ox_inventory:CanCarryItem(src, Config.TicketItem, 1) then
        exports.ox_inventory:AddItem(src, Config.TicketItem, 1, info)
    end
end

if Config.TicketItem then
    ESX.RegisterUsableItem(Config.TicketItem, function(source, item, data)
        local metadata = {}
        local found = false

        -- Analyse des arguments pour récupérer les données de l'item (slot data)
        -- Ox Inventory passe souvent (source, itemName, itemData)
        -- Standard ESX passe (source)
        local itemData = nil

        if type(item) == 'table' then
            itemData = item
        elseif type(data) == 'table' then
            itemData = data
        end

        -- Tentative 1: L'item est passé directement
        if itemData and (itemData.metadata or itemData.info) then
            metadata = itemData.metadata or itemData.info
            found = true
        end

        -- Tentative 2: Recherche manuelle dans l'inventaire via ox_inventory
        if not found then
            -- On récupère tous les slots contenant cet item
            local items = exports.ox_inventory:Search(source, 'slots', Config.TicketItem)
            if items then
                -- On cherche un item qui a des données de ticket valides
                -- On privilégie celui qui a un ticketId
                for _, invItem in pairs(items) do
                    local meta = invItem.metadata or {}
                    if meta.ticketId or meta.id then
                        metadata = meta
                        found = true
                        break
                    end
                end
                
                -- Si on n'a toujours rien trouvé, on prend le premier slot (au cas où)
                if not found and #items > 0 then
                    metadata = items[1].metadata or {}
                end
            end
        end
        
        TriggerClientEvent('burgershot_kiosk:showTicket', source, metadata)
    end)
end

RegisterNetEvent("burgershot_kiosk:submitOrder", function(items, coords, pay)
    local src = source
    local orderItems = {}
    local total = 0
    for _, it in ipairs(items or {}) do
        local qty = tonumber(it.qty) or 0
        if qty > 0 then
            local price = FindItemPrice(it.name) > 0 and FindItemPrice(it.name) or (tonumber(it.price) or 0)
            orderItems[#orderItems + 1] = { name = it.name, label = it.label, qty = qty, price = price }
            total = total + (price * qty)
        end
    end

    local xPlayer = ESX.GetPlayerFromId(src)
    local method = (pay and pay.method) or 'cash'
    local ok = true
    if xPlayer then
        if method == 'cash' then
            local count = exports.ox_inventory:Search(src, 'count', 'money') or 0
            if type(count) ~= 'number' then count = tonumber(count) or 0 end
            if count < total then
                ok = false
                TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Fonds insuffisants")
            else
                exports.ox_inventory:RemoveItem(src, 'money', total)
                if Config.SocietyAccount then
                    TriggerEvent('esx_addonaccount:getSharedAccount', Config.SocietyAccount, function(account)
                        if account then
                            account.addMoney(total)
                        end
                    end)
                end
            end
        elseif method == 'card' then
            local cbItems = exports.ox_inventory:Search(src, 1, "cb")
            local chosenCard = nil
            for _, it in pairs(cbItems or {}) do
                local meta = it.metadata or {}
                if tostring(meta.pin or '') == tostring((pay and pay.pin) or '') then
                    chosenCard = meta
                    break
                end
            end
            if not chosenCard then
                ok = false
                TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Carte non trouvée / PIN invalide")
                return
            end
            local iban = chosenCard.iban
            local function proceed(row)
                if not row then
                    TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Compte introuvable")
                    return
                end
                local dbPin = tostring(row.pin or '')
                local reqPin = tostring((pay and pay.pin) or '')
                if dbPin ~= reqPin then
                    TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Code PIN incorrect")
                    return
                end
                local balanceNum = tonumber(row.balance) or 0
                if balanceNum < total then
                    TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Solde bancaire insuffisant")
                    return
                end
                local accountId = row.id
                MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id AND balance >= @amount', {
                    ['@amount'] = total,
                    ['@id'] = accountId
                }, function(rowsChanged)
                    if not rowsChanged or rowsChanged == 0 then
                        TriggerClientEvent("burgershot_kiosk:orderFailed", src, "Débit impossible")
                        return
                    end
                    MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (@accountId, @reason, @montant, @type, NOW())', {
                        ['@accountId'] = tostring(accountId),
                        ['@reason'] = 'Commande BurgerShot',
                        ['@montant'] = total,
                        ['@type'] = 'withdraw'
                    })
                    TriggerClientEvent("fb_bankv2:refresh", src)
                    TriggerClientEvent("burgershot_kiosk:orderConfirmed", src)

                    if Config.SocietyAccount then
                        TriggerEvent('esx_addonaccount:getSharedAccount', Config.SocietyAccount, function(account)
                            if account then
                                account.addMoney(total)
                            end
                        end)
                    end

                    local players = ESX.GetPlayers()
                    for i = 1, #players do
                        local idp = players[i]
                        local xp = ESX.GetPlayerFromId(idp)
                        if xp and xp.job and xp.job.name == Config.JobName then
                            TriggerClientEvent("burgershot_kiosk:newOrder", idp, { from = src, items = orderItems, coords = coords })
                        end
                    end

                    TriggerClientEvent("burgershot_kiosk:playBell", -1, { x = Config.Bell.Coords.x, y = Config.Bell.Coords.y, z = Config.Bell.Coords.z }, Config.Bell.Distance, Config.Bell.Sound, Config.Bell.Volume)

                    OrderSeq = OrderSeq + 1
                    local newId = OrderSeq
                    Orders[newId] = {
                        id = newId,
                        from = src,
                        items = orderItems,
                        coords = coords,
                        status = "en_attente",
                        payment = method,
                        total = total,
                        createdAt = os.time()
                    }
                    BroadcastOrders()
                    GiveTicket(src, newId, method, orderItems, total)
                end)
            end
            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban AND owner = @owner', {
                ['@iban'] = iban,
                ['@owner'] = xPlayer.identifier
            }, function(r1)
                local row = r1 and r1[1] or nil
                if row then
                    proceed(row)
                else
                    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban', {
                        ['@iban'] = iban
                    }, function(r2)
                        proceed(r2 and r2[1] or nil)
                    end)
                end
            end)
            return
        end
    end
    if not ok then return end
    TriggerClientEvent("burgershot_kiosk:orderConfirmed", src)

    local players = ESX.GetPlayers()
    for i = 1, #players do
        local id = players[i]
        local xPlayer2 = ESX.GetPlayerFromId(id)
        if xPlayer2 and xPlayer2.job and xPlayer2.job.name == Config.JobName then
            TriggerClientEvent("burgershot_kiosk:newOrder", id, { from = src, items = orderItems, coords = coords })
        end
    end

    TriggerClientEvent("burgershot_kiosk:playBell", -1, { x = Config.Bell.Coords.x, y = Config.Bell.Coords.y, z = Config.Bell.Coords.z }, Config.Bell.Distance, Config.Bell.Sound, Config.Bell.Volume)

    OrderSeq = OrderSeq + 1
    local id = OrderSeq
    Orders[id] = {
        id = id,
        from = src,
        items = orderItems,
        coords = coords,
        status = "en_attente",
        payment = method,
        total = total,
        createdAt = os.time()
    }
    BroadcastOrders()
    GiveTicket(src, id, method, orderItems, total)
end)

RegisterNetEvent("burgershot_kiosk:getOrders", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not (xPlayer and xPlayer.job and xPlayer.job.name == Config.JobName) then return end
    local list = BuildList()
    TriggerClientEvent("burgershot_kiosk:openOrders", src, list)
end)

RegisterNetEvent("burgershot_kiosk:acceptOrder", function(orderId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not (xPlayer and xPlayer.job and xPlayer.job.name == Config.JobName) then return end
    local id = tonumber(orderId)
    local o = Orders[id]
    if not o then return end
    o.status = "en_cours"
    o.acceptedBy = src
    o.acceptedAt = os.time()
    BroadcastOrders()
end)

RegisterNetEvent("burgershot_kiosk:readyOrder", function(orderId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not (xPlayer and xPlayer.job and xPlayer.job.name == Config.JobName) then return end
    local id = tonumber(orderId)
    local o = Orders[id]
    if not o then return end
    o.status = "prete"
    BroadcastOrders()
    
    if o.from then
        local target = ESX.GetPlayerFromId(o.from)
        if target then
            TriggerClientEvent("burgershot_kiosk:orderReadyNotification", o.from, id)
        else
            -- Le joueur n'est peut-être plus en ligne ou ID incorrect
            -- On peut éventuellement stocker une notification en attente, mais pour l'instant on log juste
            print("[BurgerShot] Impossible de notifier le client (ID: " .. tostring(o.from) .. ") - Joueur introuvable")
        end
    end
end)

RegisterNetEvent("burgershot_kiosk:deleteOrder", function(orderId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not (xPlayer and xPlayer.job and xPlayer.job.name == Config.JobName) then return end
    local id = tonumber(orderId)
    if Orders[id] then
        Orders[id] = nil
        BroadcastOrders()
    end
end)
