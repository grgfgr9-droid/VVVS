    -- Initialisation ESX
    local ESXFramework = exports[Config.Framework]
    ESX = ESXFramework.getSharedObject()

    local currentDoorObject = nil
    local isNearVehicleDoor = false
    local targetedDoor = nil
    local targetedVehicle = nil
    Door = {}

    -- Fonction pour charger un modèle
    function LoadModel(modelName)
        local modelHash = GetHashKey(modelName)
        RequestModel(modelHash)
        local startTime = GetGameTimer()
        while not HasModelLoaded(modelHash) and GetGameTimer() - startTime < 5000 do
            Wait(10)
        end
        return HasModelLoaded(modelHash)
    end

    -- Fonction pour charger une animation
    function LoadAnimationDict(animDict)
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(10)
        end
    end

    -- Fonction pour dessiner du texte 3D à l'écran
    function Draw3DText(x, y, z, text)
        local onScreen, screenX, screenY = World3dToScreen2d(x, y, z)
        local camCoords = table.unpack(GetGameplayCamCoords())

        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(true)
        AddTextComponentString(text)
        DrawText(screenX, screenY)

        local textWidth = string.len(text) / 370
        DrawRect(screenX, screenY + 0.0125, 0.015 + textWidth, 0.03, 0, 0, 0, 75)
    end

    -- Thread pour détecter la porte cassée la plus proche d'un véhicule
    function TrackNearbyDamagedDoor()
        Citizen.CreateThread(function()
            while true do
                Wait(500)
                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                local closestVehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 5.0, 0, 71)

                isNearVehicleDoor = false
                targetedDoor = nil
                targetedVehicle = nil

                if DoesEntityExist(closestVehicle) then
                    local doors = {
                        {id = 0, name = "la porte avant gauche"},
                        {id = 1, name = "la porte avant droite"},
                        {id = 2, name = "la porte arrière gauche"},
                        {id = 3, name = "la porte arrière droite"},
                    }
                    local closestDistance = 999.9
                    local selectedDoor = nil

                    for _, door in ipairs(doors) do
                        if IsVehicleDoorDamaged(closestVehicle, door.id) then
                            local doorCoords = GetEntryPositionOfDoor(closestVehicle, door.id)
                            if doorCoords then
                                local distance = #(playerCoords - doorCoords)
                                if distance <= 0.7 and distance < closestDistance then
                                    closestDistance = distance
                                    selectedDoor = {
                                        id = door.id,
                                        coords = doorCoords,
                                        name = door.name,
                                        missing = true
                                    }
                                    isNearVehicleDoor = true
                                    targetedVehicle = closestVehicle
                                end
                            end
                        end
                    end

                    targetedDoor = selectedDoor
                end
            end
        end)
    end

    -- Fonction pour récupérer la déformation des véhicules
    function GetVehicleDeformations(vehicle)
        local minDim, maxDim = GetModelDimensions(GetEntityModel(vehicle))
        local deformationPoints = {}

        local offsets = {
            vector3(0.0, maxDim.y, 0.0),
            vector3(maxDim.x * 0.5, maxDim.y * 0.8, 0.0),
            vector3(-maxDim.x * 0.5, maxDim.y * 0.8, 0.0),
            vector3(0.0, minDim.y, 0.0),
            vector3(maxDim.x * 0.5, minDim.y * 0.8, 0.0),
            vector3(-maxDim.x * 0.5, minDim.y * 0.8, 0.0),
            vector3(maxDim.x, 0.0, 0.0),
            vector3(-maxDim.x, 0.0, 0.0),
            vector3(maxDim.x * 0.8, maxDim.y * 0.5, 0.0),
            vector3(-maxDim.x * 0.8, maxDim.y * 0.5, 0.0),
            vector3(maxDim.x * 0.8, minDim.y * 0.5, 0.0),
            vector3(-maxDim.x * 0.8, minDim.y * 0.5, 0.0),
            vector3(0.0, 0.0, maxDim.z),
            vector3(0.0, 0.0, minDim.z)
        }

        for i, offset in ipairs(offsets) do
            local deformation = GetVehicleDeformationAtPos(vehicle, offset.x, offset.y, offset.z)
            deformationPoints[i] = {offset = offset, deformation = deformation}
        end

        return deformationPoints
    end

    -- Fonction pour appliquer les déformations précédentes à un véhicule
    function ApplyVehicleDeformations(vehicle, deformations)
        for _, data in ipairs(deformations) do
            local currentDeformation = GetVehicleDeformationAtPos(vehicle, data.offset.x, data.offset.y, data.offset.z)
            if #currentDeformation < #data.deformation then
                SetVehicleDamage(vehicle, data.offset.x, data.offset.y, data.offset.z, 100.0, 150.0, true)
            end
        end
    end

    -- Event pour utiliser une porte
    RegisterNetEvent("benewww:mechanic:usedoor")
    AddEventHandler("benewww:mechanic:usedoor", function()
        local playerJob = ESX.GetPlayerData().job.name
        local allowed = false

        for _, job in ipairs(Config.Jobs) do
            if playerJob == job then
                allowed = true
                break
            end
        end

        if allowed then
            Door.TakeDoor()
            TriggerServerEvent("items:used", "door")
        else
            ESX.ShowNotification("~r~Vos compétences sont limitées, vous ne pouvez pas utiliser cet item")
        end
    end)

    -- Fonction principale pour utiliser une porte
    function Door.TakeDoor()
        TrackNearbyDamagedDoor()
        local playerPed = PlayerPedId()

        -- Supprimer l'objet précédent si existant
        if currentDoorObject and DoesEntityExist(currentDoorObject) then
            ClearPedTasks(playerPed)
            DeleteEntity(currentDoorObject)
            currentDoorObject = nil
            return
        end

        local animDict = "beachanims@molly"
        local animName = "beachanim_surf_clip"
        LoadAnimationDict(animDict)

        local doorModel = "imp_prop_impexp_car_door_03a"
        if not LoadModel(doorModel) then return end

        local coords = GetEntityCoords(playerPed)
        currentDoorObject = CreateObject(GetHashKey(doorModel), coords.x, coords.y, coords.z + 0.2, true, true, false)
        AttachEntityToEntity(currentDoorObject, playerPed, GetPedBoneIndex(playerPed, 28252),
            -0.05, 0.8, -0.1, 15.0, 280.0, -1.0, true, true, false, true, 1, true)

        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)

        Citizen.CreateThread(function()
            while currentDoorObject and DoesEntityExist(currentDoorObject) do
                Wait(3)
                if not isNearVehicleDoor then
                    ESX.ShowHelpNotification("~r~Approchez vous d'un véhicule~s~\n~INPUT_FRONTEND_RRIGHT~ pour annuler")
                else
                    local doorName = (targetedDoor and targetedDoor.name) or "LA PORTE"
                    ESX.ShowHelpNotification("~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_THROW_GRENADE~ pour réparer " .. doorName)
                end

                -- Annuler
                if IsControlJustPressed(0, 194) then
                    ClearPedTasks(playerPed)
                    DeleteEntity(currentDoorObject)
                    currentDoorObject = nil
                    TriggerServerEvent("items:usedd", "door")
                    break
                end

                -- Réparer
                if IsControlJustPressed(0, 47) then
                    if isNearVehicleDoor and targetedDoor and targetedVehicle and DoesEntityExist(targetedVehicle) then
                        local repairVehicle = targetedVehicle
                        local repairDoor = targetedDoor
                        if IsVehicleDoorDamaged(repairVehicle, repairDoor.id) then
                            local bodyHealth = GetVehicleBodyHealth(repairVehicle)
                            local engineHealth = GetVehicleEngineHealth(repairVehicle)
                            local petrolHealth = GetVehiclePetrolTankHealth(repairVehicle)
                            local savedDeformations = GetVehicleDeformations(repairVehicle)

                            ClearPedTasks(playerPed)
                            DeleteEntity(currentDoorObject)
                            currentDoorObject = nil

                            -- Démarre la barre de progression DUI pendant la réparation
                            if DUI and DUI.StartDUI then
                                local pos = (repairDoor and repairDoor.coords) and vector3(repairDoor.coords.x, repairDoor.coords.y, repairDoor.coords.z + 0.7) or GetEntityCoords(playerPed)
                                DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
                            end

                            TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_WELDING", 0, true)
                            Citizen.Wait(8000)
                            ClearPedTasksImmediately(playerPed)
                            SetVehicleFixed(repairVehicle)
                            Citizen.Wait(100)
                            SetVehicleBodyHealth(repairVehicle, bodyHealth)
                            SetVehicleEngineHealth(repairVehicle, engineHealth)
                            SetVehiclePetrolTankHealth(repairVehicle, petrolHealth)
                            Citizen.Wait(50)
                            ApplyVehicleDeformations(repairVehicle, savedDeformations)

                            ESX.ShowNotification("~g~" .. ((repairDoor and repairDoor.name) or "LA PORTE") .. " a été réparée !")
                            isNearVehicleDoor = false
                            targetedDoor = nil
                            break
                        else
                            ESX.ShowNotification("~r~Cette porte n'est pas cassée !")
                            break
                        end
                    else
                        ESX.ShowNotification("~r~Vous devez être près d'une porte cassée !")
                    end
                end
            end
        end)
    end

    -- Nettoyage lors de l'arrêt de la ressource
    AddEventHandler("onResourceStop", function(resourceName)
        if GetCurrentResourceName() ~= resourceName then return end
        local playerPed = PlayerPedId()
        ClearPedTasksImmediately(playerPed)
        if currentDoorObject and DoesEntityExist(currentDoorObject) then
            DeleteEntity(currentDoorObject)
            currentDoorObject = nil
        end
    end)
