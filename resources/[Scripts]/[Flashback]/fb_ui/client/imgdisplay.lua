local currentRef = nil

RegisterNetEvent('chID:imgdisplay', function(ref, url, duration)
    currentRef = ref
    SendReactMessage('ImgDisplay:setUrl', url)

    if not duration then return end
    SetTimeout(duration, function()
        if currentRef ~= ref then return end
        currentRef = nil
        SendReactMessage('ImgDisplay:setUrl', nil)
    end)
end)