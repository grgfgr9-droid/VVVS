ESX = exports[Config.Framework]:getSharedObject()

local isUIOpen = false
local delivered = false
local cooldown = {}

RegisterCommand('debuginvox', function(source, args)
    if args[1] then
        exports.ox_inventory:openInventory('stash', args[1])
    end
end, false)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        local markerPos = vector3(Config.Position.Marker.Position.x, Config.Position.Marker.Position.y,
            Config.Position.Marker.Position.z)

        local distanceToMarker = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, markerPos.x, markerPos.y,
            markerPos.z)
        if distanceToMarker < 5.0 then
            DrawMarker(Config.Position.Marker.DrawMarker,
                markerPos.x, markerPos.y, markerPos.z, 0, 0, 0, 0, 0, 0, Config.Position.Marker.SizeMarker.x, Config.Position.Marker.SizeMarker.y, Config.Position.Marker.SizeMarker.z, Config.Position.Marker.ColorMarker.r, Config.Position.Marker.ColorMarker.g, Config.Position.Marker.ColorMarker.b, Config.Position.Marker.ColorMarker.a, 0, 0, 0, 0)
        end

        local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z + 1, markerPos.x, markerPos.y, markerPos.z)
        if distance < 2.5 then

            ESX.ShowHelpNotification(Config.Message[Config.Locales].ShowHelpNotification)

            if IsControlJustReleased(0, 38) then

                local PlayerId = PlayerId()
                if cooldown[PlayerId] == nil then
                    cooldown[PlayerId] = 0
                end

                if GetGameTimer() / 1000 - cooldown[PlayerId] >= Config.CooldownGoFast / 1000 then

                    isUIOpen = true

                    SetNuiFocus(true, true)
    
                    local prixFacile = Config.Livraison.facile.reward
                    local prixMoyen = Config.Livraison.moyen.reward
                    local prixDifficile = Config.Livraison.difficile.reward

                    SendNUIMessage({
                        type = "showUI",
                        prixFacile = prixFacile,
                        prixMoyen = prixMoyen,
                        prixDifficile = prixDifficile
                    })
                else
                    local remainingCooldown = Config.CooldownGoFast / 1000 - (GetGameTimer() / 1000 - cooldown[PlayerId])
                    if remainingCooldown >= 3600 then
                        local hours = math.floor(remainingCooldown / 3600)
                        local minutes = math.floor((remainingCooldown % 3600) / 60)
                        ESX.ShowNotification("~r~Vous devez attendre encore " .. hours .. " heures et " .. minutes .. " minutes avant de refaire un GoFast.", 7000)
                    elseif remainingCooldown >= 60 then
                        local minutes = math.floor(remainingCooldown / 60)
                        local seconds = math.floor(remainingCooldown % 60)
                        ESX.ShowNotification("~r~Vous devez attendre encore " .. minutes .. " minutes et " .. seconds .. " secondes avant de refaire un GoFast.", 7000)
                    else
                        local seconds = math.ceil(remainingCooldown)
                        ESX.ShowNotification("~r~Vous devez attendre encore " .. seconds .. " secondes avant de refaire un GoFast.", 7000)
                    end
                end
            end
        end
    end
end)

RegisterNUICallback("closeUI", function()
    isUIOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = "hideUI"
    })
end)

RegisterNUICallback("removeNuiFocus", function(data, cb)
    SetNuiFocus(false, false)
    cb("ok")
end)

AddEventHandler('playerDropped', function()
    SendNUIMessage({ action = 'hideUI' })
    SetNuiFocus(false, false)
end)

RegisterNUICallback("selectedLevel", function(data, cb)
    cooldown[PlayerId()] = GetGameTimer() / 1000
    local vehicleModel
    local livraisonCoords
    local itemName
    local reward

    if data.level == "facile" then
        vehicleModel = GetHashKey(Config.SpawnVehicle.facile)
        livraisonCoords = Config.Livraison.facile.coords
        itemName = Config.Item.facile.name
        reward = Config.Livraison.facile.reward
    elseif data.level == "moyen" then
        vehicleModel = GetHashKey(Config.SpawnVehicle.moyen)
        livraisonCoords = Config.Livraison.moyen.coords
        itemName = Config.Item.moyen.name
        reward = Config.Livraison.moyen.reward
    elseif data.level == "difficile" then
        vehicleModel = GetHashKey(Config.SpawnVehicle.difficile)
        livraisonCoords = Config.Livraison.difficile.coords
        itemName = Config.Item.difficile.name
        reward = Config.Livraison.difficile.reward
    end

    isUIOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "hideUI" })

    if vehicleModel then
        RequestModel(vehicleModel)
        while not HasModelLoaded(vehicleModel) do
            Citizen.Wait(0)
        end

        local spawnCoords = Config.SpawnVehicle.Position[1]
        local vehicle = CreateVehicle(vehicleModel, spawnCoords.x, spawnCoords.y, spawnCoords.z, spawnCoords.w, true,
            false)
        local plate = GetVehicleNumberPlateText(vehicle)
        Wait(100)
        local playerPed = PlayerPedId()
        SetPedIntoVehicle(playerPed, vehicle, -1)
        SetModelAsNoLongerNeeded(vehicleModel)
        FreezeEntityPosition(vehicle, true)

        CreateThread(function()
            local deliveryStartTime = GetGameTimer()
            local deliveryDuration = Config.LivraisonTime * 60 * 1000

            local ButtonsHandle = RequestScaleformMovie('INSTRUCTIONAL_BUTTONS')
            while not HasScaleformMovieLoaded(ButtonsHandle) do
                Wait(0)
            end

            CallScaleformMovieMethod(ButtonsHandle, 'CLEAR_ALL')

            BeginScaleformMovieMethod(ButtonsHandle, 'SET_DATA_SLOT')
            EndScaleformMovieMethod()
            BeginScaleformMovieMethod(ButtonsHandle, 'SET_DATA_SLOT')
            ScaleformMovieMethodAddParamInt(1)
            ScaleformMovieMethodAddParamPlayerNameString('Temps restant: 10:00')
            EndScaleformMovieMethod()
            CallScaleformMovieMethod(ButtonsHandle, 'DRAW_INSTRUCTIONAL_BUTTONS')

            while GetGameTimer() - deliveryStartTime < deliveryDuration do
                Wait(0)

                local remainingTime = deliveryDuration - (GetGameTimer() - deliveryStartTime)
                local minutes = math.floor(remainingTime / 60000)
                local seconds = math.floor((remainingTime % 60000) / 1000)
                local formattedTime = string.format("Temps restant: %02d:%02d", minutes, seconds)

                BeginScaleformMovieMethod(ButtonsHandle, 'SET_DATA_SLOT')
                ScaleformMovieMethodAddParamInt(1)
                ScaleformMovieMethodAddParamPlayerNameString(formattedTime)
                EndScaleformMovieMethod()
                CallScaleformMovieMethod(ButtonsHandle, 'DRAW_INSTRUCTIONAL_BUTTONS')
                DrawScaleformMovieFullscreen(ButtonsHandle, 255, 255, 255, 255, 1)

                if delivered then
                    return
                end
            end

            SetScaleformMovieAsNoLongerNeeded(ButtonsHandle)

            ESX.ShowNotification("~r~Le temps de livraison est écoulé. Vous avez échoué à livrer le véhicule.", 7000)

            if Config.MacronExplosion then 

                ESX.ShowNotification(Config.Message[Config.Locales].MacronExplosion, 7000)

                Wait(1000)

                SendNUIMessage({
                    action = "playSound",
                    volume = 0.7
                })

                exports.rprogress:Start(" ", 4000)

                AddExplosion(GetEntityCoords(vehicle), 4, 1.0, true, false, 1.0, false)
                SetEntityHealth(vehicle, 0)        -- Endommage le véhicule
                SetVehicleEngineHealth(vehicle, 0) -- Endommage le moteur
                SetVehicleBodyHealth(vehicle, 0)   -- Endommage la carrosserie
                SetVehicleFuelLevel(vehicle, 0)    -- Vide le réservoir
                SetVehicleDoorsLocked(vehicle, 2)  -- Verrouille toutes les portes
            
            end
            
            SetScaleformMovieAsNoLongerNeeded(ButtonsHandle)
        end)

        local timer = 0

        ESX.ShowNotification(Config.Message[Config.Locales].GetItem, Config.Timer[data.level])

        if data.level == "facile" then
            timer = Config.Timer.facile
            exports.rprogress:Start("", timer)
        elseif data.level == "moyen" then
            timer = Config.Timer.moyen
            exports.rprogress:Start("", timer)
        elseif data.level == "difficile" then
            timer = Config.Timer.difficile
            exports.rprogress:Start("", timer)
        end

        FreezeEntityPosition(vehicle, false)
        FreezeEntityPosition(playerPed, false)
        TriggerServerEvent("s4na_gofast:coffreitem", plate, data.level)
        ESX.ShowNotification(Config.Message[Config.Locales].Start, 7000)

        destinationBlip = AddBlipForCoord(livraisonCoords.x, livraisonCoords.y, 0.0)
        SetBlipRoute(destinationBlip, true)
        SetBlipHighDetail(destinationBlip, true)
        SetBlipColour(destinationBlip, 5)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(".GoFast")
        EndTextCommandSetBlipName(destinationBlip)

        CreateThread(function()
            while not delivered do
                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                local distance = #(playerCoords - livraisonCoords)

                if distance < 5.0 then
                    ESX.ShowHelpNotification(Config.Message[Config.Locales].ShowHelpNotification2)
                    if IsControlJustReleased(0, 38) then
                        if IsPedInAnyVehicle(playerPed, false) then
                            local veh = GetVehiclePedIsIn(playerPed, false)
                            local vehPlate = GetVehicleNumberPlateText(veh)
                            if vehPlate == plate then
                                FreezeEntityPosition(veh, true)
                                FreezeEntityPosition(playerPed, true)

                                FreezeEntityPosition(veh, false)
                                FreezeEntityPosition(playerPed, false)
                                local damagePercentage = (100.0 -((GetVehicleBodyHealth(vehicle) / 1000.0) * 100)) * Config.DamageMultiplier

                                TriggerServerEvent('s4na_gofast:deliver', plate, data.level, itemName, reward, Config.Livraison[data.level].timer, damagePercentage)
                            else
                                ESX.ShowNotification(Config.Message[Config.Locales].NotCar, 7000)
                            end
                        else
                            ESX.ShowNotification(Config.Message[Config.Locales].NoVehicleLivraison, 7000)
                        end
                    end
                end
                Wait(0)
            end
        end)
    end
end)

RegisterNetEvent('s4na_gofast:rprogress')
AddEventHandler('s4na_gofast:rprogress', function(level)
    delivered = true

    local vehicleped = GetVehiclePedIsIn(PlayerPedId(), false) 
    if vehicleped then
        FreezeEntityPosition(vehicleped, true)
    end

    exports.rprogress:Start("", Config.Livraison[level].timer)

    if vehicleped then
        FreezeEntityPosition(vehicleped, false)
    end

    ESX.ShowNotification(Config.Message[Config.Locales].DeleteVehicle:format(math.floor(Config.DurationSupprimerVehicle)), 7000)

    CreateThread(function()
        local ButtonsHandle = RequestScaleformMovie('INSTRUCTIONAL_BUTTONS')
        while not HasScaleformMovieLoaded(ButtonsHandle) do
            Wait(0)
        end
    
        CallScaleformMovieMethod(ButtonsHandle, 'CLEAR_ALL')
        CallScaleformMovieMethod(ButtonsHandle, 'DRAW_INSTRUCTIONAL_BUTTONS')
    
        local startTime = GetGameTimer()
        local duration = Config.DurationSupprimerVehicle or 3
    
        local playerPed = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(playerPed, false)
    
        while GetGameTimer() - startTime < (duration * 60000) do
            Wait(0)
    
            local remainingTime = (duration * 60000) - (GetGameTimer() - startTime)
            local minutes = math.floor(remainingTime / 60000)
            local seconds = math.floor((remainingTime % 60000) / 1000)
            local formattedTime = string.format("Temps restant: %02d:%02d", minutes, seconds)
    
            BeginScaleformMovieMethod(ButtonsHandle, 'SET_DATA_SLOT')
            ScaleformMovieMethodAddParamInt(1)
            ScaleformMovieMethodAddParamPlayerNameString(formattedTime)
            EndScaleformMovieMethod()
    
            CallScaleformMovieMethod(ButtonsHandle, 'DRAW_INSTRUCTIONAL_BUTTONS')
            DrawScaleformMovieFullscreen(ButtonsHandle, 255, 255, 255, 255)
        end
    
        if vehicle and DoesEntityExist(vehicle) then
            SetEntityHealth(vehicle, 0)
            SetVehicleEngineHealth(vehicle, 0)
            SetVehicleBodyHealth(vehicle, 0)
            SetVehicleFuelLevel(vehicle, 0)
            SetVehicleDoorsLocked(vehicle, 2)
    
            if Config.MacronExplosion then
                SendNUIMessage({ action = "playSound", volume = 1.0 })
    
                if exports.rprogress then
                    exports.rprogress:Start(" ", 4000)
                end
    
                AddExplosion(GetEntityCoords(vehicle), 4, 1.0, true, false, 1.0, false)
            end
    
            Wait(30000)
    
            if DoesEntityExist(vehicle) then
                DeleteEntity(vehicle)
            end
        end
    
        SetScaleformMovieAsNoLongerNeeded(ButtonsHandle)
    end)
end)