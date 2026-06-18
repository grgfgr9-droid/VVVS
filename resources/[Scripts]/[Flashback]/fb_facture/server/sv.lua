ESX = exports["es_extended"]:getSharedObject()

local function GetGroupBankOwner(tag)
    if not tag then
        return nil
    end
    if string.sub(tag, 1, 8) == "society:" then
        return tag
    end
    if tag == "LSPD" then
        return "society:police"
    end
    if tag == "SAMD" then
        return "society:ambulance"
    end
    return "society:" .. string.lower(tag)
end

local function GetGroupBankIban(tag)
    local owner = GetGroupBankOwner(tag)
    if not owner then
        return nil
    end
    local row = MySQL.single.await("SELECT iban FROM bank_accounts WHERE owner = ? ORDER BY id ASC LIMIT 1", { owner })
    if row and row.iban then
        return row.iban
    end
    row = MySQL.single.await("SELECT iban FROM bank_accounts WHERE name = ? ORDER BY id ASC LIMIT 1", { owner })
    if row and row.iban then
        return row.iban
    end
    row = MySQL.single.await("SELECT iban FROM bank_accounts WHERE name = ? ORDER BY id ASC LIMIT 1", { tag })
    if row and row.iban then
        return row.iban
    end
    return nil
end

ESX.RegisterServerCallback('fb_facture:hasBankCard', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        cb(false)
        return
    end
    local item = xPlayer.getInventoryItem('cb')
    if item and item.count and item.count > 0 then
        cb(true)
    else
        cb(false)
    end
end)

RegisterNetEvent('xBilling:createbill')
AddEventHandler('xBilling:createbill', function(raison, montant, groupe, cible, ftype, jour, rep)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(cible)
    local xIdentifier = xPlayer.getIdentifier()
    local tIdentifier = xTarget.getIdentifier()
    local name = xPlayer.getName()
    local name2 = xTarget.getName()

    -- Restriction de création: LSPD uniquement par police, SAMD uniquement par ambulance
    local jobName = xPlayer.getJob() and xPlayer.getJob().name or nil
    if groupe == 'LSPD' and jobName ~= 'police' then
        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'êtes pas autorisé à créer des factures pour LSPD")
        return
    end
    if groupe == 'SAMD' and jobName ~= 'ambulance' then
        TriggerClientEvent('esx:showNotification', source, "~r~Vous n'êtes pas autorisé à créer des factures pour SAMD")
        return
    end

    if (not xIdentifier) then return end
    if (not tIdentifier) then return end
    MySQL.Async.execute("INSERT INTO xBilling (identifier, sender, raison, montant, groupe, ftype, jour, rep, name, name2) VALUES (@identifier, @sender, @raison, @montant, @groupe, @ftype, @jour, @rep, @name, @name2)", {
        ['@identifier'] = tIdentifier,
        ['@sender'] = xIdentifier,
        ['@raison'] = raison,
        ['@montant'] = montant,
        ['@groupe'] = groupe,
        ['@ftype'] = ftype,
        ['@jour'] = jour,
        ['@rep'] = rep,
        ['@name'] = name,
        ['@name2'] = name2
    }, function(rowsChanged)
        MySQL.Async.fetchAll("SELECT id FROM xBilling WHERE identifier = @identifier ORDER BY id DESC LIMIT 1", {
            ['@identifier'] = tIdentifier
        }, function(result)
            local factureId = result[1] and result[1].id or nil
            if factureId then
                TriggerClientEvent('xBilling:requestfacture', xTarget.source, factureId, montant)
                TriggerClientEvent('esx:showNotification', xTarget.source, 'Vous avez reçu une facture !')
            end
        end)
    end)
end)


RegisterServerEvent('fbBilling:PayInvoice')
AddEventHandler('fbBilling:PayInvoice', function(invoiceId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local id = tonumber(invoiceId)
    if not id then return end

    -- Récupération de la facture
    local inv = MySQL.single.await('SELECT id, group_name, amount, paid FROM fb_billing_invoices WHERE id = ?', { id })
    if not inv or inv.paid == 1 then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, ('~y~Facture #%s déjà payée ou introuvable'):format(id))
        return
    end

    local amount = tonumber(inv.amount or 0) or 0
    if amount <= 0 then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, '~y~Montant invalide')
        return
    end

    local license = xPlayer.identifier or (xPlayer.getIdentifier and xPlayer.getIdentifier()) or nil
    if not license then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, '~r~Impossible de récupérer votre identifiant')
        return
    end

    local payerAcc = MySQL.single.await('SELECT iban, balance FROM bank_accounts WHERE owner = ? ORDER BY id ASC LIMIT 1', { license })
    if not payerAcc then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, '~y~Aucun compte bancaire trouvé')
        return
    end

    if (tonumber(payerAcc.balance) or 0) < amount then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, '~r~Fonds insuffisants')
        return
    end

    local groupIban = GetGroupBankIban(inv.group_name)
        if not groupIban then
            TriggerClientEvent('ContextMenu:Player:Notify', src, nil, ('~y~Compte du groupe introuvable: %s'):format(inv.group_name or '?'))
            return
        end
    
    TriggerEvent('bank:addTransaction', {
        amount = amount,
        type = 'withdraw',
        from = payerAcc.iban,
        iban = payerAcc.iban,
        reason = ('Paiement facture #%s -> %s'):format(id, inv.group_name),
        more = ('Facture #%s'):format(id)
    })

    local _ = MySQL.update.await('UPDATE bank_accounts SET balance = balance + ? WHERE iban = ?', { amount, groupIban })

    -- Mise à jour de l'état
    local affected = MySQL.update.await('UPDATE fb_billing_invoices SET paid = 1, paid_at = NOW() WHERE id = ? AND paid = 0', { id }) or 0
    if affected > 0 then
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, ('Facture #%s ~g~payée'):format(id))
        TriggerClientEvent('fb_bankv2:refresh', src)
    else
        TriggerClientEvent('ContextMenu:Player:Notify', src, nil, ('~y~Facture #%s déjà payée ou introuvable'):format(id))
    end
end)
--
local resultCibleServer = {}
RegisterNetEvent('xBilling:tcheckfactureCible')
AddEventHandler('xBilling:tcheckfactureCible', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if (not xPlayer) then return end
    MySQL.Async.fetchAll("SELECT * FROM xBilling WHERE identifier = @identifier", {
        ['@identifier'] = xPlayer.getIdentifier()
    }, function(result)
        if (result) then
            resultCibleServer = result
            TriggerClientEvent('xBilling:resultciblefacture', source, resultCibleServer)
        end
    end)
end)
local resultSourceServer = {}
RegisterNetEvent('xBilling:tcheckfactureSource')
AddEventHandler('xBilling:tcheckfactureSource', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    if (not xPlayer) then return end
    MySQL.Async.fetchAll("SELECT * FROM xBilling WHERE sender = @sender", {
        ['@sender'] = xPlayer.getIdentifier()
    }, function(result)
        if (result) then
            resultSourceServer = result
            TriggerClientEvent('xBilling:resultsourcefacture', source, resultSourceServer)
        end
    end)
end)
local resultGroupServer = {}
RegisterNetEvent('xBilling:tcheckfactureGroup')
AddEventHandler('xBilling:tcheckfactureGroup', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if (not xPlayer) then return end

    -- Aligner l'étiquette de groupe avec les sections LSPD/SAMD
    local job = xPlayer.getJob() or {}
    local jobName = job.name
    local groupe = (jobName == 'police' and 'LSPD') or (jobName == 'ambulance' and 'SAMD') or jobName

    MySQL.Async.fetchAll("SELECT * FROM xBilling WHERE groupe = @groupe", {
        ['@groupe'] = groupe
    }, function(result)
        if (result) then
            resultGroupServer = result
            TriggerClientEvent('xBilling:resultgroupfacture', source, resultGroupServer)
        end
    end)
end)

RegisterNetEvent('xBilling:payercb')
AddEventHandler('xBilling:payercb', function(amount, society, id, sender)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromIdentifier(sender)
    
    if (not xPlayer) then return end
    if xPlayer.getAccount('bank').money >= amount then
        xPlayer.removeAccountMoney('bank', amount)
        TriggerClientEvent('esx:showAdvancedNotification', source, 'Fleeca Bank', 'Virement', ('Virement de ~g~%s$~s~ effectué avec succès !'):format(amount), 'CHAR_BANK_FLEECA', 1)
        TriggerClientEvent('esx:showAdvancedNotification', xTarget.source, 'Fleeca Bank', 'Virement', ('L\'entreprise à reçu un virement de ~g~%s$~s~ !'):format(amount), 'CHAR_BANK_FLEECA', 1)
        MySQL.Async.execute("DELETE FROM xBilling WHERE id = "..id.."", {}, function(rowsChanged)
        end)
    else
        TriggerClientEvent('esx:showAdvancedNotification', source, 'Fleeca Bank', 'Paiement refusé', 'Vous n\'avez pas assez d\'argent sur votre compte !', 'CHAR_BANK_FLEECA', 1)
    end
end)

RegisterNetEvent('xBilling:payere')
AddEventHandler('xBilling:payere', function(amount, id)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if (not xPlayer) then return end

    amount = tonumber(amount) or 0
    id = tonumber(id)
    if amount <= 0 or not id then
        TriggerClientEvent('esx:showNotification', src, '~r~Montant/ID de facture invalide')
        return
    end

    if xPlayer.getMoney() >= amount then
        -- Récupérer le créateur (sender) et le groupe avant suppression
        local inv = MySQL.single and MySQL.single.await and MySQL.single.await('SELECT sender, groupe FROM xBilling WHERE id = ?', { id }) or nil

        xPlayer.removeMoney(amount)
        TriggerClientEvent('esx:showNotification', src, ('Paiment de ~g~%s$~s~ effectué avec succès !'):format(amount))

        if inv and inv.groupe then
            local groupIban = GetGroupBankIban(inv.groupe)
            if groupIban then
                local _ = MySQL.update.await('UPDATE bank_accounts SET balance = balance + ? WHERE iban = ?', { amount, groupIban })
            end
        end

        -- Notifier le créateur si en ligne
        if inv and inv.sender then
            local xCreator = ESX.GetPlayerFromIdentifier(inv.sender)
            if xCreator and xCreator.source then
                TriggerClientEvent('esx:showNotification', xCreator.source, 'La personne a payer sa facture')
            end
        end

        MySQL.Async.execute("DELETE FROM xBilling WHERE id = @id", {
            ['@id'] = id
        }, function(_) end)
    else
        TriggerClientEvent('esx:showNotification', src, 'Vous n\'avez pas assez d\'argent sur vous !')
    end
end)

RegisterNetEvent('xBilling:annuler')
AddEventHandler('xBilling:annuler', function(id)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.Async.execute("DELETE FROM xBilling WHERE id = @id", {
        ['@id'] = id
    }, function(rowsChanged)
    end)
end)

RegisterNetEvent('fb:facture:payWithCb')
AddEventHandler('fb:facture:payWithCb', function(amount, factureId, pin)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    amount = tonumber(amount) or 0
    factureId = tonumber(factureId)
    if amount <= 0 or not factureId then
        TriggerClientEvent('esx:showNotification', src, '~r~Données invalides')
        return
    end

    -- Chercher une CB avec ce PIN dans l'inventaire
    local cards = exports.ox_inventory:Search(src, 'slots', 'cb')
    local chosenCard = nil
    
    if cards then
        for _, c in pairs(cards) do
            local md = c.metadata or {}
            if tostring(md.pin) == tostring(pin) then
                chosenCard = md
                break
            end
        end
    end

    if not chosenCard then
        TriggerClientEvent('esx:showNotification', src, '~r~Code PIN incorrect ou carte introuvable.')
        return
    end
    
    local iban = chosenCard.iban
    if not iban then
        TriggerClientEvent('esx:showNotification', src, '~r~Carte invalide (pas d\'IBAN).')
        return
    end

    local account = MySQL.single.await('SELECT id, balance FROM bank_accounts WHERE iban = ?', { iban })

    if not account then
        TriggerClientEvent('esx:showNotification', src, '~r~Compte bancaire introuvable.')
        return
    end

    if (tonumber(account.balance) or 0) < amount then
        TriggerClientEvent('esx:showNotification', src, '~r~Fonds insuffisants.')
        return
    end

    -- Récupérer infos facture pour créditer la société
    local inv = MySQL.single.await('SELECT sender, groupe FROM xBilling WHERE id = ?', { factureId })

    local rowsChanged = MySQL.update.await('UPDATE bank_accounts SET balance = balance - ? WHERE id = ?', { amount, account.id })

    if rowsChanged > 0 then
        TriggerClientEvent('esx:showNotification', src, ('Paiement de ~g~%s$~s~ effectué avec succès !'):format(amount))
        
        -- Record transaction
        MySQL.insert.await('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (?, ?, ?, ?, NOW())', {
            account.id, 'Paiement facture #' .. factureId, amount, 'withdraw'
        })

        -- Credit society
        if inv and inv.groupe then
            local groupIban = GetGroupBankIban(inv.groupe)
            if groupIban then
                    MySQL.update.await('UPDATE bank_accounts SET balance = balance + ? WHERE iban = ?', { amount, groupIban })
            end
        end

        -- Notify sender
        if inv and inv.sender then
            local xCreator = ESX.GetPlayerFromIdentifier(inv.sender)
            if xCreator and xCreator.source then
                TriggerClientEvent('esx:showNotification', xCreator.source, 'La facture a été payée.')
            end
        end

        -- Delete bill
        MySQL.update.await("DELETE FROM xBilling WHERE id = ?", { factureId })
        
        TriggerClientEvent('fb_bankv2:refresh', src)
    else
        TriggerClientEvent('esx:showNotification', src, '~r~Erreur lors du paiement.')
    end
end)
