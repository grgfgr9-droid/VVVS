RegisterServerEvent(GetCurrentResourceName() .. ':giveCreditCard')
AddEventHandler(GetCurrentResourceName() .. ':giveCreditCard', function(source, iban, pin, name)
    if not source or not GetPlayerName(source) then
        print(('[fb_bankv2] giveCreditCard: player %s not online, skipping item grant'):format(tostring(source)))
        return
    end
    exports.ox_inventory:AddItem(source, "cb", 1, {
        iban = iban,
        pin = pin,
        name = name
    })
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.showNotification then
        xPlayer.showNotification('Compte bancaire créé avec succès.')
    end
end)

RegisterServerEvent(GetCurrentResourceName() .. ':changeData')
AddEventHandler(GetCurrentResourceName() .. ':changeData', function(source, type, old, new)
    local cbItems = exports.ox_inventory:Search(source, 1, "cb")
    for _, v in pairs(cbItems) do
        if v.metadata and v.metadata[type] == old then
            v.metadata[type] = new
            exports.ox_inventory:SetMetadata(source, v.slot, v.metadata)
            local xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer and xPlayer.showNotification then
                xPlayer.showNotification(type .. ' mis à jour.')
            end
            break
        end
    end
end)

function SendNotificationPlayer(source, message)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.showNotification then
        xPlayer.showNotification(message)
    else
        print(('[fb_bankv2] (no player %s) %s'):format(tostring(source), tostring(message)))
    end
end