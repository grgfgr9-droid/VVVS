local isWatching = false

RegisterNetEvent("screenwatch:startWatching")
AddEventHandler("screenwatch:startWatching", function(targetId, targetName)
    isWatching = true
    SendNUIMessage({
        type = "startWatching",
        targetId = targetId,
        targetName = targetName
    })
end)

RegisterNetEvent("screenwatch:stopWatching")
AddEventHandler("screenwatch:stopWatching", function()
    isWatching = false
    SendNUIMessage({
        type = "stopWatching"
    })
end)

RegisterNetEvent("screenwatch:newScreenshot")
AddEventHandler("screenwatch:newScreenshot", function(imageData)
    if isWatching then
        SendNUIMessage({
            type = "updateScreenshot",
            data = imageData
        })
    end
end)

RegisterNUICallback("stopWatching", function(_, cb)
    cb("ok")
end)
