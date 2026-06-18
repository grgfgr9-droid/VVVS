---Adds a transaction to the wallet app and sends a notification
---@param phoneNumber string
---@param amount number
---@param company string
---@param logo? string
---@return nil
function AddTransaction(phoneNumber, amount, company, logo)
    if not phoneNumber or not amount or not company then
        return
    end

    MySQL.insert.await("INSERT INTO phone_wallet_transactions (phone_number, amount, company, logo) VALUES (@phoneNumber, @amount, @company, @logo)", {
        ["@phoneNumber"] = phoneNumber,
        ["@amount"] = amount,
        ["@company"] = company,
        ["@logo"] = logo
    })

    local source = GetSourceFromNumber(phoneNumber)
    local content = (amount < 0 and "-" or "") .. Config.CurrencyFormat:format(SeperateNumber(math.abs(amount)))

    SendNotification(phoneNumber, {
        app = "Wallet",
        title = company,
        content = content,
        thumbnail = logo
    })

    TriggerEvent("lb-phone:onAddTransaction", amount > 0 and "received" or "paid", phoneNumber, amount, company, logo)

    Log("Wallet", source or nil, amount > 0 and "success" or "error", L("BACKEND.LOGS." .. (amount > 0 and "RECEIVED" or "PAID") .. "_TITLE", { amount = math.abs(amount) }), L("BACKEND.LOGS.TRANSACTION", {
        number = FormatNumber(phoneNumber),
        amount = amount,
        company = company
    }), logo)

    if not source then
        return
    end

    TriggerClientEvent("phone:wallet:addTransaction", source, {
        amount = amount,
        company = company,
        logo = logo,
        timestamp = os.time()
    })
end

exports("AddTransaction", AddTransaction)

---@param phoneNumber string
---@param page? number
---@param perPage? number
local function GetTransactions(phoneNumber, page, perPage)
    page = math.max(page or 0, 0)
    perPage = math.max(perPage or 5, 1)

    return MySQL.query.await([[
        SELECT amount, company, logo, `timestamp`
        FROM phone_wallet_transactions
        WHERE phone_number = ?

        ORDER BY `timestamp` DESC

        LIMIT ?, ?
    ]], { phoneNumber, (page or 0) * perPage, perPage })
end

if not _G.__LB_WALLET_CB_GETBALANCE then
    _G.__LB_WALLET_CB_GETBALANCE = true
    BaseCallback("wallet:getBalance", function(source, phoneNumber, accountId)
        return GetBalance(source, accountId)
    end)
end
    
---@param page number
---@param recent? true
if not _G.__LB_WALLET_CB_GETTRANSACTIONS then
    _G.__LB_WALLET_CB_GETTRANSACTIONS = true
    BaseCallback("wallet:getTransactions", function(source, phoneNumber, page, recent)
        return GetTransactions(phoneNumber, page, recent and 5 or 25)
    end)
end

if not _G.__LB_WALLET_CB_GETACCOUNTS then
    _G.__LB_WALLET_CB_GETACCOUNTS = true
    BaseCallback("wallet:getAccounts", function(source, phoneNumber)
    local identifier = GetIdentifier(source)
    if not identifier then return {} end

    local xPlayer = ESX and ESX.GetPlayerFromId and ESX.GetPlayerFromId(source) or nil
    local altId = xPlayer and (xPlayer.identifier ~= identifier and xPlayer.identifier or nil) or nil

    local accounts = MySQL.query.await(
        "SELECT id, name, iban, balance, owner FROM bank_accounts WHERE owner = ? ORDER BY id",
        { identifier }
    ) or {}

    if #accounts == 0 and altId then
        accounts = MySQL.query.await(
            "SELECT id, name, iban, balance, owner FROM bank_accounts WHERE owner = ? ORDER BY id",
            { altId }
        ) or {}
        if #accounts > 0 then
            for i = 1, #accounts do
                local a = accounts[i]
                MySQL.update.await("UPDATE bank_accounts SET owner = ? WHERE id = ?", { identifier, a.id })
                accounts[i].owner = identifier
            end
        end
    end

    if #accounts == 0 and ESX and ESX.GetPlayerFromId then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer then
            local function geniban()
                return ("CPT-%06d"):format(math.random(0, 999999))
            end
            local function genpin()
                return ("%04d"):format(math.random(0, 9999))
            end
            local iban = geniban()
            for i = 1, 5 do
                local exists = MySQL.scalar.await("SELECT 1 FROM bank_accounts WHERE iban = ?", { iban }) == 1
                if not exists then break end
                iban = geniban()
            end
            local pin = genpin()
            local name = (xPlayer.getName and xPlayer.getName() or "Compte Personnel") .. " - Compte"
            MySQL.insert.await(
                "INSERT INTO bank_accounts (owner, name, iban, pin, balance) VALUES (?, ?, ?, ?, 0)",
                { identifier, name, iban, pin }
            )
            accounts = MySQL.query.await(
                "SELECT id, name, iban, balance, owner FROM bank_accounts WHERE owner = ? ORDER BY id",
                { identifier }
            ) or {}
        end
    end

    local xPlayer = ESX and ESX.GetPlayerFromId and ESX.GetPlayerFromId(source) or nil
    local function isBoss(job)
        if not job then return false end
        if job.grade_name and job.grade_name == 'boss' then return true end
        if job.grade_label and string.lower(job.grade_label) == 'boss' then return true end
        if job.isboss == true or job.isBoss == true then return true end
        return false
    end

    if xPlayer and xPlayer.getJob then
        local job = xPlayer.getJob()
        if job and isBoss(job) and job.name then
            local societyOwner = 'society:' .. tostring(job.name)
            local societyAccounts = MySQL.query.await(
                "SELECT id, name, iban, balance FROM bank_accounts WHERE owner = ? ORDER BY id",
                { societyOwner }
            ) or {}
            for i = 1, #societyAccounts do
                accounts[#accounts + 1] = societyAccounts[i]
            end
        end
    end

        local list = {}
        for i = 1, #accounts do
            list[#list+1] = { id = accounts[i].id, name = accounts[i].name, iban = accounts[i].iban, balance = accounts[i].balance }
        end
        return list
    end)
end

if not _G.__LB_WALLET_CB_DOESNUMBEREXIST then
    _G.__LB_WALLET_CB_DOESNUMBEREXIST = true
    BaseCallback("wallet:doesNumberExist", function(source, phoneNumber, number)
    local sourceFromNumber = GetSourceFromNumber(number)

    if sourceFromNumber then
        return true
    end

    if Config.TransferOffline then
        return MySQL.scalar.await("SELECT 1 FROM phone_phones WHERE phone_number = ?", { number }) == 1
    end
    end, false)
end

---@param data { amount: number, phoneNumber: string, accountId?: number }
if not _G.__LB_WALLET_CB_SENDPAYMENT then
    _G.__LB_WALLET_CB_SENDPAYMENT = true
    BaseCallback("wallet:sendPayment", function(source, phoneNumber, data)
    amount = tonumber(data.amount)

    if not amount or amount <= 0 then
        return { success = false, reason = "INVALID_AMOUNT" }
    end

    if GetBalance(source, data.accountId) < amount then
        return { success = false, reason = "INSUFFICIENT_FUNDS" }
    end

    if type(Config.TransferLimits.Daily) == "number" and Config.TransferLimits.Daily > 0 then
        local spentToday = MySQL.scalar.await("SELECT -SUM(amount) FROM phone_wallet_transactions WHERE phone_number = ? AND amount < 0 AND `timestamp` > DATE_SUB(NOW(), INTERVAL 1 DAY)", { phoneNumber }) or 0

        if spentToday + amount > Config.TransferLimits.Daily then
            return { success = false, reason = "EXCEED_DAILY" }
        end
    elseif Config.TransferLimits.Daily then
        infoprint("error", "TransferLimits.Daily must be a number and greater than 0, or false.")
    end

    if type(Config.TransferLimits.Weekly) == "number" and Config.TransferLimits.Weekly > 0 then
        local spentWeek = MySQL.scalar.await("SELECT -SUM(amount) FROM phone_wallet_transactions WHERE phone_number = ? AND amount < 0 AND `timestamp` > DATE_SUB(NOW(), INTERVAL 7 DAY)", { phoneNumber }) or 0

        if spentWeek + amount > Config.TransferLimits.Weekly then
            return { success = false, reason = "EXCEED_WEEKLY" }
        end
    elseif Config.TransferLimits.Weekly then
        infoprint("error", "TransferLimits.Weekly must be a number and greater than 0, or false.")
    end

    local sendToSource = GetSourceFromNumber(data.phoneNumber)
    local added = false

    if sendToSource then
        if sendToSource ~= source then
            added = AddMoney(sendToSource, amount)
        else
            debugprint("Can't send money to yourself (source).", source, sendToSource)
        end
    elseif Config.TransferOffline then
        local identifier = GetIdentifier(source)
        local sendToIdentifier = MySQL.scalar.await("SELECT owner_id FROM phone_phones WHERE phone_number = ?", { data.phoneNumber })

        if sendToIdentifier and sendToIdentifier ~= identifier then
            added = AddMoneyOffline and AddMoneyOffline(sendToIdentifier, amount)
        elseif sendToIdentifier == identifier then
            debugprint("Can't send money to yourself (identifier).", identifier, sendToIdentifier)
        end
    end

    if not added then
        return { success = false, reason = "FAILED_ADD" }
    end

    RemoveMoney(source, amount, data.accountId)
    SendMessage(phoneNumber, data.phoneNumber, "<!SENT-PAYMENT-" .. amount .. "!>")

    GetContact(data.phoneNumber, phoneNumber, function(contact)
        if contact then
            AddTransaction(phoneNumber, -amount, contact.name, contact.avatar)
        else
            AddTransaction(phoneNumber, -amount, data.phoneNumber)
        end
    end)

    GetContact(phoneNumber, data.phoneNumber, function(contact)
        if contact then
            AddTransaction(data.phoneNumber, amount, contact.name, contact.avatar)
        else
            AddTransaction(data.phoneNumber, amount, phoneNumber)
        end
    end)

        return { success = true }
    end)
end
