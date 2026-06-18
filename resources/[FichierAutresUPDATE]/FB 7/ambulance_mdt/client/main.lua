ESX = exports["es_extended"]:getSharedObject()

local isMdtOpen = false

RegisterNetEvent('ambulance_mdt:open')
AddEventHandler('ambulance_mdt:open', function()
    if not isMdtOpen then
        ToggleMDT(true)
    end
end)


RegisterNUICallback('close', function(data, cb)
    ToggleMDT(false)
    cb('ok')
end)

RegisterNUICallback('login', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:login', function(success, name, rank)
        if success then
            cb({status = 'ok', name = name, rank = rank})
        else
            cb({status = 'error', message = message})
        end
    end, data.username, data.password)
end)

RegisterNUICallback('searchPerson', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:searchPerson', function(results)
        cb(results)
    end, data.query)
end)

RegisterNUICallback('searchUnregisteredPerson', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:searchUnregisteredPerson', function(results)
        cb(results)
    end, data.query)
end)

RegisterNUICallback('getCitizenData', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getCitizenData', function(result)
        cb(result)
    end, data.identifier)
end)

RegisterNUICallback('getAdditionalCitizenData', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getAdditionalCitizenData', function(result)
        cb(result)
    end, data.identifier)
end)

RegisterNUICallback('updateMugshot', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:updateMugshot', function(success)
        cb(success)
    end, data.identifier, data.url)
end)

RegisterNUICallback('registerCitizen', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:registerCitizen', function(success)
        cb(success)
    end, data)
end)

-- Removed searchPlate and vehicle details as ambulance usually deals with people

RegisterNUICallback('createReport', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:createReport', function(id)
        if id then
            cb({status = 'ok', id = id})
        else
            cb({status = 'error'})
        end
    end, data)
end)

RegisterNUICallback('updateReport', function(data, cb)
    print("[Ambulance MDT] Client: updateReport called", json.encode(data))
    ESX.TriggerServerCallback('ambulance_mdt:updateReport', function(success)
        print("[Ambulance MDT] Client: updateReport result", success)
        cb({status = 'ok'})
    end, data)
end)

RegisterNUICallback('deleteReport', function(data, cb)
    print("[Ambulance MDT] Client: deleteReport called", json.encode(data))
    ESX.TriggerServerCallback('ambulance_mdt:deleteReport', function(success)
        print("[Ambulance MDT] Client: deleteReport result", success)
        cb({status = 'ok'})
    end, data.id)
end)

RegisterNUICallback('getReports', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getReports', function(results)
        cb(results)
    end, data.limit)
end)

RegisterNUICallback('getAmbulanceForce', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getAmbulanceForce', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('getOfficerProfile', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getOfficerProfile', function(result)
        cb(result)
    end)
end)

RegisterNUICallback('getOfficerInfo', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getOfficerInfo', function(result)
        cb(result)
    end)
end)

RegisterNUICallback('updateOfficerProfile', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:updateOfficerProfile', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('updateOfficerInfo', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:updateOfficerInfo', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('saveOfficerNote', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:saveOfficerNote', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('getRegisteredCitizens', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getRegisteredCitizens', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('duplicateReport', function(data, cb)
    TriggerServerEvent('ambulance_mdt:duplicateReport', data)
    cb('ok')
end)

RegisterNUICallback('getReport', function(data, cb)
    ESX.TriggerServerCallback('ambulance_mdt:getReport', function(result)
        cb(result)
    end, data.id)
end)

local mdtItemName = 'mdtambulance' -- You might want to change this to 'ambulance_tablet'
local paperMdtItemName = 'mdt_paper2'

-- Helper to parse report metadata
local function ParseReportMetadata(metadata)
    if not metadata then return nil end
    
    local rId = metadata.reportId or metadata.report_id
    local rType = metadata.reportType or metadata.report_type

    -- Fallback: Parse description if specific fields are missing
    if not rId and metadata.description then
        local parsedId, parsedType = metadata.description:match("Rapport #(%d+) %((.+)%)")
        if parsedId then
            rId = tonumber(parsedId)
            rType = parsedType
        end
    end

    if rId then
        return {
            id = rId,
            type = rType
        }
    end
    return nil
end

function ToggleMDT(state, style, reportData)
    isMdtOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({
        action = state and 'open' or 'close',
        style = style or 'digital',
        reportData = reportData
    })
    if state then
        local ped = PlayerPedId()
        local animDict = "amb@world_human_seat_wall_tablet@female@base"
        local animName = "base"
        
        if style == 'paper' then
            animDict = "amb@world_human_clipboard@male@idle_a"
            animName = "idle_a"
        end

        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do Citizen.Wait(0) end
        TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 50, 0, false, false, false)
    else
        ClearPedTasks(PlayerPedId())
    end
end

RegisterNetEvent('ambulance_mdt:open')
AddEventHandler('ambulance_mdt:open', function(style)
    if not isMdtOpen then
        ToggleMDT(true, style)
    end
end)

-- Commande pour dupliquer (à utiliser via menu contextuel ou commande directe)
RegisterCommand('duplicate_mdt_ems', function()
    TriggerServerEvent('ambulance_mdt:duplicateMdt')
end)

-- Gestion ouverture via Item (Compatible Ox Inventory si configuré comme usable)
exports('useMdt', function(data, slot)
    ToggleMDT(true, 'digital')
end)

-- Helper function to broadcast to nearby players
local function BroadcastToNearbyPlayers(metadata)
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    local nearbyPlayers = {}
    
    -- Get active players (client side known players)
    local activePlayers = GetActivePlayers()
    
    for _, player in ipairs(activePlayers) do
        local targetPed = GetPlayerPed(player)
        local targetCoords = GetEntityCoords(targetPed)
        local distance = #(myCoords - targetCoords)
        
        if player ~= PlayerId() and distance < 5.0 then
            local serverId = GetPlayerServerId(player)
            table.insert(nearbyPlayers, serverId)
        end
    end
    
    if #nearbyPlayers > 0 then
        TriggerServerEvent('ambulance_mdt:broadcastPaperItem', nearbyPlayers, metadata)
    end
end

exports('usePaperMdt', function(data, slot)
    -- Try to find metadata in various places (Ox Inventory structure vs others)
    local metadata = data and (data.metadata or data.info)
    local reportData = ParseReportMetadata(metadata)
    
    -- If no report data found but we have a slot, try fetching from server (Ox Inventory workaround)
    if not reportData and data and data.slot then
        ESX.TriggerServerCallback('ambulance_mdt:getPaperMetadata', function(serverMetadata)
            if serverMetadata then
                reportData = ParseReportMetadata(serverMetadata)
                if reportData then
                    ToggleMDT(true, 'paper', reportData)
                    BroadcastToNearbyPlayers(serverMetadata)
                else
                    ToggleMDT(true, 'paper', nil)
                end
            else
                ToggleMDT(true, 'paper', nil)
            end
        end, data.slot)
        return -- Exit and wait for callback
    end
    
    ToggleMDT(true, 'paper', reportData)
    BroadcastToNearbyPlayers(metadata)
end)

RegisterNetEvent('ambulance_mdt:usePaperItem', function(metadata, isSource)
    print("[Ambulance MDT] Client: usePaperItem triggered. isSource: " .. tostring(isSource))
    
    local reportData = ParseReportMetadata(metadata)
    
    ToggleMDT(true, 'paper', reportData)

    -- If we are the source user, find nearby players and tell server to show them too
    if isSource then
        BroadcastToNearbyPlayers(metadata)
    end
end)

RegisterCommand('openmdt_ems', function()
    local hasItem = false
    local style = 'digital'
    
    if GetResourceState('ox_inventory') == 'started' then
        local count = exports.ox_inventory:Search('count', mdtItemName)
        if count and count > 0 then 
            hasItem = true 
            style = 'digital'
        else
            local countPaper = exports.ox_inventory:Search('count', paperMdtItemName)
            if countPaper and countPaper > 0 then
                hasItem = true
                style = 'paper'
            end
        end
    else
        local playerData = ESX.GetPlayerData()
        if playerData and playerData.inventory then
            for _, item in ipairs(playerData.inventory) do
                if item.name == mdtItemName and item.count > 0 then
                    hasItem = true
                    style = 'digital'
                    break
                elseif item.name == paperMdtItemName and item.count > 0 then
                    hasItem = true
                    style = 'paper'
                    break
                end
            end
        end
    end

    if hasItem then
        if not isMdtOpen then
            ToggleMDT(true, style)
        else
            ToggleMDT(false)
        end
    else
        ESX.ShowNotification('Vous avez besoin d\'une tablette ou d\'un dossier pour faire cela.')
    end
end)

RegisterKeyMapping('openmdt_ems', 'Ouvrir le MDT Ambulance', 'keyboard', 'F7')
