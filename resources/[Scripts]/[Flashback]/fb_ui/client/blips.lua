-- Produced by Chinaleak
-- Mis par S4NA LEAKS
-- N'essaie pas de modifier ce code sans mon consentement ou tu vas payer !
-- Discord: MadeInChina
-- Discord: S4NA LEAKS

local activeBlips = {}

local function CreateMapBlip(data)
    if data.hidden then
        return nil
    end

    if activeBlips[data.id] then
        if DoesBlipExist(activeBlips[data.id]) then
            RemoveBlip(activeBlips[data.id])
        end
    end

    local blip = AddBlipForCoord(data.x, data.y, data.z)
    SetBlipSprite(blip, tonumber(data.sprite))
    SetBlipColour(blip, tonumber(data.color))
    SetBlipScale(blip, tonumber(data.scale))
    SetBlipAlpha(blip, tonumber(data.alpha) or 255)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.name)
    EndTextCommandSetBlipName(blip)

    activeBlips[data.id] = blip
    return blip
end


CreateThread(function()
    while true do
        Wait(800)

        local isOnMap = false
        if GetPauseMenuSelection then
            local a, b = GetPauseMenuSelection()
            isOnMap = a == 0 and b == 0
        end
        if IsUiappActiveByHash then
            isOnMap = IsUiappActiveByHash(`MAP`)
        end
        if IsPauseMenuActive() and isOnMap then
            SendReactMessage('Blips:MapActive', {})

            while IsPauseMenuActive() and isOnMap do
                if GetPauseMenuSelection then
                    local a, b = GetPauseMenuSelection()
                    isOnMap = a == 0 and b == 0
                end
                if IsUiappActiveByHash then
                    isOnMap = IsUiappActiveByHash(`MAP`)
                end

                if IS_RDR2 then
                    DisableControlAction(0, ControlsByInput.INPUT_FRONTEND_X, true)
                end

                if IsDisabledControlJustReleased(2, ControlsByInput.INPUT_FRONTEND_X) then
                    TriggerEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_', function(blips)
                        SendReactMessage('Blips:Update', blips)
                        SendReactMessage('Blips:Open', {})
                        AddNuiFocus('blips')
                    end)
                end

                Wait(0)
            end

            SendReactMessage('Blips:Closed', {})
        end
    end
end)

RegisterNetEvent('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_')
AddEventHandler('Chinaleak:qskodoqkgjrijpqsmxwcxchinaleakk_', function(blipId, blipData)
    CreateMapBlip(blipData)
    if HasNuiFocus('blips') then
        SendReactMessage('Blips:Patch', { blipId = blipId, blipData = blipData })
    end
end)

RegisterNUICallback('Blips:DeleteLive', function(data, cb)
    TriggerEvent('Chinaleak:sdplazretuzilpsflqssjgritejzaeazchinaleaksdko_', data.blipId)
    cb('ok')
end)

RegisterNUICallback('Blips:LiveBlip', function(body, cb)
    TriggerEvent('Chinaleak:skqokdoqkghpzzapzaepazchinasppsps_', body)
    cb('ok')
end)

RegisterNUICallback('Blips:ToggleBlip', function(data, cb)
    TriggerServerEvent(
    data.hide and 'Chinaleak:sqjdjsdqisdqjsqdichinahidesqjdsdiqjsd_' or
    'Chinaleak:sqjdjsdqisdqjsqdichinashowwwsqjdsdiqjsd_', data.blipId)
    cb('ok')
end)

RegisterNUICallback('Blips:Close', function(_, cb)
    RemoveNuiFocus('blips')
    SendReactMessage('Blips:Closed', {})
    cb('ok')
end)

RegisterNUICallback('Blips:Create', function(data, cb)
    if IS_RDR2 then
        data.streetName = tostring(GetMapZoneAtCoords(data.x, data.y, data.z, 10))
    else
        local streetNameHash = GetStreetNameAtCoord(data.x, data.y, data.z)
        data.streetName = GetStreetNameFromHashKey(streetNameHash)
    end
    TriggerServerEvent('chinaleak:sqidjjsdqijsidqijsqdchinacreateskjosqdkdsq_', data)
    cb('ok')
end)

RegisterNUICallback('Blips:Update', function(data, cb)
    if IS_RDR2 then
        data.streetName = tostring(GetMapZoneAtCoords(data.x, data.y, data.z, 10))
    else
        local streetNameHash = GetStreetNameAtCoord(data.x, data.y, data.z)
        data.streetName = GetStreetNameFromHashKey(streetNameHash)
    end
    TriggerServerEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsupdate_', data)
    cb('ok')
end)

RegisterNUICallback('Blips:GetPlayerPosition', function(_, cb)
    local x, y, z = table.unpack(GetEntityCoords(PlayerPedId()))
    cb({ x = x, y = y, z = z })
end)

RegisterNUICallback('Blips:GetMapPosition', function(_, cb)
    SetCursorLocation(0.50, 0.50)

    local blipCreated = false
    local blipCoords = {}

    RemoveNuiFocus('blips')
    while not blipCreated do
        SetMouseCursorSprite(11)

        if IsWaypointActive() then
            blipCreated = true
            local coords = nil
            if IS_GTA5 then
                local waypointBlip = GetFirstBlipInfoId(8)
                coords = GetBlipCoords(waypointBlip)
            else
                coords = GetWaypointCoords()
            end
            SetWaypointOff()
            blipCoords = { x = coords.x, y = coords.y, z = coords.z }
        end

        Wait(0)
    end
    Wait(1000)
    AddNuiFocus('blips')
    cb(blipCoords)
end)

RegisterNUICallback('Blips:GetGroup', function(_, cb)
    local groupId = exports.fb_ui:ShowInput('Numéro du groupe', false, 32, 'number')
    cb(groupId)
end)

RegisterNUICallback('Blips:Delete', function(data, cb)
    TriggerServerEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsdelete_', data.blipId)
    cb('ok')
end)

RegisterNUICallback('Blips:SharePlayer', function(data, cb)
    local playerId = exports.fb_ui:ShowInput('ID du joueur', false, 32, 'number')
    if playerId and playerId ~= '' and tonumber(playerId) > 0 then
        TriggerServerEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdsshare_', playerId, data.blipId)
    end
    cb('ok')
end)

RegisterNUICallback('Blips:ShareGroup', function(data, cb)
    local groupId = exports.fb_ui:ShowInput('Numéro du groupe', false, 32, 'number')
    if groupId and groupId ~= '' and tonumber(groupId) > 0 then
        TriggerEvent('chinaleak:chinajsdsqdjiqsdjlzpdalzpdsmqdssharetogrouppp_', groupId, data.blipId)
    end
    cb('ok')
end)

RegisterNetEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_')
AddEventHandler('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_', function(cb)
    TriggerServerEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_', cb)
end)

RegisterNetEvent('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinahideblip')
AddEventHandler('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinahideblip', function(blipId)
    if activeBlips[blipId] then
        if DoesBlipExist(activeBlips[blipId]) then
            RemoveBlip(activeBlips[blipId])
        end
        activeBlips[blipId] = nil
    end
    SendReactMessage('Blips:Hide', { blipId = blipId })
end)

RegisterNetEvent('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinashowblip')
AddEventHandler('chinaleak:sqdqskdosqdkosqkodokqsdkosqdkoeifchinashowblip', function(blipId, blipData)
    CreateMapBlip(blipData)
    SendReactMessage('Blips:Show', { blipId = blipId })
end)


RegisterNetEvent('Blips:OpenMenu', function()
    TriggerEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_', function(blips)
        SendReactMessage('Blips:Update', blips)
        SendReactMessage('Blips:Open', {})
        AddNuiFocus('blips')
    end)
end)

RegisterNetEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjiremoveblipp')
AddEventHandler('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjiremoveblipp', function(blipId)
    if activeBlips[blipId] then
        RemoveBlip(activeBlips[blipId])
        activeBlips[blipId] = nil
    end
    SendReactMessage('Blips:Remove', { blipId = blipId })
end)

RegisterNetEvent('fb:blips:authorizedOpen')
AddEventHandler('fb:blips:authorizedOpen', function()
    SendReactMessage('Blips:Open', {})
    AddNuiFocus('blips')
end)

RegisterCommand('fb_blips', function()
    TriggerServerEvent('fb:blips:requestOpen')
end, false)

RegisterNetEvent('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjirloaddblipp')
AddEventHandler('chinaleak:jsjqsidsqjqsdjdqsjisqdjisjirloaddblipp', function(blips)
    for id, blip in pairs(activeBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    activeBlips = {}

    if blips and type(blips) == 'table' then
        for _, blipData in ipairs(blips) do
            CreateMapBlip(blipData)
        end
    end

    SendReactMessage('Blips:Update', blips)
end)

CreateThread(function()
    Wait(2000)
    print("check")
    TriggerServerEvent('ChinaLeak:sqkodkqdoksqodkqchinaleakskdqodkqodkqs_')
end)

