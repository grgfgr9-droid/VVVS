ESX = exports['es_extended']:getSharedObject()

-- HUD sync utilities (top-level)
function syncHudIfOwner(src, accountOwner, newBalance)
    if not src or not accountOwner or newBalance == nil then return end
    if type(accountOwner) ~= 'string' then accountOwner = tostring(accountOwner) end
    if accountOwner:sub(1, 8) ~= 'license:' then return end
    local xp = ESX.GetPlayerFromId(src)
    if not xp then return end
    local identifier = (xp.getIdentifier and xp.getIdentifier()) or xp.identifier
    if identifier ~= accountOwner then return end
    if xp.setAccountMoney then
        xp.setAccountMoney('bank', tonumber(newBalance) or 0)
    end
    -- Fallback pour HUDs qui n'écoutent que l'évènement client
    TriggerClientEvent('esx:setAccountMoney', src, 'bank', tonumber(newBalance) or 0)
end

-- Met à jour le HUD du joueur propriétaire si connecté
local function updateHudForOwner(ownerLicense, newBalance)
    if not ownerLicense or ownerLicense == '' or newBalance == nil then return end
    for _, pid in pairs(GetPlayers()) do
        local p = ESX.GetPlayerFromId(tonumber(pid))
        if p then
            local idf = (p.getIdentifier and p:getIdentifier()) or p.identifier or (p.getIdentifier and p.getIdentifier())
            if idf == ownerLicense then
                if p.setAccountMoney then p.setAccountMoney('bank', tonumber(newBalance) or 0) end
                -- Forcer l'update HUD côté client pour l'owner ciblé
                TriggerClientEvent('esx:setAccountMoney', tonumber(pid), 'bank', tonumber(newBalance) or 0)
                break
            end
        end
    end
end

local function syncHudFromIban(src, iban)
    if not src or not iban or iban == '' then return end
    MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(res)
        if res and res[1] then
            syncHudIfOwner(src, res[1].owner, res[1].balance)
        end
    end)
end

-- Generators and helpers (top-level)
local function generateIban()
    local prefix = 'CPT'
    local num = ('%06d'):format(math.random(0, 999999))
    return (prefix .. '-' .. num)
end

local function generatePin()
    return ('%04d'):format(math.random(0, 9999))
end

local function getOrCreateDefaultAccount(xPlayer, cb)
    local license = xPlayer.identifier
    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE owner = @owner LIMIT 1', { ['@owner'] = license }, function(res)
        if res and res[1] then cb(res[1]) return end
        local iban = generateIban()
        local pin = generatePin()
        local name = (xPlayer.getName and xPlayer.getName() or 'Compte Personnel') .. ' - Compte'
        MySQL.Async.execute('INSERT INTO bank_accounts (owner, name, iban, pin, balance) VALUES (@owner, @name, @iban, @pin, @balance)', {
            ['@owner'] = license, ['@name'] = name, ['@iban'] = iban, ['@pin'] = pin, ['@balance'] = 0
        }, function(rows)
            if rows and rows > 0 then
                MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE iban = @iban LIMIT 1', { ['@iban'] = iban }, function(newRes)
                    if newRes and newRes[1] then
                        TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', xPlayer.source, iban, pin, name)
                        cb(newRes[1])
                    else
                        cb(nil)
                    end
                end)
            else
                cb(nil)
            end
        end)
    end)
end

local function creditAccountByIban(iban, amount, reason, cb)
    if not iban or amount <= 0 then cb(false) return end
    local cap = (Config and Config.maxLegacyMigration) or 1000000
    local amt = math.floor(tonumber(amount) or 0)
    if (reason == 'Auto-migration ESX' or reason == 'Migration solde ESX') and amt > cap then
        print(('[fb_bankv2] Migration bloquée: montant %d > cap %d'):format(amt, cap))
        cb(false)
        return
    end
    MySQL.Async.fetchAll('SELECT id FROM bank_accounts WHERE iban = @iban LIMIT 1', { ['@iban'] = iban }, function(res)
        if not res or not res[1] then cb(false) return end
        local id = res[1].id
        local idStr = tostring(id)
        amt = math.floor(amt)
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', { ['@amount'] = amt, ['@id'] = id }, function(rows)
            if rows and rows > 0 then
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', { ['@accountId'] = idStr, ['@reason'] = reason or 'Migration solde ESX', ['@more'] = 'legacy_bank', ['@montant'] = amt, ['@type'] = 'deposit' })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@iban'] = iban, ['@id'] = idStr }, function(dres)
                    if dres and #dres > 0 then
                        MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@amount'] = amt, ['@iban'] = iban, ['@id'] = idStr })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', { ['@revenus'] = amt, ['@depenses'] = 0, ['@accountId'] = iban })
                    end
                end)
                cb(true)
            else
                cb(false)
            end
        end)
    end)
end

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    local xp = xPlayer or ESX.GetPlayerFromId(playerId)
    if not xp then return end
    local license = (xp.getIdentifier and xp.getIdentifier()) or xp.identifier
    if not license then return end
    MySQL.Async.fetchAll('SELECT balance FROM bank_accounts WHERE owner = @owner ORDER BY id ASC LIMIT 1', { ['@owner'] = license }, function(res)
        if res and res[1] and xp.setAccountMoney then
            xp.setAccountMoney('bank', tonumber(res[1].balance) or 0)
        end
    end)
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    -- bank_accounts
    MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS bank_accounts (
        id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        owner VARCHAR(150) DEFAULT NULL,
        name VARCHAR(50) NOT NULL,
        iban VARCHAR(50) NOT NULL,
        pin VARCHAR(4) NOT NULL,
        balance INT NOT NULL DEFAULT 0,
        frozen TINYINT(1) NOT NULL DEFAULT 0,
        UNIQUE KEY uk_bank_accounts_iban (iban)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]], {}, function(rowsChanged)
        if rowsChanged == 0 then
            print('^1La table bank_accounts a déjà été créée.^0')
        else
            print('^2La table bank_accounts a bien ete creee.^0')
        end
    end)

    -- bank_datas (date as DATE)
    MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS bank_datas (
        id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        revenus INT NOT NULL DEFAULT 0,
        depenses INT NOT NULL DEFAULT 0,
        date DATE NOT NULL,
        accountId VARCHAR(50) NOT NULL,
        KEY idx_bank_datas_account_date (accountId, date)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]], {}, function(rowsChanged)
        if rowsChanged == 0 then
            print('^1La table bank_datas a déjà été créée.^0')
        else
            print('^2La table bank_datas a bien été crée.^0')
        end
    end)

    -- bank_transactions
    MySQL.Async.execute([[CREATE TABLE IF NOT EXISTS bank_transactions (
        id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        accountId VARCHAR(50) NOT NULL,
        reason VARCHAR(200) DEFAULT NULL,
        more VARCHAR(200) DEFAULT NULL,
        montant INT NOT NULL,
        type VARCHAR(20) NOT NULL,
        date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
        KEY idx_bank_transactions_accountId (accountId),
        KEY idx_bank_transactions_date (date)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;]], {}, function(rowsChanged)
        if rowsChanged == 0 then
            print('^1La table bank_transactions a deja ete creee.^0')
        else
            print('^2La table bank_transactions a bien ete creee.^0')
        end
    end)

    -- ALTERs de correction (ne lèvent pas d'erreur si déjà conformes)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS frozen TINYINT(1) NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS overdraft_limit INT NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS currency VARCHAR(5) NOT NULL DEFAULT '$';]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS account_type VARCHAR(30) NOT NULL DEFAULT 'courant';]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS migrated_esx TINYINT(1) NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts MODIFY COLUMN balance INT NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_accounts ADD UNIQUE KEY IF NOT EXISTS uk_bank_accounts_iban (iban);]], {}, function() end)

    MySQL.Async.execute([[ALTER TABLE bank_datas MODIFY COLUMN revenus INT NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_datas MODIFY COLUMN depenses INT NOT NULL DEFAULT 0;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_datas MODIFY COLUMN date DATE NOT NULL;]], {}, function() end)
    MySQL.Async.execute([[CREATE INDEX IF NOT EXISTS idx_bank_datas_account_date ON bank_datas (accountId, date);]], {}, function() end)

    MySQL.Async.execute([[ALTER TABLE bank_transactions ADD COLUMN IF NOT EXISTS accountId VARCHAR(50) NOT NULL;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_transactions MODIFY COLUMN montant INT NOT NULL;]], {}, function() end)
    MySQL.Async.execute([[ALTER TABLE bank_transactions MODIFY COLUMN date DATETIME NOT NULL;]], {}, function() end)
    MySQL.Async.execute([[CREATE INDEX IF NOT EXISTS idx_bank_transactions_accountId ON bank_transactions (accountId);]], {}, function() end)
    MySQL.Async.execute([[CREATE INDEX IF NOT EXISTS idx_bank_transactions_date ON bank_transactions (date);]], {}, function() end)
end)

RegisterCommand('bankmigrate', function(source)
    if source == 0 then
        print('[fb_bankv2] La commande bankmigrate doit être utilisée en jeu (joueur).')
        return
    end
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local bankAcc = xPlayer.getAccount and xPlayer.getAccount('bank') or nil
    local legacy = bankAcc and tonumber(bankAcc.money or bankAcc.balance or 0) or 0

    if legacy <= 0 then
        SendNotificationPlayer(source, 'Aucun solde à migrer depuis ESX.')
        return
    end

    local amt = math.floor(legacy)
    -- Créer/récupérer un compte et migrer
    getOrCreateDefaultAccount(xPlayer, function(acc)
        if not acc then SendNotificationPlayer(source, '~r~Impossible de créer/récupérer un compte bancaire.') return end
        creditAccountByIban(acc.iban, amt, 'Migration solde ESX', function(ok2)
            if ok2 and xPlayer.setAccountMoney then xPlayer.setAccountMoney('bank', 0) end
            if ok2 then
                SendNotificationPlayer(source, ('~g~%d$ migrés sur votre compte %s'):format(amt, acc.iban))
                TriggerClientEvent('fb_bankv2:refresh', source)
            else
                SendNotificationPlayer(source, '~r~Échec de la migration (update).')
            end
        end)
    end)
end, false)

-- Forcer la synchro HUD ESX avec le solde d'un IBAN joueur
RegisterCommand('bankhud', function(source, args)
    if source == 0 then
        print('[fb_bankv2] /bankhud ne peut pas être utilisé depuis la console')
        return
    end
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    local iban = args[1]
    if not iban or iban == '' then
        SendNotificationPlayer(source, 'Usage: /bankhud <iban>')
        return
    end
    MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(res)
        if not res or not res[1] then
            SendNotificationPlayer(source, 'Compte introuvable.')
            return
        end
        local row = res[1]
        if row.owner ~= xPlayer.identifier then
            SendNotificationPlayer(source, 'Ce compte ne vous appartient pas.')
            return
        end
        if xPlayer.setAccountMoney then
            xPlayer.setAccountMoney('bank', tonumber(row.balance) or 0)
        end
        SendNotificationPlayer(source, ('HUD synchronisé: $%s'):format(tonumber(row.balance) or 0))
    end)
end, false)

-- Auto-migration au login (évite les doubles soldes)
AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    local xp = xPlayer or ESX.GetPlayerFromId(playerId)
    if not xp then return end
    if not (Config and Config.autoMigrationEnabled) then return end
    local bankAcc = xp.getAccount and xp.getAccount('bank') or nil
    local legacy = bankAcc and tonumber(bankAcc.money or bankAcc.balance or 0) or 0
    if legacy and legacy > 0 then
        local src = xp.source
        local amt = math.floor(legacy)
        getOrCreateDefaultAccount(xp, function(acc)
            if not acc then return end
            if tonumber(acc.migrated_esx or 0) == 1 then return end
            creditAccountByIban(acc.iban, amt, 'Auto-migration ESX', function(ok2)
                if ok2 and xp.setAccountMoney then xp.setAccountMoney('bank', 0) end
                if ok2 then
                    MySQL.Async.execute('UPDATE bank_accounts SET migrated_esx = 1 WHERE id = @id', { ['@id'] = acc.id })
                    SendNotificationPlayer(src, ('~g~Auto-migration: %d$ -> %s'):format(amt, acc.iban))
                    TriggerClientEvent('fb_bankv2:refresh', src)
                end
            end)
        end)
    end
end)

ESX.RegisterServerCallback('bank:getBankAccounts', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local license = xPlayer.getIdentifier()

    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE owner = @license', {
        ['@license'] = license
    }, function(result)
        cb(result)
    end)
end)

ESX.RegisterServerCallback('bank:getAccountsByOwner', function(source, cb, owner)
    if not owner or owner == '' then cb({}) return end
    MySQL.Async.fetchAll('SELECT id, owner, name, iban, pin, balance FROM bank_accounts WHERE owner = @owner', {
        ['@owner'] = owner
    }, function(result)
        cb(result or {})
    end)
end)

ESX.RegisterServerCallback('bank:getAllIbans', function(source, cb)
    local allIbans = {}
    MySQL.Async.fetchAll('SELECT * FROM bank_accounts', {}, function(result)
        for _, v in pairs(result) do
            table.insert(allIbans, v.iban)
        end
        cb(allIbans)
    end)
end)

ESX.RegisterServerCallback('bank:getId', function(source, cb, iban)
    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE iban = @iban', {
        ['@iban'] = iban
    }, function(result)
        if result[1] then
            cb(result[1].id)
        else
            cb(nil)
        end
    end)
end)

ESX.RegisterServerCallback('bank:getBalance', function(source, cb, iban)
    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE iban = @iban', {
        ['@iban'] = iban
    }, function(result)
        if result[1] then
            cb(result[1].balance)
        else
            cb(nil)
        end
    end)
end)

ESX.RegisterServerCallback('bank:getTransactions', function(source, cb, iban)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        cb({})
        return
    end
    MySQL.Async.fetchAll('SELECT id FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(acc)
        local idStr = acc and acc[1] and tostring(acc[1].id) or nil
        if idStr then
            MySQL.Async.fetchAll('SELECT * FROM bank_transactions WHERE accountId = @iban OR accountId = @id ORDER BY id DESC', {
                ['@iban'] = iban,
                ['@id'] = idStr
            }, function(transactions)
                cb(transactions or {})
            end)
        else
            MySQL.Async.fetchAll('SELECT * FROM bank_transactions WHERE accountId = @iban ORDER BY id DESC', { ['@iban'] = iban }, function(transactions)
                cb(transactions or {})
            end)
        end
    end)
end)

ESX.RegisterServerCallback('bank:getDatas', function(source, cb, key)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        -- key peut être un ID numérique ou un IBAN
        MySQL.Async.fetchAll('SELECT iban FROM bank_accounts WHERE id = @key OR iban = @key LIMIT 1', {
            ['@key'] = key
        }, function(acc)
            local iban = acc and acc[1] and acc[1].iban or tostring(key)
            MySQL.Async.fetchAll(
                'SELECT revenus, depenses, date FROM bank_datas WHERE accountId = @iban ORDER BY date',
                { ['@iban'] = iban },
                function(datas)
                    for i, data in ipairs(datas or {}) do
                        datas[i].revenus = tonumber(data.revenus)
                        datas[i].depenses = tonumber(data.depenses)
                    end
                    cb(datas or {})
                end
            )
        end)
    else
        cb({})
    end
end)

ESX.RegisterServerCallback('bank:checkMoney', function(source, cb, amount, txType, iban)
    local xPlayer = ESX.GetPlayerFromId(source)

    if not xPlayer then
        print("Erreur: Joueur non trouvé.")
        cb(false)
        return
    end

    if txType == 'deposit' then
        local item = Config.GetPlayerMoneyItem(source)
        if not item then
            print("Erreur: Objet non trouvé dans l'inventaire.")
            cb(false)
            return
        end

        -- Bloque si le compte est gelé
        MySQL.Async.fetchAll('SELECT frozen FROM bank_accounts WHERE id = @key OR iban = @key LIMIT 1', { ['@key'] = iban }, function(res)
            if res and res[1] and tonumber(res[1].frozen) == 1 then
                SendNotificationPlayer(source, 'Ce compte est gelé.')
                cb(false)
                return
            end

            -- Limitation du montant de dépôt si activée
            if Config.depositmax and tonumber(amount) > tonumber(Config.depositmaxprice or 0) then
                SendNotificationPlayer(source, ("Le montant maximum de dépôt est de %d$. "):format(tonumber(Config.depositmaxprice or 0)))
                cb(false)
                return
            end

            if tonumber(item.count) >= tonumber(amount) then
                cb(true)
            else
                SendNotificationPlayer(source, 'Vous n\'avez pas assez d\'argent.')
                cb(false)
            end
        end)
        return
    else
        -- Pour withdraw et transfer, on vérifie le compte source et, si transfer, le compte destinataire
        MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE id = @iban OR iban = @iban LIMIT 1', {
            ['@iban'] = iban,
        }, function(result)
            if not result or #result == 0 then
                print("Erreur: Compte bancaire non trouvé pour la clé:", iban, "et l'identifiant:", xPlayer.identifier)
                cb(false)
                return
            end
            local sourceAcc = result[1]
            local balance = tonumber(sourceAcc.balance)
            if not balance then
                print("Erreur: Solde non valide pour la clé:", iban)
                cb(false)
                return
            end

            if tonumber(sourceAcc.frozen or 0) == 1 then
                SendNotificationPlayer(source, 'Ce compte est gelé.')
                cb(false)
                return
            end

            if tonumber(balance) < tonumber(amount) then
                SendNotificationPlayer(source, 'Fonds insuffisants sur votre compte.')
                cb(false)
                return
            end

            if txType == 'transfer' then
                -- On s'assure que le destinataire existe et n'est pas gelé
                -- Ici, "iban" est la clé du compte source. Le client doit fournir le destinataire dans data.more lors de l'addTransaction.
                -- Comme checkMoney n'a pas "more", on se contente de vérifier le compte source ici; la validation destinataire sera refaite dans addTransaction.
                cb(true)
                return
            end

            cb(true)
        end)
    end
end)

RegisterServerEvent('bank:addTransaction')
AddEventHandler('bank:addTransaction', function(data)
    local _src = source
    -- Normalisation des clés en provenance du NUI
    local amount = tonumber((data and (data.amount or data.montant or data.value)))
    local txType = tostring((data and (data.type or data.action)) or '')
    txType = string.lower(txType)
    if txType == 'transfert' then txType = 'transfer' end
    if txType == 'depot' then txType = 'deposit' end
    if txType == 'retrait' then txType = 'withdraw' end
    local key = (data and (data.iban or data.sourceIban or data.from))
    local destinataire = (data and (data.more or data.destinataire or data.toIban or data.to))

    -- Log debug
    print(('[fb_bankv2] addTransaction type=%s amount=%s from=%s to=%s'):format(txType, tostring(amount), tostring(key), tostring(destinataire)))
    if txType ~= 'deposit' and txType ~= 'withdraw' and txType ~= 'transfer' then
        print('[fb_bankv2] addTransaction: type inconnu, attendu: deposit/withdraw/transfer')
    end

    if not amount or amount <= 0 or key == nil or key == '' then
        print('[fb_bankv2] addTransaction paramètres invalides', amount, key)
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end

    -- Résoudre le compte par id OU iban
    MySQL.Async.fetchAll('SELECT id, owner, iban, balance, frozen, overdraft_limit FROM bank_accounts WHERE id = @key OR iban = @key LIMIT 1', { ['@key'] = key }, function(accRes)
        if not accRes or #accRes == 0 then
            SendNotificationPlayer(_src, 'Compte introuvable.')
            return
        end
        local account = accRes[1]
        local idStr = tostring(account.id)
        local iban = account.iban

        -- Bloquer si gelé
        if tonumber(account.frozen or 0) == 1 then
            SendNotificationPlayer(_src, 'Ce compte est gelé.')
            return
        end

        -- Limite du montant de dépôt
        if txType == 'deposit' and Config.depositmax and tonumber(amount) > tonumber(Config.depositmaxprice or 0) then
            SendNotificationPlayer(_src, ("Le montant maximum de dépôt est de %d$. "):format(tonumber(Config.depositmaxprice or 0)))
            return
        end

        -- Vérifier le solde pour un retrait
        if txType == 'withdraw' and ((tonumber(account.balance or 0) or 0) + (tonumber(account.overdraft_limit or 0) or 0)) < math.floor(amount) then
            SendNotificationPlayer(_src, 'Solde insuffisant pour ce retrait.')
            return
        end

        -- Normaliser le montant
        local amt = math.floor(tonumber(amount) or 0)

        -- Transactions et logique selon le type
        if txType == 'transfer' then
            -- Virement: débiter le compte source (account) et créditer le compte destinataire (par IBAN)
            if not destinataire or destinataire == '' then
                SendNotificationPlayer(_src, 'IBAN du destinataire manquant.')
                return
            end

            -- Vérifier compte destinataire
            MySQL.Async.fetchAll('SELECT id, owner, iban, balance, frozen FROM bank_accounts WHERE iban = @iban LIMIT 1', { ['@iban'] = destinataire }, function(destRes)
                if not destRes or #destRes == 0 then
                    SendNotificationPlayer(_src, 'Compte destinataire introuvable.')
                    return
                end
                local destAcc = destRes[1]
                if tonumber(destAcc.frozen or 0) == 1 then
                    SendNotificationPlayer(_src, 'Le compte destinataire est gelé.')
                    return
                end

                if amt <= 0 then
                    SendNotificationPlayer(_src, 'Montant invalide.')
                    return
                end

                -- Vérifier solde source une dernière fois
                if ((tonumber(account.balance or 0) or 0) + (tonumber(account.overdraft_limit or 0) or 0)) < amt then
                    SendNotificationPlayer(_src, 'Solde insuffisant pour ce virement.')
                    return
                end

                -- Débiter source, créditer destination
                MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', {
                    ['@amount'] = amt,
                    ['@id'] = account.id
                })
                MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', {
                    ['@amount'] = amt,
                    ['@id'] = destAcc.id
                })

                -- MAJ HUD immédiate (estimation) pour source et destinataire
                local estSrcBal = (tonumber(account.balance or 0) or 0) - amt
                syncHudIfOwner(_src, account.owner, estSrcBal)
                -- Fallback: forcer directement l'update HUD côté source
                TriggerClientEvent('esx:setAccountMoney', _src, 'bank', estSrcBal)
                if destAcc.owner and type(destAcc.owner) == 'string' and destAcc.owner:sub(1,8) == 'license:' then
                    local estDstBal = (tonumber(destAcc.balance or 0) or 0) + amt
                    updateHudForOwner(destAcc.owner, estDstBal)
                end

                -- Relecture des soldes réels et MAJ HUD (source et destinataire)
                MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = account.id }, function(srcBal)
                    if srcBal and srcBal[1] and type(srcBal[1].owner) == 'string' then
                        updateHudForOwner(srcBal[1].owner, tonumber(srcBal[1].balance) or 0)
                        -- Forcer HUD et rafraîchir NUI côté source après relecture
                        TriggerClientEvent('esx:setAccountMoney', _src, 'bank', tonumber(srcBal[1].balance) or 0)
                        TriggerClientEvent('fb_bankv2:refresh', _src)
                    end
                end)
                MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = destAcc.id }, function(dstBal)
                    if dstBal and dstBal[1] and type(dstBal[1].owner) == 'string' then
                        updateHudForOwner(dstBal[1].owner, tonumber(dstBal[1].balance) or 0)
                        -- Si le destinataire est connecté, on peut rafraîchir aussi son UI
                        for _, pid in pairs(GetPlayers()) do
                            local p = ESX.GetPlayerFromId(tonumber(pid))
                            if p then
                                local idf = (p.getIdentifier and p:getIdentifier()) or p.identifier
                                if idf == dstBal[1].owner then
                                    TriggerClientEvent('fb_bankv2:refresh', tonumber(pid))
                                    break
                                end
                            end
                        end
                    end
                end)

                -- Transactions (source = withdraw transfer, dest = deposit transfer)
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                    ['@accountId'] = idStr,
                    ['@reason'] = data.reason or 'Virement sortant',
                    ['@more'] = destAcc.iban,
                    ['@montant'] = amt,
                    ['@type'] = 'transfer_out'
                })
                local destIdStr = tostring(destAcc.id)
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                    ['@accountId'] = destIdStr,
                    ['@reason'] = data.reason or 'Virement entrant',
                    ['@more'] = iban,
                    ['@montant'] = amt,
                    ['@type'] = 'transfer_in'
                })

                -- Datas journalières
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                    ['@iban'] = iban,
                    ['@id'] = idStr
                }, function(resultSrc)
                    if resultSrc and #resultSrc > 0 then
                        MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                            ['@amount'] = amt,
                            ['@iban'] = iban,
                            ['@id'] = idStr
                        })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', {
                            ['@revenus'] = 0,
                            ['@depenses'] = amt,
                            ['@accountId'] = iban
                        })
                    end
                end)
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                    ['@iban'] = destAcc.iban,
                    ['@id'] = destIdStr
                }, function(resultDst)
                    if resultDst and #resultDst > 0 then
                        MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                            ['@amount'] = amt,
                            ['@iban'] = destAcc.iban,
                            ['@id'] = destIdStr
                        })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', {
                            ['@revenus'] = amt,
                            ['@depenses'] = 0,
                            ['@accountId'] = destAcc.iban
                        })
                    end
                end)
            end)

            return
        end

        -- Appliquer l'inventaire pour dépôt/retrait uniquement
        local invOk = true
        if txType == 'deposit' then
            if amt <= 0 then
                SendNotificationPlayer(_src, 'Montant invalide.')
                return
            end
            invOk = Config.RemoveItem(_src, Config.CashItem, amt)
            if not invOk then
                SendNotificationPlayer(_src, 'Impossible de déposer: objet argent introuvable.')
                return
            end
        elseif txType == 'withdraw' then
            if amt <= 0 then
                SendNotificationPlayer(_src, 'Montant invalide.')
                return
            end
            invOk = Config.AddItem(_src, Config.CashItem, amt)
            if not invOk then
                SendNotificationPlayer(_src, 'Inventaire plein: impossible de retirer.')
                return
            end
        end

        -- Insérer la transaction (deposit/withdraw)
        MySQL.Async.execute(
            'INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())',
            {
                ['@accountId'] = idStr,
                ['@reason'] = data.reason or 'Label par default',
                ['@more'] = data.more or '',
                ['@montant'] = amt,
                ['@type'] = txType
            }
        )

        -- Mettre à jour le solde (deposit/withdraw)
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', {
            ['@amount'] = (txType == 'deposit' and amt or -amt),
            ['@id'] = account.id
        })

        -- Sync HUD pour comptes joueurs appartenant à la source
        local newBalance = (txType == 'deposit') and ((tonumber(account.balance or 0) or 0) + amt) or ((tonumber(account.balance or 0) or 0) - amt)
        syncHudIfOwner(_src, account.owner, newBalance)

        
        MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = account.id }, function(bres)
            if bres and bres[1] and type(bres[1].owner) == 'string' then
                updateHudForOwner(bres[1].owner, tonumber(bres[1].balance) or 0)
            end
        end)

        -- Mettre à jour/insérer les datas journalières (compat id/iban)
        MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
            ['@iban'] = iban,
            ['@id'] = idStr
        }, function(result)
            if result and #result > 0 then
                if txType == 'deposit' then
                    MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                        ['@amount'] = math.floor(amount),
                        ['@iban'] = iban,
                        ['@id'] = idStr
                    })
                else
                    MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', {
                        ['@amount'] = math.floor(amount),
                        ['@iban'] = iban,
                        ['@id'] = idStr
                    })
                end
            else
                MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', {
                    ['@revenus'] = (txType == 'deposit' and math.floor(amount) or 0),
                    ['@depenses'] = (txType == 'withdraw' and math.floor(amount) or 0),
                    ['@accountId'] = iban
                })
            end
        end)
    end)
end)


RegisterServerEvent('bank:createAccount')
AddEventHandler('bank:createAccount', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    MySQL.Async.execute(
        'INSERT INTO bank_accounts (owner, name, iban, pin, balance) VALUES (@owner, @name, @iban, @pin, @balance)',
        {
            ['@owner'] = xPlayer.identifier,
            ['@name'] = data.name,
            ['@iban'] = data.iban,
            ['@pin'] = data.pin,
            ['@balance'] = 0
        }, function(rowsChanged)
            if rowsChanged > 0 then
                TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', xPlayer.source, data.iban, data.pin,
                data.name)
            end
        end)
end)

-- RegisterCommand('GetCB', function(source, args, rawCommand)
--     local idAccount = args[1]

--     MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE id = @idAccount', {
--         ['@idAccount'] = idAccount,
--     }, function(result)
--         if result[1] then
--             exports.ox_inventory:AddItem(source, "cb", 1, {
--                 iban = result[1].iban,
--                 pin = result[1].pin,
--                 name = result[1].name,
--             })
--         end
--     end)
-- end, false)

RegisterServerEvent('bank:changeAccountIbanDatas')
AddEventHandler('bank:changeAccountIbanDatas', function(data)
    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE iban = @iban', {
        ['@iban'] = data.new
    }, function(result)
        if result[1] then
            SendNotificationPlayer(source, 'Ce compte bancaire existe déjà.')
        else
            MySQL.Async.execute('UPDATE bank_accounts SET iban = @iban WHERE iban = @oldIban', {
                ['@iban'] = data.new,
                ['@oldIban'] = data.old,
            })

            TriggerEvent(GetCurrentResourceName() .. ':changeData', source, 'iban', data.old, data.new)
        end
    end)
end)

RegisterServerEvent('bank:changeAccountPinDatas')
AddEventHandler('bank:changeAccountPinDatas', function(data)
    MySQL.Async.execute('UPDATE bank_accounts SET pin = @pin WHERE iban = @iban', {
        ['@pin'] = data.new,
        ['@iban'] = data.iban,
    })
    TriggerEvent(GetCurrentResourceName() .. ':changeData', source, 'pin', data.old, data.new)
end)

RegisterServerEvent('bank:changeAccountNameDatas')
AddEventHandler('bank:changeAccountNameDatas', function(data)
    MySQL.Async.execute('UPDATE bank_accounts SET name = @name WHERE iban = @iban', {
        ['@name'] = data.new,
        ['@iban'] = data.iban,
    })
    TriggerEvent(GetCurrentResourceName() .. ':changeData', source, 'name', data.old, data.new)
end)

local function isPlayerBoss(xPlayer)
    if not xPlayer or not xPlayer.getJob then return false end
    local job = xPlayer.getJob()
    if not job then return false end
    if job.grade_name and job.grade_name == 'boss' then return true end
    if job.grade_label and string.lower(job.grade_label) == 'boss' then return true end
    if job.isboss == true or job.isBoss == true then return true end
    return false
end

local function isAdminOrDev(xPlayer)
    if not xPlayer then return false end
    local group = xPlayer.getGroup and xPlayer.getGroup()
    if type(group) == 'string' then
        group = string.lower(group)
        if group == 'superadmin' or group == '_dev' or group == 'admin' then return true end
    end
    return false
end

        MySQL.Async.execute([[ALTER TABLE bank_accounts ADD COLUMN IF NOT EXISTS frozen TINYINT(1) NOT NULL DEFAULT 0;]], {}, function() end)

RegisterCommand('createsocietybank', function(source, args, raw)
    if source == 0 then
        print('[fb_bankv2] Cette commande ne peut pas être utilisée depuis la console serveur.')
        return
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not (isPlayerBoss(xPlayer) or isAdminOrDev(xPlayer)) then
        SendNotificationPlayer(source, "Vous devez être patron, superadmin ou _dev pour créer un compte société.")
        return
    end

    local iban = args[1]
    local pin = args[2]
    local name = table.concat(args, ' ', 3)

    if not iban or not pin or pin:len() ~= 4 or not tonumber(pin) then
        SendNotificationPlayer(source, "Usage: /createsocietybank <iban> <pin(4 chiffres)> <nom du compte>")
        return
    end
    iban = string.upper(iban)
    if not iban:find('^SOC%-%d+$') then
        SendNotificationPlayer(source, "IBAN société invalide. Utilisez SOC-<chiffres>.")
        return
    end
    if name == nil or name == '' then
        local job = xPlayer.getJob and xPlayer.getJob() or nil
        name = ((job and job.label) or 'Société') .. ' - Compte'
    end

    MySQL.Async.fetchAll('SELECT owner, name FROM bank_accounts WHERE iban = @iban LIMIT 1', {
        ['@iban'] = iban
    }, function(result)
        if result and #result > 0 then
            local owner = tostring(result[1].owner or '')
            local accName = result[1].name or 'Entreprise'
            if owner:sub(1, 8) == 'society:' then
                local jobName = owner:sub(9)
                SendNotificationPlayer(source, ('IBAN déjà choisi pour une entreprise: %s @%s'):format(accName, jobName))
            else
                SendNotificationPlayer(source, 'Cet IBAN existe déjà, choisissez-en un autre.')
            end
            return
        end

        local job = xPlayer.getJob and xPlayer.getJob() or nil
        local owner = ('society:%s'):format(job and job.name or 'unknown')

        MySQL.Async.execute(
            'INSERT INTO bank_accounts (owner, name, iban, pin, balance) VALUES (@owner, @name, @iban, @pin, @balance)',
            {
                ['@owner'] = owner,
                ['@name'] = name,
                ['@iban'] = iban,
                ['@pin'] = pin,
                ['@balance'] = 0
            }, function(rowsChanged)
                if rowsChanged and rowsChanged > 0 then
                    TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', xPlayer.source, iban, pin, name)
                    SendNotificationPlayer(source, ('Compte société créé: %s (%s)'):format(name, iban))
                else
                    SendNotificationPlayer(source, 'Erreur lors de la création du compte société.')
                end
            end)
    end)
end, false)

-- /givesocietycb <iban> pour give cb
RegisterCommand('givesocietycb', function(source, args, raw)
    if source == 0 then
        print('[fb_bankv2] Cette commande ne peut pas être utilisée depuis la console serveur.')
        return
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not isPlayerBoss(xPlayer) then
        SendNotificationPlayer(source, "Vous devez être patron pour récupérer une CB société.")
        return
    end

    if not (isPlayerBoss(xPlayer) or isAdminOrDev(xPlayer)) then
        SendNotificationPlayer(source, "Vous devez être patron, superadmin ou _dev pour créer un compte société.")
        return
    end

    local iban = args[1]
    if not iban then
        SendNotificationPlayer(source, "Usage: /givesocietycb <iban>")
        return
    end

    local job = xPlayer.getJob and xPlayer.getJob() or nil
    local owner = ('society:%s'):format(job and job.name or 'unknown')

    MySQL.Async.fetchAll('SELECT * FROM bank_accounts WHERE iban = @iban AND owner = @owner', {
        ['@iban'] = iban,
        ['@owner'] = owner
    }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(source, 'Aucun compte société trouvé pour cet IBAN et votre métier.')
            return
        end
        local account = result[1]
        TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', xPlayer.source, account.iban, account.pin, account.name)
        SendNotificationPlayer(source, ('CB société attribuée: %s'):format(account.name))
    end)
end, false)

RegisterServerEvent('bank:createSocietyAccount')
AddEventHandler('bank:createSocietyAccount', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not (isPlayerBoss(xPlayer) or isAdminOrDev(xPlayer)) then
        SendNotificationPlayer(source, "Vous devez être patron, superadmin ou _dev pour créer un compte société.")
        return
    end

    local iban = data and data.iban
    local pin = data and tostring(data.pin or '')
    local name = data and data.name or ''
    local overrideJob = data and data.job 

    if not iban or iban == '' or not pin or pin:len() ~= 4 or not tonumber(pin) then
        SendNotificationPlayer(source, "Champs invalides. IBAN requis, PIN à 4 chiffres requis.")
        return
    end
    iban = string.upper(iban)
    if not iban:find('^SOC%-%d+$') then
        SendNotificationPlayer(source, "IBAN société invalide. Utilisez SOC-<chiffres>.")
        return
    end
    if name == '' then
        local job = xPlayer.getJob and xPlayer.getJob() or nil
        name = ((job and job.label) or 'Société') .. ' - Compte'
    end

    MySQL.Async.fetchAll('SELECT owner, name FROM bank_accounts WHERE iban = @iban LIMIT 1', { ['@iban'] = iban }, function(result)
        if result and #result > 0 then
            local owner = tostring(result[1].owner or '')
            local accName = result[1].name or 'Entreprise'
            if owner:sub(1, 8) == 'society:' then
                local jobName = owner:sub(9)
                SendNotificationPlayer(source, ('IBAN déjà choisi pour une entreprise: %s @%s'):format(accName, jobName))
            else
                SendNotificationPlayer(source, 'Cet IBAN existe déjà, choisissez-en un autre.')
            end
            return
        end

        local job = xPlayer.getJob and xPlayer.getJob() or nil
        local jobName = job and job.name or 'unknown'
        if overrideJob and overrideJob ~= '' and isAdminOrDev(xPlayer) then
            jobName = overrideJob
        end
        local owner = ('society:%s'):format(jobName)

        MySQL.Async.execute(
            'INSERT INTO bank_accounts (owner, name, iban, pin, balance) VALUES (@owner, @name, @iban, @pin, @balance)',
            {
                ['@owner'] = owner,
                ['@name'] = name,
                ['@iban'] = iban,
                ['@pin'] = pin,
                ['@balance'] = 0
            }, function(rowsChanged)
                if rowsChanged and rowsChanged > 0 then
                    TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', xPlayer.source, iban, pin, name)
                    SendNotificationPlayer(source, ('Compte société créé: %s (%s) [owner=%s]'):format(name, iban, owner))
                else
                    SendNotificationPlayer(source, 'Erreur lors de la création du compte société.')
                end
            end)
    end)
end)

ESX.RegisterServerCallback('bank:isAdminOrDev', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    cb(isAdminOrDev(xPlayer))
end)

ESX.RegisterServerCallback('bank:getAllAccounts', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        cb({})
        return
    end
    MySQL.Async.fetchAll('SELECT id, owner, name, iban, balance, frozen, overdraft_limit, currency, account_type FROM bank_accounts ORDER BY id DESC', {}, function(result)
        cb(result or {})
    end)
end)

RegisterServerEvent('bank:adminAddMoney')
AddEventHandler('bank:adminAddMoney', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end

    local iban = data and data.iban
    local amount = tonumber(data and data.amount)
    if not iban or not amount or amount <= 0 then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end

    MySQL.Async.fetchAll('SELECT id, name FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(source, 'Compte introuvable.')
            return
        end
        local account = result[1]
        local idStr = tostring(account.id)
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', {
            ['@amount'] = math.floor(amount),
            ['@id'] = account.id
        }, function(rows)
            if rows and rows > 0 then
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                    ['@accountId'] = idStr,
                    ['@reason'] = 'Dépôt admin',
                    ['@more'] = 'by staff',
                    ['@montant'] = math.floor(amount),
                    ['@type'] = 'deposit'
                })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = @id AND date = CURDATE()', { ['@id'] = idStr }, function(dres)
                    if dres and #dres > 0 then
                        MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE accountId = @id AND date = CURDATE()', { ['@amount'] = math.floor(amount), ['@id'] = idStr })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @id)', { ['@revenus'] = math.floor(amount), ['@depenses'] = 0, ['@id'] = idStr })
                    end
                end)
                -- MAJ HUD du propriétaire si connecté (post-update)
                MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = account.id }, function(bres)
                    if bres and bres[1] and type(bres[1].owner) == 'string' then
                        updateHudForOwner(bres[1].owner, tonumber(bres[1].balance) or 0)
                    end
                end)
                SendNotificationPlayer(source, ('~g~+%d$ ajoutés sur %s'):format(math.floor(amount), account.name))
            else
                SendNotificationPlayer(source, '~r~Échec de la mise à jour du solde.')
            end
        end)
    end)
end)

RegisterServerEvent('bank:adminGiveCB')
AddEventHandler('bank:adminGiveCB', function(data)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(_src, 'Accès refusé.')
        return
    end

    local iban = (type(data) == 'table' and data.iban) or data
    if not iban or iban == '' then
        SendNotificationPlayer(_src, 'IBAN manquant.')
        return
    end

    MySQL.Async.fetchAll('SELECT iban, pin, name FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(_src, 'Compte introuvable.')
            return
        end
        local a = result[1]
        TriggerEvent(GetCurrentResourceName() .. ':giveCreditCard', _src, a.iban, a.pin, a.name)
        SendNotificationPlayer(_src, ('CB attribuée pour le compte ~b~%s'):format(a.name))
    end)
end)

RegisterServerEvent('bank:adminWithdrawMoney')
AddEventHandler('bank:adminWithdrawMoney', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end

    local iban = data and data.iban
    local amount = tonumber(data and data.amount)
    if not iban or not amount or amount <= 0 then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end

    MySQL.Async.fetchAll('SELECT id, name, balance, overdraft_limit FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(source, 'Compte introuvable.')
            return
        end
        local account = result[1]
        local limit = tonumber(account.overdraft_limit or 0) or 0
        if (tonumber(account.balance or 0) + limit) < math.floor(amount) then
            SendNotificationPlayer(source, 'Solde insuffisant pour ce retrait.')
            return
        end
        local idStr = tostring(account.id)
        MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', {
            ['@amount'] = math.floor(amount),
            ['@id'] = account.id
        }, function(rows)
            if rows and rows > 0 then
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                    ['@accountId'] = idStr,
                    ['@reason'] = 'Retrait admin',
                    ['@more'] = 'by staff',
                    ['@montant'] = math.floor(amount),
                    ['@type'] = 'withdraw'
                })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = @id AND date = CURDATE()', { ['@id'] = idStr }, function(dres)
                    if dres and #dres > 0 then
                        MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE accountId = @id AND date = CURDATE()', { ['@amount'] = math.floor(amount), ['@id'] = idStr })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @id)', { ['@revenus'] = 0, ['@depenses'] = math.floor(amount), ['@id'] = idStr })
                    end
                end)
                -- MAJ HUD du propriétaire si connecté (post-update)
                MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = account.id }, function(bres)
                    if bres and bres[1] and type(bres[1].owner) == 'string' then
                        updateHudForOwner(bres[1].owner, tonumber(bres[1].balance) or 0)
                    end
                end)
                SendNotificationPlayer(source, ('~r~-%d$ retirés depuis %s'):format(math.floor(amount), account.name))
            else
                SendNotificationPlayer(source, '~r~Échec de la mise à jour du solde.')
            end
        end)
    end)
end)

RegisterServerEvent('bank:adminToggleFreeze')
AddEventHandler('bank:adminToggleFreeze', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end
    local iban = data and data.iban
    local state = data and data.state
    if not iban or type(state) ~= 'boolean' then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end

    MySQL.Async.execute('UPDATE bank_accounts SET frozen = @frozen WHERE iban = @iban', {
        ['@frozen'] = state and 1 or 0,
        ['@iban'] = iban
    }, function(rows)
        if rows and rows > 0 then
            SendNotificationPlayer(source, state and 'Compte gelé.' or 'Compte dégelé.')
        else
            SendNotificationPlayer(source, 'Compte introuvable.')
        end
    end)
end)

RegisterServerEvent('bank:adminDeleteAccount')
AddEventHandler('bank:adminDeleteAccount', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end
    local iban = data and data.iban
    if not iban or iban == '' then
        SendNotificationPlayer(source, 'IBAN manquant.')
        return
    end

    MySQL.Async.fetchAll('SELECT id, name FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(source, 'Compte introuvable.')
            return
        end
        local idStr = tostring(result[1].id)
        local accName = result[1].name
        MySQL.Async.execute('DELETE FROM bank_transactions WHERE accountId = @id OR accountId = @iban', { ['@id'] = idStr, ['@iban'] = iban })
        MySQL.Async.execute('DELETE FROM bank_datas WHERE accountId = @id OR accountId = @iban', { ['@id'] = idStr, ['@iban'] = iban })
        MySQL.Async.execute('DELETE FROM bank_accounts WHERE id = @id', { ['@id'] = idStr }, function(rows)
            if rows and rows > 0 then
                SendNotificationPlayer(source, ('Compte supprimé: ~b~%s (~y~%s~s~)'):format(accName, iban))
            else
                SendNotificationPlayer(source, '~r~Échec de la suppression du compte.')
            end
        end)
    end)
end)
RegisterServerEvent('bank:adminSetMoney')
AddEventHandler('bank:adminSetMoney', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end
    local iban = data and data.iban
    local amount = tonumber(data and data.amount)
    if not iban or amount == nil or amount < 0 then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end
    MySQL.Async.fetchAll('SELECT id, name, balance FROM bank_accounts WHERE iban = @iban', { ['@iban'] = iban }, function(result)
        if not result or #result == 0 then
            SendNotificationPlayer(source, 'Compte introuvable.')
            return
        end
        local account = result[1]
        local idStr = tostring(account.id)
        local current = tonumber(account.balance) or 0
        local target = math.floor(amount)
        local delta = target - current
        MySQL.Async.execute('UPDATE bank_accounts SET balance = @balance WHERE id = @id', {
            ['@balance'] = target,
            ['@id'] = account.id
        }, function(rows)
            if rows and rows > 0 then
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', {
                    ['@accountId'] = idStr,
                    ['@reason'] = 'Réglage solde admin',
                    ['@more'] = 'by staff',
                    ['@montant'] = math.abs(delta),
                    ['@type'] = (delta >= 0 and 'deposit' or 'withdraw')
                })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = @id AND date = CURDATE()', { ['@id'] = idStr }, function(dres)
                    if dres and #dres > 0 then
                        if delta >= 0 then
                            MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE accountId = @id AND date = CURDATE()', { ['@amount'] = math.abs(delta), ['@id'] = idStr })
                        else
                            MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE accountId = @id AND date = CURDATE()', { ['@amount'] = math.abs(delta), ['@id'] = idStr })
                        end
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @id)', { ['@revenus'] = (delta >= 0 and math.abs(delta) or 0), ['@depenses'] = (delta < 0 and math.abs(delta) or 0), ['@id'] = idStr })
                    end
                end)
                MySQL.Async.fetchAll('SELECT owner, balance FROM bank_accounts WHERE id = @id', { ['@id'] = account.id }, function(bres)
                    if bres and bres[1] and type(bres[1].owner) == 'string' then
                        updateHudForOwner(bres[1].owner, tonumber(bres[1].balance) or 0)
                    end
                end)
                SendNotificationPlayer(source, ('Solde défini à ~g~$%d~s~ sur %s'):format(target, account.name))
            else
                SendNotificationPlayer(source, '~r~Échec de la mise à jour du solde.')
            end
        end)
    end)
end)

RegisterServerEvent('bank:adminSetOverdraft')
AddEventHandler('bank:adminSetOverdraft', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end
    local iban = data and data.iban
    local limit = tonumber(data and data.limit)
    if not iban or limit == nil or limit < 0 then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end
    MySQL.Async.execute('UPDATE bank_accounts SET overdraft_limit = @limit WHERE iban = @iban', { ['@limit'] = math.floor(limit), ['@iban'] = iban }, function(rows)
        if rows and rows > 0 then
            SendNotificationPlayer(source, ('Découvert autorisé défini à ~y~$%d'):format(math.floor(limit)))
        else
            SendNotificationPlayer(source, 'Compte introuvable.')
        end
    end)
end)

RegisterServerEvent('bank:adminSetCurrency')
AddEventHandler('bank:adminSetCurrency', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Accès refusé.')
        return
    end
    local iban = data and data.iban
    local currency = data and tostring(data.currency or '')
    if not iban or currency == '' then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end
    MySQL.Async.execute('UPDATE bank_accounts SET currency = @currency WHERE iban = @iban', { ['@currency'] = currency, ['@iban'] = iban }, function(rows)
        if rows and rows > 0 then
            SendNotificationPlayer(source, ('Devise mise à jour: %s'):format(currency))
        else
            SendNotificationPlayer(source, 'Compte introuvable.')
        end
    end)
end)

RegisterServerEvent('bank:adminSetType')
AddEventHandler('bank:adminSetType', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Acc�s refus�.')
        return
    end
    local iban = data and data.iban
    local accType = data and tostring(data.type or '')
    if not iban or accType == '' then
        SendNotificationPlayer(source, 'Param�tres invalides.')
        return
    end
    MySQL.Async.execute('UPDATE bank_accounts SET account_type = @type WHERE iban = @iban', { ['@type'] = accType, ['@iban'] = iban }, function(rows)
        if rows and rows > 0 then
            SendNotificationPlayer(source, ('Type de compte mis à jour: %s'):format(accType))
        else
            SendNotificationPlayer(source, 'Compte introuvable.')
        end
    end)
end)

RegisterServerEvent('bank:adminTransferMoney')
AddEventHandler('bank:adminTransferMoney', function(data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not isAdminOrDev(xPlayer) then
        SendNotificationPlayer(source, 'Acc�s refus�.')
        return
    end
    local fromIban = data and data.from
    local toIban = data and data.to
    local amount = tonumber(data and data.amount)
    if not fromIban or not toIban or not amount or amount <= 0 then
        SendNotificationPlayer(source, 'Paramètres invalides.')
        return
    end
    MySQL.Async.fetchAll('SELECT id, owner, name, iban, balance, frozen, overdraft_limit FROM bank_accounts WHERE iban = @iban', { ['@iban'] = fromIban }, function(srcRes)
        if not srcRes or #srcRes == 0 then SendNotificationPlayer(source, 'Compte source introuvable.') return end
        local srcAcc = srcRes[1]
        if tonumber(srcAcc.frozen or 0) == 1 then SendNotificationPlayer(source, 'Compte source gelé.') return end
        local limit = tonumber(srcAcc.overdraft_limit or 0) or 0
        if ((tonumber(srcAcc.balance or 0) or 0) + limit) < math.floor(amount) then SendNotificationPlayer(source, 'Solde insuffisant.') return end
        MySQL.Async.fetchAll('SELECT id, owner, name, iban, balance, frozen FROM bank_accounts WHERE iban = @iban', { ['@iban'] = toIban }, function(dstRes)
            if not dstRes or #dstRes == 0 then SendNotificationPlayer(source, 'Compte destinataire introuvable.') return end
            local dstAcc = dstRes[1]
            if tonumber(dstAcc.frozen or 0) == 1 then SendNotificationPlayer(source, 'Compte destinataire gelé.') return end
            local amt = math.floor(amount)
            MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id', { ['@amount'] = amt, ['@id'] = srcAcc.id })
            MySQL.Async.execute('UPDATE bank_accounts SET balance = balance + @amount WHERE id = @id', { ['@amount'] = amt, ['@id'] = dstAcc.id })
            local srcIdStr = tostring(srcAcc.id)
            local dstIdStr = tostring(dstAcc.id)
            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', { ['@accountId'] = srcIdStr, ['@reason'] = 'Virement admin sortant', ['@more'] = dstAcc.iban, ['@montant'] = amt, ['@type'] = 'transfer_out' })
            MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (@accountId, @reason, @more, @montant, @type, NOW())', { ['@accountId'] = dstIdStr, ['@reason'] = 'Virement admin entrant', ['@more'] = srcAcc.iban, ['@montant'] = amt, ['@type'] = 'transfer_in' })
            MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@iban'] = srcAcc.iban, ['@id'] = srcIdStr }, function(d1)
                if d1 and #d1 > 0 then
                    MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@amount'] = amt, ['@iban'] = srcAcc.iban, ['@id'] = srcIdStr })
                else
                    MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', { ['@revenus'] = 0, ['@depenses'] = amt, ['@accountId'] = srcAcc.iban })
                end
            end)
            MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@iban'] = dstAcc.iban, ['@id'] = dstIdStr }, function(d2)
                if d2 and #d2 > 0 then
                    MySQL.Async.execute('UPDATE bank_datas SET revenus = revenus + @amount WHERE (accountId = @iban OR accountId = @id) AND date = CURDATE()', { ['@amount'] = amt, ['@iban'] = dstAcc.iban, ['@id'] = dstIdStr })
                else
                    MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', { ['@revenus'] = amt, ['@depenses'] = 0, ['@accountId'] = dstAcc.iban })
                end
            end)
            if srcAcc.owner and type(srcAcc.owner) == 'string' then updateHudForOwner(srcAcc.owner, (tonumber(srcAcc.balance or 0) or 0) - amt) end
            if dstAcc.owner and type(dstAcc.owner) == 'string' then updateHudForOwner(dstAcc.owner, (tonumber(dstAcc.balance or 0) or 0) + amt) end
            SendNotificationPlayer(source, ('Virement effectué: ~r~-%d$ -> ~g~+%d$'):format(amt, amt))
        end)
    end)
end)

exports('AddSocietyMoney', function(societyName, amount, reason, cb)
    local owner = 'society:' .. societyName
    MySQL.Async.fetchAll('SELECT iban FROM bank_accounts WHERE owner = @owner LIMIT 1', {
        ['@owner'] = owner
    }, function(result)
        if result and result[1] then
            creditAccountByIban(result[1].iban, amount, reason or 'D�p�t Soci�t�', function(success)
                if cb then cb(success) end
            end)
        else
            -- Create society account if it doesn't exist
            local iban = generateIban()
            local pin = generatePin()
            local name = 'Soci�t� ' .. (societyName:gsub("^%l", string.upper))
            
            MySQL.Async.execute('INSERT INTO bank_accounts (owner, name, iban, pin, balance, account_type) VALUES (@owner, @name, @iban, @pin, @balance, @account_type)', {
                ['@owner'] = owner,
                ['@name'] = name,
                ['@iban'] = iban,
                ['@pin'] = pin,
                ['@balance'] = 0,
                ['@account_type'] = 'society'
            }, function(rows)
                if rows and rows > 0 then
                    print(('[fb_bankv2] Compte soci�t� cr�� pour %s (IBAN: %s)'):format(societyName, iban))
                    creditAccountByIban(iban, amount, reason or 'D�p�t Soci�t�', function(success)
                        if cb then cb(success) end
                    end)
                else
                    print(('[fb_bankv2] AddSocietyMoney: Erreur cr�ation compte pour %s'):format(societyName))
                    if cb then cb(false) end
                end
            end)
        end
    end)
end)

