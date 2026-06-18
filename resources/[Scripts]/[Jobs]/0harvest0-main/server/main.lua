local cd, canCarry, getItem, giveItem, removeItem = {}
local ljcd = {}
local rentalState = {}

if Config.oldESX then
    ESX = exports["es_extended"]:getSharedObject()
end

--compatability of different inventory system
if Config.oxinv then
    canCarry = function(source, item, count)
        return exports.ox_inventory:CanCarryItem(source, item, count)
    end

    getItem = function(source, name)
        return exports.ox_inventory:GetItem(source, name, nil, false)
    end

    giveItem = function(source, name, count)
        return exports.ox_inventory:AddItem(source, name, count)
    end

    removeItem = function(source, name, count)
        return exports.ox_inventory:RemoveItem(source, name, count)
    end
    
else
    if Config.weight then
        canCarry = function(source, item, count)
            local xPlayer = ESX.GetPlayerFromId(source)
            return xPlayer.canCarryItem(item, count)
        end
    else
        canCarry = function(source, item, count)
            local xPlayer = ESX.GetPlayerFromId(source)
            local xItem = xPlayer.getInventoryItem(item)
            return xItem.count + count <= xItem.limit
        end
    end

    getItem = function(source, name)
        local xPlayer = ESX.GetPlayerFromId(source)
        return xPlayer.getInventoryItem(name)
    end

    giveItem = function(source, name, count)
        local xPlayer = ESX.GetPlayerFromId(source)
        xPlayer.addInventoryItem(name, count)
    end

    removeItem = function(source, name, count)
        local xPlayer = ESX.GetPlayerFromId(source)
        xPlayer.removeInventoryItem(name, count)
    end
end

ESX.RegisterServerCallback('0harvest0:harvestItem', function(source, cb, id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local data = Config.Harvest[id]
    local coords = xPlayer.getCoords(true)
    if type(coords) == 'table' then
        coords = vec3(coords.x, coords.y, coords.z)
    end
    if cd[source] or #(coords - data.coords) > ((Config.Marker.x / 2) + Config.Safezone) then --make sure action is valid
        local reason = _U('far_reason_log')
        if cd[source] then
            reason = _U('repeat_reason_log')
        end
        toDiscord(source, _U('suspect_log', reason))
        cb(false)
        return
    end
    cd[source] = true
    local invalid1
    for k, v in pairs(data.product) do
        local canCarryRes = canCarry(source, v.name, v.count)
        if not canCarryRes then
            local xItem = getItem(source, v.name)
            invalid1 = (xItem and xItem.label) or v.name
            break
        end
    end
    if not invalid1 then
        if data.material then
            local invalid2
            for k, v in pairs(data.material) do
                local xItem = getItem(source, v.name)
                local count = (xItem and (xItem.count or xItem.quantity) ) or 0
                if count < v.count then
                    invalid2 = (xItem and xItem.label) or v.name
                    break
                end
            end
            if not invalid2 then
                for k, v in pairs(data.material) do
                    removeItem(source, v.name, v.count)
                end
            else
                cb(false)
                TriggerClientEvent('esx:showNotification', source, _U('no_material', invalid2))
                Citizen.Wait((data.time * 1000) - 500)
                cd[source] = false
                return
            end
        end
        local chance = math.random(0, 100)
        for k, v in pairs(data.product) do
            if chance >= v.chance.x and chance <= v.chance.y then
                giveItem(source, v.name, v.count)
                toDiscord(source, _U('getitem_log', v.name, v.count))
            end
        end
        cb(true)
    else
        cb(false)
        TriggerClientEvent('esx:showNotification', source, _U('cannot_carry', invalid1))
    end
    Citizen.Wait((data.time * 1000) - 500)
    cd[source] = false
end)

ESX.RegisterServerCallback('0harvest0:rental:pay', function(source, cb, id, method, pin)
    local xPlayer = ESX.GetPlayerFromId(source)
    local data = Config.Rental[id]
    if not data then
        cb(false)
        return
    end
    local coords = xPlayer.getCoords(true)
    if type(coords) == 'table' then
        coords = vec3(coords.x, coords.y, coords.z)
    end
    if rentalState[source] then
        cb(false)
        return
    end
    if #(coords - data.coords) > ((Config.Marker.x / 2) + Config.Safezone) then
        toDiscord(source, _U('suspect_log', _U('far_reason_log')))
        cb(false)
        return
    end
    local amount = data.deposit
    local ok = false
    if method == 'cash' then
        if xPlayer.getMoney() >= amount then
            xPlayer.removeMoney(amount)
            ok = true
        end
    elseif method == 'bank' then
        if not pin or type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
            cb(false, 'bad_pin')
            return
        end
        local cards = exports.ox_inventory:Search(source, 'slots', 'cb')
        if not cards or #cards == 0 then
            TriggerClientEvent('esx:showNotification', source, "~r~Vous n'avez pas de CB.")
            cb(false, 'no_cb')
            return
        end
        local chosenId
        local foundAccount, foundSufficient = false, false

        local function proceed(row)
            if not row then return end
            foundAccount = true
            local balanceNum = tonumber(row.balance) or 0
            if tostring(row.pin) ~= tostring(pin) then return end
            if balanceNum < amount then return end
            foundSufficient = true
            chosenId = row.id
        end

        local function fallbackByOwner()
            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE owner = @owner AND pin = @pin', {
                ['@owner'] = xPlayer.identifier,
                ['@pin'] = tostring(pin)
            }, function(rows)
                if rows and rows[1] then
                    local chosen
                    for _, r in ipairs(rows) do
                        local bal = tonumber(r.balance) or 0
                        if bal >= amount then
                            chosen = r
                            break
                        end
                    end
                    if not chosen then
                        TriggerClientEvent('esx:showNotification', source, '~r~Solde insuffisant sur le compte.')
                        cb(false, 'insufficient')
                        return
                    end
                    chosenId = chosen.id
                    MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', {
                        ['@amount'] = amount,
                        ['@id'] = chosenId
                    }, function()
                        local plate = ('RNT%05d'):format(source)
                        rentalState[source] = {id = id, deposit = amount, method = method, plate = plate, accountId = chosenId}
                        toDiscord(source, 'rental_deposit_paid '..amount)
                        TriggerClientEvent('fb_bankv2:refresh', source)
                        cb(true, plate)
                    end)
                else
                    cb(false, 'bad_pin')
                end
            end)
        end

        local function tryNext(idx)
            if idx > #cards then
                if foundAccount and not foundSufficient then
                    TriggerClientEvent('esx:showNotification', source, '~r~Solde insuffisant sur le compte.')
                    cb(false, 'insufficient')
                    return
                end
                fallbackByOwner()
                return
            end
            local c = cards[idx]
            local md = c.metadata or {}
            local iban = md.iban
            local cp = md.pin
            if not iban or iban == '' then
                tryNext(idx + 1)
                return
            end
            if tostring(cp) ~= tostring(pin) then
                tryNext(idx + 1)
                return
            end
            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban AND owner = @owner LIMIT 1', {
                ['@iban'] = iban,
                ['@owner'] = xPlayer.identifier
            }, function(r1)
                if r1 and r1[1] then
                    proceed(r1[1])
                    if chosenId then
                        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', {
                            ['@amount'] = amount,
                            ['@id'] = chosenId
                        }, function()
                            local plate = ('RNT%05d'):format(source)
                            rentalState[source] = {id = id, deposit = amount, method = method, plate = plate, accountId = chosenId}
                            toDiscord(source, 'rental_deposit_paid '..amount)
                            TriggerClientEvent('fb_bankv2:refresh', source)
                            cb(true, plate)
                        end)
                    else
                        tryNext(idx + 1)
                    end
                else
                    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban LIMIT 1', {
                        ['@iban'] = iban
                    }, function(r2)
                        if r2 and r2[1] then
                            proceed(r2[1])
                            if chosenId then
                                MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', {
                                    ['@amount'] = amount,
                                    ['@id'] = chosenId
                                }, function()
                                    local plate = ('RNT%05d'):format(source)
                                    rentalState[source] = {id = id, deposit = amount, method = method, plate = plate, accountId = chosenId}
                                    toDiscord(source, 'rental_deposit_paid '..amount)
                                    TriggerClientEvent('fb_bankv2:refresh', source)
                                    cb(true, plate)
                                end)
                            else
                                tryNext(idx + 1)
                            end
                        else
                            tryNext(idx + 1)
                        end
                    end)
                end
            end)
        end

        tryNext(1)
        return
    end
    if not ok then
        cb(false)
        return
    end
    local plate = ('RNT%05d'):format(source)
    rentalState[source] = {id = id, deposit = amount, method = method, plate = plate}
    toDiscord(source, 'rental_deposit_paid '..amount)
    cb(true, plate)
end)

ESX.RegisterServerCallback('0harvest0:rental:refund', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local state = rentalState[source]
    if not state then
        cb(false)
        return
    end
    local data = Config.Rental[state.id]
    local coords = xPlayer.getCoords(true)
    if type(coords) == 'table' then
        coords = vec3(coords.x, coords.y, coords.z)
    end
    if #(coords - data.returnCoords) > ((Config.Marker.x / 2) + Config.Safezone) then
        cb(false)
        return
    end
    local ped = GetPlayerPed(source)
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 then
        cb(false)
        return
    end
    local plateText = GetVehicleNumberPlateText(veh)
    local plateTrim = string.gsub(plateText or '', '%s+', '')
    local expected8 = string.sub(state.plate or '', 1, 8)
    if plateTrim ~= state.plate and plateTrim ~= expected8 then
        cb(false)
        return
    end
    if state.method == 'cash' then
        xPlayer.addMoney(state.deposit)
    else
        if state.accountId then
            MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', {
                ['@amount'] = state.deposit,
                ['@id'] = state.accountId
            })
            TriggerClientEvent('fb_bankv2:refresh', source)
        else
            xPlayer.addAccountMoney('bank', state.deposit)
        end
    end
    toDiscord(source, 'rental_deposit_refunded '..state.deposit)
    rentalState[source] = nil
    cb(true)
end)

ESX.RegisterServerCallback('0harvest0:lumberjack:reward', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local center = Config.Lumberjack.zoneCenter
    local radius = Config.Lumberjack.radius
    local coords = xPlayer.getCoords(true)
    if type(coords) == 'table' then coords = vec3(coords.x, coords.y, coords.z) end
    if ljcd[source] or #(coords - center) > (radius + Config.Safezone) then
        cb(false)
        return
    end
    ljcd[source] = true
    local item = Config.Lumberjack.reward.item
    local count = Config.Lumberjack.reward.count
    local ok = canCarry(source, item, count)
    if ok then
        giveItem(source, item, count)
        cb(true)
    else
        cb(false)
        TriggerClientEvent('esx:showNotification', source, _U('cannot_carry', item))
    end
    Citizen.Wait((Config.Lumberjack.chopTime * 1000) - 500)
    ljcd[source] = false
end)

function toDiscord(source, message)
    local identifiers, id = GetPlayerIdentifiers(source)
    if FetchDiscord(identifiers) ~= nil then
        id = '<@' ..FetchDiscord(identifiers).. '> \n'..table.concat(identifiers, '\n')
    else
        id = table.concat(identifiers, '\n')
    end
    local connect = {
        {
            ["color"] = 3066993,
            ["title"] = message,
            ["description"] = id,
            ["footer"] = {
                ["text"] = os.date("%x %X %p"),
            },
        }
    }
    PerformHttpRequest(Config.Webhook, function(Error, Content, Head) end, 'POST', json.encode({username = "server-log", embeds = connect}), {['Content-Type'] = 'application/json'})
end

function FetchDiscord(identifiers)
    for _, v in pairs(identifiers) do
        if string.find(v, 'discord:') then
            return v:sub(9)
        end
    end
end
