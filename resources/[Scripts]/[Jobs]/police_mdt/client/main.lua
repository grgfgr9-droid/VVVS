ESX = exports["es_extended"]:getSharedObject()

local isMdtOpen = false

RegisterNetEvent('police_mdt:open')
AddEventHandler('police_mdt:open', function()
    if not isMdtOpen then
        ToggleMDT(true)
    end
end)


RegisterNUICallback('close', function(data, cb)
    ToggleMDT(false)
    cb('ok')
end)

RegisterNUICallback('login', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:login', function(success, name, rank)
        if success then
            cb({status = 'ok', name = name, rank = rank})
        else
            cb({status = 'error', message = message})
        end
    end, data.username, data.password)
end)

RegisterNUICallback('searchPerson', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:searchPerson', function(results)
        cb(results)
    end, data.query)
end)

RegisterNUICallback('searchUnregisteredPerson', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:searchUnregisteredPerson', function(results)
        cb(results)
    end, data.query)
end)

RegisterNUICallback('getCitizenData', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getCitizenData', function(result)
        cb(result)
    end, data.identifier)
end)

RegisterNUICallback('getAdditionalCitizenData', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getAdditionalCitizenData', function(result)
        cb(result)
    end, data.identifier)
end)

RegisterNUICallback('updateMugshot', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:updateMugshot', function(success)
        cb(success)
    end, data.identifier, data.url)
end)

RegisterNUICallback('registerCitizen', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:registerCitizen', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('searchPlate', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:searchPlate', function(results)
        cb(results or {})
    end, data.query)
end)

RegisterNUICallback('getVehicleDetails', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getVehicleDetails', function(result)
        cb(result)
    end, data.plate)
end)

RegisterNUICallback('createReport', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:createReport', function(id)
        if id then
            cb({status = 'ok', id = id})
        else
            cb({status = 'error'})
        end
    end, data)
end)

RegisterNUICallback('updateReport', function(data, cb)
    print("[Police MDT] Client: updateReport called", json.encode(data))
    ESX.TriggerServerCallback('police_mdt:updateReport', function(success)
        print("[Police MDT] Client: updateReport result", success)
        cb({status = 'ok'})
    end, data)
end)

RegisterNUICallback('deleteReport', function(data, cb)
    print("[Police MDT] Client: deleteReport called", json.encode(data))
    ESX.TriggerServerCallback('police_mdt:deleteReport', function(success)
        print("[Police MDT] Client: deleteReport result", success)
        cb({status = 'ok'})
    end, data.id)
end)

RegisterNUICallback('deleteTicket', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:deleteTicket', function(success)
        cb(success)
    end, data.id)
end)

RegisterNUICallback('createWarrant', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:createWarrant', function(success)
        cb({status = 'ok'})
    end, data)
end)

RegisterNUICallback('getReports', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getReports', function(results)
        cb(results)
    end, data.limit)
end)

RegisterNUICallback('getWarrants', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getWarrants', function(results)
        cb(results)
    end, data.limit)
end)

RegisterNUICallback('getConvictions', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getConvictions', function(results)
        cb(results)
    end, data.identifier)
end)

RegisterNUICallback('addConviction', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:addConviction', function(success)
        cb({status = 'ok'})
    end, data)
end)

RegisterNUICallback('deleteConviction', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:deleteConviction', function(success)
        cb(success)
    end, data.id, data.username)
end)

RegisterNUICallback('getPoliceForce', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getPoliceForce', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('getOfficerProfile', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getOfficerProfile', function(result)
        cb(result)
    end)
end)

RegisterNUICallback('updateOfficerProfile', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:updateOfficerProfile', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('saveOfficerNote', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:saveOfficerNote', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('createTicket', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:createTicket', function(success)
        cb(success or false)
    end, data)
end)

RegisterNUICallback('getTickets', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getTickets', function(results)
        cb(results or {})
    end, data.identifier)
end)

RegisterNUICallback('getArrestReports', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getArrestReports', function(results)
        cb(results or {})
    end, data.identifier)
end)

RegisterNUICallback('getDispatchBolos', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getDispatchBolos', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('getWeaponsRegistry', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getWeaponsRegistry', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('addWeaponToRegistry', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:addWeaponToRegistry', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('deleteWeaponFromRegistry', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:deleteWeaponFromRegistry', function(success)
        cb(success)
    end, data.id)
end)

RegisterNUICallback('getRegisteredCitizens', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getRegisteredCitizens', function(results)
        cb(results)
    end)
end)

RegisterNUICallback('updateWeaponStatus', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:updateWeaponStatus', function(success)
        cb(success)
    end, data.id, data.is_stolen)
end)

RegisterNUICallback('duplicateReport', function(data, cb)
    TriggerServerEvent('police_mdt:duplicateReport', data)
    cb('ok')
end)

RegisterNUICallback('getReport', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getReport', function(result)
        cb(result)
    end, data.id)
end)

RegisterNUICallback('getTicket', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getTicket', function(result)
        cb(result)
    end, data.id)
end)

local mdtItemName = 'mdt' -- Nom de l'item nécessaire
local paperMdtItemName = 'mdt_paper' -- Nom de l'item papier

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
        -- Auto-detect type if missing but ID looks like an identifier
        if not rType and type(rId) == 'string' and (string.match(rId, "char%d+:") or string.match(rId, ":")) then
            rType = 'criminal_record'
        end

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

RegisterNetEvent('police_mdt:open')
AddEventHandler('police_mdt:open', function(style)
    if not isMdtOpen then
        ToggleMDT(true, style)
    end
end)

-- Commande pour dupliquer (à utiliser via menu contextuel ou commande directe)
RegisterCommand('duplicate_mdt', function()
    TriggerServerEvent('police_mdt:duplicateMdt')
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
    -- print("[Police MDT] Client: Found " .. #activePlayers .. " active players.")
    
    for _, player in ipairs(activePlayers) do
        local targetPed = GetPlayerPed(player)
        local targetCoords = GetEntityCoords(targetPed)
        local distance = #(myCoords - targetCoords)
        
        -- print("[Police MDT] Client: Checking player ID " .. player .. " Distance: " .. distance)

        if player ~= PlayerId() and distance < 5.0 then
            local serverId = GetPlayerServerId(player)
            -- print("[Police MDT] Client: Adding nearby player Server ID: " .. serverId)
            table.insert(nearbyPlayers, serverId)
        end
    end
    
    if #nearbyPlayers > 0 then
        -- print("[Police MDT] Client: Sending broadcast request for " .. #nearbyPlayers .. " players.")
        TriggerServerEvent('police_mdt:broadcastPaperItem', nearbyPlayers, metadata)
    else
        -- print("[Police MDT] Client: No nearby players found to broadcast to.")
    end
end

exports('usePaperMdt', function(data, slot)
    -- Try to find metadata in various places (Ox Inventory structure vs others)
    local metadata = data and (data.metadata or data.info)
    local reportData = ParseReportMetadata(metadata)
    
    -- If no report data found but we have a slot, try fetching from server (Ox Inventory workaround)
    if not reportData and data and data.slot then
        ESX.TriggerServerCallback('police_mdt:getPaperMetadata', function(serverMetadata)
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

RegisterNetEvent('police_mdt:usePaperItem', function(metadata, isSource)
    print("[Police MDT] Client: usePaperItem triggered. isSource: " .. tostring(isSource))
    if metadata then
        print("[Police MDT] Metadata content: " .. json.encode(metadata))
    else
        print("[Police MDT] Metadata is NIL!")
    end

    local reportData = ParseReportMetadata(metadata)
    
    if reportData then
        print("[Police MDT] Parsed reportData: " .. json.encode(reportData))
    else
        print("[Police MDT] Parsed reportData is NIL!")
    end

    ToggleMDT(true, 'paper', reportData)

    -- If we are the source user, find nearby players and tell server to show them too
    if isSource then
        BroadcastToNearbyPlayers(metadata)
    end
end)

RegisterCommand('openmdt', function()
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

RegisterNUICallback('getVehicleLabel', function(data, cb)
    local model = data.model
    if not model then cb("Inconnu") return end
    
    local hash = tonumber(model)
    if not hash then hash = GetHashKey(model) end
    
    local label = GetLabelText(GetDisplayNameFromVehicleModel(hash))
    if label == "NULL" then label = GetDisplayNameFromVehicleModel(hash) end
    
    cb(label)
end)

RegisterNUICallback('getVehicleDetails', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getVehicleDetails', function(result)
        cb(result)
    end, data.plate)
end)

RegisterNUICallback('saveVehicleImage', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:saveVehicleImage', function(success)
        cb(success)
    end, data.plate, data.url)
end)

RegisterNUICallback('addEvidence', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:addEvidence', function(success)
        cb(success)
    end, data)
end)

RegisterNUICallback('getEvidence', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:getEvidence', function(result)
        cb(result)
    end, data.report_id)
end)

RegisterNUICallback('deleteEvidence', function(data, cb)
    ESX.TriggerServerCallback('police_mdt:deleteEvidence', function(success)
        cb(success)
    end, data.id)
end)

RegisterKeyMapping('openmdt', 'Ouvrir le MDT', 'keyboard', 'F7')
