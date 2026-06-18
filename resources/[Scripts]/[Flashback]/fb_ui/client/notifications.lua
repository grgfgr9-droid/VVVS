local lastPositionData = nil
local tmpHideResources = {}
local isHidden = false
local lastHiddenState = nil -- Track last hidden state

local SetPosition = function(positionData)
    -- Only update position if it has actually changed
    if not lastPositionData or not TableEquals(lastPositionData, positionData) then
        lastPositionData = positionData
        SendReactMessage('Notifications:SetPosition', positionData)
    end
end

local SetHideNotification = function(hide)
    -- Only update hide state if it has changed
    if lastHiddenState ~= hide then
        lastHiddenState = hide
        SendReactMessage('Notifications:hideNotification', hide)
    end
end

CreateThread(function()
    repeat Wait(0) until HudReady
    while true do
        local ui = GetMinimapAnchor()
        local resX, resY = GetActiveScreenResolution()

        local x = ui.x * resX
        local y = ui.x * resY + ui.height * resY
        local width = ui.width * resX

        local tmpHide = false
        for _, _ in pairs(tmpHideResources) do tmpHide = true end

        if IsPauseMenuActive() then
            x = 0
            y = 0
        elseif IS_GTA5 and not IsMinimapRendering() then
            x = ui.x * resX
            y = ui.x * resY * 0.4
        elseif IsBigmapActive() then
            x = ui.x * resX
            y = ui.x * resY + ui.height * resY * 2.4
        elseif IsRadarHidden() then 
            x = ui.x * resX
            y = ui.x * resY * 1.5
        end

        -- Only send hide notification if the state changes
        if tmpHide ~= isHidden then
            SetHideNotification(tmpHide)
            isHidden = tmpHide
        end

        -- Update position only if it changes
        SetPosition({
            x = math.floor(x),
            y = math.floor(y),
            width = math.floor(width * (IsBigmapActive() and 1.6 or 1.0)),
        })

        Wait(100)
    end
end)

local lastHash, lastTime = nil, 0

local lastHash, lastTime = nil, 0

exports('addNotification', function(icon, header, title, subtitle, content, duration, sticky)
    local data = {
        icon = icon,
        header = header,
        title = title,
        subtitle = subtitle,
        content = content,
        duration = duration or 10000,
        sticky = sticky or false
    }

    local hash = json.encode(data)
    local now = GetGameTimer()

    if hash == lastHash and now - lastTime < 150 then
        return
    end

    lastHash = hash
    lastTime = now
    SendReactMessage('addNotification', data)
end)


--RegisterNetEvent('fb_ui:addNotification')
--AddEventHandler('fb_ui:addNotification', function(icon, header, title, subtitle, content, duration, sticky)
 ---   print('[DEBUG] fb_ui:addNotification EVENT')
--    exports['fb_ui']:addNotification(icon, header, title, subtitle, content, duration, sticky)
--end)

exports('tmpHideNotification', function(value, forceResource)
    if value then
        tmpHideResources[forceResource or GetInvokingResource()] = true
    else
        tmpHideResources[forceResource or GetInvokingResource()] = nil
    end
end)

RegisterCommand('p', function()
    exports['fb_ui']:displayRequest(
        'Demande de Confirmation',
        'Voulez-vous accepter cette demande ?',
        function()
            print('Vous avez accepté la demande.')
        end,
        function()
            print('Vous avez refusé la demande.')
        end
    )
end)


-- Commande pour tester les notifications
RegisterCommand('notifTest', function()
    exports['fb_ui']:addNotification(
        'https://image.noelshack.com/fichiers/2025/41/6/1760205509-logo-png.png', -- ou ce que tu veux afficher comme icône/bannière
        nil,
        'Test Notification',
        'Test',
        '~p~Ceci est une notification de test.\n~s~Merci de l\'avoir lancée !',
        6000
    )
end)

-- CreateThread(function()
--     while true do
--         exports[GetCurrentResourceName()]:addNotification('https://cdn.discordapp.com/attachments/1252025248228839454/1252025317128667278/E7OqkCqWYAUGHdd.png?ex=6675fcf1&is=6674ab71&hm=d80d4b73f2214b030dd42d45db22d3d46977963763f36fb68a7a5aa4eef7ea97&', nil, '' .. serverName, 'Annonce', '~p~' .. math.random(0, 200) .. ' ~s~joueurs connecté !\n~s~Nous vous remercions de jouer à FlashBack.', 6000)
--         Wait(10000)
--     end
-- end)

RegisterCommand('testadvnotif', function()
    ESX.ShowAdvancedNotification(
        'https://image.noelshack.com/fichiers/2025/41/6/1760205509-logo-png.png', -- ou ce que tu veux afficher comme icône/bannière
        nil,
        'Test Notification',
        'Test',
        '~p~Ceci est une notification de test.\n~s~Merci de l\'avoir lancée !',
        6000
    )
end)

RegisterCommand('testadvnotif2', function()
    ESX.ShowAdvancedNotification2(
        'Titre Avancé 2',
        'Sous-titre 2',
        '~b~Ceci est un test de ShowAdvancedNotification2\n~s~Deuxième version OK !',
        nil,
        10000,
        nil
    )
end)
