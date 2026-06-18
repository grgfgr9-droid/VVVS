local Blips, busy, harvest = {}, false, false
local rbusy, rplate, rid = false, nil, false
local rveh = 0
local LumberjackTrees, lbusy = {}, false
if Config.oldESX then
    ESX = exports["es_extended"]:getSharedObject()

    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function(xPlayer)
        ESX.PlayerData = xPlayer
        PlayerLoaded = true
    end)
end

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    for k, v in pairs(Blips) do
        RemoveBlip(v)
    end
    Blips = {}
    ESX.PlayerData.job = job
    for k, v in pairs(Config.Harvest) do
        if (not v.job or v.job == job.name) and v.blip then
            local blip = AddBlipForCoord(v.coords)

            SetBlipSprite (blip, v.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale  (blip, 0.7)
            SetBlipColour (blip, v.blip.color)
            SetBlipAsShortRange(blip, true)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.blip.label)
            EndTextCommandSetBlipName(blip)
            table.insert(Blips, blip)
        end
    end
    for k, v in pairs(Config.Rental or {}) do
        if (not v.job or v.job == job.name) and v.blip then
            local blip = AddBlipForCoord(v.coords)

            SetBlipSprite (blip, v.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale  (blip, 0.7)
            SetBlipColour (blip, v.blip.color)
            SetBlipAsShortRange(blip, true)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.blip.label)
            EndTextCommandSetBlipName(blip)
            table.insert(Blips, blip)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX.PlayerData do Citizen.Wait(100) end
    while not ESX.PlayerData.job do Citizen.Wait(100) end
    for k, v in pairs(Config.Harvest) do
        if (not v.job or v.job == ESX.PlayerData.job.name) and v.blip then
            local blip = AddBlipForCoord(v.coords)

            SetBlipSprite (blip, v.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale  (blip, 0.7)
            SetBlipColour (blip, v.blip.color)
            SetBlipAsShortRange(blip, true)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.blip.label)
            EndTextCommandSetBlipName(blip)
            table.insert(Blips, blip)
        end
    end
    for k, v in pairs(Config.Rental or {}) do
        if (not v.job or v.job == ESX.PlayerData.job.name) and v.blip then
            local blip = AddBlipForCoord(v.coords)

            SetBlipSprite (blip, v.blip.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale  (blip, 0.7)
            SetBlipColour (blip, v.blip.color)
            SetBlipAsShortRange(blip, true)

            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.blip.label)
            EndTextCommandSetBlipName(blip)
            table.insert(Blips, blip)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX.PlayerData do Citizen.Wait(100) end
    while not ESX.PlayerData.job do Citizen.Wait(100) end
    if Config.Lumberjack and Config.Lumberjack.blip then
        local blip = AddBlipForCoord(Config.Lumberjack.zoneCenter)
        SetBlipSprite (blip, Config.Lumberjack.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale  (blip, 0.8)
        SetBlipColour (blip, Config.Lumberjack.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Lumberjack.blip.label)
        EndTextCommandSetBlipName(blip)
        table.insert(Blips, blip)
    end
end)

local function SpawnTreeAt(pos)
    local models = Config.Lumberjack.props or {}
    local model = models[math.random(1, #models)]
    local hash = GetHashKey(model)
    RequestModel(hash)
    local tries = 0
    while not HasModelLoaded(hash) and tries < 200 do Citizen.Wait(0) tries = tries + 1 end
    local obj = CreateObject(hash, pos.x, pos.y, pos.z, true, true, false)
    PlaceObjectOnGroundProperly(obj)
    SetEntityAsMissionEntity(obj, true, true)
    FreezeEntityPosition(obj, true)
    return obj
end

local function RandomPosInZone()
    local c = Config.Lumberjack.zoneCenter
    local r = Config.Lumberjack.radius
    local angle = math.random() * 2.0 * math.pi
    local dist = math.random() * r
    local x = c.x + math.cos(angle) * dist
    local y = c.y + math.sin(angle) * dist
    local z = c.z + 50.0
    local found, gz = GetGroundZFor_3dCoord(x, y, z, false)
    return vec3(x, y, (found and gz) or c.z)
end

local function PopulateLumberjack()
    local max = Config.Lumberjack.maxTrees or 10
    while #LumberjackTrees < max do
        local pos = RandomPosInZone()
        local ok = true
        for i = 1, #LumberjackTrees do
            if #(pos - LumberjackTrees[i].pos) < 3.0 then ok = false break end
        end
        if ok then
            local obj = SpawnTreeAt(pos)
            table.insert(LumberjackTrees, {obj = obj, pos = pos})
        end
        Citizen.Wait(0)
    end
end

Citizen.CreateThread(function()
    while not ESX.PlayerData do Citizen.Wait(100) end
    while not ESX.PlayerData.job do Citizen.Wait(100) end
    while true do
        local sleep = 1000
        if Config.Lumberjack then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distZone = #(coords - Config.Lumberjack.zoneCenter)
            if distZone < (Config.Lumberjack.radius + 30.0) then
                sleep = 0
                if #LumberjackTrees == 0 then PopulateLumberjack() end
                for i = 1, #LumberjackTrees do
                    local t = LumberjackTrees[i]
                    local d = #(coords - t.pos)
                    --if d < 10.0 then
                     --   DrawMarker(1, t.pos.x, t.pos.y, t.pos.z+0.5, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 1.2, 1.2, 1.0, 139,69,19, 100, false, true, 2, false, false, false, false)
                    --end
                    if d < 2.0 and not lbusy then
                        ESX.ShowHelpNotification(Config.Control.name..'couper l\'arbre')
                        if IsControlJustReleased(0, Config.Control.index) then
                            lbusy = true
                            local dict = 'melee@large_wpn@streamed_core'
                            RequestAnimDict(dict)
                            while not HasAnimDictLoaded(dict) do Citizen.Wait(0) end

                            local axeModel = GetHashKey('prop_w_me_hatchet')
                            RequestModel(axeModel)
                            while not HasModelLoaded(axeModel) do Citizen.Wait(0) end
                            local axe = CreateObject(axeModel, coords.x, coords.y, coords.z, true, true, true)
                            AttachEntityToEntity(axe, ped, GetPedBoneIndex(ped, 57005), 0.09, 0.03, -0.02, -78.0, 13.0, 28.0, false, true, true, true, 0, true)

                            TaskPlayAnim(ped, dict, 'ground_attack_on_spot', 8.0, -8.0, -1, 1, 0, false, false, false)
                            Citizen.Wait((Config.Lumberjack.chopTime or 5) * 1000)
                            DeleteObject(axe)
                            ClearPedTasksImmediately(ped)
                            ESX.TriggerServerCallback('0harvest0:lumberjack:reward', function(ok)
                                if ok then
                                    DeleteObject(t.obj)
                                    table.remove(LumberjackTrees, i)
                                    local pos = RandomPosInZone()
                                    local obj = SpawnTreeAt(pos)
                                    table.insert(LumberjackTrees, {obj = obj, pos = pos})
                                    ESX.ShowNotification('Bois récupéré')
                                else
                                    ESX.ShowNotification('Action invalide')
                                end
                                lbusy = false
                            end)
                            break
                        end
                    end
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)

RegisterNetEvent('0harvest0:lumberjack:chopFromObject')
AddEventHandler('0harvest0:lumberjack:chopFromObject', function(obj)
    if not Config.Lumberjack then return end
    for i = 1, #LumberjackTrees do
        local t = LumberjackTrees[i]
        if t.obj == obj then
            DeleteObject(t.obj)
            table.remove(LumberjackTrees, i)
            local pos = RandomPosInZone()
            local newObj = SpawnTreeAt(pos)
            table.insert(LumberjackTrees, {obj = newObj, pos = pos})
            return
        end
    end
    if DoesEntityExist(obj) then
        DeleteObject(obj)
    end
end)

Citizen.CreateThread(function()
    while not ESX.PlayerData do Citizen.Wait(100) end
    while not ESX.PlayerData.job do Citizen.Wait(100) end
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        for k, v in pairs(Config.Harvest) do
            if not v.job or v.job == ESX.PlayerData.job.name then
                local dist = Vdist(v.coords, coords)
                if dist < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(Config.Marker.type, v.coords, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.Marker.x, Config.Marker.y, Config.Marker.z, 255, 0, 0, 100, false, true, 2, false, false, false, false)
                    if dist < (Config.Marker.x / 2) and not busy then
                        ESX.ShowHelpNotification(Config.Control.name..v.label)
                        if IsControlJustReleased(0, Config.Control.index) then
                            busy = true
                            StartHarvest(k)
                        end
                    end
                end
                if dist > (Config.Marker.x / 2) and harvest == k then
                    Citizen.CreateThread(function()
                        harvest = false
                        ClearPedTasksImmediately(PlayerPedId())
                        Citizen.Wait((v.time + Config.cd) * 1000)
                        busy = false
                    end)
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)

Citizen.CreateThread(function()
    while not ESX.PlayerData do Citizen.Wait(100) end
    while not ESX.PlayerData.job do Citizen.Wait(100) end
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        for k, v in pairs(Config.Rental or {}) do
            if not v.job or v.job == ESX.PlayerData.job.name then
                local dist = Vdist(v.coords, coords)
                if dist < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(Config.Marker.type, v.coords, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.Marker.x, Config.Marker.y, Config.Marker.z, Config.Marker.r, Config.Marker.g, Config.Marker.b, 100, false, true, 2, false, false, false, false)
                    if dist < (Config.Marker.x / 2) and not rbusy and not rplate then
                        ESX.ShowHelpNotification(Config.Control.name..v.label)
                        if IsControlJustReleased(0, Config.Control.index) then
                            rbusy = true
                            OpenRentalMenu(k)
                        end
                    end
                end
                local distReturn = Vdist(v.returnCoords, coords)
                if distReturn < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(Config.Marker.type, v.returnCoords, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.Marker.x, Config.Marker.y, Config.Marker.z, 0, 255, 0, 100, false, true, 2, false, false, false, false)
                    if distReturn < (Config.Marker.x / 2) and rplate then
                        ESX.ShowHelpNotification(Config.Control.name..'ramener le véhicule pour récupérer la caution')
                        if IsControlJustReleased(0, Config.Control.index) then
                            local veh = GetVehiclePedIsIn(ped, false)
                            if veh ~= 0 then
                                local plateText = GetVehicleNumberPlateText(veh)
                                local plateTrim = string.gsub(plateText or '', '%s+', '')
                                local expected8 = string.sub(rplate or '', 1, 8)
                                if veh == rveh or plateTrim == rplate or plateTrim == expected8 then
                                    ESX.TriggerServerCallback('0harvest0:rental:refund', function(ok)
                                        if ok then
                                            SetEntityAsMissionEntity(veh, true, true)
                                            DeleteVehicle(veh)
                                            rplate = nil
                                            rid = false
                                            rbusy = false
                                            rveh = 0
                                            ESX.ShowNotification('Caution remboursée')
                                        else
                                            ESX.ShowNotification('Action invalide')
                                        end
                                    end)
                                else
                                    ESX.ShowNotification('Ce n\'est pas le véhicule de location')
                                end
                            end
                        end
                    end
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)

function OpenRentalMenu(id)
    exports['fb_ui']:displayPrompt('Achat véhicule', 'Choisissez votre moyen de paiement', false, {
        {
            text = 'Payer en espèces',
            style = { color = 'green', active = true, icon = 'money' },
            cb = function()
                ESX.TriggerServerCallback('0harvest0:rental:pay', function(ok, plate)
                    if ok then
                        rplate = plate
                        rid = id
                        SpawnRentalVehicle(id, plate)
                        ESX.ShowNotification('Caution payée')
                    else
                        ESX.ShowNotification('Paiement refusé')
                        rbusy = false
                    end
                end, id, 'cash')
            end
        },
        {
            text = 'Payer par carte bancaire',
            style = { color = 'blue', active = true, icon = 'credit_card' },
            cb = function()
                exports['fb_ui']:OpenKeypad(function(pin)
                    if not pin or type(pin) ~= 'string' then return end
                    ESX.TriggerServerCallback('0harvest0:rental:pay', function(ok, plate_or_reason)
                        if ok then
                            rplate = plate_or_reason
                            rid = id
                            SpawnRentalVehicle(id, plate_or_reason)
                            if exports and exports['fb_ui'] and exports['fb_ui'].CloseKeypad then exports['fb_ui']:CloseKeypad() end
                            ESX.ShowNotification('Caution payée')
                        else
                            if plate_or_reason == 'bad_pin' then
                                ESX.ShowNotification('Mauvais code')
                            elseif plate_or_reason == 'no_cb' then
                                ESX.ShowNotification("Vous n'avez pas de CB")
                            elseif plate_or_reason == 'insufficient' then
                                ESX.ShowNotification('Solde insuffisant')
                            else
                                ESX.ShowNotification('Paiement refusé')
                            end
                            rbusy = false
                        end
                    end, id, 'bank', pin)
                end, 'Entrez le code de la carte')
            end
        },
        {
            text = 'Annuler',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function() rbusy = false end
        }
    })
end

function SpawnRentalVehicle(id, plate)
    local v = Config.Rental[id]
    local model = GetHashKey(v.vehicle)
    RequestModel(model)
    while not HasModelLoaded(model) do Citizen.Wait(0) end
    local veh = CreateVehicle(model, v.spawn.x, v.spawn.y, v.spawn.z, v.heading or 0.0, true, false)
    SetVehicleNumberPlateText(veh, plate)
    SetVehicleOnGroundProperly(veh)
    SetEntityAsMissionEntity(veh, true, true)
    TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    SetModelAsNoLongerNeeded(model)
    rveh = veh
end

function StartHarvest(id)
    harvest = id
    local time = Config.Harvest[id].time
    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        local anim = Config.Harvest[id].anim
        local propObj = nil

        if Config.Harvest[id].prop then
            local model = GetHashKey(Config.Harvest[id].prop)
            RequestModel(model)
            while not HasModelLoaded(model) do Citizen.Wait(0) end
            local coords = GetEntityCoords(ped)
             propObj = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
             local p = Config.Harvest[id].propPlacement or {0.09, 0.03, -0.02, -78.0, 13.0, 28.0}
             AttachEntityToEntity(propObj, ped, GetPedBoneIndex(ped, 57005), p[1], p[2], p[3], p[4], p[5], p[6], false, true, true, true, 0, true)
         end

        if anim and anim.dict then
            RequestAnimDict(anim.dict)
            while not HasAnimDictLoaded(anim.dict) do Citizen.Wait(0) end
            TaskPlayAnim(ped, anim.dict, anim.name or 'base_female', 8.0, -8.0, -1, anim.flag or 1, 0, false, false, false)
        end
        while harvest == id do
            for i = 1, time * 10 do
                if harvest ~= id then break end
                Citizen.Wait(100)
            end
            if harvest ~= id then break end
            
            local loading = true
            if harvest == id then
                ESX.TriggerServerCallback('0harvest0:harvestItem', function(cb)
                    if not cb then
                        harvest = false
                        loading = false
                        ClearPedTasksImmediately(PlayerPedId())
                        Citizen.Wait((time + Config.cd) * 1000)
                        busy = false
                    else
                        loading = false
                    end
                end, id)
                while loading do Citizen.Wait(0) end
            end
        end
        if propObj then
            DeleteObject(propObj)
        end
    end)
end
