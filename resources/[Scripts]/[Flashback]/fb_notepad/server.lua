local ox_inventory = exports.ox_inventory
ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('removeUsedNotepad')
AddEventHandler('removeUsedNotepad', function(slot, metadata)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer then
        local success = exports.ox_inventory:RemoveItem(src, 'notepad', 1, metadata, slot)
    end
end)

RegisterNetEvent('ox_inventory:server:SaveNotepad')
AddEventHandler('ox_inventory:server:SaveNotepad', function(text)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        exports.ox_inventory:AddItem(source, 'notepad', 1, {text = text})
    end
end)

