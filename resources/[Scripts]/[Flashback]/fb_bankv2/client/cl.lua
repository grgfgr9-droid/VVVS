ESX = exports['es_extended']:getSharedObject()
visible = false
local lastIsATM = false

-- Ouverte fb_bankv2

function openBankInterface(isATM)
    lastIsATM = isATM
    local items = Config.GetAllItems()
    local accounts = {}
    local totalCards = 0
    local loadedCallbacks = 0

    for _, item in pairs(items) do
        if item.name == "cb" then totalCards = totalCards + 1 end
    end
    if totalCards == 0 then
        -- Fallback: charger les comptes depuis le serveur même sans CB
        ESX.TriggerServerCallback('bank:getBankAccounts', function(list)
            local srvAccounts = {}
            local toLoad = 0
            local loaded = 0
            local function done()
                loaded = loaded + 1
                if loaded >= toLoad then
                    for i = 1, #srvAccounts do
                        srvAccounts[i].transactions = normalizeTransactionDates(srvAccounts[i].transactions)
                    end
                    visible = true
                    SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, accounts = srvAccounts, isATM = isATM, creation = false })
                    SetNuiFocus(visible, visible)
                end
            end
            for _, a in ipairs(list or {}) do
                local acc = {
                    id = a.id or 0,
                    iban = a.iban,
                    name = a.name,
                    pin = a.pin or "",
                    balance = a.balance or 0,
                    transactions = {},
                    datas = {}
                }
                table.insert(srvAccounts, acc)
                toLoad = toLoad + 3
                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                    acc.transactions = transactions or {}
                    done()
                end, a.id)
                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                    acc.datas = datas or {}
                    done()
                end, a.id)
                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                    acc.balance = balance or acc.balance or 0
                    done()
                end, a.iban)
            end
            if toLoad == 0 then
                visible = true
                SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, accounts = {}, isATM = isATM, creation = false })
                SetNuiFocus(visible, visible)
            end
        end)
        return
    end

    local function checkAllLoaded()
        loadedCallbacks = loadedCallbacks + 1
        if loadedCallbacks == totalCards * 4 then 
            -- affiche les transactions
            for i = 1, #accounts do
                accounts[i].transactions = normalizeTransactionDates(accounts[i].transactions)
            end
            visible = true
            SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, accounts = accounts, isATM = isATM, creation = false })
            SetNuiFocus(visible, visible)
        end
    end

    for _, item in pairs(items) do
        if item.name == "cb" then
            local account = {
                id = 0,
                iban = item.metadata.iban,
                name = item.metadata.name,
                pin = item.metadata.pin,
                balance = 0,
                transactions = {},
                datas = {}
            }
            table.insert(accounts, account)
            local index = #accounts

            ESX.TriggerServerCallback('bank:getId', function(id)
                accounts[index].id = id or 0

                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                    accounts[index].transactions = transactions or {}
                    checkAllLoaded()
                end, id)

                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                    accounts[index].datas = datas or {}
                    checkAllLoaded()
                end, id)

                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                    accounts[index].balance = balance or 0
                    checkAllLoaded()
                end, item.metadata.iban)

                checkAllLoaded()
            end, item.metadata.iban)
        end
    end
end

-- Export client: ouvrir l'interface banque
exports('OpenATM', function()
    openBankInterface(true)
end)
exports('OpenBank', function()
    openBankInterface(false)
end)

local function openBankForOwner(owner, isATM)
    lastIsATM = isATM and true or false
    ESX.TriggerServerCallback('bank:getAccountsByOwner', function(list)
        local srvAccounts = {}
        local toLoad = 0
        local loaded = 0
        local function done()
            loaded = loaded + 1
            if loaded >= toLoad then
                for i = 1, #srvAccounts do
                    srvAccounts[i].transactions = normalizeTransactionDates(srvAccounts[i].transactions)
                end
                visible = true
                SendNUIMessage({ type = 'SET_VISIBILITY', visible = visible, accounts = srvAccounts, isATM = lastIsATM, creation = false })
                SetNuiFocus(visible, visible)
            end
        end
        for _, a in ipairs(list or {}) do
            local acc = { id = a.id or 0, iban = a.iban, name = a.name, pin = a.pin or '', balance = a.balance or 0, transactions = {}, datas = {} }
            table.insert(srvAccounts, acc)
            toLoad = toLoad + 3
            ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                acc.transactions = transactions or {}
                done()
            end, a.id)
            ESX.TriggerServerCallback('bank:getDatas', function(datas)
                acc.datas = datas or {}
                done()
            end, a.id)
            ESX.TriggerServerCallback('bank:getBalance', function(balance)
                acc.balance = balance or acc.balance or 0
                done()
            end, a.iban)
        end
        if toLoad == 0 then
            visible = true
            SendNUIMessage({ type = 'SET_VISIBILITY', visible = visible, accounts = {}, isATM = lastIsATM, creation = false })
            SetNuiFocus(visible, visible)
        end
    end, owner)
end

exports('OpenOwnerBank', function(owner)
    openBankForOwner(owner, false)
end)

local function drawMarkerIfClose(pos, type, message, playerCoords, distThreshold)
    distThreshold = distThreshold or 10.0
    local distance = #(playerCoords - vector3(pos.x, pos.y, pos.z))
    if distance < distThreshold then
        Marker(type, pos.x, pos.y, pos.z, message)
        return true
    end
    return false
end

-- format de date (pas toucher)
function formatDateTime(input)
    if input == nil then return 'N/A' end
    local s = tostring(input)
    if s == '' then return 'N/A' end
    local y, m, d, hh, mm, ss = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d):(%d%d)$')
    if y then return string.format('%s/%s/%s %s:%s:%s', d, m, y, hh, mm, ss) end
    local y2, m2, d2 = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    if y2 then return string.format('%s/%s/%s', d2, m2, y2) end
    local d3, m3, y3 = s:match('^(%d%d)/(%d%d)/(%d%d%d%d)$')
    if d3 then return string.format('%s/%s/%s', d3, m3, y3) end
    if s:match('^%d+$') then
        local ts = tonumber(s)
        -- Supporte les timestamps en millisecondes
        if ts and ts > 20000000000 then
            ts = math.floor(ts / 1000)
        end
        if ts and ts > 100000000 and ts < 20000000000 then
            local dt = os.date('*t', ts)
            return string.format('%02d/%02d/%04d %02d:%02d:%02d', dt.day, dt.month, dt.year, dt.hour, dt.min, dt.sec)
        end
    end
    return s
end

function normalizeTransactionDates(list)
    if type(list) ~= 'table' then return list end
    for i, t in ipairs(list) do
        if t and t.date ~= nil then
            t.date = formatDateTime(t.date)
        end
    end
    return list
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local playerCoords = GetEntityCoords(ped)
        local waitTime = 500
       local handledInteraction = false

        for _, bank in pairs(Config.Banks) do
            if drawMarkerIfClose(bank[1], bank.type, Config.OpenBankMessage, playerCoords, Config.distance or 3.0) then
                waitTime = 0
               if IsControlJustPressed(0, 38) then openBankInterface(false) end
               if not handledInteraction and IsControlJustPressed(0, 38) then
                   handledInteraction = true
                   openBankInterface(false)
               end
            end
        end

        -- Créer un compte cb user
        for _, acc in pairs(Config.CreateAccount) do
            if drawMarkerIfClose(acc[1], acc.type, Config.CreateAccountMessage, playerCoords, 2.0) then
                waitTime = 0
                if IsControlJustPressed(0, 38) then
                    visible = true
                   ESX.TriggerServerCallback('bank:getAllIbans', function(allIbans)
                        SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, creation = true, ibans = allIbans })
                        SetNuiFocus(visible, visible)
                    end)
                end
            end
        end
        for _, propModel in pairs(Config.ATMProps or {}) do
            local closestATM = GetClosestObjectOfType(playerCoords, 1.5, propModel, false, false, false)
            if closestATM ~= 0 then
                local atmCoords = GetEntityCoords(closestATM)
                if drawMarkerIfClose(atmCoords, 1, Config.ATMMessage, playerCoords, 1.5) then
                    waitTime = 0
                    if not handledInteraction and IsControlJustPressed(0, 38) then
                       handledInteraction = true
                        openBankInterface(true)
                    end
                end
            end
        end
        for _, propModel in pairs(Config.ATMProps or {}) do
           local closestATM = GetClosestObjectOfType(playerCoords, 1.5, propModel, false, false, false)
            if closestATM ~= 0 then
                local atmCoords = GetEntityCoords(closestATM)
               if drawMarkerIfClose(atmCoords, 1, Config.ATMMessage, playerCoords, 1.5) then
                    waitTime = 0
                    if IsControlJustPressed(0, 38) then openBankInterface(true) end
                end
            end
        end

       for _, atmPos in pairs(Config.ATMs or {}) do
            if drawMarkerIfClose(atmPos, 1, Config.ATMMessage, playerCoords) then
                waitTime = 0
               if IsControlJustPressed(0, 38) then openBankInterface(true) end
               if not handledInteraction and IsControlJustPressed(0, 38) then
                   handledInteraction = true
                   openBankInterface(true)
              end
            end
        end

        -- Créer un compte cb user (traité en dernier, après Banks/ATMs)
        for _, acc in pairs(Config.CreateAccount) do
            if drawMarkerIfClose(acc[1], acc.type, Config.CreateAccountMessage, playerCoords, 2.0) then
                waitTime = 0
                if not handledInteraction and IsControlJustPressed(0, 38) then
                   handledInteraction = true
                    visible = true
                    ESX.TriggerServerCallback('bank:getAllIbans', function(allIbans)
                        SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, creation = true, ibans = allIbans })
                        SetNuiFocus(visible, visible)
                    end)
                end
            end
        end
        Wait(waitTime)
    end
end)

RegisterNUICallback("addTransaction", function(data, cb)
    TriggerServerEvent('bank:addTransaction', data)
    cb("ok")
end)

RegisterNUICallback("checkMoney", function(data, cb)
    ESX.TriggerServerCallback('bank:checkMoney', function(result)
        if result then
            cb("ok")
        else
            cb("not_enough")
        end
    end, data.montant, data.type, data.iban)
end)

RegisterNUICallback("close", function(_, cb)
    visible = false
    SendNUIMessage({ type = "SET_VISIBILITY", visible = false })
    SetNuiFocus(false, false)
    cb("ok")
end)

RegisterNUICallback("createAccount", function(data, cb)
    TriggerServerEvent('bank:createAccount', data)
    cb("ok")
end)

RegisterNUICallback("changeAccountDatas", function(data, cb)
    if data.iban then
        TriggerServerEvent('bank:changeAccountIbanDatas', data.iban)
    elseif data.pin then
        TriggerServerEvent('bank:changeAccountPinDatas', data.pin)
    elseif data.name then
        TriggerServerEvent('bank:changeAccountNameDatas', data.name)
    end
    cb("ok")
end)

exports('openBankInterface', openBankInterface)

--rafraichi l'interface
RegisterNetEvent('fb_bankv2:refresh')
AddEventHandler('fb_bankv2:refresh', function()
    if not visible then return end

    local items = Config.GetAllItems()
    local accounts = {}
    local totalCards = 0
    local loadedCallbacks = 0

    for _, item in pairs(items) do
        if item.name == "cb" then totalCards += 1 end
    end

    if totalCards == 0 then
        -- Fallback: charger les comptes depuis le serveur même sans CB
        ESX.TriggerServerCallback('bank:getBankAccounts', function(list)
            local srvAccounts = {}
            local toLoad, loaded = 0, 0
            local function done()
                loaded = loaded + 1
                if loaded >= toLoad then
                    for i = 1, #srvAccounts do
                        srvAccounts[i].transactions = normalizeTransactionDates(srvAccounts[i].transactions)
                    end
                    SendNUIMessage({ type = "SET_VISIBILITY", visible = true, accounts = srvAccounts, isATM = lastIsATM, creation = false })
                end
            end
            for _, a in ipairs(list or {}) do
                local acc = {
                    id = a.id or 0,
                    iban = a.iban,
                    name = a.name,
                    pin = a.pin or "",
                    balance = a.balance or 0,
                    transactions = {},
                    datas = {}
                }
                table.insert(srvAccounts, acc)
                toLoad = toLoad + 3
                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                    acc.transactions = transactions or {}
                    done()
                end, a.id)
                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                    acc.datas = datas or {}
                    done()
                end, a.id)
                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                    acc.balance = balance or acc.balance or 0
                    done()
                end, a.iban)
            end
            if toLoad == 0 then
                SendNUIMessage({ type = "SET_VISIBILITY", visible = true, accounts = {}, isATM = lastIsATM, creation = false })
            end
        end)
        return
    end

    local function checkAllLoaded()
        loadedCallbacks = loadedCallbacks + 1
        if loadedCallbacks == totalCards * 4 then
            -- Normaliser les dates de toutes les transactions avant l'envoi au NUI
            for i = 1, #accounts do
                accounts[i].transactions = normalizeTransactionDates(accounts[i].transactions)
            end
            SendNUIMessage({ type = "SET_VISIBILITY", visible = true, accounts = accounts, isATM = lastIsATM, creation = false })
        end
    end

    for _, item in pairs(items) do
        if item.name == "cb" then
            local account = {
                id = 0,
                iban = item.metadata.iban,
                name = item.metadata.name,
                pin = item.metadata.pin,
                balance = 0,
                transactions = {},
                datas = {}
            }
            table.insert(accounts, account)
            local index = #accounts

            ESX.TriggerServerCallback('bank:getId', function(id)
                accounts[index].id = id or 0

                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                    accounts[index].transactions = transactions or {}
                    checkAllLoaded()
                end, id)

                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                    accounts[index].datas = datas or {}
                    checkAllLoaded()
                end, id)

                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                    accounts[index].balance = balance or 0
                    checkAllLoaded()
                end, item.metadata.iban)

                checkAllLoaded()
            end, item.metadata.iban)
        end
    end
end)

--rageui keyborad
local function KeyboardInput(entryTitle, exampleText, maxInputLength)
    AddTextEntry('FMMC_KEY_TIP1', entryTitle)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', exampleText or '', '', '', '', maxInputLength or 30)
    while UpdateOnscreenKeyboard() == 0 do
        Wait(0)
    end
    if GetOnscreenKeyboardResult() then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

local function openAdminSocietyCreatorFallback()
    local iban = KeyboardInput('IBAN du compte société', 'SOC-001', 20)
    if not iban or iban == '' then return end

    local pin = KeyboardInput('PIN (4 chiffres)', '1234', 4)
    if not pin or pin == '' or #pin ~= 4 or tonumber(pin) == nil then
        ShowNotification('~r~PIN invalide (4 chiffres requis)')
        return
    end

    local name = KeyboardInput('Nom du compte', 'Compte Société', 30)
    if not name or name == '' then name = 'Compte Société' end

    local job = KeyboardInput('Nom court du job (ex: police) - optionnel', '', 30)
    if job and job ~= '' then
        job = string.lower(job)
    end

    TriggerServerEvent('bank:createSocietyAccount', { iban = iban, pin = pin, name = name, job = job })
end

local function openAdminSocietyCreator()
    local iban, pin, name, job = '', '', 'Compte Société', ''
    local menu = RageUI.CreateMenu('Banque', 'Création compte société')

    RageUI.Visible(menu, true)

    CreateThread(function()
        while true do
            Wait(0)
            RageUI.IsVisible(menu, function()
                RageUI.Separator('Informations du compte')

                RageUI.Button(('IBAN: %s'):format(iban ~= '' and iban or '~c~vide'), 'Identifiant unique du compte', {}, true, {
                    onSelected = function()
                        local input = KeyboardInput('IBAN du compte société', iban ~= '' and iban or 'SOC-001', 20)
                        if input and input ~= '' then iban = input end
                    end
                })

                RageUI.Button(('PIN: %s'):format(pin ~= '' and pin or '~c~(4 chiffres)'), 'Code PIN à 4 chiffres', {}, true, {
                    onSelected = function()
                        local input = KeyboardInput('PIN (4 chiffres)', pin ~= '' and pin or '1234', 4)
                        if input and #input == 4 and tonumber(input) ~= nil then
                            pin = input
                        else
                            ShowNotification('~r~PIN invalide (4 chiffres requis)')
                        end
                    end
                })

                RageUI.Button(('Nom: %s'):format(name ~= '' and name or '~c~vide'), 'Nom lisible du compte', {}, true, {
                    onSelected = function()
                        local input = KeyboardInput('Nom du compte', name, 30)
                        if input and input ~= '' then name = input end
                    end
                })

                RageUI.Button(('Job (opt.): %s'):format(job ~= '' and job or '~c~aucun'), "Nom court du job (ex: police). Laissez vide pour votre job.", {}, true, {
                    onSelected = function()
                        local input = KeyboardInput('Nom court du job (ex: police) - optionnel', job, 30)
                        if input then job = string.lower(input) end
                    end
                })

                RageUI.Separator('Actions')
                RageUI.Button('Créer le compte', 'Crée le compte société et vous donne une CB', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                    onSelected = function()
                        if iban == '' then ShowNotification('~r~IBAN requis') return end
                        iban = string.upper(iban)
                        if not iban:find('^SOC%-%d+$') then ShowNotification('~y~Format IBAN société requis: SOC-<chiffres>') return end
                        if pin == '' or #pin ~= 4 or tonumber(pin) == nil then ShowNotification('~r~PIN invalide (4 chiffres)') return end
                        if name == '' then name = 'Compte Société' end

                        local targetJob = (job ~= '' and job) or nil
                        TriggerServerEvent('bank:createSocietyAccount', { iban = iban, pin = pin, name = name, job = targetJob })
                        ShowNotification('~g~Demande de création envoyée')
                        RageUI.Visible(menu, false)
                    end
                })

                RageUI.Button('Fermer', nil, { RightBadge = RageUI.BadgeStyle.Alert }, true, {
                    onSelected = function()
                        RageUI.Visible(menu, false)
                    end
                })
            end)

            if not RageUI.Visible(menu) then
                if RMenu and RMenu.DeleteType then
                    pcall(function() RMenu:DeleteType(menu, true) end)
                end
                break
            end
        end
    end)
end

local function fetchAllAccounts(cb)
    ESX.TriggerServerCallback('bank:getAllAccounts', function(list)
        if type(cb) == 'function' then cb(list or {}) end
    end)
end

local function openAdminBankMenu()
    if type(RageUI) ~= 'table' or type(RageUI.CreateMenu) ~= 'function' then
        ShowNotification('~y~RageUI non détecté, ouverture du menu de création basique...')
        return openAdminSocietyCreatorFallback()
    end

    ESX.TriggerServerCallback('bank:isAdminOrDev', function(isAdmin)
        if not isAdmin then
            ShowNotification('~r~Accès refusé (admin/_dev requis)')
            return
        end

        local menuMain = RageUI.CreateMenu('Banque', 'Menu Admin Banque')
        local menuList = RageUI.CreateSubMenu(menuMain, 'Banque', 'Gestion des comptes')
        local menuActions = RageUI.CreateSubMenu(menuList, 'Banque', 'Actions du compte')
        local menuTransactions = RageUI.CreateSubMenu(menuActions, 'Banque', 'Transactions')
        local menuDatas = RageUI.CreateSubMenu(menuActions, 'Banque', 'Données (revenus/dépenses)')

        local accounts = {}
        local filter = ''
        local selected = nil
        local selectedTransactions = {}
        local selectedDatas = {}

        local function formatDateTime(s)
            if not s or s == '' then return 'N/A' end
            local y, m, d, hh, mm, ss = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d):(%d%d)$')
            if y then return string.format('%s/%s/%s %s:%s:%s', d, m, y, hh, mm, ss) end
            local y2, m2, d2 = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
            if y2 then return string.format('%s/%s/%s', d2, m2, y2) end
            local d3, m3, y3 = s:match('^(%d%d)/(%d%d)/(%d%d%d%d)$')
            if d3 then return string.format('%s/%s/%s', d3, m3, y3) end
            return tostring(s)
        end
        local function formatDateTime(input)
            if input == nil then return 'N/A' end
            local s = tostring(input)
            if s == '' then return 'N/A' end
            local y, m, d, hh, mm, ss = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d):(%d%d)$')
            if y then return string.format('%s/%s/%s %s:%s:%s', d, m, y, hh, mm, ss) end
            local y2, m2, d2 = s:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
           if y2 then return string.format('%s/%s/%s', d2, m2, y2) end
            local d3, m3, y3 = s:match('^(%d%d)/(%d%d)/(%d%d%d%d)$')
            if d3 then return string.format('%s/%s/%s', d3, m3, y3) end
            if s:match('^%d+$') then
                local ts = tonumber(s)
                -- Supporte les timestamps en millisecondes
                if ts and ts > 20000000000 then
                    ts = math.floor(ts / 1000)
                end
                if ts and ts > 100000000 and ts < 20000000000 then
                   local dt = os.date('*t', ts)
                    return string.format('%02d/%02d/%04d %02d:%02d:%02d', dt.day, dt.month, dt.year, dt.hour, dt.min, dt.sec)
                end
            end
            return s
        end

        local function normalizeOwner(owner)
            if owner == nil then return 'N/A' end
            if type(owner) ~= 'string' then owner = tostring(owner) end
            if owner == '' then return 'N/A' end
            if owner:sub(1, 8) == 'society:' then
                local job = owner:sub(9)
                job = job:gsub('[_%-]', ' ')
                job = job:gsub('(%a)(%w*)', function(a, b) return string.upper(a) .. string.lower(b) end)
                return 'Société: ' .. job
            end
            return owner
        end

        -- Détecte si un owner à un compte société
        local function isSocietyOwner(owner)
            if not owner then return false end
            if type(owner) ~= 'string' then owner = tostring(owner) end
            return owner:sub(1, 8) == 'society:'
        end

        local function reload()
            fetchAllAccounts(function(list)
                accounts = {}
                for _, a in ipairs(list or {}) do
                    a.owner_display = normalizeOwner(a.owner)
                    table.insert(accounts, a)
                end
            end)
        end

        local function loadTransactions()
            if not selected or not selected.iban then selectedTransactions = {} return end
            ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                selectedTransactions = transactions or {}
            end, selected.iban)
        end

        local function loadDatas()
            if not selected or not selected.iban then selectedDatas = {} return end
            ESX.TriggerServerCallback('bank:getDatas', function(datas)
                selectedDatas = datas or {}
            end, selected.iban)
        end
        reload()

        RageUI.Visible(menuMain, true)

        CreateThread(function()
            while true do
                Wait(0)

                RageUI.IsVisible(menuMain, function()
                    RageUI.Button('Créer un compte société', nil, { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            openAdminSocietyCreator()
                        end
                    })

                    RageUI.Button('Gérer les comptes (admin)', 'Voir tous les comptes (joueurs et sociétés)', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                        end
                    }, menuList)

                    RageUI.Button('Fermer', nil, { RightBadge = RageUI.BadgeStyle.Alert }, true, {
                        onSelected = function()
                            RageUI.Visible(menuMain, false)
                        end
                    })
                end)

                RageUI.IsVisible(menuList, function()
                    RageUI.Button(('Rechercher/Filtrer: %s'):format(filter ~= '' and filter or '~c~(aucun)'), nil, {}, true, {
                        onSelected = function()
                            local input = KeyboardInput('Filtre (nom/iban/owner)', filter, 30)
                            local input = KeyboardInput('Filtre (nom/iban/propriétaire)', filter, 30)
                            if input ~= nil then filter = input end
                        end
                    })

                    RageUI.Button('Rafraîchir', nil, { RightBadge = RageUI.BadgeStyle.Tick }, true, {
                        onSelected = function()
                            reload()
                            ShowNotification('~g~Liste rafraîchie')
                        end
                    })

                    if #accounts == 0 then
                        RageUI.Separator('~c~Aucun compte')
                    else
                        for _, a in ipairs(accounts) do
                            local display = ('%s ~c~[%s]~s~ | $%s%s'):format(
                                a.name or 'Compte',
                                a.iban or 'N/A',
                                a.balance or 0,
                                (a.frozen == 1 and ' ~r~[gelé]' or '')
                            )
                            local isSoc = isSocietyOwner(a.owner)
                            local tag = isSoc and '~b~[Société]~s~ ' or '~g~[Joueur]~s~ '
                            local display = (tag .. '%s ~c~[%s]~s~ | $%s%s'):format(
                                a.name or 'Compte',
                                a.iban or 'N/A',
                                a.balance or 0,
                                (a.frozen == 1 and ' ~r~[gelé]' or '')
                            )
                            local match = true
                            if filter ~= '' then
                                local f = string.lower(filter)
                                local s = string.lower(('%s %s %s %s'):format(tostring(a.name), tostring(a.iban), tostring(a.owner), tostring(a.owner_display)))
                                local typeTokens = isSocietyOwner(a.owner) and 'societe societe société society' or 'joueur player'
                                local s = string.lower(('%s %s %s %s %s'):format(tostring(a.name), tostring(a.iban), tostring(a.owner), tostring(a.owner_display), typeTokens))
                                 match = string.find(s, f, 1, true) ~= nil
                            end
                            if match then
                                RageUI.Button(display, ('Propriétaire: %s'):format(a.owner_display or a.owner or 'N/A'), { RightBadge = (isSoc and RageUI.BadgeStyle.Star or RageUI.BadgeStyle.Cash) }, true, {
                                    onSelected = function()
                                        selected = a
                                    end
                                }, menuActions)
                            end
                        end
                    end
                end)

                RageUI.IsVisible(menuActions, function()
                    if not selected then
                        RageUI.Separator('~c~Aucun compte sélectionné')
                        return
                    end

                    RageUI.Separator(('Nom: ~b~%s'):format(selected.name or ''))
                    RageUI.Separator(('IBAN: ~b~%s'):format(selected.iban or ''))
                    local _type = (selected.owner and isSocietyOwner(selected.owner)) and 'Société' or (selected.owner and 'Joueur' or 'Inconnu')
                    RageUI.Separator(('Type: ~b~%s'):format(_type))
                    RageUI.Separator(('Propriétaire: ~b~%s'):format(selected.owner_display or selected.owner or ''))
                     RageUI.Separator(('Solde: ~g~$%s'):format(selected.balance or 0))
                    if selected.frozen == 1 then
                        RageUI.Separator('~r~Compte gelé')
                    end

                    RageUI.Button('Ajouter de l\'argent', 'Ajoute un montant au solde du compte', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput("Montant à ajouter", "1000", 10)
                            local amount = tonumber(input)
                            if not amount or amount <= 0 then
                                ShowNotification('~r~Montant invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminAddMoney', { iban = selected.iban, amount = math.floor(amount) })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Retirer de l\'argent', 'Retire un montant du solde du compte', { RightBadge = RageUI.BadgeStyle.Alert }, true, {
                        onSelected = function()
                            local input = KeyboardInput("Montant à retirer", "1000", 10)
                            local amount = tonumber(input)
                            if not amount or amount <= 0 then
                                ShowNotification('~r~Montant invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminWithdrawMoney', { iban = selected.iban, amount = math.floor(amount) })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Définir l\'argent', 'Fixe le solde à une valeur donnée', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput("Nouveau solde", tostring(selected.balance or 0), 12)
                            local amount = tonumber(input)
                            if amount == nil or amount < 0 then
                                ShowNotification('~r~Montant invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminSetMoney', { iban = selected.iban, amount = math.floor(amount) })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Se give une CB', 'Vous attribue une CB liée à ce compte', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            TriggerServerEvent('bank:adminGiveCB', { iban = selected.iban })
                        end
                    })

                    RageUI.Button('Définir le découvert autorisé', 'Montant de découvert autorisé', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput("Découvert autorisé", tostring(selected.overdraft_limit or 0), 10)
                            local amount = tonumber(input)
                            if amount == nil or amount < 0 then
                                ShowNotification('~r~Montant invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminSetOverdraft', { iban = selected.iban, limit = math.floor(amount) })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Changer le code PIN', 'Met à jour le code PIN (4 chiffres)', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput('PIN (4 chiffres)', '1234', 4)
                            if not input or #input ~= 4 or tonumber(input) == nil then
                                ShowNotification('~r~PIN invalide (4 chiffres)')
                                return
                            end
                            TriggerServerEvent('bank:changeAccountPinDatas', { iban = selected.iban, old = selected.pin or '', new = input })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Changer d\'IBAN', 'Met à jour l\'IBAN du compte', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput('Nouvel IBAN', selected.iban or 'CPT-000001', 20)
                            if not input or input == '' then
                                ShowNotification('~r~IBAN invalide')
                                return
                            end
                            local newIban = string.upper(input)
                            if selected.owner and tostring(selected.owner):sub(1,8) == 'society:' then
                                if not newIban:find('^SOC%-%d+$') then
                                    ShowNotification('~y~Format IBAN société requis: SOC-<chiffres>')
                                    return
                                end
                            end
                            TriggerServerEvent('bank:changeAccountIbanDatas', { old = selected.iban, new = newIban })
                            Citizen.SetTimeout(700, reload)
                        end
                    })

                    RageUI.Button('Changer de devise', 'Met à jour le symbole de devise', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput('Symbole devise (ex: $, €)', '$', 3)
                            if not input or input == '' then
                                ShowNotification('~r~Valeur invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminSetCurrency', { iban = selected.iban, currency = input })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Changer le type de compte', 'Met à jour le type (ex: courant, épargne)', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local input = KeyboardInput('Type de compte', (selected.account_type or 'courant'), 20)
                            if not input or input == '' then
                                ShowNotification('~r~Valeur invalide')
                                return
                            end
                            TriggerServerEvent('bank:adminSetType', { iban = selected.iban, type = input })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('Transférer vers un compte (IBAN)', 'Virement depuis ce compte', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            local dest = KeyboardInput('IBAN destinataire', selected.iban or 'CPT-000001', 20)
                            if not dest or dest == '' then ShowNotification('~r~Destinataire invalide') return end
                            local amtStr = KeyboardInput('Montant à transférer', '1000', 10)
                            local amount = tonumber(amtStr)
                            if not amount or amount <= 0 then ShowNotification('~r~Montant invalide') return end
                            TriggerServerEvent('bank:adminTransferMoney', { from = selected.iban, to = dest, amount = math.floor(amount) })
                            Citizen.SetTimeout(700, reload)
                        end
                    })

                    RageUI.Button('Ouvrir en mode ATM', 'Voir interface joueur en mode ATM', { RightBadge = RageUI.BadgeStyle.Star }, true, {
                        onSelected = function()
                            if RageUI and RageUI.Visible then
                                RageUI.Visible(menuDatas, false)
                                RageUI.Visible(menuTransactions, false)
                                RageUI.Visible(menuActions, false)
                                RageUI.Visible(menuList, false)
                                RageUI.Visible(menuMain, false)
                            end

                            visible = true
                            local acc = {
                                id = 0,
                                iban = selected.iban,
                                name = selected.name or "Compte",
                                pin = selected.pin or "",
                                balance = 0,
                                transactions = {},
                                datas = {}
                            }
                            local loaded = 0
                            local function done()
                                loaded = loaded + 1
                                if loaded >= 4 then
                                    acc.transactions = normalizeTransactionDates(acc.transactions)
                                    SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, accounts = { acc }, isATM = true, selectedOption = 1, creation = false })
                                    SetNuiFocus(visible, visible)
                                end
                            end
                            ESX.TriggerServerCallback('bank:getId', function(id)
                                acc.id = id or 0
                                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                                    acc.transactions = transactions or {}
                                    done()
                                end, id)
                                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                                    acc.datas = datas or {}
                                    done()
                                end, id)
                                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                                    acc.balance = balance or 0
                                    done()
                                end, selected.iban)
                                done()
                            end, selected.iban)
                        end
                    })

                    RageUI.Button('Voir transactions', 'Ouvrir l\'interface joueur (onglet Transactions)', {}, true, {
                        onSelected = function()
                            if RageUI and RageUI.Visible then
                                RageUI.Visible(menuDatas, false)
                                RageUI.Visible(menuTransactions, false)
                                RageUI.Visible(menuActions, false)
                                RageUI.Visible(menuList, false)
                                RageUI.Visible(menuMain, false)
                            end

                            visible = true
                            local acc = {
                                id = 0,
                                iban = selected.iban,
                                name = selected.name or "Compte",
                                pin = selected.pin or "",
                                balance = 0,
                                transactions = {},
                                datas = {}
                            }
                            local loaded = 0
                            local function done()
                                loaded = loaded + 1
                                if loaded >= 4 then
                                    -- Normaliser les dates des transactions pour l'aperçu NUI admin
                                    acc.transactions = normalizeTransactionDates(acc.transactions)
                                    SendNUIMessage({ type = "SET_VISIBILITY", visible = visible, accounts = { acc }, isATM = false, selectedOption = 2, creation = false })
                                    SetNuiFocus(visible, visible)
                                end
                            end

                            ESX.TriggerServerCallback('bank:getId', function(id)
                                acc.id = id or 0
                                ESX.TriggerServerCallback('bank:getTransactions', function(transactions)
                                    acc.transactions = transactions or {}
                                    done()
                                end, id)
                                ESX.TriggerServerCallback('bank:getDatas', function(datas)
                                    acc.datas = datas or {}
                                    done()
                                end, id)
                                ESX.TriggerServerCallback('bank:getBalance', function(balance)
                                    acc.balance = balance or 0
                                    done()
                                end, selected.iban)
                                done()
                            end, selected.iban)
                        end
                    })

                    RageUI.Button('Voir datas', 'Consulter les revenus/dépenses journaliers', {}, true, {
                        onSelected = function()
                            loadDatas()
                        end
                    }, menuDatas)

                    local willFreeze = not (selected.frozen == 1)
                    RageUI.Button(willFreeze and 'Geler le compte' or 'Dégeler le compte', 'Empêche dépôts/retraits côté joueur', { RightBadge = RageUI.BadgeStyle.Lock }, true, {
                        onSelected = function()
                            TriggerServerEvent('bank:adminToggleFreeze', { iban = selected.iban, state = willFreeze })
                            Citizen.SetTimeout(500, reload)
                        end
                    })

                    RageUI.Button('~r~Supprimer le compte', 'Supprime le compte et ses historiques', { RightBadge = RageUI.BadgeStyle.Alert }, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt('Banque', 'Voulez-vous supprimer ce compte et ses historiques ?', false, {
                                {
                                    text = "Supprimer le compte",
                                    style = { color = "red", active = true, icon = "confirm" },
                                    cb = function()
                                        TriggerServerEvent('bank:adminDeleteAccount', { iban = selected.iban })
                                        Citizen.SetTimeout(700, reload)
                                    end
                                },
                                {
                                    text = "Annuler",
                                    style = { color = "yellow", active = true, icon = "cancel" },
                                    cb = function()
                                        ShowNotification('~y~Suppression annulée')
                                    end
                                }
                            })
                        end
                    })
                end)

                -- Transactions
                RageUI.IsVisible(menuTransactions, function()
                    if not selected then
                        RageUI.Separator('~c~Aucun compte sélectionné')
                        return
                    end

                    RageUI.Button('Rafraîchir', nil, { RightBadge = RageUI.BadgeStyle.Tick }, true, {
                        onSelected = function()
                            loadTransactions()
                        end
                    })

                    if not selectedTransactions or #selectedTransactions == 0 then
                        RageUI.Separator('~c~Aucune transaction')
                    else
                        for _, t in ipairs(selectedTransactions) do
                            local amount = tonumber(t.montant) or 0
                            local isCredit = tostring(t.type or ''):lower():match('add') or tostring(t.type or ''):lower():match('deposit') or tostring(t.type or ''):lower():match('credit')
                            local color = isCredit and '~g~' or '~r~'
                            local sign = isCredit and '+' or '-'
                            local dateStr = formatDateTime(t.date)
                            local reason = t.reason or (t.type or '')
                            local more = t.more or ''
                            local title = ('%s%s$%s'):format(color, sign, math.abs(math.floor(amount)))
                            local subtitle = ('%s | %s%s'):format(dateStr, reason, more ~= '' and (' | '..more) or '')
                            RageUI.Button(title, subtitle, {}, false, {})
                        end
                    end
                end)

                RageUI.IsVisible(menuDatas, function()
                    if not selected then
                        RageUI.Separator('~c~Aucun compte sélectionné')
                        return
                    end

                    RageUI.Button('Rafraîchir', nil, { RightBadge = RageUI.BadgeStyle.Tick }, true, {
                        onSelected = function()
                            loadDatas()
                        end
                    })

                    if not selectedDatas or #selectedDatas == 0 then
                        RageUI.Separator('~c~Aucune donnée')
                    else
                        for _, d in ipairs(selectedDatas) do
                            local revenus = tonumber(d.revenus) or 0
                            local depenses = tonumber(d.depenses) or 0
                            local dateStr = tostring(d.date or 'N/A')
                            local title = ('%s'):format(dateStr)
                            local subtitle = ('Revenus: ~g~$%s~s~ | Dépenses: ~r~$%s'):format(math.floor(revenus), math.floor(depenses))
                            RageUI.Button(title, subtitle, {}, false, {})
                        end
                    end
                end)

                if not RageUI.Visible(menuMain) and not RageUI.Visible(menuList) and not RageUI.Visible(menuActions) and not RageUI.Visible(menuTransactions) and not RageUI.Visible(menuDatas) then
                    if RMenu and RMenu.DeleteType then
                        pcall(function()
                            RMenu:DeleteType(menuDatas, true)
                            RMenu:DeleteType(menuTransactions, true)
                            RMenu:DeleteType(menuActions, true)
                            RMenu:DeleteType(menuList, true)
                            RMenu:DeleteType(menuMain, true)
                        end)
                    end
                    break
                end
            end
        end)
    end)
end

RegisterNetEvent("fb_bankv2:openMenu")
AddEventHandler("fb_bankv2:openMenu", function()
    openAdminBankMenu()
end)

RegisterCommand('adminSocietyCreator', function()
    openAdminBankMenu()
end)
