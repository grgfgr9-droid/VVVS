if Config.Framework ~= "esx" then
    return
end

while not ESX do
    Wait(500)
    debugprint("Money: Waiting for ESX to load")
end

function GetBalance(source, accountId)
    local xPlayer = ESX.GetPlayerFromId(source)
    if accountId ~= nil then
        local row = MySQL.single.await("SELECT balance FROM bank_accounts WHERE id = ? OR iban = ? LIMIT 1", { accountId, accountId })
        if row and row.balance ~= nil then
            return tonumber(row.balance) or 0
        end
    end
    return xPlayer?.getAccount("bank")?.money or 0
end

function AddMoney(source, amount)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or amount < 0 then
        return false
    end
    local amt = math.floor(amount + 0.5)
    local acc = MySQL.single.await("SELECT id, iban, balance FROM bank_accounts WHERE owner = ? ORDER BY id ASC LIMIT 1", { xPlayer.identifier })
    if acc and acc.id then
        MySQL.update.await("UPDATE bank_accounts SET balance = balance + ? WHERE id = ?", { amt, acc.id })
        local idStr = tostring(acc.id)
        MySQL.insert.await("INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (?, ?, ?, ?, ?, NOW())", { idStr, "LB Phone", "wallet", amt, "deposit" })
        local hasData = MySQL.scalar.await("SELECT 1 FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { acc.iban, idStr }) == 1
        if hasData then
            MySQL.update.await("UPDATE bank_datas SET revenus = revenus + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { amt, acc.iban, idStr })
        else
            MySQL.insert.await("INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)", { amt, 0, acc.iban })
        end
        local nb = MySQL.single.await("SELECT balance FROM bank_accounts WHERE id = ?", { acc.id })
        local newBalance = nb and tonumber(nb.balance) or nil
        if newBalance then
            TriggerClientEvent("esx:setAccountMoney", source, "bank", newBalance)
        end
        return true
    end
    xPlayer.addAccountMoney("bank", amt)
    return true
end

function AddMoneyOffline(identifier, amount)
    if not identifier or amount <= 0 then
        return false
    end
    local amt = math.floor(amount + 0.5)
    local acc = MySQL.single.await("SELECT id, iban FROM bank_accounts WHERE owner = ? ORDER BY id ASC LIMIT 1", { identifier })
    if acc and acc.id then
        MySQL.update.await("UPDATE bank_accounts SET balance = balance + ? WHERE id = ?", { amt, acc.id })
        local idStr = tostring(acc.id)
        MySQL.insert.await("INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (?, ?, ?, ?, ?, NOW())", { idStr, "LB Phone", "wallet_offline", amt, "deposit" })
        local hasData = MySQL.scalar.await("SELECT 1 FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { acc.iban, idStr }) == 1
        if hasData then
            MySQL.update.await("UPDATE bank_datas SET revenus = revenus + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { amt, acc.iban, idStr })
        else
            MySQL.insert.await("INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)", { amt, 0, acc.iban })
        end
        local src = GetSourceFromIdentifier and GetSourceFromIdentifier(identifier)
        if src then
            local nb = MySQL.single.await("SELECT balance FROM bank_accounts WHERE id = ?", { acc.id })
            local newBalance = nb and tonumber(nb.balance) or nil
            if newBalance then
                TriggerClientEvent("esx:setAccountMoney", src, "bank", newBalance)
            end
        end
        return true
    end
    return MySQL.update.await("UPDATE users SET accounts = JSON_SET(accounts, '$.bank', JSON_EXTRACT(accounts, '$.bank') + ?) WHERE identifier = ?", { amt, identifier }) > 0
end

function RemoveMoney(source, amount, accountId)
    if amount < 0 then
        return false
    end
    local xPlayer = ESX.GetPlayerFromId(source)
    local amt = math.floor(amount + 0.5)
    if accountId ~= nil then
    local acc = MySQL.single.await("SELECT id, owner, iban, balance FROM bank_accounts WHERE id = ? OR iban = ? LIMIT 1", { accountId, accountId })
        if not acc or not acc.id then
            return false
        end
        if tonumber(acc.balance or 0) < amt then
            return false
        end
        MySQL.update.await("UPDATE bank_accounts SET balance = balance - ? WHERE id = ?", { amt, acc.id })
        local idStr = tostring(acc.id)
        MySQL.insert.await("INSERT INTO bank_transactions (accountId, reason, more, montant, type, date) VALUES (?, ?, ?, ?, ?, NOW())", { idStr, "LB Phone", "wallet", amt, "withdraw" })
        local hasData = MySQL.scalar.await("SELECT 1 FROM bank_datas WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { acc.iban, idStr }) == 1
        if hasData then
            MySQL.update.await("UPDATE bank_datas SET depenses = depenses + ? WHERE (accountId = ? OR accountId = ?) AND date = CURDATE()", { amt, acc.iban, idStr })
        else
            MySQL.insert.await("INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (?, ?, CURDATE(), ?)", { 0, amt, acc.iban })
        end
        local nb = MySQL.single.await("SELECT balance, owner FROM bank_accounts WHERE id = ?", { acc.id })
        local newBalance = nb and tonumber(nb.balance) or nil
        if newBalance and type(acc.owner) == "string" and acc.owner:sub(1, 8) == "license:" then
            TriggerClientEvent("esx:setAccountMoney", source, "bank", newBalance)
        end
        return true
    end
    if not xPlayer or GetBalance(source) < amt then
        return false
    end
    xPlayer.removeAccountMoney("bank", amt)
    return true
end
