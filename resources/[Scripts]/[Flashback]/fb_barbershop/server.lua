ESX = exports[Config.Framework]:getSharedObject()

RegisterNetEvent('xl_hair:saveAppearance')
AddEventHandler('xl_hair:saveAppearance', function(appearanceData)
    local source = source
    local player = GetPlayerName(source)
end)

RegisterNetEvent('xl_hair:loadAppearance')
AddEventHandler('xl_hair:loadAppearance', function()
    local source = source
    local player = GetPlayerName(source)
    
    MySQL.Async.fetchAll('SELECT appearance FROM users WHERE identifier = @identifier', {
        ['@identifier'] = GetPlayerIdentifier(source, 0)
    }, function(result)
        if result[1] and result[1].appearance then
            local appearanceData = json.decode(result[1].appearance)
            TriggerClientEvent('xl_hair:setAppearance', source, appearanceData)
        end
    end)
end)

RegisterNetEvent('xl_hair:getPlayerInfo')
AddEventHandler('xl_hair:getPlayerInfo', function()
    local source = source
    local player = GetPlayerName(source)
    local identifier = GetPlayerIdentifier(source, 0)
    
    local playerInfo = {
        name = player,
        identifier = identifier,
        source = source
    }
    
    TriggerClientEvent('xl_hair:receivePlayerInfo', source, playerInfo)
end)

RegisterNetEvent('xl_hair:checkPermission')
AddEventHandler('xl_hair:checkPermission', function()
    local source = source
    local player = GetPlayerName(source)
    
    local hasPermission = true 
    
    if hasPermission then
        TriggerClientEvent('xl_hair:permissionGranted', source)
    else
        TriggerClientEvent('xl_hair:permissionDenied', source, "Vous n'avez pas les permissions nécessaires")
    end
end)

RegisterNetEvent('xl_hair:chargePlayer')
AddEventHandler('xl_hair:chargePlayer', function(price)
    local source = source
    local player = GetPlayerName(source)
    
end)
local function CanUseHairInterfaceServer(xPlayer)
    if not Config.Jobs then
        return true
    end
    if not xPlayer or not xPlayer.getJob then
        return false
    end
    local job = xPlayer.getJob()
    if not job or not job.name then
        return false
    end
    if job.name == 'barber' then
        return true
    end
    return false
end
RegisterNetEvent('xl_hair:openForTarget')
AddEventHandler('xl_hair:openForTarget', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return
    end
    if Config.Jobs and not CanUseHairInterfaceServer(xPlayer) then
        TriggerClientEvent('esx:showNotification', src, "~r~Accès réservé au métier")
        return
    end
    local target = tonumber(targetId)
    if not target or target <= 0 or not GetPlayerName(target) then
        TriggerClientEvent('esx:showNotification', src, "~r~Joueur invalide")
        return
    end
    
    local targetXPlayer = ESX.GetPlayerFromId(target)
    if targetXPlayer then
        MySQL.Async.fetchAll('SELECT skin FROM users WHERE identifier = @identifier', {
            ['@identifier'] = targetXPlayer.identifier
        }, function(result)
            if result[1] and result[1].skin then
                local skinData = json.decode(result[1].skin)
                TriggerClientEvent('xl_hair:openBarberInterface', src, target, skinData)
            else
                TriggerClientEvent('esx:showNotification', src, "~r~Impossible de récupérer le skin du joueur")
            end
        end)
    else
        TriggerClientEvent('esx:showNotification', src, "~r~Joueur introuvable")
    end
end)

RegisterNetEvent('xl_hair:syncChange')
AddEventHandler('xl_hair:syncChange', function(targetId, type, data)
    local src = source
    -- Security check: Ensure src has barber job?
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job and xPlayer.job.name == 'barber' then
        TriggerClientEvent('xl_hair:applyChange', targetId, type, data)
    end
end)

RegisterNetEvent('xl_hair:saveTargetSkin')
AddEventHandler('xl_hair:saveTargetSkin', function(targetId, skin)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job and xPlayer.job.name == 'barber' then
        local targetXPlayer = ESX.GetPlayerFromId(targetId)
        if targetXPlayer then
            MySQL.Async.execute('UPDATE users SET skin = @skin WHERE identifier = @identifier', {
                ['@skin'] = json.encode(skin),
                ['@identifier'] = targetXPlayer.identifier
            })
            TriggerClientEvent('esx:showNotification', src, "Skin du joueur sauvegardé")
            TriggerClientEvent('esx:showNotification', targetId, "Votre nouvelle coiffure a été validée")
        end
    end
end)

RegisterNetEvent('xl_hair:cancelTargetEdit')
AddEventHandler('xl_hair:cancelTargetEdit', function(targetId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job and xPlayer.job.name == 'barber' then
        TriggerClientEvent('xl_hair:freezeTarget', targetId, false)
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
    end
end)

exports('isPlayerInHairSalon', function(playerId)
    return false
end)

RegisterNetEvent('xl_hair:requestPayment')
AddEventHandler('xl_hair:requestPayment', function(totalPrice, newSkin)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.getMoney() >= totalPrice then
        xPlayer.removeMoney(totalPrice)
        MySQL.Async.execute('UPDATE users SET skin = @skin WHERE identifier = @identifier', {
            ['@skin'] = json.encode(newSkin),
            ['@identifier'] = xPlayer.identifier
        })
        TriggerClientEvent('esx:showNotification', source, 'Changements appliqués !')
        TriggerClientEvent('xl_hair:paymentResult', source, true)
    else
        TriggerClientEvent('esx:showNotification', source, '~r~Pas assez d\'argent')
        TriggerClientEvent('xl_hair:paymentResult', source, false)
    end
end)

RegisterNetEvent('xl_hair:requestCardPayment')
AddEventHandler('xl_hair:requestCardPayment', function(amount, appearance, iban)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not amount or not iban or amount <= 0 then
        TriggerClientEvent('xl_hair:paymentResult', src, false)
        return
    end
    MySQL.Async.fetchAll('SELECT id, owner, balance, frozen, name FROM bank_accounts WHERE iban = @iban LIMIT 1', {
        ['@iban'] = tostring(iban)
    }, function(accRes)
        if not accRes or #accRes == 0 then
            TriggerClientEvent('esx:showNotification', src, '~r~Compte bancaire introuvable')
            TriggerClientEvent('xl_hair:paymentResult', src, false)
            return
        end
        local account = accRes[1]
        local playerIdentifier = (xPlayer.getIdentifier and xPlayer:getIdentifier()) or xPlayer.identifier
        if tostring(account.owner or '') ~= tostring(playerIdentifier or '') then
            TriggerClientEvent('esx:showNotification', src, '~r~Ce compte ne vous appartient pas')
            TriggerClientEvent('xl_hair:paymentResult', src, false)
            return
        end
        if tonumber(account.frozen or 0) == 1 then
            TriggerClientEvent('esx:showNotification', src, '~r~Ce compte est gelé')
            TriggerClientEvent('xl_hair:paymentResult', src, false)
            return
        end
        local bal = tonumber(account.balance or 0) or 0
        local amt = math.floor(tonumber(amount) or 0)
        if bal < amt then
            TriggerClientEvent('esx:showNotification', src, '~r~Fonds insuffisants sur ce compte')
            TriggerClientEvent('xl_hair:paymentResult', src, false)
            return
        end
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE iban = @iban', {
            ['@amount'] = amt,
            ['@iban'] = tostring(iban)
        }, function(rowsChanged)
            local idStr = tostring(account.id)
            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                ['@accountId'] = idStr,
                ['@reason'] = 'Salon de coiffure',
                ['@more'] = 'Hair purchase',
                ['@montant'] = amt,
                ['@type'] = 'withdraw'
            })
            if appearance then
                MySQL.Async.execute('UPDATE users SET skin = @skin WHERE identifier = @identifier', {
                    ['@skin'] = json.encode(appearance),
                    ['@identifier'] = xPlayer.identifier
                })
            end
            local newBal = bal - amt
            TriggerClientEvent('esx:setAccountMoney', src, 'bank', newBal)
            TriggerClientEvent('fb_bankv2:refresh', src)
            TriggerClientEvent('esx:showNotification', src, 'Changements appliqués ! (CB)')
            TriggerClientEvent('xl_hair:paymentResult', src, true)
        end)
    end)
end)

RegisterNetEvent('xl_hair:loadSkin')
AddEventHandler('xl_hair:loadSkin', function()
    local _src = source
    if not _src or _src == 0 then return end
    local xPlayer = ESX.GetPlayerFromId(_src)
    if xPlayer then
        MySQL.Async.fetchAll('SELECT skin FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xPlayer.identifier
        }, function(result)
            if result[1] and result[1].skin then
                local skinData = json.decode(result[1].skin)
                TriggerClientEvent('xl_hair:setSkin', _src, skinData)
            end
        end)
    end
end)

local points = {}

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        LoadPostePoints()
    end
end)

function LoadPostePoints()
    MySQL.Async.fetchAll('SELECT * FROM xl_hairpos', {}, function(result)
        points = result or {}
        if not points then points = {} end
        if points then
            TriggerClientEvent('xl_hairpos:receivePoints', -1, points)
        end
    end)
end

RegisterNetEvent('xl_hairpos:getPoints')
AddEventHandler('xl_hairpos:getPoints', function()
    local src = source
    if not src then return end
    if not points then points = {} end
    if src and src > 0 then
        TriggerClientEvent('xl_hairpos:receivePoints', src, points)
    end
end)

RegisterNetEvent('xl_hairpos:addPoint')
AddEventHandler('xl_hairpos:addPoint', function(data)
    MySQL.Async.execute('INSERT INTO xl_hairpos (x, y, z, marker_type, marker_color_r, marker_color_g, marker_color_b, blip_name, blip_color, blip_scale) VALUES (@x, @y, @z, @marker_type, @marker_color_r, @marker_color_g, @marker_color_b, @blip_name, @blip_color, @blip_scale)', {
        ['@x'] = data.x,
        ['@y'] = data.y,
        ['@z'] = data.z,
        ['@marker_type'] = data.marker_type,
        ['@marker_color_r'] = data.marker_color_r or 255,
        ['@marker_color_g'] = data.marker_color_g or 255,
        ['@marker_color_b'] = data.marker_color_b or 255,
        ['@blip_name'] = data.blip_name,
        ['@blip_color'] = data.blip_color,
        ['@blip_scale'] = data.blip_scale or 0.8
    }, function(rowsChanged)
        LoadPostePoints()
    end)
end)

RegisterNetEvent('xl_hairpos:removePoint')
AddEventHandler('xl_hairpos:removePoint', function(id)
    MySQL.Async.execute('DELETE FROM xl_hairpos WHERE id = @id', {
        ['@id'] = id
    }, function(rowsChanged)
        LoadPostePoints()
    end)
end)

RegisterNetEvent('xl_hairpos:updatePoint')
AddEventHandler('xl_hairpos:updatePoint', function(data)
    MySQL.Async.execute('UPDATE xl_hairpos SET x=@x, y=@y, z=@z, marker_type=@marker_type, marker_color_r=@marker_color_r, marker_color_g=@marker_color_g, marker_color_b=@marker_color_b, blip_name=@blip_name, blip_color=@blip_color, blip_scale=@blip_scale WHERE id=@id', {
        ['@id'] = data.id,
        ['@x'] = data.x,
        ['@y'] = data.y,
        ['@z'] = data.z,
        ['@marker_type'] = data.marker_type,
        ['@marker_color_r'] = data.marker_color_r or 255,
        ['@marker_color_g'] = data.marker_color_g or 255,
        ['@marker_color_b'] = data.marker_color_b or 255,
        ['@blip_name'] = data.blip_name,
        ['@blip_color'] = data.blip_color,
        ['@blip_scale'] = data.blip_scale or 0.8
    }, function(rowsChanged)
        LoadPostePoints()
    end)
end)

ESX.RegisterServerCallback('xl_hairpos:canUseBuilder', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not xPlayer.getGroup then
        cb(false)
        return
    end

    local group = xPlayer.getGroup and xPlayer:getGroup() or (xPlayer.getGroup and xPlayer.getGroup() or nil)
    if not group then
        cb(false)
        return
    end

    if Config.BuilderRoles[group] then
        cb(true)
    else
        cb(false)
    end
end)

RegisterNetEvent('xl_hair:requestCharacterSkin')
AddEventHandler('xl_hair:requestCharacterSkin', function()
    local source = source
    if not source or source == 0 then return end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    MySQL.Async.fetchAll('SELECT skin FROM users WHERE identifier = @identifier', {
        ['@identifier'] = xPlayer.identifier
    }, function(result)
        if result and result[1] and result[1].skin then
            local success, skinData = pcall(json.decode, result[1].skin)
            if success and skinData then
                TriggerClientEvent('xl_hair:loadCharacterSkin', source, skinData)
            end
        end
    end)
end)

RegisterNetEvent('xl_hair:saveCharacterData')
AddEventHandler('xl_hair:saveCharacterData', function(skinData)
    local source = source
    if not source or source == 0 then return end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    if skinData then
        MySQL.Async.execute('UPDATE users SET skin = @skin WHERE identifier = @identifier', {
            ['@skin'] = json.encode(skinData),
            ['@identifier'] = xPlayer.identifier
        })
    end
end)
