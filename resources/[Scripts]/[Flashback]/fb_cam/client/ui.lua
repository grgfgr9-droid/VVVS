local nuiOpen = false
local images = {}
local currentSlot = nil

local function showSdCardUi(imageList, slot)
    if nuiOpen then return end
    nuiOpen = true
    
    -- Mettre à jour la liste des images et le slot
    images = imageList or {}
    currentSlot = slot
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openSDCard",
        images = images
    })
end

local function closeImageViewer()
    if not nuiOpen then return end
    nuiOpen = false

    SetNuiFocus(false, false)
    SendNUIMessage({
        type = "closeInterface"
    })
end

RegisterNUICallback('closeui', function(data, cb)
    closeImageViewer()
    cb('ok')
end)

exports('sdcard', function(source, data) 
    if data and data.metadata and data.metadata.links then  
        local slot = data.slot or source
        showSdCardUi(data.metadata.links, slot)
    end
end)

RegisterNUICallback('deleteImage', function(data, cb)
    local imageIndex = data.imageIndex
    
    if currentSlot and imageIndex then
        TriggerServerEvent('nz:cam:server:DeleteImage', currentSlot, imageIndex)
    end
    
    cb('ok')
end)

RegisterNetEvent('nz:cam:client:ImageDeleted', function(slot, imageIndex)
    if nuiOpen and slot == currentSlot then
        if images[imageIndex] then
            table.remove(images, imageIndex)
        end
        
        SendNUIMessage({
            type = "imageDeleted",
            imageIndex = imageIndex,
            images = images
        })
    end
end)