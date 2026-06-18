

AddEventHandler('fb:sprite:setImageConfig', function(data)
    SendReactMessage('fb:sprite:setImageConfig', data or {})
end)

AddEventHandler('fb:sprite:showImage', function()
    SendReactMessage('fb:sprite:showImage')
end)

AddEventHandler('fb:sprite:hideImage', function()
    SendReactMessage('fb:sprite:hideImage')
end)