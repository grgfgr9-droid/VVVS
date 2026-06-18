ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('ox_inventory:server:SavePostIt')
AddEventHandler('ox_inventory:server:SavePostIt', function(text, slot)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if slot then
            exports.ox_inventory:SetMetadata(source, slot, {text = text, description = text})
        else
            exports.ox_inventory:AddItem(source, 'postit', 1, {text = text, description = text})
        end
    end
end)


RegisterNetEvent('removeUsedPostIt')
AddEventHandler('removeUsedPostIt', function(slot, metadata)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer then
        local success = exports.ox_inventory:RemoveItem(src, 'postit', 1, metadata, slot)
    end
end)
