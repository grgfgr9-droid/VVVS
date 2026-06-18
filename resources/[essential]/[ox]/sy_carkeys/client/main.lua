lib.locale()

    local vehiculocerrado = nil

    -- Normalisation des plaques: supprime espaces et met en MAJ pour comparaison robuste
    local function normPlate(s)
        if not s then return nil end
        s = string.gsub(s, "%s+", "")
        return string.upper(s)
    end



    local function hasKeyForPlate(plate)
        if not plate or plate == '' then return false end
        local keys = exports.ox_inventory:Search('slots', Keys.ItemName) or {}
        local p = normPlate(plate)
        for i, v in ipairs(keys) do
            local meta = v.metadata or {}
            local vPlate = normPlate(meta.plate or meta.Plate or meta.matricula or meta.Matricula)
            if vPlate == p then
                return true
            end
        end
        return false
    end

    local ownedPlateCache = {}
    local function isPlayerOwnedPlate(plate)
        if not plate or plate == '' then return false end
        local p = normPlate(plate)
        if ownedPlateCache[p] ~= nil then return ownedPlateCache[p] end
        local owned = lib.callback.await('sy_carkeys:isOwnedPlate', false, p)
        ownedPlateCache[p] = owned and true or false
        return ownedPlateCache[p]
    end

local enforceEngineLock = false
local restrictedVehicle = 0
local lastNoKeyMsgTime = 0
local manualEngineLock = false
local driverVeh = 0
local engineOnAtEntry = false
local entryPlate = nil
local lockedVehicles = {}

CreateThread(function()
    while true do
        if enforceEngineLock and restrictedVehicle ~= 0 then
            DisableControlAction(0, 71, true)
            DisableControlAction(0, 72, true)
            SetVehicleEngineOn(restrictedVehicle, false, true, true)
            SetVehicleUndriveable(restrictedVehicle, true)
            if IsDisabledControlJustPressed(0, 71) and not manualEngineLock then
                local now = GetGameTimer()
                if now - lastNoKeyMsgTime > 1500 then
                    TriggerEvent('sy_carkeys:Notification', locale('title'), locale('key_not_owned_car'), 'error')
                    lastNoKeyMsgTime = now
                end
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    while true do
        local ped = cache.ped
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(veh, -1) == ped then
                if veh ~= driverVeh then
                    driverVeh = veh
                    engineOnAtEntry = GetIsVehicleEngineRunning(veh)
                    entryPlate = GetVehicleNumberPlateText(veh)
                end
                local plate = GetVehicleNumberPlateText(veh)
                local netId = NetworkGetNetworkIdFromEntity(veh)
                local owned = isPlayerOwnedPlate(plate)
                local isGloballyLocked = lockedVehicles[netId] and true or false
                if manualEngineLock then
                    enforceEngineLock = true
                    restrictedVehicle = veh
                elseif not owned then
                    enforceEngineLock = false
                    restrictedVehicle = 0
                elseif isGloballyLocked then
                    if hasKeyForPlate(plate) then
                        TriggerServerEvent('sy_carkeys:EngineUnlock', netId)
                        lockedVehicles[netId] = nil
                        enforceEngineLock = false
                        restrictedVehicle = 0
                        SetVehicleUndriveable(veh, false)
                    else
                        enforceEngineLock = true
                        restrictedVehicle = veh
                        SetVehicleEngineOn(veh, false, true, true)
                        SetVehicleUndriveable(veh, true)
                    end
                else
                    if engineOnAtEntry then
                        enforceEngineLock = false
                        restrictedVehicle = 0
                    else
                        if hasKeyForPlate(plate) then
                            enforceEngineLock = false
                            restrictedVehicle = 0
                            SetVehicleUndriveable(veh, false)
                        else
                            enforceEngineLock = true
                            restrictedVehicle = veh
                            SetVehicleEngineOn(veh, false, true, true)
                        end
                    end
                end
            else
                enforceEngineLock = false
                restrictedVehicle = 0
                manualEngineLock = false
                driverVeh = 0
                engineOnAtEntry = false
                entryPlate = nil
            end
        else
            enforceEngineLock = false
            restrictedVehicle = 0
            manualEngineLock = false
            driverVeh = 0
            engineOnAtEntry = false
            entryPlate = nil
        end
        Wait(200)
    end
end)

    exports('HasVehicleKey', function(plate)
        return hasKeyForPlate(plate)
    end)

RegisterCommand('stopmoteur', function()
        local ped = cache.ped
        if not IsPedInAnyVehicle(ped, false) then
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('dentrocar'), 'error')
            return
        end
        local veh = GetVehiclePedIsIn(ped, false)
        if GetPedInVehicleSeat(veh, -1) ~= ped then
            TriggerEvent('sy_carkeys:Notification', locale('title'), 'Tu dois être conducteur du véhicule.', 'error')
            return
        end
    if not GetIsVehicleEngineRunning(veh) then
        TriggerEvent('sy_carkeys:Notification', locale('title'), 'Moteur déjà arrêté.', 'alert')
        return
    end
    manualEngineLock = true
    restrictedVehicle = veh
    enforceEngineLock = true
    SetVehicleEngineOn(veh, false, true, true)
    local netId = NetworkGetNetworkIdFromEntity(veh)
    TriggerServerEvent('sy_carkeys:EngineLock', netId)
    TriggerEvent('sy_carkeys:Notification', locale('title'), 'Moteur arrêté.', 'success')
end, false)
    vehiculocerrado = SetInterval(function()
        local ped = cache.ped
        if DoesEntityExist(GetVehiclePedIsTryingToEnter(ped)) then
            local veh = GetVehiclePedIsTryingToEnter(ped)
            local lock = GetVehicleDoorLockStatus(veh)
            if lock == 4 then
                ClearPedTasks(ped)
            end
        else
            SetInterval(vehiculocerrado, 500)
        end
end, 10)

    RegisterNetEvent('sy_carkeys:llavesindatos', function(data)
        if not data or not data.metadata or not data.metadata.plate then
            print('^1[sy_carkeys] Pas de metadata ou pas de plaque pour cette clé.^7')
            return
        end

        print('^2[sy_carkeys] Clé valide pour le véhicule :^7 ' .. data.metadata.plate)
end)

RegisterNetEvent('sy_carkeys:EngineLock')
AddEventHandler('sy_carkeys:EngineLock', function(netId)
    if netId then
        lockedVehicles[netId] = true
        local veh = NetworkGetEntityFromNetworkId(netId)
        if veh and veh ~= 0 then
            SetVehicleEngineOn(veh, false, true, true)
        end
    end
end)

RegisterNetEvent('sy_carkeys:EngineUnlock')
AddEventHandler('sy_carkeys:EngineUnlock', function(netId)
    if netId then
        lockedVehicles[netId] = nil
    end
end)

    lib.addKeybind({
        name = 'car_key',
        description = locale('keybindDesc'),
        defaultKey = Keys.Key,
        onPressed = function()
            AbrirCerrarPuertas()
        end
    })

    function AbrirCerrarPuertas()
        local ped = cache.ped
        local playerCoords = GetEntityCoords(ped)
        local closet = lib.getClosestVehicle(playerCoords, Keys.Distance, true)
        -- Si le joueur est dans un véhicule, on cible ce véhicule directement
        if IsPedInAnyVehicle(ped, false) then
            closet = GetVehiclePedIsIn(ped, false)
        end
        if closet then
            local prop = GetHashKey('p_car_keys_01')

            RequestModel(prop)
            while not HasModelLoaded(prop) do
                Wait(10)
            end
            local prop = CreateObject(prop, 1.0, 1.0, 1.0, 1, 1, 0)


            local plate = normPlate(GetVehicleNumberPlateText(closet))
    
            local key = nil
            local keys = exports.ox_inventory:Search('slots', Keys.ItemName) or {}
            for i, v in ipairs(keys) do
                local meta = v.metadata or {}
                local vPlate = normPlate(meta.plate or meta.Plate or meta.matricula or meta.Matricula)
                if vPlate == plate then
                    key = v
                    break
                end
            end

            if not key then
                -- Debug utile si jamais la clé n'est pas trouvée
                -- print(('^3[sy_carkeys] Aucune clé correspondante. Plaque véhicule=%s^7'):format(tostring(plate)))
                TriggerEvent('sy_carkeys:Notification', locale('title'), locale('key_not_owned_car'), 'error')
                return
            end
            if not IsPedInAnyVehicle(ped, true) then
                AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 57005), 0.08, 0.039, 0.0, 0.0, 0.0, 0.0, true,
                    true, false, true, 1, true)
            elseif not key then

            end
            if not IsPedInAnyVehicle(ped, true) then
                TaskPlayAnim(ped, "anim@mp_player_intmenu@key_fob@", "fob_click_fp", 8.0, 8.0, -1, 48, 1, false, false, false)
            elseif not key then

            end
            local EstadoPuertas = GetVehicleDoorLockStatus(closet)

        if EstadoPuertas == 4 then
            SetVehicleDoorsLocked(closet, 1)
            PlayVehicleDoorOpenSound(closet, 0)
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('unlock_veh'), 'success')
            LucesLocas(closet,prop)
        elseif EstadoPuertas == 1 then
            SetVehicleDoorsLocked(closet, 4)
            if isPlayerOwnedPlate(plate) then
                SetVehicleEngineOn(closet, false, true, true)
            end
            PlayVehicleDoorCloseSound(closet, 1)
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('lock_veh'), 'alert')
            LucesLocas(closet,prop)
        end
        else
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('no_veh_nearby'), 'error')
            return
        end
    end

    function LucesLocas(closet,prop)
        SetVehicleLights(closet, 2)
        Wait(250)
        SetVehicleLights(closet, 0)
        Wait(250)
        SetVehicleLights(closet, 2)
        Wait(250)
        SetVehicleLights(closet, 0)
        Wait(600)
        DetachEntity(prop, false, false)
        DeleteEntity(prop)
    end

    AddEventHandler('sy_carkeys:AddKeysCars', function()
        local ped = cache.ped
        local playerVehicle = GetVehiclePedIsIn(ped, false)
        if playerVehicle ~= 0 then
            local vehicleProps = lib.getVehicleProperties(playerVehicle)
            local model = GetEntityModel(playerVehicle)
            local name = GetDisplayNameFromVehicleModel(model)
            TriggerServerEvent('sy_carkeys:CreateKey', vehicleProps.plate, name)
        else
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('dentrocar'), 'error')
        end
    end)





    function CarKey()
        local ped = cache.ped
        local pedcords = GetEntityCoords(ped)
        local car = lib.getClosestVehicle(pedcords, Keys.DistanceCreate, true)
        local model = GetEntityModel(car)
        local name = GetDisplayNameFromVehicleModel(model)
        local plate = GetVehicleNumberPlateText(car)
        if car == nil then
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('nocarcerca'), 'error')
        else
            exports.rprogress:Start("", 1000)
            TriggerServerEvent('sy_carkeys:KeyOnBuy', plate, name)

        end
    end

    exports('CarKey', CarKey)



    function CarKeyBuy()
        local ped = cache.ped
        local pedcords = GetEntityCoords(ped)
        local car = lib.getClosestVehicle(pedcords, Keys.DistanceCreate, true)
        local model = GetEntityModel(car)
        local name = GetDisplayNameFromVehicleModel(model)
        local plate = GetVehicleNumberPlateText(car)
        if car == nil then
            TriggerEvent('sy_carkeys:Notification', locale('title'), locale('nocarcerca'), 'error')
        else
            TriggerServerEvent('sy_carkeys:KeyOnBuy', plate, name)
        end
    end

    exports('CarKeyBuy', CarKeyBuy)
