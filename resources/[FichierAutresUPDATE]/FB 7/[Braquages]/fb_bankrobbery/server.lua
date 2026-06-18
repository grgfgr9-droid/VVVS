local ESX = exports['es_extended']:getSharedObject()
local banks = {}
local usedLockers = {}
local activeContracts = {}

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    for id, bank in pairs(Config.Banks) do
        banks[id] = {doorUnlocked=false, vaultOpened=false, code=bank.code, tries=0}
    end
    if GetResourceState('ox_doorlock') == 'started' then
        for id, bank in pairs(Config.Banks) do
            if bank.doorLockId then
                TriggerEvent('ox_doorlock:setState', bank.doorLockId, true)
            end
        end
    end
    
    if GetResourceState('es_extended') == 'started' then
        ESX.RegisterUsableItem(Config.ContractItemName or 'fb_contract', function(source, item, ...)
            TriggerClientEvent('fb_bankrobbery:useContractItem', source, item)
        end)
    end
end)

RegisterNetEvent('fb_bankrobbery:giveContract')
AddEventHandler('fb_bankrobbery:giveContract', function(bankId)
    local src = source
    local bank = Config.Banks[bankId]
    if not bank then return end
    local codes = {}
    if bank.Lockers then
        for lockerId, locker in pairs(bank.Lockers) do
            codes[#codes+1] = { locker = lockerId, code = tostring(locker.code) }
        end
    end
    local item = (Config.ContractItemName or 'fb_contract')
    local desc
    if #codes > 0 then
        local parts = {}
        for _, e in ipairs(codes) do parts[#parts+1] = ("%s:%s"):format(e.locker, e.code) end
        desc = ("%s | %s"):format(bank.label, table.concat(parts, ", "))
    else
        desc = bank.label
    end
    if GetResourceState('ox_inventory') == 'started' then
        local htmlParts = { '<h1>'..bank.label..'</h1>', '<ul>' }
        for _, e in ipairs(codes) do htmlParts[#htmlParts+1] = '<li>'..e.locker..': '..e.code..'</li>' end
        htmlParts[#htmlParts+1] = '</ul>'
        local html = table.concat(htmlParts, '')
        local text = desc
        local meta = { bank = bankId, bank_id = bankId, label = bank.label, codes = codes, desc = desc, description = desc, html = html, text = text, document = html }
        local tried = {}
        local candidates = { item, 'fb_contrart', 'contract', 'contrat' }
        for _, name in ipairs(candidates) do
            tried[#tried+1] = name
            local ok = exports.ox_inventory:AddItem(src, name, 1, meta)
            if ok then
                activeContracts[src] = { bank = bankId, label = bank.label, codes = codes }
                TriggerClientEvent('fb_bankrobbery:contractResult', src, true, ('Contrat reçu (%s)'):format(name))
                return
            end
        end
        TriggerClientEvent('fb_bankrobbery:contractResult', src, false, ('Item introuvable (%s). Configure Config.ContractItemName selon ton item.'):format(table.concat(tried, ', ')))
        
    else
        if GetResourceState('es_extended') == 'started' then
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then
                xPlayer.addInventoryItem(item, 1)
                activeContracts[src] = { bank = bankId, label = bank.label, codes = codes }
                TriggerClientEvent('fb_bankrobbery:contractResult', src, true, 'Contrat reçu')
            else
                TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'ESX non disponible pour distribuer le contrat')
            end
        end
    end
end)

RegisterNetEvent('fb_bankrobbery:getContractCodes')
AddEventHandler('fb_bankrobbery:getContractCodes', function()
    local src = source
    local c = activeContracts[src]
    if not c or not c.codes or #c.codes == 0 then
        TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'Aucun contrat actif')
        return
    end
    TriggerClientEvent('fb_bankrobbery:contractCodes', src, c.label or c.bank, c.codes)
end)

RegisterNetEvent('fb_bankrobbery:giveSignedContractFromActive')
AddEventHandler('fb_bankrobbery:giveSignedContractFromActive', function()
    local src = source
    local c = activeContracts[src]
    if not c or not c.codes or #c.codes == 0 then
        TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'Aucun contrat actif')
        return
    end
    local parts = {}
    for _, e in ipairs(c.codes) do parts[#parts+1] = ("%s:%s"):format(e.locker, e.code) end
    local desc = ("%s | %s"):format(c.label or c.bank, table.concat(parts, ", "))
    local htmlParts = { '<h1>'..(c.label or c.bank)..'</h1>', '<ul>' }
    for _, e in ipairs(c.codes) do htmlParts[#htmlParts+1] = '<li>'..e.locker..': '..e.code..'</li>' end
    htmlParts[#htmlParts+1] = '</ul>'
    local html = table.concat(htmlParts, '')
    local meta = { bank = c.bank, label = c.label or c.bank, codes = c.codes, desc = desc, description = desc, html = html, text = desc, document = html }
    local signedCandidates = { 'contrat', Config.ContractItemName or 'fb_contract', 'fb_contrart' }
    if GetResourceState('ox_inventory') == 'started' then
        local blank = Config.BlankContractItemName or 'contrat_vierge'
        if exports.ox_inventory.RemoveItem then exports.ox_inventory:RemoveItem(src, blank, 1) end
        for _, name in ipairs(signedCandidates) do
            if exports.ox_inventory.CanCarryItem and not exports.ox_inventory:CanCarryItem(src, name, 1) then
                TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'Inventaire plein, impossible de recevoir le contrat')
                return
            end
            local ok = exports.ox_inventory:AddItem(src, name, 1, meta)
            if ok then
                TriggerClientEvent('fb_bankrobbery:contractResult', src, true, ('Contrat reçu (%s)'):format(name))
                return
            end
        end
        TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'Item contrat introuvable')
    else
        if GetResourceState('es_extended') == 'started' then
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then
                xPlayer.addInventoryItem('contrat', 1)
                TriggerClientEvent('fb_bankrobbery:contractResult', src, true, 'Contrat reçu')
            else
                TriggerClientEvent('fb_bankrobbery:contractResult', src, false, 'ESX non disponible')
            end
        end
    end
end)

RegisterNetEvent('fb_bankrobbery:unlockDoor')
AddEventHandler('fb_bankrobbery:unlockDoor', function(bankId)
    local src = source
    local s = banks[bankId]
    if not s then return end
    s.doorUnlocked = true
    TriggerClientEvent('ox_lib:notify', src, {title='Braquage', description='Porte déverrouillée', type='success'})
    
    -- Sync pour tout le monde (pour unfreeze l'entité si besoin)
    TriggerClientEvent('fb_bankrobbery:clientUnlockDoor', -1, bankId)
    if GetResourceState('ox_doorlock') == 'started' then
        local doorId = Config.Banks[bankId].doorLockId
        TriggerEvent('ox_doorlock:setState', doorId, false)
        TriggerEvent('ox_doorlock:setState', doorId, 0)
    end
end)

RegisterNetEvent('fb_bankrobbery:openVaultDoor')
AddEventHandler('fb_bankrobbery:openVaultDoor', function(bankId)
    local s = banks[bankId]
    if not s then return end
    s.vaultOpened = true
    -- Diffuse l'ouverture du coffre à tous les clients pour l'effet visuel
    TriggerClientEvent('fb_bankrobbery:clientOpenVaultDoor', -1, bankId)
end)

RegisterNetEvent('fb_bankrobbery:validateCode')
AddEventHandler('fb_bankrobbery:validateCode', function(bankId, code)
    local src = source
    local s = banks[bankId]
    if not s then return end
    if s.tries >= Config.MaxCodeAttempts then
        TriggerClientEvent('fb_bankrobbery:codeResult', src, bankId, false)
        return
    end
    if tostring(code) == tostring(s.code) then
        TriggerClientEvent('fb_bankrobbery:codeResult', src, bankId, true)
    else
        s.tries = s.tries + 1
        TriggerClientEvent('fb_bankrobbery:codeResult', src, bankId, false)
    end
end)

local function giveMoney(src, amount)
    amount = math.floor(amount)
    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local Player = QBCore.Functions.GetPlayer(src)
        if Player then Player.Functions.AddMoney('cash', amount) return end
    end
    if GetResourceState('es_extended') == 'started' then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then xPlayer.addMoney(amount) return end
    end
    if GetResourceState('ox_inventory') == 'started' then
        exports.ox_inventory:AddItem(src, 'money', amount)
        return
    end
end

RegisterNetEvent('fb_bankrobbery:reward')
AddEventHandler('fb_bankrobbery:reward', function(bankId)
    local src = source
    local s = banks[bankId]
    if not s or not s.vaultOpened then return end
    giveMoney(src, 25000)
end)

RegisterNetEvent('fb_bankrobbery:tryLockerCode')
AddEventHandler('fb_bankrobbery:tryLockerCode', function(bankId, lockerId, code)
    local src = source
    local bank = Config.Banks[bankId]
    if not bank or not bank.Lockers or not bank.Lockers[lockerId] then
        TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, false, 'Coffre inconnu')
        return
    end
    local ped = GetPlayerPed(src)
    if ped == 0 then return end
    local pos = GetEntityCoords(ped)
    local target = bank.Lockers[lockerId].pos
    local dist = #(pos - target)
    local radius = (Config.LockerRadius or 1.2) + 0.05
    if dist > radius then
        TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, false, 'Trop loin du coffre')
        return
    end
    local key = ('%s:%s'):format(bankId, lockerId)
    if usedLockers[key] then
        TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, false, 'Coffre déjà ouvert')
        return
    end
    if tostring(code) == tostring(bank.Lockers[lockerId].code) then
        usedLockers[key] = true
        
        -- Gestion récompense Gold aléatoire
        local maxReward = bank.Lockers[lockerId].reward or Config.LockerDefaultReward or 5
        -- Si la config contient encore des valeurs d'argent (ex: 8000), on force une petite quantité d'or
        if maxReward > 100 then maxReward = 5 end
        
        local qty = math.random(1, maxReward)
        
        if GetResourceState('ox_inventory') == 'started' then
            exports.ox_inventory:AddItem(src, 'gold', qty)
            TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, true, ('Coffre ouvert (+%d Gold)'):format(qty))
        else
            -- Fallback si pas ox_inventory
            giveMoney(src, qty * 2000) 
            TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, true, ('Coffre ouvert (+$%d)'):format(qty * 2000))
        end
        
        TriggerClientEvent('fb_bankrobbery:lockerOpened', -1, bankId, lockerId)
    else
        TriggerClientEvent('fb_bankrobbery:lockerResult', src, bankId, lockerId, false, 'Mauvais code')
        -- Trigger du son bank via interact-sound
        TriggerClientEvent('InteractSound_CL:PlayOnOne', src, 'bank', 0.2)
        exports['u_dispatch']:CreateNotification('police', 'Braquage', 'Braquage de fleeca', 'fas fa-bell', '#FFFF0000', coords)
    end
end)
