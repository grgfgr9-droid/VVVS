local ox_inventory = exports.ox_inventory

RegisterServerEvent('fb_contract:giveBlankContract')
AddEventHandler('fb_contract:giveBlankContract', function()
    local source = source
    ox_inventory:AddItem(source, 'contrat_vierge', 1)
end)

RegisterNetEvent('fb_contract:createSignedContract')
AddEventHandler('fb_contract:createSignedContract', function(data)
    local source = source
    
    local hasItem = ox_inventory:Search(source, 'count', 'contrat_vierge')
    
    if hasItem and hasItem > 0 then
        local success = ox_inventory:RemoveItem(source, 'contrat_vierge', 1)
        
        if success then
            local id = MySQL.insert.await('INSERT INTO contracts (title, content, signature) VALUES (?, ?, ?)', {data.title, data.content, data.signature})
            if not id or id == 0 then
                TriggerClientEvent('ox_lib:notify', source, {
                    title = 'Erreur',
                    description = 'Erreur base de données lors de la création du contrat',
                    type = 'error'
                })
                ox_inventory:AddItem(source, 'contrat_vierge', 1)
                return
            end

            local metadata = {
                title = data.title,
                content = data.content,
                signature = data.signature,
                contract_id = id
            }

            local canCarry = true
            if ox_inventory and ox_inventory.CanCarryItem then
                canCarry = ox_inventory:CanCarryItem(source, 'contrat', 1, metadata)
            end
            if not canCarry then
                TriggerClientEvent('ox_lib:notify', source, {
                    title = 'Inventaire',
                    description = 'Inventaire plein ou aucune case libre pour le contrat',
                    type = 'error'
                })
                ox_inventory:AddItem(source, 'contrat_vierge', 1)
                return
            end

            success = ox_inventory:AddItem(source, 'contrat', 1, metadata)
            
            if success then
                TriggerClientEvent('ox_lib:notify', source, {
                    title = 'Contrat',
                    description = 'Contrat signé avec succès',
                    type = 'success'
                })
            else
                TriggerClientEvent('ox_lib:notify', source, {
                    title = 'Erreur',
                    description = 'Erreur lors de la création du contrat (poids/slots)',
                    type = 'error'
                })
                ox_inventory:AddItem(source, 'contrat_vierge', 1)
            end
        end
    else
        TriggerClientEvent('ox_lib:notify', source, {
            title = 'Erreur',
            description = 'Vous n\'avez pas de contrat vierge',
            type = 'error'
        })
    end
end)

RegisterServerEvent('fb_contract:getContractInfo')
AddEventHandler('fb_contract:getContractInfo', function(contractId)
    local source = source
    local result = MySQL.single.await('SELECT * FROM contracts WHERE id = ?', {contractId})
    TriggerClientEvent('fb_contract:receiveContractInfo', source, result)
end)

RegisterNetEvent('fb_contract:showContract')
AddEventHandler('fb_contract:showContract', function(contractId, target)
    local result = MySQL.single.await('SELECT * FROM contracts WHERE id = ?', {contractId})
    if result then
        TriggerClientEvent('fb_contract:showContract', target or source, {
            title = result.title,
            content = result.content,
            showSign = true,
            signed1 = result.signature,
            readOnly = true
        })
    end
end) 
