RegisterNetEvent('nz:cam:server:GetPlayerItem', function()
    local playerItems = exports.ox_inventory:GetInventoryItems(source)
    TriggerClientEvent('nz:cam:client:GetPlayerItem', source, playerItems)
end)

RegisterNetEvent('nz:cam:camScreen', function(slot)
    local playerItems = exports.ox_inventory:GetInventoryItems(source)

    for itemSlot, data in pairs(playerItems) do 
        if tonumber(itemSlot) == tonumber(slot) then 
            print(json.encode(data.metadata))  
            
            TriggerClientEvent('nz:cam:screen', source)
        end
    end
end)

RegisterNetEvent('nz:cam:saveScreen', function(data, slot, metadata) 
    local playerItems = exports.ox_inventory:GetInventoryItems(source)
    
    for itemSlot, itemData in pairs(playerItems) do 
        if tonumber(itemSlot) == tonumber(slot) then 
            local decodedData = json.decode(data)
            
            if not decodedData or not decodedData.url then
                return
            end
            
            local currentMetadata = itemData.metadata or {}
            
            if not currentMetadata.links then
                currentMetadata.links = {}
            end
            
            if #currentMetadata.links >= 10 then
                table.remove(currentMetadata.links, 1)
            end
            
            table.insert(currentMetadata.links, decodedData.url)
            
            if metadata then
                for key, value in pairs(metadata) do
                    currentMetadata[key] = value
                end
            end
            
            exports.ox_inventory:SetMetadata(source, itemSlot, currentMetadata)
            
            break
        end
    end
end)

RegisterNetEvent('nz:cam:server:DeleteImage', function(slot, imageIndex)
    local source = source
    local playerItems = exports.ox_inventory:GetInventoryItems(source)
    
    for itemSlot, itemData in pairs(playerItems) do 
        if tonumber(itemSlot) == tonumber(slot) then 
            local currentMetadata = itemData.metadata or {}
            
            if currentMetadata.links and #currentMetadata.links >= imageIndex then
                table.remove(currentMetadata.links, imageIndex)
                
                exports.ox_inventory:SetMetadata(source, itemSlot, currentMetadata)
                
                TriggerClientEvent('nz:cam:client:ImageDeleted', source, slot, imageIndex)
            end
            
            break
        end
    end
end)